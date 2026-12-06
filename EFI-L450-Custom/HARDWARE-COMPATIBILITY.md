# Hardware Compatibility — ThinkPad L450 (20DSS1YX25)

Target: **macOS Monterey 12.7.6**, OpenCore 1.0.4, SMBIOS `MacBookAir7,2`.

> **Nothing in this document has been tested on the laptop yet.**
> The EFI passed static validation only (ocvalidate 1.0.4, file and load-order checks).
> "Expected" means the driver officially supports the device ID below; it is not a test result.
> Update the *Verified* column as you test.

Device IDs come from the Windows hardware report of this unit (`Get-PnpDevice`).

## Status legend

| Class | Meaning |
|---|---|
| Compatible | Supported by a stable driver in this EFI |
| Needs modification | Works only after a change that is still pending (usually Step B, needs DSDT) |
| Not supported | No reliable macOS driver |
| Requires additional hardware information | Cannot be decided without data from this unit |
| Experimental | Community driver, not suitable as a default |

## Core platform

| Component | ID | Driver / setting | Class | Verified |
|---|---|---|---|---|
| CPU Intel Core i5-5300U (Broadwell-U) | — | Native XCPM, `AppleXcpmCfgLock` | Compatible | ☐ |
| Host bridge | 8086:1604 | Native | Compatible | ☐ |
| RAM 16 GB DDR3-1600 | — | Native | Compatible | ☐ |
| SATA AHCI (Wildcat Point-LP) | 8086:9C83 | Native AHCI | Compatible | ☐ |
| SSD KLEVV NEO N500 120 GB (SATA) | — | Native; TRIM via `ThirdPartyDrives` | Compatible | ☐ |
| LPC / SMBus / thermal | 8086:9CC3, 9CA2, 9CA4 | Native | Compatible | ☐ |
| Intel ME | 8086:9CBA | Not needed | Compatible | — |
| TPM 1.2 | ACPI SMO1200 | Ignored by macOS | Compatible | — |

## Graphics and display

| Component | ID | Driver / setting | Class | Verified |
|---|---|---|---|---|
| Intel HD Graphics 5500 | 8086:1616 (subsys 17AA:503C) | WhateverGreen; `AAPL,ig-platform-id 06002616`; no device-id spoof (0x1616 is native) | Compatible | ☐ QE/CI |
| Internal panel 1366×768 | DISPLAY\LEN40A0 | eDP, default connector | Compatible | ☐ |
| Backlight control | — | `SSDT-PNLF` + WhateverGreen | Compatible (assumes `_SB.PCI0.VID`; confirm in DSDT) | ☐ |
| Brightness keys (Fn+F5/F6) | — | BrightnessKeys.kext | Requires additional hardware information (depends on how the DSDT `_Q14/_Q15` notify) | ☐ |
| Mini DisplayPort | — | Default DP connector, no connector patch | Requires additional hardware information | ☐ |
| VGA port | — | — | Not supported | — |
| DVMT pre-allocation | — | Not exposed in factory BIOS; `framebuffer-stolenmem`/`fbmem` patches cover a 32 MB DVMT | Compatible | ☐ |

## Audio

| Component | ID | Driver / setting | Class | Verified |
|---|---|---|---|---|
| HDA controller | 8086:9CA0 | AppleHDA via AppleALC 1.9.3 | Compatible | ☐ |
| Realtek ALC292 codec | HDAUDIO VEN_10EC DEV_0292 | `layout-id 15`; alternatives 28, 32, 12 | Requires additional hardware information (layout must be tested) | ☐ speakers ☐ headphones ☐ mic |
| HPET / IRQ conflict fix | — | `SSDT-DEVICES` + 3 patches, **disabled** | Needs modification (Step B) | ☐ |

AppleALC has **no layout 17 for ALC292** (available: 12, 15, 18, 28, 32, 55, 59).
The `alcid=17` value from the original repository is not valid for this codec.

## Input

