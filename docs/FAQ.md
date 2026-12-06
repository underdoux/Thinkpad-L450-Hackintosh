# FAQ

### Why macOS Monterey and not Ventura or newer?

The Intel HD 5500 (Broadwell) has native graphics drivers only up to **macOS Monterey 12**. From Ventura on, Apple removed them, and acceleration would need OpenCore Legacy Patcher root patches. Those modify the system volume, need SIP partly disabled, and can break with each update. Monterey keeps SIP, Apple Secure Boot and native acceleration, so it is the stable target for this laptop.

### Does Monterey still get updates?

No. **12.7.6 is the final Monterey release.** Apps such as Safari may still update for a while, but the OS gets no further security fixes. Keep that in mind for sensitive use.

### Does Wi-Fi or Bluetooth work?

Not with the built-in **Realtek RTL8821CE**. No stable Monterey driver exists, and macOS has no Realtek Bluetooth support. Options:

- Use **Ethernet** (Intel I218-LM, supported).
- A USB Wi-Fi adapter with a macOS driver, or USB tethering from a phone.
- Replace the card with a Lenovo-part **Intel** card (for example AC 7265) plus AirportItlwm and IntelBluetoothFirmware, or a Broadcom card supported natively. ThinkPads of this generation may reject non-Lenovo cards at boot (error 1802), so prefer a card with a Lenovo FRU number.

Details: [HARDWARE-COMPATIBILITY.md](HARDWARE-COMPATIBILITY.md).

### Can I keep Windows?

Yes. Shrink Windows from Windows first, install macOS into the free space, and copy only `EFI/OC` to the SSD's EFI partition. Then set `LauncherOption` to `Full` (see [POST-INSTALL.md](POST-INSTALL.md)). On a 120 GB SSD space is tight; 40 GB or more for macOS is advisable.

### Can I use iMessage, FaceTime and iCloud?

Usually yes, if the SMBIOS is personalised correctly: a unique serial and MLB, and ROM set to the Ethernet MAC address ([SMBIOS-GUIDE.md](SMBIOS-GUIDE.md)). Never use serials found online.

### Why does the picker look like plain text?

The graphical picker (OpenCanopy) needs extra resource files and adds failure points. The text picker is more robust for a first install. Press **Space** to show hidden entries.

### Why are some ACPI fixes disabled?

They replace firmware code and must match the BIOS exactly. They stay off until checked against a DSDT dump from this laptop ([STEP-B-ACPI.md](STEP-B-ACPI.md)).

### Where is the original EFI from this repository?

It was replaced by this EFI on `main`. The original stays available at the git tag **`original-efi`**. Note that its `config.plist` uses an old format and does not boot with OpenCore 1.0.4 (see [EFI-CHANGELOG.md](EFI-CHANGELOG.md)).

### Should I update OpenCore or the kexts to the newest versions?

Not unless you need a fix. The included versions were verified against the official releases and validated together. If you update, follow [POST-INSTALL.md](POST-INSTALL.md) → Updating, and always run the `ocvalidate` matching the OpenCore version.

### Is the EFI safe to use?

All OpenCore files and kexts are byte-identical to the official acidanthera / ECEnabler releases (checked in CI). Apple Secure Boot and SIP stay enabled. The EFI has not yet been tested on hardware, though, so treat the first boots as testing.

### My L450 has different hardware

Compare the device IDs in [HARDWARE-COMPATIBILITY.md](HARDWARE-COMPATIBILITY.md) with your Device Manager. A different Wi-Fi card is harmless. A different touchpad, audio codec or display panel may need adjustments; ask before guessing values.
