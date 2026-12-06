# Creating the macOS Monterey USB Installer

You need a USB drive of **16 GB or more**. Everything on it is erased.

There are two kinds of installer:

| Method | Built on | Needs internet during install | Notes |
|---|---|---|---|
| **Recovery** (`macrecovery`) | Windows, Linux or macOS | **Yes** — use the I218-LM Ethernet | Small download (~700 MB); installs the latest Monterey, 12.7.6 |
| **Full installer** (`createinstallmedia`) | A real Mac or a working Hackintosh only | No | ~12 GB download |

Wi-Fi does not work in macOS on this laptop (RTL8821CE), so for the recovery method **plug in Ethernet** before booting the USB.

## A. Windows (recovery method)

1. **Get the files**
   - Download and extract **OpenCore 1.0.4 RELEASE**: <https://github.com/acidanthera/OpenCorePkg/releases/tag/1.0.4>
   - Download and extract this project's latest **release zip** from the repository's *Releases* page.
   - Install **Python 3** (<https://www.python.org/downloads/>, tick *Add python.exe to PATH*).
2. **Download Monterey recovery.** Open a terminal in `OpenCore-1.0.4-RELEASE\Utilities\macrecovery` and run:
   ```
   python macrecovery.py -b Mac-E43C1C25D4880AD6 -m 00000000000000000 download
   ```
   This creates a `com.apple.recovery.boot` folder with `BaseSystem.dmg` and `BaseSystem.chunklist`.
3. **Format the USB** with [Rufus](https://rufus.ie/):
   - *Boot selection*: **Non bootable**
   - *Partition scheme*: **GPT**
   - *File system*: **FAT32** (*Large FAT32* is fine)
   - Click **START**.
4. **Copy to the USB root:**
   - the `com.apple.recovery.boot` folder
   - the `EFI` folder from the release zip
5. **Personalise SMBIOS** in `USB:\EFI\OC\config.plist` → `SMBIOS-GUIDE.md`.

The USB should look like this:

```
USB (FAT32)
├── com.apple.recovery.boot/
│   ├── BaseSystem.dmg
│   └── BaseSystem.chunklist
└── EFI/
    ├── BOOT/BOOTx64.efi
    └── OC/
        ├── ACPI/  Drivers/  Kexts/  Tools/
        ├── OpenCore.efi
        └── config.plist
```

## B. Linux (recovery method)

```
# 1. Download recovery (inside OpenCore-1.0.4-RELEASE/Utilities/macrecovery)
python3 macrecovery.py -b Mac-E43C1C25D4880AD6 -m 00000000000000000 download

# 2. Find the USB device. Double-check it: the next commands ERASE it.
lsblk -o NAME,SIZE,MODEL,TRAN

# 3. Partition (GPT, one FAT32 partition) - replace sdX
sudo sgdisk --zap-all /dev/sdX
sudo sgdisk -n 1:0:0 -t 1:0700 /dev/sdX
sudo mkfs.vfat -F 32 -n OPENCORE /dev/sdX1

# 4. Copy files
sudo mount /dev/sdX1 /mnt
sudo cp -r com.apple.recovery.boot /mnt/
sudo cp -r <release>/EFI /mnt/
sync && sudo umount /mnt
```

Then personalise SMBIOS (`SMBIOS-GUIDE.md`).

## C. macOS (full installer)

```
# 1. Download the full Monterey 12.7.6 installer into /Applications
softwareupdate --fetch-full-installer --full-installer-version 12.7.6

# 2. Format the USB (replace diskN; check with `diskutil list`)
diskutil partitionDisk /dev/diskN GPT JHFS+ USB 100%

# 3. Write the installer
sudo "/Applications/Install macOS Monterey.app/Contents/Resources/createinstallmedia" --volume /Volumes/USB

# 4. Mount the USB's EFI partition and copy OpenCore
sudo diskutil mount diskNs1
cp -R <release>/EFI /Volumes/EFI/
```

Then personalise SMBIOS (`SMBIOS-GUIDE.md`).

## Before booting it

- [ ] BIOS configured (`BIOS-SETTINGS.md`)
- [ ] SMBIOS personalised and the config validated
- [ ] Ethernet cable plugged in (recovery method)
- [ ] Data on the laptop's SSD backed up

Next: `INSTALLATION-GUIDE.md`, step 4.
