#!/usr/bin/env python3
"""Static consistency checks for an OpenCore EFI folder.

Complements ocvalidate (which checks the config schema) with checks against
the files on disk:
  - config.plist parses
  - every ACPI/Add, UEFI/Drivers, Misc/Tools path exists
  - every Kernel/Add bundle, executable and Info.plist exists,
    and CFBundleExecutable matches the ExecutablePath
  - no duplicate bundle identifiers among enabled kexts
  - every non-Apple OSBundleLibraries dependency of an enabled kext is
    provided by an enabled kext listed *earlier* (load order)
  - lists files on disk that config.plist never references (orphans)

Usage: python3 -I validate_efi.py <path to EFI folder>
Exit code 0 = no errors (warnings may still be printed).
"""
import os
import plistlib
import sys

errors, warnings = [], []


def err(msg):
    errors.append(msg)
    print("ERROR  ", msg)


def warn(msg):
    warnings.append(msg)
    print("WARN   ", msg)


def ok(msg):
    print("OK     ", msg)


def main(efi):
    oc = os.path.join(efi, "OC")
    for required in ("BOOT/BOOTx64.efi", "OC/OpenCore.efi", "OC/config.plist"):
        if os.path.isfile(os.path.join(efi, required)):
            ok(f"structure: {required}")
        else:
            err(f"structure: missing {required}")
    try:
        with open(os.path.join(oc, "config.plist"), "rb") as f:
            cfg = plistlib.load(f)
        ok("config.plist parses as a plist")
    except Exception as exc:  # noqa: BLE001 - report any parse failure
        err(f"config.plist does not parse: {exc}")
        return

    referenced = set()

    for entry in cfg["ACPI"]["Add"]:
        rel = os.path.join("ACPI", entry["Path"])
        referenced.add(rel)
        state = "enabled" if entry["Enabled"] else "disabled"
        if os.path.isfile(os.path.join(oc, rel)):
            ok(f"ACPI    {entry['Path']} ({state})")
        else:
            err(f"ACPI    {entry['Path']} referenced but missing")

    for entry in cfg["UEFI"]["Drivers"]:
        if not isinstance(entry, dict):
            err(f"Driver  {entry!r} uses the pre-0.7.3 string format; OpenCore will not load it")
            continue
        rel = os.path.join("Drivers", entry["Path"])
        referenced.add(rel)
        if os.path.isfile(os.path.join(oc, rel)):
            ok(f"Driver  {entry['Path']} ({'enabled' if entry['Enabled'] else 'disabled'})")
        else:
            err(f"Driver  {entry['Path']} referenced but missing")

    for entry in cfg["Misc"]["Tools"]:
        rel = os.path.join("Tools", entry["Path"])
        referenced.add(rel)
        if os.path.isfile(os.path.join(oc, rel)):
            ok(f"Tool    {entry['Path']}")
        else:
            err(f"Tool    {entry['Path']} referenced but missing")

    provided = {}  # bundle id -> index of the enabled kext providing it
    for idx, entry in enumerate(cfg["Kernel"]["Add"]):
        bundle = os.path.join(oc, "Kexts", entry["BundlePath"])
        referenced.add(os.path.join("Kexts", entry["BundlePath"].split("/")[0]))
        name = entry["BundlePath"]
        info_path = os.path.join(bundle, entry["PlistPath"])
        if not os.path.isfile(info_path):
            err(f"Kext    {name}: {entry['PlistPath']} missing")
            continue
        with open(info_path, "rb") as f:
            info = plistlib.load(f)
        exe = entry["ExecutablePath"]
        if exe:
            if not os.path.isfile(os.path.join(bundle, exe)):
                err(f"Kext    {name}: executable {exe} missing")
            elif os.path.basename(exe) != info.get("CFBundleExecutable"):
                err(f"Kext    {name}: ExecutablePath {exe} != CFBundleExecutable {info.get('CFBundleExecutable')}")
        version = info.get("CFBundleShortVersionString") or info.get("CFBundleVersion")
        if not entry["Enabled"]:
            ok(f"Kext    {name} {version} (disabled)")
            continue
        bid = info["CFBundleIdentifier"]
        if bid in provided:
            err(f"Kext    duplicate bundle id {bid} ({name})")
        provided[bid] = idx
        for lib in info.get("OSBundleLibraries", {}):
            if lib.startswith("com.apple."):
                continue
            if lib not in provided:
                err(f"Kext    {name} needs {lib}, which is not loaded before it")
        ok(f"Kext    {name} {version} [{bid}]")

    for folder in ("ACPI", "Drivers", "Tools", "Kexts"):
        path = os.path.join(oc, folder)
        if not os.path.isdir(path):
            continue
        for item in sorted(os.listdir(path)):
            if os.path.join(folder, item) not in referenced:
                warn(f"orphan  {folder}/{item} is on disk but not referenced in config.plist")

    print(f"\n{len(errors)} error(s), {len(warnings)} warning(s)")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
    sys.exit(1 if errors else 0)