| Component | ID | Driver / setting | Class | Verified |
|---|---|---|---|---|
| PS/2 keyboard | ACPI\LEN0071 | VoodooPS2Keyboard 2.3.7 | Compatible | ☐ |
| Synaptics touchpad | ACPI\LEN200A | VoodooPS2Trackpad + VoodooInput; `Thinkpad_ClickPad` profile via `SSDT-KBD-L450` | Compatible | ☐ gestures |
| TrackPoint + physical buttons | — | VoodooPS2Trackpad pass-through | Compatible | ☐ |
| Synaptics SMBus (RMI4) mode | 8086:9CA2 | VoodooRMI + VoodooSMBus — **not included** | Experimental | — |
| Volume / mute keys | — | VoodooPS2Keyboard | Compatible | ☐ |

## Power

| Component | ID | Driver / setting | Class | Verified |
|---|---|---|---|---|
| Battery status | ACPI PNP0C0A | ECEnabler + SMCBatteryManager (no SSDT-BATT) | Requires additional hardware information | ☐ |
| AC adapter | ACPI0003 | SMCBatteryManager | Compatible | ☐ |
| Sleep / wake | — | Native S3; `hibernatemode 0` recommended | Requires additional hardware information | ☐ |
| Lid sleep / wake | ACPI PNP0C0D | Native; SSDT-BATT lid fix kept as fallback | Requires additional hardware information | ☐ |
| Hibernation | — | HibernationFixup present but disabled | Not supported (not configured) | — |
| CPUFriend idle tuning | — | Not included (original `ssdt_data.aml` was generated for another machine) | Requires additional hardware information | — |

## USB

| Component | ID | Driver / setting | Class | Verified |
|---|---|---|---|---|
| xHCI controller | 8086:9CB1 | Native; 15 ports = macOS limit, no `XhciPortLimit` needed | Compatible | ☐ |
| EHCI controller | 8086:9CA6 (+ hub 8087:8001) | Native; ACPI rename `EHC1 → EH01` | Compatible | ☐ |
| Port map | — | None yet; generate on this unit after install | Needs modification | ☐ |
| Integrated camera | USB 1BCF:2C70 | Native UVC | Compatible | ☐ |

## Networking and wireless

| Component | ID | Driver / setting | Class | Verified |
|---|---|---|---|---|
| Ethernet Intel I218-LM | 8086:15A2 | IntelMausi 1.0.8 (matches 0x15A28086) | Compatible | ☐ |
| Wi-Fi Realtek RTL8821CE | 10EC:C821 (subsys 17AA:C024, Lenovo part) | None | Not supported (stable); Experimental drivers exist | — |
| Bluetooth Realtek | USB 0BDA:C024 | None | Not supported | — |
| Card reader Realtek RTS5227 | 10EC:5227 | Not included | Experimental | — |

### Wi-Fi notes (RTL8821CE)

As of December 2026 there is no stable Monterey driver:

- [Airport_RTW88](https://github.com/xnoah222/Airport_RTW88) and [RTL88WiFi](https://github.com/X1REN41L/RTL88WiFi) list Monterey as unsupported.
- [AirportRtw88 (FolKc9)](https://github.com/FolKc9/AirportRtw88) is experimental and tested on macOS 26 only.
- [RTL8821CEwifi.kext](https://github.com/crangel660/RTL8821CEwifi.kext) targets Sequoia and later.
- [AirportRTW](https://github.com/taxmalalas0001/AirportRTW): only a third-party listing claims macOS 12 support; no independent test report found.

None of these are in the EFI. Practical options:

1. **Swap the card** for a Lenovo-part Intel card (for example Intel AC 7265) and add AirportItlwm (Monterey build) + IntelBluetoothFirmware.
   Older ThinkPads reject non-Lenovo cards with BIOS error 1802; this could not be confirmed for the L450, so prefer a card with a Lenovo FRU number.
2. A Broadcom BCM94360NG-class card works natively, subject to the same whitelist question.
3. A USB Wi-Fi adapter with a macOS driver, or USB tethering from a phone.
4. Use Ethernet (supported) for installation and updates.
