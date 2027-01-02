# Samsung Book NP550XDA - OpenCore Hackintosh EFI

**11th Gen Intel Core i3-1115G4 (Tiger Lake Gen12 Xe-LP GT1)**  
*Verified Daily Driver on macOS Sequoia (15.8.5) with OpenCore 1.0.9, XePlus (Metal 3), Native Wi-Fi (`ForbiddenItlwm`), and Working S0ix Deep Idle Sleep (`PC10 = 99%`)*

---

[![OpenCore](https://img.shields.io/badge/OpenCore-1.0.9-blue.svg?style=for-the-badge&logo=apple)](https://github.com/acidanthera/OpenCorePkg)
[![EFI Version](https://img.shields.io/badge/EFI%20Version-v0.0.9-yellowgreen.svg?style=for-the-badge)](https://github.com/cost-12/Hackintosh-Samsung-Book-INTEL-CORE-I3-1115G4-11TH/releases)
[![macOS Support](https://img.shields.io/badge/macOS-Sonoma%20--%20Tahoe%20(15.8.5%20Verified)-orange.svg?style=for-the-badge&logo=apple)](https://www.apple.com/macos/)
[![Graphics](https://img.shields.io/badge/XePlus-v0.0.6%20(Metal%203)-purple.svg?style=for-the-badge&logo=intel)](https://github.com/b00t0x/WhateverXe)
[![Sleep](https://img.shields.io/badge/S0ix%20Deep%20Idle-PC10%2099%25-brightgreen.svg?style=for-the-badge)](https://github.com/labrouss/S0ixStandby)
[![Status](https://img.shields.io/badge/Status-Daily%20Driver-brightgreen.svg?style=for-the-badge)](./Utils/Docs/STATUS_EFI_SAMSUNG_NP550XDA.md)

---

![macOS on Samsung Book NP550XDA](https://github.com/user-attachments/assets/16739b43-fcb3-492a-a6c7-4698e2c53817)

---

## 📌 About This Project

This repository provides a production-ready, fully validated **OpenCore 1.0.9 EFI** for running macOS on the **Samsung Book (`NP550XDA` / Motherboard `LH43STAR` / `SECCSD`)** powered by the **11th Gen Intel Core i3-1115G4 (Tiger Lake-U)**.

Starting with **`v0.0.9`**, this EFI achieves two major breakthroughs on macOS **Sequoia `15.8.5` (`24H350`)** (with built-in support for Sonoma `14.x`, Sequoia `15.x`, and Tahoe `26.x`):

1. **Working Modern Standby (S0ix / Deep Idle) Sleep at `PC10 = 99%`:** Because the Samsung `NP550XDA` AMI UEFI firmware is built for Modern Standby (`LOW_POWER_S0_IDLE = 1`, `PEPD` `INT33A1`/`PNP0D80`) rather than legacy ACPI S3, `v0.0.9` integrates **[S0ixStandby](https://github.com/labrouss/S0ixStandby) (`v0.13.1`)**, **`SSDT-DEEPIDLE.aml`**, and **`DeepIdleInputWake.kext` (`v1.1.1`)** with full PCIe L1.2, HDA/Wi-Fi/LAN/LPSS/SATA D3hot, and PMC LTR power-gating — enabling cool, reliable multi-minute and lid-closed sleep/wake with zero GPU resets or EFI `0x0000001F` hangs.
2. **Full Intel Xe-LP Acceleration & Native Sequoia Wi-Fi/BT:** Combines **`XePlus.kext` (`v0.0.6`)**, **[AMFIAnchor](https://github.com/b00t0x/AMFIAnchor) (`v0.1.2`)**, and **[WhateverXe-Graphics](https://github.com/b00t0x/WhateverXe-Graphics)** (`AppleIntelTGLCompat 0.8.1`) with **`ForbiddenItlwm` (`v0.8.0`)** + **`BTLEAdvFixup` (`v0.9.15`)** — delivering Metal/OpenGL 3D acceleration, hardware video decode, native Wi-Fi/AirDrop/Continuity BLE, and verified SSD TRIM without requiring OCLP Wi-Fi root patches.

> [!NOTE]
> All OpenCore `1.0.9` binaries, drivers, tools, `OcBinaryData` icons (`CapsLock.icns` / `SdCard.icns`), and core kexts (`Lilu 1.7.3`, `VirtualSMC 1.3.9`, `AppleALC 1.9.9`, `BlueToolFixup 2.7.3`, `NVMeFix 1.1.4`) are updated and validated with **`ocvalidate 1.0.9` (`0` issues)**.

---

## 💻 System Specifications

| Component | Technical Details | Hardware ID / Model |
| :--- | :--- | :--- |
| **Processor (CPU)** | Intel Core i3-1115G4 (2 Cores, 4 Threads, Base 3.00 GHz, Boost up to 4.10 GHz) | Tiger Lake-U (Family 6, Model 140, Stepping 1) |
| **Integrated GPU (iGPU)** | Intel UHD Graphics (Xe-LP Gen12 GT1, 48 Execution Units) | PCI ID `8086:9A78` (Subvendor `144D:C195` / `144D:C193`) |
| **Internal Panel** | 15.6" Full HD (`1920 × 1080`) / HD (`1366 × 768`) @ 60 Hz *(varies by NP550XDA SKU)* | Embedded DisplayPort (eDP 1.4b, 16-bit PWM) |
| **Chipset** | Intel Tiger Lake-LP PCH-LP (Modern Standby `PEPD` `INT33A1` / `PNP0D80`) | Intel 500 Series Chipset Family |
| **Memory (RAM)** | 12 GB DDR4 3200 MHz (4 GB soldered + 8 GB SODIMM) | Dual-Channel Configuration |
| **Primary Storage** | SATA SSD (`LITEON CV8-CE128`, 128 GB, TRIM Verified) / NVMe M.2 2280 | `8086:A0D3` (SATA 6 Gb/s, `No_Soft_Reset = Yes`) |
| **Audio Codec** | Realtek ALC256 (Internal Speakers + 3.5mm Combo Headphone/Mic Jack) | Intel Smart Sound (`8086:A0C8`, `layout-id = 11`) |
| **Ethernet (LAN)** | Realtek RTL8111/8168 PCI Express Gigabit Controller | `10EC:8168` (`RP09`, 10/100/1000 Mbps) |
| **Wireless (Wi-Fi)** | Intel Wireless-AC 9462 / Wi-Fi 6 AX201 (CNVi) | `8086:A0F0` / `8086:02F0` (`PciRoot(0x0)/Pci(0x14,0x3)`) |
| **Bluetooth** | Intel Wireless Bluetooth Controller | USB Bus VID `8087`, PID `0AAA` |
| **Trackpad** | Samsung Precision Touchpad (I2C HID Multitouch, polling mode) | ACPI `_SB.PC00.I2C0.TPD0` (`8086:A0E8`) |
| **Keyboard** | Integrated Notebook Keyboard (ABNT2 Brazilian Layout) | ACPI `_SB.PC00.LPCB.PS2K` |
| **SD Card Reader** | O2 Micro / BayHub SD Host Controller *(disabled by default for S0ix `PC10`)* | `1217:8621` (`RP10`, optional `EmeraldSDHC.kext`) |
| **BIOS / Firmware** | AMI Aptio UEFI (`SECCSD LH43STAR`) | `LOW_POWER_S0_IDLE = 1` (Modern Standby) |

---

## 📊 Hardware Working Status

Verified on real hardware with **macOS 15.8.5 Sequoia (`24H350`)**, **OpenCore 1.0.9**, **`XePlus.kext` (`v0.0.6`)**, **`AMFIAnchor` (`v0.1.2`)**, and **`S0ixStandby` (`v0.13.1`)**:

| Feature | Status | Driver / Mechanism | Technical Details |
| :--- | :---: | :--- | :--- |
| **macOS Boot & OpenCanopy** | ✅ **Working** | OpenCore `1.0.9` (`REL-109`) + `OcBinaryData` | Clean Apple-logo boot, `ocvalidate 1.0.9` = 0 issues, CapsLock & SdCard icons in OpenCanopy. |
| **Metal & OpenGL Acceleration** | ✅ **Working** | `XePlus.kext` (`v0.0.6`) + `AMFIAnchor` (`0.1.2`) + `WhateverXe-Graphics` | Full 3D acceleration, `TGLCoherencyQualified = Yes`, Host Scheduler (`-disablegfxfirmware`). |
| **Hardware Video Decode (VDA)** | ✅ **Working** | `AppleIntelTGLGraphicsVADriver` | Hardware H.264 4K decode/encode (HEVC HW requires [`XeGfx v0.3.2`](./Utils/Docs/GUIA_XEGFX_SAMSUNG_NP550XDA.md)). |
| **Display Brightness & PWM** | ✅ **Working** | `SSDT-PNLF.aml` (`_UID = 19`) + `XePlus` PWM restore | Native slider + post-wake `0xC8250`/`0xC8254` backlight restore (`17777` period). |
| **Brightness Keys (Fn + F2 / F3)** | ✅ **Working** | `SSDT-SMSG.aml` (`_Q63`/`_Q64`) + `BrightnessKeys.kext` | Intercepts Samsung EC queries (`_Q63`/`_Q64` -> `_X63`/`_X64`) and notifies `GFX0.DD1F`. |
| **Volume & Media Keys (Fn)** | ✅ **Working** | `SSDT-VOLKEYSS.aml` + `VoodooPS2Controller.kext` (`v2.3.7`) | Custom Samsung PS/2 scancodes and ADB mappings. |
| **Multi-touch Trackpad** | ✅ **Working** | `VoodooI2C.kext` (`v2.8`) + `VoodooI2CHID.kext` | Full gestures; cleanly enters D3hot during Deep Idle (`-s0ixlpssd3`) and restores on wake. |
| **Internal Keyboard** | ✅ **Working** | `VoodooPS2Keyboard.kext` (`v2.3.7`) | ABNT2 layout, dead keys, and wake support via `DeepIdleInputWake.kext`. |
| **Audio & Microphone** | ✅ **Working** | `AppleALC.kext` (`v1.9.9`, `layout-id = 11`) | Realtek ALC256 speakers + 3.5mm combo jack; full HDA power-gating in sleep (`-s0ixhdapm s0ixhdapg=0`). |
| **Intel Wi-Fi (Sonoma–Tahoe)** | ✅ **Working** | `ForbiddenItlwm` (`0.8.0` Sonoma/Sequoia, `0.7.0` Tahoe) | Native Wi-Fi + WPA3 + AWDL without OCLP Wi-Fi patches; enters D3 in sleep (`-s0ixwifipm`). |
| **Intel Bluetooth & Continuity BLE** | ✅ **Working** | `IntelBluetoothFirmware` (`2.5.4`) + `BlueToolFixup` (`2.7.3`) + `BTLEAdvFixup` (`0.9.15`) | Stable audio/peripherals + BLE advertisement support on Sonoma/Sequoia/Tahoe. |
| **Gigabit Ethernet** | ✅ **Working** | `RealtekRTL8111.kext` (`v3.0.0`) | 1000BASE-T wired LAN; enters D3hot + PCI-PM L1.2 during sleep (`-s0ixlanpm -s0ixl12`). |
| **Battery Readout & Status** | ✅ **Working** | `SMCBatteryManager` (`v1.3.9`) + `ECEnabler.kext` (`1.0.6`) | Real-time percentage, charging status, and cycle count via native DSDT + ECEnabler. |
| **SSD TRIM & Storage** | ✅ **Working** | OpenCore `Enable TRIM for SSD` (`IOAHCIBlockStorage`) | Verified `TRIM Support: Yes`, `S.M.A.R.T. Verified`, SATA `D3hot -> D0` in sleep (`-s0ixsatad3`). |
| **System Sleep (S0ix Deep Idle)** | ✅ **Working (`PC10 = 99%`)** | `S0ixStandby` (`0.13.1`) + `SSDT-DEEPIDLE.aml` + `DeepIdleInputWake` (`1.1.1`) | Native XNU Deep Idle (`SleepType 7`), `CC7 = 99%`, `PC10 = 99%`, cool lid-closed sleep, GT reset in ~67 µs. |
| **Wake from Sleep (Lid / Key)** | ✅ **Working** | `DeepIdleInputWake.kext` (`v1.1.1`) + `S0ixStandby` EC replay | Open lid + press any key or Power button to wake immediately with full display & zero GPU hangs. |
| **SD Card Reader (`1217:8621`)** | ℹ️ **Disabled by Default** | `EmeraldSDHC.kext` (`Enabled = False`) | Disabled so `02:00.0` enters D3hot + L1.2 (`SPC`) and unlocks `PC10 = 99%`; re-enable if SD reader is needed. |
| **Legacy ACPI S3 Sleep** | ❌ **Firmware Unsupported** | Samsung NP550XDA AMI BIOS (`LOW_POWER_S0_IDLE = 1`) | Replaced by native **S0ix Deep Idle** (`SSDT-DEEPIDLE.aml`); legacy `SSDT-S3.aml` and `HibernationFixup` disabled. |
| **External HDMI Output** | ⚠️ **Under Validation** | `XePlus` Display Pipeline | Internal eDP panel verified; direct HDMI output remains under ongoing validation. |

---

## 🌙 Native S0ix Deep Idle Sleep (`PC10 = 99%`)

### Why Legacy S3 Failed & How `v0.0.9` Solves It

Hardware inspection (`FADT flags 0x0021C4E5`, `LOW_POWER_S0_IDLE = 1`, active ACPI `PEPD` `INT33A1`/`PNP0D80`, and Linux `/sys/power/mem_sleep = [s2idle] deep`) confirmed that the Samsung Book `NP550XDA` firmware is built for **Modern Standby (S0ix)**. Traditional ACPI S3 attempts fail inside UEFI with `0x0000001F` (`EFI/Bootrom Failure`) and an unresponsive Caps Lock LED.

In **`v0.0.9`**, macOS uses XNU's native **Deep Idle (`IOPMDeepIdleSupported = Yes`, `IOPMSystemSleepType = 7`)** instead of broken S3:

* **`SSDT-DEEPIDLE.aml`**: Exposes `\_SB.LPS0` and `\_GPE.LXEN` on Darwin so macOS selects native Deep Idle.
* **`S0ixStandby.kext` (`v0.13.1`)**: Matches on `PEPD` (`PNP0D80`), performs the Tiger Lake GT reset (~67 µs) on wake, clears HPET standing matches, blocks RTC maintenance dark wakes on AC (`-s0ixacnortc`), puts Wi-Fi/HDA/LAN/LPSS/SATA/unbound PCI devices into D3hot + PCI-PM L1.2, and ignores idle SATA/ME PMC LTRs during the halt (`s0ixltrignore=0x44`).
* **`DeepIdleInputWake.kext` (`v1.1.1`)**: Enables waking from Deep Idle via internal PS/2 keyboard (`VoodooPS2`) and I2C trackpad (`VoodooI2C`).
* **`XePlus.kext` (`v0.0.6`) fixes**: Defers Host Scheduler coherency/GT workarounds until after `startGraphicsEngine()` (`TGLCoherencyQualified = Yes`), restores `0xC8250` bit 31 in the backlight PWM hook, and restores unbound PCI functions (`9A03`/`9A11`) cleanly across sleep transitions.

### Measured Power-State Progression (Verified Live)

| Stage | C-State Residency in Sleep | Result |
| :--- | :--- | :--- |
| Legacy S3 (`v0.0.8` without `disablesleep`) | N/A | `0x0000001F` EFI hang, dead Caps Lock |
| Initial Deep Idle (`-s0ixd3 -s0ixacnortc`) | `CC7 = 99%`, `PC2 = 99%` | Wakes cleanly, but warm (~4–5 W draw) |
| + Device PM + `-s0ixsatad3` + `s0ixltrignore=0x4` | `CC7 = 99%`, `PC8 = 95%` | Cool sleep, SATA `D3hot -> D0` clean |
| **Final `v0.0.9` (`s0ixltrignore=0x44`)** | **`CC7 = 99%`, `PC10 = 99%`** | **Cool, low-power sleep; 0 GPU restarts, 0 panics** |

### 🛡️ Recommended `pmset` Configuration (for S0ix Deep Idle)

Run the included script `./Utils/configurar_s0ix_pmset.sh`, or execute manually in Terminal:

```bash
sudo pmset -a disablesleep 0 hibernatemode 0 standby 0 autopoweroff 0 powernap 0 proximitywake 0 tcpkeepalive 0 womp 0 ttyskeepawake 0
sudo pmset -b displaysleep 10 sleep 15
sudo pmset -c displaysleep 15 sleep 30
sudo rm -f /var/vm/sleepimage
```

> [!TIP]
>
> * **Waking after closing the lid:** Open the lid and press any key (or the Power button) — `DeepIdleInputWake` wakes the system and `S0ixStandby` replays the EC lid-open query (`_Q5F`) so the display turns on immediately with zero glitches.
> * **Optional fallback:** Legacy Display-Sleep-only scripts (`./Utils/ajustar_sleep_tampa.sh` and `./Utils/restaurar_sleep_padrao.sh`) remain in [`Utils/`](./Utils) if you ever prefer disabling system sleep completely.

---

## 🧪 Alternative Graphics Stack: XeGfx `v0.3.2` (Validated via USB Test EFI)

We have also validated **[XeGfx `v0.3.2`](https://github.com/rodgod-rr/XeGfx-intel-drivers)** (Linux `i915` + Intel GuC/HuC + Mesa ANV Vulkan + `NVMTLDriverXe` Metal 3 + Intel VideoToolbox decoders/encoders) on this exact **`8086:9A78`** Tiger Lake-U GPU using an isolated USB test EFI while keeping the internal `XePlus` EFI untouched as fallback:

* **Full Intel Firmware & Engines:** `GuC 70.1.1` (submission + SLPC + RC6, `100–1250 MHz`), `HuC 7.9.3` authenticated, all 4 rings (`render`, `copy`, `video`, `video-enhance`) passing `xgprobe`, Metal 3 passing `mtlprobe` & `mtlbench` (`0` hangs / `0` failures across `315k+` frames).
* **Complete Hardware Video Codecs:** **H.264** (8K decode / 4K encode at `84.5 fps` 1080p), **HEVC** (8K decode / 4K encode at `95.5 fps` 1080p), **VP9** (8K decode), and **AV1 8/10-bit** (4K decode, `467.8 fps` 720p native VideoToolbox) — unlocking hardware HEVC/VP9/AV1 unavailable under `XePlus`.
* **Full S0ix Deep Idle (`PC10 = 99%`):** Achieved with `xeintelfbpower=229376` (eDP panel off + `refclk` off + display core **DC9**) + `-xefbsleep` + `-s0ixnogpureset`, waking cleanly from both `pmset` and lid-closed sleep with working brightness.
* **Zero Dropped VBlanks in Transitions:** `-xegfxvmguard` (`192 MB` GPU page pool), `/Library/XeGfx-G15/sem-sonda`, and [`Utils/instalar_xegfx_boost_daemon.sh`](./Utils/instalar_xegfx_boost_daemon.sh) (`boost_us=1500`, `boost_hold_ms=600`).

> [!TIP]
> For the complete step-by-step setup, USB `config.plist` diff, `boot-args`, VideoProc/FFmpeg `DYLD_INSERT_LIBRARIES` commands, diagnostics, and rollback instructions, see **[`Utils/Docs/GUIA_XEGFX_SAMSUNG_NP550XDA.md`](./Utils/Docs/GUIA_XEGFX_SAMSUNG_NP550XDA.md)**.

---

## 🛠️ ACPI, Kexts & OpenCore `1.0.9` Configuration

### Active ACPI Tables (`EFI/OC/ACPI`, 24 Active)

* **`SSDT-DEEPIDLE.aml`** *(New in `v0.0.9`)*: Activates XNU native Deep Idle (`\_SB.LPS0` + `\_GPE.LXEN`).
* **`SSDT-PNLF.aml`**: `_UID = 19` with Tiger Lake Xe-LP IDs (`0x9A78`) for native 16-bit PWM backlight control.
* **`SSDT-SMSG.aml`**: Intercepts Samsung EC `_Q63`/`_Q64` (`-> _X63`/`_X64`) for brightness keys (`Fn + F2 / F3`).
* **`SSDT-VOLKEYSS.aml`**: Samsung volume/media scancodes (`Fn + F6 / F7 / F8`).
* **`SSDT-GPRW.aml`**, **`SSDT-USBW.aml`**, **`SSDT-USBX.aml`**, **`SSDT-EC.aml`**, **`SSDT-PLUG.aml`**, **`SSDT-RTCAWAC.aml`**, **`SSDT-ARTC.aml`**, **`SSDT-XOSI.aml`**, **`SSDT-OSYS.aml`**, **`SSDT-HPET.aml`**, **`SSDT-PMC.aml`**, **`SSDT-SBUS-MCHC.aml`**, **`SSDT-MEM2.aml`**, **`SSDT-FWHD.aml`**, **`SSDT-ALS0.aml`**, **`SSDT-ACAD.aml`**, **`SSDT-Bridge.aml`**, **`SSDT-RHUB.aml`**, **`SSDT-SPTP.aml`**, **`DMAR.aml`**.
* **Disabled legacy/problematic items:** `SSDT-S3.aml` (XPS 13 leftover), `_S0 -> XS0` global rename, orphan `GOST`/`QWAK` renames, and the serial `_panic` infinite-loop kernel patches.

### Active Kexts (`EFI/OC/Kexts`)

* **Core & Trust Anchor:** `Lilu.kext` (`1.7.3`), `AMFIAnchor.kext` (`0.1.2`), `AMFIAnchorInjector.kext` (`1.0.0`, codeless).
* **Sensors & Power:** `VirtualSMC.kext` (`1.3.9`), `SMCProcessor.kext` (`1.3.9`), `SMCSuperIO.kext` (`1.3.9`), `SMCLightSensor.kext` (`1.3.9`), `SMCBatteryManager.kext` (`1.3.9`), `ECEnabler.kext` (`1.0.6`), `CpuTscSync.kext` (`1.1.2`), `CPUFriend.kext` (`1.3.0`) + `CPUFriendDataProvider.kext` (`1.0.1`), `HWPEnabler.kext` (`1.2`).
* **S0ix Modern Standby:** `S0ixStandby.kext` (`0.13.1`), `DeepIdleInputWake.kext` (`1.1.1`).
* **Graphics:** `XePlus.kext` (`0.0.6`, paired with `WhateverXe-Graphics` / `AppleIntelTGLCompat 0.8.1`).
* **Audio & Networking:** `AppleALC.kext` (`1.9.9`, `layout-id = 11`), `RealtekRTL8111.kext` (`3.0.0`), `ForbiddenItlwmSonoma/Sequoia` (`0.8.0`), `ForbiddenItlwmTahoe` (`0.7.0`), `IntelBluetoothFirmware.kext` (`2.5.4`), `BlueToolFixup.kext` (`2.7.3`), `BTLEAdvFixupSonoma/Sequoia` (`0.9.15`), `BTLEAdvFixupTahoe` (`0.9.13`).
* **Input & Platform:** `VoodooPS2Controller.kext` (`2.3.7`), `VoodooI2C.kext` (`2.8`) + `VoodooI2CHID.kext` (`1.0`), `BrightnessKeys.kext` (`1.0.4`), `USBMap.kext` (`1.1`), `USBWakeFixup.kext` (`1.0`), `NVMeFix.kext` (`1.1.4`), `RestrictEvents.kext` (`1.1.6`), `FeatureUnlock.kext` (`1.1.8`), `NoTouchID.kext` (`1.0.4`), `RTCMemoryFixup.kext` (`1.0.8`), `SystemProfilerMemoryFixup.kext` (`1.0.0`), `EFICheckDisabler.kext` (`1.0`).
* **Disabled for Sleep Stability:** `HibernationFixup.kext` (conflicts with `hibernatemode=0` S0ix Deep Idle) and `EmeraldSDHC.kext` (keeps `02:00.0` in D0 and blocks `SPC` L1.2 / `PC10`).

### Boot Arguments (`boot-args`)

```text
debug=0x100 -allow3d -disablegfxfirmware -btleadv -btleadvnodupfilter -itlawdlamsdurx -itlawdlamsdutx -itlwmwpa3 -btleadvlocalkeys -btleadvirklist -wex-pmg4 -igfxdvmt keepsyms=1 nvme=-1 -wex-edp-wake-cycle -s0ixd3 -s0ixacnortc -s0ixecwake -s0ixecfilter -s0ixwifipm -s0ixhdapm s0ixhdapg=0 -s0ixlanpm -s0ixlpssd3 -s0ixl12 -s0ixclkpm s0ixecignore=66,f1 -s0ixsatad3 s0ixltrignore=0x44
```

> [!IMPORTANT]
> **`AppleXcpmExtraMsrs = True`** is mandatory in `Kernel -> Quirks` on this Tiger Lake-U CPU (spoofed via `Cpuid1Data = E5060700`). Disabling it will freeze boot at `[EB|#LOG:EXITBS:START]`.

### SMBIOS Profile

* **Model:** `MacBookAir9,1`
* `PlatformInfo -> Generic` fields (`SystemSerialNumber`, `SystemUUID`, `MLB`, `ROM`) are sanitized in this repository — generate unique values with **GenSMBIOS** before signing into Apple ID / iCloud.

---

## 💿 macOS Version Compatibility

| Version | Status | Notes |
| :--- | :---: | :--- |
| **macOS 15 Sequoia (`15.8.5`)** | 🌟 **Verified Daily Driver** | Fully validated with OpenCore `1.0.9`, `XePlus 0.0.6`, `AMFIAnchor 0.1.2`, `ForbiddenItlwmSequoia 0.8.0`, `BTLEAdvFixupSequoia 0.9.15`, `S0ixStandby 0.13.1` (`PC10 = 99%`), and TRIM active. |
| **macOS 14 Sonoma** | ✔️ **Supported** | Includes `ForbiddenItlwmSonoma 0.8.0` and `BTLEAdvFixupSonoma 0.9.15` (`MinKernel 23.0.0`, `MaxKernel 23.99.99`). |
| **macOS 26 Tahoe** | ⚠️ **Experimental** | Includes `ForbiddenItlwmTahoe 0.7.0` and `BTLEAdvFixupTahoe 0.9.13` (`MinKernel 25.0.0`, `MaxKernel 25.99.99`). |
| **macOS 12 Monterey / 13 Ventura** | ℹ️ **Legacy Support** | Use release [`v0.0.8`](https://github.com/cost-12/Hackintosh-Samsung-Book-INTEL-CORE-I3-1115G4-11TH/releases/tag/v0.0.8) if you need `AirportItlwm` for Monterey/Ventura. |

> [!TIP]
> For the complete Portuguese technical report covering hardware status, Deep Idle `PC10` verification, and every fix applied, see [`Utils/Docs/STATUS_EFI_SAMSUNG_NP550XDA.md`](./Utils/Docs/STATUS_EFI_SAMSUNG_NP550XDA.md).

---

## 🚀 Quick Setup & Verification Checklist

1. **Generate SMBIOS:** Populate `PlatformInfo -> Generic` (`SystemSerialNumber`, `SystemUUID`, `MLB`, `ROM`) for `MacBookAir9,1` in `EFI/OC/config.plist` using `ProperTree` + `GenSMBIOS`.
2. **Validate config:** Run `./Utils/ocvalidate/ocvalidate EFI/OC/config.plist` (`0` issues expected with OpenCore `1.0.9`).
3. **Install Graphics Stack:** Boot macOS with this EFI, install the matching **`WhateverXe-Graphics`** `.pkg` from [b00t0x/WhateverXe-Graphics](https://github.com/b00t0x/WhateverXe-Graphics/releases), and reboot.
4. **Configure S0ix Deep Idle `pmset`:** Run `./Utils/configurar_s0ix_pmset.sh`.
5. **Verify Runtime Status:**

```sh
nvram 4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102:opencore-version
ioreg -rd1 -c IOPMrootDomain | grep -E 'IOPMDeepIdleSupported|IOPMSystemSleepType|Hibernate Mode'
ioreg -rd1 -c S0ixStandby -w0 | grep -E 'Last C-state|SATA D3|LTR ignore'
system_profiler SPSerialATADataType | grep -iE 'Model|TRIM|S.M.A.R.T'
```

Expected: `REL-109-...`, `IOPMDeepIdleSupported = Yes`, `IOPMSystemSleepType = 7`, `PC10 = 99%` after a 4+ minute sleep, and `TRIM Support: Yes`.

---

## 📚 References & Community Credits

* **[WhateverXe](https://github.com/b00t0x/WhateverXe)**, **[AMFIAnchor](https://github.com/b00t0x/AMFIAnchor)**, & **[WhateverXe-Graphics](https://github.com/b00t0x/WhateverXe-Graphics)** by **b00t0x** & contributors (and **XePlus** fork contributors) for Tiger Lake Xe-LP acceleration and CoreTrust anchoring.
* **[XeGfx-intel-drivers](https://github.com/rodgod-rr/XeGfx-intel-drivers)** by **rodgod-rr** & contributors for Linux `i915` + GuC/HuC + Mesa ANV Metal 3 + H.264/HEVC/VP9/AV1 VideoToolbox acceleration on Intel Xe GPUs.
* **[S0ixStandby](https://github.com/labrouss/S0ixStandby)** by **labrouss** & contributors, plus **DeepIdleInputWake** (`com.agostino64.DeepIdleInputWake`), for making native macOS S0ix Deep Idle (`PC10 = 99%`) possible on Modern Standby laptops.
* **[Acidanthera](https://github.com/acidanthera)** for OpenCorePkg (`1.0.9`), Lilu (`1.7.3`), VirtualSMC (`1.3.9`), AppleALC (`1.9.9`), VoodooPS2, NVMeFix (`1.1.4`), and BrcmPatchRAM (`2.7.3`).
* **[OpenIntelWireless](https://github.com/OpenIntelWireless)** & **ForbiddenItlwm / BTLEAdvFixup** contributors for modern Intel Wi-Fi & Bluetooth support on Sonoma–Tahoe.
* **[VoodooI2C Team](https://github.com/VoodooI2C/VoodooI2C)**, **[Gabriel Luchina](https://github.com/luchina-gabriel)**, and **[Dortania Guides](https://dortania.github.io/OpenCore-Install-Guide/)**.

---

## 💬 Community & Support

Contributions, issue reports, and diagnostic dumps are always welcome!

[![Discord](https://img.shields.io/badge/Discord--%235865F2.svg?style=for-the-badge&logo=discord&logoColor=white)](https://discord.universohackintosh.com.br/)
[![YouTube](https://img.shields.io/badge/YouTube-%23FF0000.svg?style=for-the-badge&logo=YouTube&logoColor=white)](https://www.youtube.com/@UniversoHackintosh)
[![Gmail](https://img.shields.io/badge/Gmail-hackinthc@gmail.com-D14836?style=for-the-badge&logo=gmail&logoColor=white)](mailto:hackinthc@gmail.com)
