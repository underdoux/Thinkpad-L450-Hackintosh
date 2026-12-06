# Post-Installation

Do these steps once macOS boots from the SSD through the USB.

## 1. Boot without the USB: copy OpenCore to the SSD

The SSD has an EFI system partition (ESP). OpenCore must be copied there.

1. In macOS, open Terminal:
   ```
   diskutil list
   ```
   Find the SSD (`disk0`, *KLEVV*) and its `EFI` partition (usually `disk0s1`). Find the USB's EFI partition too: the FAT32 partition on the USB disk, or `diskNs1` for a `createinstallmedia` USB.
2. Mount both and check their names:
   ```
   sudo diskutil mount disk0s1        # SSD ESP
   sudo diskutil mount diskNs1        # USB EFI partition (skip if the USB is already mounted as a FAT32 volume)
   ls /Volumes
   ```
   Two partitions named `EFI` show up as `EFI` and `EFI 1`. Run `diskutil info /Volumes/EFI | grep "Device Node"` to see which is which.
3. Copy the EFI **from the USB**; it contains your personalised config.

### macOS only on the SSD

The SSD ESP is empty or contains only an old `EFI/BOOT`:

```
sudo cp -R "/Volumes/<USB>/EFI" "/Volumes/<SSD-EFI>/"
```

The firmware boots `EFI/BOOT/BOOTx64.efi` (OpenCore) automatically. Shut down, remove the USB, and power on.

### Dual boot with Windows on the SSD

The SSD ESP already contains `EFI/Microsoft` and `EFI/Boot`. **Do not delete or overwrite them.**

```
sudo cp -R "/Volumes/<USB>/EFI/OC" "/Volumes/<SSD-EFI>/EFI/"
```

Then make the firmware start OpenCore:

1. Open the SSD's `EFI/OC/config.plist` in ProperTree.
2. Set `Misc → Boot → LauncherOption` to **`Full`**. OpenCore then registers itself as a firmware boot entry on its next start, and keeps it first even after Windows updates.
3. Validate, then boot OpenCore **once** from the USB with F12. On the following boot, OpenCore starts from the SSD.
4. Windows appears in the OpenCore picker. Choose it there, or use F12 → *Windows Boot Manager*.

If OpenCore still does not start first, set it as the first entry under BIOS **Startup → Boot**. If the firmware misbehaves with `Full`, try `Short`.

**Keep the USB.** It is your recovery tool if an EFI change ever breaks booting.

## 2. Power and sleep settings

Hibernation is not configured, so disable it and the related standby modes:

```
sudo pmset -a hibernatemode 0
sudo pmset -a standby 0
sudo pmset -a autopoweroff 0
sudo pmset -a powernap 0
sudo pmset -a proximitywake 0
sudo rm -f /var/vm/sleepimage
```

Check with `pmset -g`.

## 3. Remove the verbose boot (after a few stable days)

In `config.plist` → `NVRAM → Add → 7C436110-AB2A-4BBB-A880-FE41995C9F82 → boot-args`, change

```
-v keepsyms=1 debug=0x100
```

to

```
keepsyms=1
```

Optionally set `Misc → Debug → Target` to `0` to turn off OpenCore logging. Validate after editing.

Keep `-v` while you are still testing: it shows where a boot stops.

## 4. Optional: hide the picker

Once everything works, set `Misc → Boot → ShowPicker` to `false`. Hold **Option (Alt)** or **Esc** while booting to show it again; `PollAppleHotKeys` is enabled.

## 5. Back up the working EFI

Copy the SSD's `EFI` folder somewhere safe: a second USB, or a cloud drive (your config contains your SMBIOS values, so use a private location).

## 6. Updating

- **macOS:** Monterey 12.7.6 is the **final** Monterey release, so there are no more macOS updates. Safari and other apps may still update. Do not upgrade to Ventura or later; it is not supported by this EFI (see [FAQ.md](FAQ.md)).
- **Kexts / OpenCore:** update only on purpose, one component at a time:
  1. Read the release notes of the new version.
  2. Replace the `.kext` folder in `EFI/OC/Kexts` (keep the same `config.plist` entry), or for OpenCore replace `BOOTx64.efi`, `OpenCore.efi` and the drivers. Compare the config against the new `Sample.plist` and run the **matching** `ocvalidate`.
  3. Validate, then test from a USB copy before replacing the SSD EFI.

## 7. Test

Continue with [TESTING-CHECKLIST.md](TESTING-CHECKLIST.md).
