# Testing Checklist

Use this after installation to find out what really works on your L450. Record the results in the *Verified* column of [HARDWARE-COMPATIBILITY.md](HARDWARE-COMPATIBILITY.md), and in an issue if you report a problem.

Run the commands in **Terminal**. Test with the charger connected unless the test says otherwise.

## Basic system

| # | Test | How | Expected |
|---|---|---|---|
| 1 | Custom kexts loaded | `kextstat \| grep -v com.apple` | Lilu, VirtualSMC, SMCBatteryManager, ECEnabler, WhateverGreen, AppleALC, IntelMausi, VoodooPS2 (Controller, Keyboard, Trackpad, VoodooInput), BrightnessKeys |
| 2 | SIP enabled | `csrutil status` | `enabled` |
| 3 | CPU power management | `sysctl machdep.xcpm.mode` | `1` (XCPM active) |
| 4 | CPU and RAM | *About This Mac* | i5 2.3 GHz, 16 GB |
| 5 | SMBIOS | *About This Mac → System Report → Hardware* | MacBook Air (13-inch, Early 2015), **your** serial |
| 6 | NVRAM works | `sudo nvram l450test=ok`, reboot, `nvram l450test` | prints `ok` (then `sudo nvram -d l450test`) |

## Graphics and display

| # | Test | How | Expected |
|---|---|---|---|
| 7 | Acceleration | `system_profiler SPDisplaysDataType` | Intel HD Graphics 5500, VRAM about 1536 MB, Metal supported |
| 8 | Smooth UI | Mission Control, Dock magnification, menu bar transparency | No stutter, transparency visible |
| 9 | Brightness slider | *System Preferences → Displays* | Slider present and changes brightness |
| 10 | Brightness keys | Fn+F5 / Fn+F6 (or without Fn, depending on BIOS) | Brightness changes, OSD shown |
| 11 | Mini DisplayPort | Connect an external monitor | Picture on the monitor (record adapter type) |
| 12 | Video playback | Play a YouTube video in Safari | Plays smoothly |

## Audio (layout-id 15)

| # | Test | How | Expected |
|---|---|---|---|
| 13 | Output device listed | *System Preferences → Sound → Output* | *Internal Speakers* |
| 14 | Speakers | Play audio | Sound from the speakers |
| 15 | Headphone jack | Plug in headphones | Sound switches to headphones |
| 16 | Internal microphone | *Sound → Input*, speak | Input level moves |
| 17 | Volume keys | Mute / Vol- / Vol+ | Volume changes, OSD shown |

If audio fails, try layouts 28, 32 and 12 ([TROUBLESHOOTING.md](TROUBLESHOOTING.md) → Audio). Record which layout gave which result.

## Input

| # | Test | How | Expected |
|---|---|---|---|
| 18 | Keyboard | Type, use Fn keys | All keys work |
| 19 | Touchpad pointer and click | Move, tap, click | Works |
| 20 | Gestures | Two-finger scroll, three/four-finger swipes (*System Preferences → Trackpad*) | Recognised |
| 21 | TrackPoint and its buttons | Use the TrackPoint and the three buttons | Works, middle-button scroll |

## Power

| # | Test | How | Expected |
|---|---|---|---|
| 22 | Battery percentage | `pmset -g batt`, menu bar icon | Real percentage |
| 23 | Charging state | Unplug and plug in the charger | Status changes within a few seconds |
| 24 | Sleep from menu | *Apple menu → Sleep*, wait 1 min, press a key | Wakes, screen on, keyboard and touchpad work |
| 25 | Lid sleep | Close the lid 1 min, open | Wakes to the lock screen |
| 26 | After wake | Repeat tests 10, 17, 22 after waking | Still working |
| 27 | Wake reason | `pmset -g log \| grep -E "Wake from\|DarkWake" \| tail -5` | No unexpected wakes |

## Connectivity

| # | Test | How | Expected |
|---|---|---|---|
| 28 | Ethernet | *System Preferences → Network* | Connected, IP address |
| 29 | USB 3.0 ports | Copy a large file to a USB 3 stick, check *System Report → USB* | Device under the USB 3.0 bus |
| 30 | USB 2.0 port | Plug the same stick in the other ports | Recognised |
| 31 | Webcam | Photo Booth | Picture |
| 32 | Wi-Fi / Bluetooth | — | **Not expected to work** (RTL8821CE) |

## Collect logs for problems

```
log show --last boot --predicate 'process == "kernel"' > ~/Desktop/kernel-log.txt
kextstat | grep -v com.apple > ~/Desktop/kexts.txt
pmset -g log | tail -300 > ~/Desktop/pmset.txt
system_profiler SPDisplaysDataType SPAudioDataType SPPowerDataType > ~/Desktop/system.txt
```

Attach these files and say which `config.plist` change was the last one. **Remove your serial number** from `system.txt` before sharing it publicly.
