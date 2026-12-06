# SMBIOS Guide — Your Own Serial, MLB, UUID and ROM

The `EFI/OC/config.plist` in this repository ships with **placeholder** SMBIOS values from OpenCore's sample config:

| Field (`PlatformInfo → Generic`) | Placeholder | You must replace it with |
|---|---|---|
| `SystemProductName` | `MacBookAir7,2` | Keep this value |
| `SystemSerialNumber` | `W00000000001` | A generated MacBookAir7,2 serial |
| `MLB` | `M0000000000000001` | The board serial generated together with that serial |
| `SystemUUID` | `00000000-0000-0000-0000-000000000000` | A fresh random UUID |
| `ROM` | `112233445566` | The MAC address of your I218-LM Ethernet |

macOS installs and boots with the placeholders, but you should personalise them **before** installing. Changing the serial later makes macOS treat it as a different Mac (iCloud, iMessage, Find My).

**Never** use values copied from a public repository, a video or a forum post, including the values found in this repository's history (tag `original-efi`). Anyone else using them collides with you.

## Why MacBookAir7,2

A real MacBookAir7,2 (13-inch, Early 2015) has a Broadwell-U CPU, like the i5-5300U. It is supported up to macOS Monterey, which is the target here. Don't change the model.

## Step 1 — Generate serial, MLB and UUID

### Windows: GenSMBIOS

1. Install Python 3 from <https://www.python.org/downloads/>. Tick **Add python.exe to PATH**.
2. Download [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) (*Code → Download ZIP*), extract it, and run `GenSMBIOS.bat`.
3. In the menu, first choose the option that **installs/updates MacSerial**.
4. Choose **Generate SMBIOS** and type `MacBookAir7,2 1` (one set).
5. Copy the printed **Serial**, **Board Serial** (= MLB) and **SmUUID** into a text file.

GenSMBIOS can also write the values into a selected `config.plist`. Either way, check the result in ProperTree (step 3).

### Linux or macOS: macserial

`macserial` is in the OpenCore 1.0.4 release zip under `Utilities/macserial/`. Use `macserial.linux` on Linux and `macserial` on macOS.

```
./macserial -m MacBookAir7,2 -n 1
uuidgen
```

The output line is `Serial | MLB`.

> **Linux caveat:** `macserial.linux` seeds its random generator from the clock. Two runs in the same second print the same serial. Generate a batch (`-n 1000`) and pick a random line, for example `./macserial -m MacBookAir7,2 -n 1000 | shuf -n 1`.

## Step 2 — Check the serial with Apple

1. Open <https://checkcoverage.apple.com> and enter the serial.
2. You want **"Please enter a valid serial number"**. That means no real Mac uses it.
3. If Apple shows a purchase date or coverage, the serial belongs to a real Mac. Generate another one.

## Step 3 — Get your ROM (Ethernet MAC address)

In Windows, open a terminal:

```
getmac /v /fo list
```

Find the entry whose connection name is the **Ethernet** (Intel I218-LM) adapter. Take its *Physical Address*, for example `A1-B2-C3-D4-E5-F6`, and drop the dashes: `A1B2C3D4E5F6`.

After macOS is installed you can confirm it with `ifconfig en0 | grep ether`.

## Step 4 — Edit config.plist with ProperTree

1. Download [ProperTree](https://github.com/corpnewt/ProperTree) and run `ProperTree.bat` (Windows) or `ProperTree.command` (macOS), or `python3 ProperTree.py`.
2. Open the `EFI/OC/config.plist` **on your USB drive** (not the copy in the git repository).
3. Expand `PlatformInfo → Generic` and edit:
   - `SystemSerialNumber` ← the serial
   - `MLB` ← the board serial (17 characters)
   - `SystemUUID` ← the UUID (format `XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX`)
   - `ROM` ← the MAC address as data. In ProperTree, data values are shown as hex in angle brackets; type `A1B2C3D4E5F6`
4. Save.

Leave `Automatic`, `UpdateSMBIOS` and the other PlatformInfo switches as they are.

## Step 5 — Validate

From the downloaded release (or repository) folder:

```
python3 -I tools/validate_efi.py <USB>/EFI
<OpenCore-1.0.4>/Utilities/ocvalidate/ocvalidate <USB>/EFI/OC/config.plist
```

Use `ocvalidate.exe` on Windows and `ocvalidate.linux` on Linux. Both must report no errors.

## Keep your values private

- Keep a copy of your personalised `config.plist` in a private place (a password manager, a private drive).
- **Do not commit it to a public repository.** This repository's CI rejects any config that does not contain the placeholders.
- If your values ever become public, generate new ones. Then sign out of iCloud/iMessage in macOS, change the values, reset NVRAM and sign in again.
