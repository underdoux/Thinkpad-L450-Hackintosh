#!/usr/bin/env python3
"""Check config.plist ACPI renames against this laptop's dumped ACPI tables.

OpenCore applies ACPI/Patch to the firmware tables *before* ACPI/Add, so a
rename only takes effect if its Find bytes exist in the dumped DSDT/SSDTs.
A rename with zero matches means its paired SSDT would redefine an existing
object (AE_ALREADY_EXISTS) - keep that pair disabled.

Usage:
  python3 -I check_acpi_patches.py <config.plist> <DSDT.aml> [SSDT-*.aml ...]

Dump the tables on Windows with SSDTTime ("Dump the current system's ACPI
tables"); pass every .aml from its Results/ACPI folder.
Exit code 1 if any *enabled* patch has zero matches.
"""
import plistlib
import sys

# 4-byte name renames legitimately match many call sites; method-definition
# finds (name + arg-count byte, or longer patterns) should match exactly once.
NAME_LENGTH = 4


def load_tables(paths):
    tables = []
    for path in paths:
        with open(path, "rb") as f:
            data = f.read()
        if len(data) < 36:
            sys.exit(f"{path}: too small to be an ACPI table")
        tables.append({
            "path": path,
            "sig": data[0:4],
            "oem_table_id": data[16:24],
            "data": data,
        })
    return tables


def applies_to(patch, table):
    sig = patch.get("TableSignature", b"")
    if sig and sig != table["sig"]:
        return False
    oem = patch.get("OemTableId", b"")
    if oem and oem != table["oem_table_id"]:
        return False
    length = patch.get("TableLength", 0)
    return not (length and length != len(table["data"]))


def main(config_path, table_paths):
    with open(config_path, "rb") as f:
        cfg = plistlib.load(f)
    tables = load_tables(table_paths)
    print("Tables:", ", ".join(f"{t['sig'].decode(errors='replace')}:{t['path']}" for t in tables))
    print()

    failures = 0
    for patch in cfg["ACPI"]["Patch"]:
        find = patch["Find"]
        if patch.get("Mask"):
            print(f"SKIP  {patch['Comment']}: masked patches are not checked")
            continue
        hits = {}
        for table in tables:
            if applies_to(patch, table):
                count = table["data"].count(find)
                if count:
                    hits[table["path"]] = count
        total = sum(hits.values())
        state = "enabled " if patch["Enabled"] else "disabled"
        where = ", ".join(f"{p} x{n}" for p, n in hits.items()) or "-"
        if total == 0:
            verdict = "NO MATCH  -> keep this patch and its paired SSDT disabled"
            if patch["Enabled"]:
                failures += 1
        elif total == 1:
            verdict = "OK (unique)"
        elif len(find) <= NAME_LENGTH:
            verdict = f"OK ({total} matches; normal for a name rename - review the call sites)"
        else:
            verdict = f"REVIEW ({total} matches for a method/pattern patch; expected 1)"
        print(f"[{state}] {patch['Comment']}")
        print(f"           find {find.hex()}  matches: {where}")
        print(f"           {verdict}")
    print()
    print("Enabled patches with no match:", failures)
    return failures


if __name__ == "__main__":
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    sys.exit(1 if main(sys.argv[1], sys.argv[2:]) else 0)
