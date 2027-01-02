# Status da EFI & Compatibilidade de Hardware

**Samsung Book NP550XDA (`LH43STAR` / `SECCSD`) — `v0.0.9`**  
*macOS Sequoia 15.8.5 (`24H350`) validado como Daily Driver (compatível com Sonoma 14 até Tahoe 26) • OpenCore 1.0.9 • XePlus 0.0.6 + AMFIAnchor 0.1.2 • S0ixStandby 0.13.1 (`PC10 = 99%`)*

---

## 1. Especificações do Hardware

| Componente | Detalhes do Hardware | Identificador / Device-ID |
| :--- | :--- | :--- |
| **Processador (CPU)** | Intel Core i3-1115G4 (Tiger Lake-U Gen12, 2C/4T, até 4.10 GHz) | Family 6, Model 140, Stepping 1 (`0x806C1`) |
| **Gráficos Integrados (iGPU)** | Intel UHD Graphics (Xe-LP Gen12 GT1, 48 EUs) | `8086:9A78` (Subvendor `144D:C195` / `144D:C193`) |
| **Painel Interno** | Display LCD eDP 15.6" Full HD (`1920 × 1080 @ 60 Hz`) / HD (`1366 × 768` em outras SKUs) | Conector interno eDP 1.4b (PWM 16-bit `17777`) |
| **Armazenamento Primário** | SSD SATA `LITEON CV8-CE128` (`128 GB`, `SATA 6 Gb/s`, TRIM ativo) | `8086:A0D3` (`No_Soft_Reset = Yes`) |
| **Controlador de Áudio** | Realtek ALC256 (Combo Headphone/Mic + Falantes Internos) | `8086:A0C8` (`layout-id = 11` via `DeviceProperties`) |
| **Rede Cabeada (Ethernet)** | Realtek RTL8111/8168 PCI Express Gigabit Ethernet | `10EC:8168` (`RP09` `00:1d.0`) |
| **Rede Sem Fio (Wi-Fi)** | Intel Wireless-AC 9462 / Wi-Fi 6 AX201 (CNVi) | `8086:A0F0` / `8086:02F0` (`PciRoot(0x0)/Pci(0x14,0x3)`) |
| **Bluetooth** | Intel Wireless Bluetooth Controller | USB VID `8087` / PID `0AAA` |
| **Dispositivos de Entrada** | Teclado PS/2 ABNT2 + Trackpad I2C HID Multitoque (polling) | ACPI `I2C0` (`8086:A0E8`) / `TPD0` & `PS2K` |
| **Leitor de Cartão SD** | O2 Micro / BayHub SD Host Controller *(desativado por padrão para `PC10`)* | `1217:8621` (`RP10` `00:1d.1`) |
| **Firmware & Standby** | AMI Aptio UEFI (`SECCSD LH43STAR`) — Modern Standby nativo | `PEPD` (`INT33A1`/`PNP0D80`), `LOW_POWER_S0_IDLE = 1` |
| **Gerenciamento de Bateria** | Bateria Inteligente Samsung Li-Ion + Embedded Controller (EC) | ACPI `H_EC` (GPE `0x6e`) / `BAT1` |

---

## 2. Matriz de Funcionamento Atual (`v0.0.9`)

Estado validado em hardware real com **macOS 15.8.5 Sequoia (`24H350`)**, **OpenCore `1.0.9` (`REL-109-2026-12-31`)**, **`XePlus.kext` (`v0.0.6`)**, **`AMFIAnchor` (`v0.1.2`)** e **`S0ixStandby` (`v0.13.1`)**:

| Funcionalidade | Status | Driver / Mecanismo Responsável | Observações Técnicas |
| :--- | :---: | :--- | :--- |
| **Boot & Interface UEFI** | ✅ **100% Funcional** | OpenCore `1.0.9` + `OcBinaryData` + `UsbMouseDxe.efi` | `config.plist` validado pelo `ocvalidate 1.0.9` com **0 erros** (`DeviceColors`, `SimpleTextInputEx`); ícones `CapsLock`/`SdCard` no OpenCanopy. |
| **Aceleração Gráfica Metal/OpenGL** | ✅ **100% Funcional** | `XePlus.kext` (`v0.0.6`) + `AMFIAnchor` (`0.1.2`) + `WhateverXe-Graphics` | Aceleração 3D nativa, `TGLCoherencyQualified = Yes`, `AppleIntelTGLCompat` (`0.8.1`), modo Host Scheduler (`-disablegfxfirmware`). |
| **Decodificação de Vídeo (VDA)** | ✅ **H.264 HW** | `AppleIntelTGLGraphicsVADriver` | H.264 4K decode/encode em hardware (para HEVC/VP9/AV1 HW, ver guia [`XeGfx v0.3.2`](./GUIA_XEGFX_SAMSUNG_NP550XDA.md)). |
| **Controle de Brilho & PWM** | ✅ **100% Funcional** | `SSDT-PNLF.aml` (`_UID = 19`) + hook PWM no `XePlus` | Slider fluido + restauração de `0xC8250` bit 31 e `0xC8254` (`17777`) após wake. |
| **Teclas de Brilho (FN + F2 / F3)** | ✅ **100% Funcional** | `SSDT-SMSG.aml` (`_Q63`/`_Q64`) + `BrightnessKeys.kext` | Interceptação dos métodos `_Q63`/`_Q64` (`-> _X63`/`_X64`) notificando `GFX0.DD1F`. |
| **Teclas de Volume e Mídia (FN)** | ✅ **100% Funcional** | `SSDT-VOLKEYSS.aml` + `VoodooPS2Controller.kext` (`v2.3.7`) | Scancodes em `Breakless PS2` e `Custom ADB Map`. |
| **Trackpad Multitoque** | ✅ **100% Funcional** | `VoodooI2C.kext` (`v2.8`) + `VoodooI2CHID.kext` | Gestos nativos; entra em D3hot durante o Deep Idle (`-s0ixlpssd3`) e restaura perfeitamente no wake. |
| **Teclado Integrado** | ✅ **100% Funcional** | `VoodooPS2Keyboard.kext` (`v2.3.7`) | Layout ABNT2, resposta imediata e wake via `DeepIdleInputWake.kext`. |
| **Áudio e Microfone** | ✅ **100% Funcional** | `AppleALC.kext` (`v1.9.9`, `layout-id = 11`) | Realtek ALC256 com troca automática fone/falante; clock/power gating no sleep (`-s0ixhdapm s0ixhdapg=0`, `PGCTL 0x7 -> 0x0`). |
| **Wi-Fi Integrado (Sonoma–Tahoe)** | ✅ **100% Funcional** | `ForbiddenItlwm` (`0.8.0` Sonoma/Sequoia, `0.7.0` Tahoe) | Wi-Fi nativo + WPA3 + AWDL sem root patches OCLP; entra em D3 no sleep (`-s0ixwifipm`). |
| **Bluetooth & BLE Continuity** | ✅ **100% Funcional** | `IntelBluetoothFirmware` (`2.5.4`) + `BlueToolFixup` (`2.7.3`) + `BTLEAdvFixup` (`0.9.15`) | Pareamento estável e suporte a BLE advertising em Sonoma/Sequoia/Tahoe. |
| **Rede Cabeada Gigabit** | ✅ **100% Funcional** | `RealtekRTL8111.kext` (`v3.0.0`) | 1000BASE-T estável; entra em D3hot + PCI-PM L1.2 no sleep (`-s0ixlanpm -s0ixl12`). |
| **Leitura de Bateria** | ✅ **100% Funcional** | `SMCBatteryManager.kext` (`v1.3.9`) + `ECEnabler.kext` (`v1.0.6`) | Percentual em tempo real, carregamento e ciclos via DSDT nativa + ECEnabler. |
| **TRIM no SSD SATA** | ✅ **100% Funcional** | Patch `Enable TRIM for SSD` (`IOAHCIBlockStorage`) | Verificado `TRIM Support: Yes`, `S.M.A.R.T. Verified`; controlador AHCI entra em `D3hot` no sleep (`-s0ixsatad3`). |
| **Sleep Profundo (S0ix Deep Idle)** | ✅ **100% Funcional (`PC10 = 99%`)** | `S0ixStandby` (`0.13.1`) + `SSDT-DEEPIDLE.aml` + `DeepIdleInputWake` (`1.1.1`) | Deep Idle nativo (`SleepType 7`), `CC7 = 99%`, `PC10 = 99%`, máquina fria em repouso, reset GT em ~67 µs, zero `.gpuRestart` e zero panics. |
| **Acordar após Fechar a Tampa** | ✅ **100% Funcional** | `DeepIdleInputWake` (`1.1.1`) + replay EC (`_Q5F`) | Abrir a tampa e pressionar qualquer tecla (ou botão Power) acorda imediatamente com a tela acesa. |
| **Leitor de Cartão SD (`1217:8621`)** | ℹ️ **Desativado por Padrão** | `EmeraldSDHC.kext` (`Enabled = False`) | Desativado para permitir `D3hot + L1.2` no `RP10` (`SPC`) e liberar `PC10 = 99%`; reative se precisar de cartão SD. |
| **S3 Legado (RAM Sleep)** | ❌ **Sem Suporte na BIOS** | Firmware AMI focado em Modern Standby (`LOW_POWER_S0_IDLE = 1`) | Substituído integralmente pelo **S0ix Deep Idle** (`SSDT-DEEPIDLE.aml`); `SSDT-S3.aml` e `HibernationFixup` desativados. |
| **Saída Externa HDMI** | ⚠️ **Sob Acompanhamento** | Pipeline de Vídeo `XePlus` | Painel interno eDP 100% validado; saída HDMI direta segue em acompanhamento. |

---

## 3. Detalhamento Técnico das Melhorias da `v0.0.9`

### 3.1. Resolução Definitiva do Sleep Profundo (S0ix Deep Idle `PC10 = 99%`)

A investigação aprofundada dos logs (`0x0000001F` *EFI/Bootrom Failure*, LED de energia fixo e Caps Lock sem resposta), somada à inspeção do Linux (`/sys/power/mem_sleep = [s2idle] deep`) e do IORegistry (`FADT flags 0x0021C4E5`, `LOW_POWER_S0_IDLE = 1`, dispositivo ACPI `PEPD` `INT33A1`/`PNP0D80`), confirmou que o firmware AMI do Samsung Book NP550XDA foi projetado para **Modern Standby (S0ix)** e não conclui retornos S3 legados.

A solução definitiva implementada na `v0.0.9` substitui o S3 quebrado pelo **Deep Idle nativo do XNU (`IOPMDeepIdleSupported = Yes`, `IOPMSystemSleepType = 7`)**:

1. **Ativação do Deep Idle:**
   * Adicionado `SSDT-DEEPIDLE.aml` (`\_SB.LPS0` + `\_GPE.LXEN`), `S0ixStandby.kext` (`v0.13.1`, driver IOKit puro acoplado ao `PEPD` `PNP0D80`) e `DeepIdleInputWake.kext` (`v1.1.1`, plugin Lilu para wake via `VoodooPS2`/`VoodooI2C`).
   * Desativados `HibernationFixup.kext`, `SSDT-S3.aml` (resquício de Dell XPS 13), rename global `_S0 -> XS0`, renames órfãos `GOST`/`QWAK` e patches de kernel que substituíam `_panic` por loop infinito em porta serial.
2. **Correções de Wake no `XePlus.kext` (`v0.0.6`):**
   * Adiamento de `tglCoherencyApply` / `tglGTWorkaroundsApply` / `tglL3CCRestore` para após `startGraphicsEngine()` em modo Host Scheduler (`TGLCoherencyQualified = Yes`), reduzindo o desligamento de tela de ~19 s para ~385 ms sem `.gpuRestart`.
   * Garantia de reabilitação do bit 31 de `SBLC_PWM_CTL` (`0xC8250`) no hook de brilho pós-wake.
   * Restauração limpa (`D3hot -> D0`) dos dispositivos PCI sem driver (`9A03`/`9A11`) na entrada em sleep.
3. **Otimização de Consumo e Temperatura (`PC2 99%` → `PC8 95%` → `PC10 99%`):**
   * **Áudio (`HDA_PGD0..6`):** `-s0ixhdapm s0ixhdapg=0` eliminou todos os 7 bloqueadores HDA (`PGCTL 0x7 -> 0x0`).
   * **Wi-Fi, LAN, LPSS e PCIe L1.2:** `-s0ixwifipm`, `-s0ixlanpm`, `-s0ixlpssd3`, `-s0ixl12 -s0ixclkpm` e desativação da `EmeraldSDHC.kext` colocaram `CNVI`, `10ec:8168`, `1217:8621` e `I2C0` em D3hot/L1.2 (`0 skipped`).
   * **SSD SATA (`8086:A0D3`) & PMC LTR:** `-s0ixsatad3` coloca o controlador AHCI em `D3hot` (`0x0008 -> 0x000b -> 0x0008`) com segurança (`No_Soft_Reset = Yes`), e `s0ixltrignore=0x44` ignora os pedidos de latência ociosos de `SATA` (`10 µs`) e `ME` (`261 µs`) apenas durante o Deep Idle — elevando o pacote de **`PC2 = 99%` para `PC10 = 99%`**!
   * **Filtro de EC & RTC em AC:** `-s0ixacnortc` bloqueia *dark wakes* de manutenção por RTC na tomada; `-s0ixecwake -s0ixecfilter s0ixecignore=66,f1` filtra eventos ruidosos de bateria (`0x66`/`0xF1`) e reproduz `_Q5F` (tampa aberta) no wake para acender a tela imediatamente.

---

### 3.2. OpenCore `1.0.9`, Kexts e `config.plist`

* **OpenCore `1.0.9` (`REL-109-2026-12-31`):** Atualização de `BOOTx64.efi`, `OpenCore.efi`, 8 drivers UEFI, tools, `ocvalidate 1.0.9`, `macrecovery 1.0.9`, documentação oficial e *merge* dos novos ícones do `OcBinaryData` (`CapsLock.icns`, `SdCard.icns`) preservando os temas customizados.
* **Esquema `config.plist` 1.0.9:** Adicionadas `PlatformInfo -> Generic -> DeviceColors = <>` e `UEFI -> AppleInput -> SimpleTextInputEx = Disabled` (`ocvalidate 1.0.9`: **0 erros**).
* **Kexts atualizadas:**
  * `Lilu.kext`: `1.7.2` → **`1.7.3`**
  * `VirtualSMC.kext`, `SMCBatteryManager.kext`, `SMCProcessor.kext`, `SMCLightSensor.kext`, `SMCSuperIO.kext`: → **`1.3.9`**
  * `AppleALC.kext`: `1.9.8` → **`1.9.9`**
  * `BlueToolFixup.kext`: `2.7.2` → **`2.7.3`**
  * `NVMeFix.kext`: `1.1.3` → **`1.1.4`**
  * `ForbiddenItlwm` (`0.8.0` Sonoma/Sequoia, `0.7.0` Tahoe), `BTLEAdvFixup` (`0.9.15` Sonoma/Sequoia, `0.9.13` Tahoe), `IntelBluetoothFirmware` (`2.5.4`), `CpuTscSync` (`1.1.2`).
* **Quirks críticos de boot:** `Kernel -> Quirks -> AppleXcpmExtraMsrs = True` e `AppleXcpmForceBoost = True` são **obrigatórios** nesta CPU Tiger Lake-U com spoof `Cpuid1Data = E5060700` (desativar `AppleXcpmExtraMsrs` trava o boot em `[EB|#LOG:EXITBS:START]`).
* **TRIM no SSD SATA:** Confirmado ativo via `Kernel -> Patch -> Enable TRIM for SSD` (`IOAHCIBlockStorage`), reportando `TRIM Support: Yes` e `S.M.A.R.T. status: Verified` no `LITEON CV8-CE128` (não é necessário rodar `trimforce enable`).

---

### 3.3. Testes Validados com o Driver Alternativo `XeGfx v0.3.2` (Pendrive USB)

Como alternativa experimental ao `XePlus 0.0.6` (mantendo a EFI interna como fallback), o projeto **[`XeGfx v0.3.2`](https://github.com/rodgod-rr/XeGfx-intel-drivers)** foi validado integralmente nesta máquina (`8086:9A78`, macOS `15.8.5`), entregando:

* **Stack Intel completo:** `i915 1.6.0` + `GuC 70.1.1` (SLPC + RC6) + `HuC 7.9.3` autenticado + Metal 3 (`9216 MB`) + `0` hangs e `0` falhas em `315.674+` quadros.
* **Codecs em hardware completos (VideoToolbox & VideoProc):** H.264 (8K dec / 4K enc `84,5 fps`), **HEVC (8K dec / 4K enc `95,5 fps`)**, **VP9 (8K dec)** e **AV1 8/10-bit (4K dec, `467,8 fps` em 720p)**.
* **Deep Idle `PC10 = 99%` preservado:** com `xeintelfbpower=229376` (painel eDP off + `refclk` off + **DC9**) + `-xefbsleep` + `-s0ixnogpureset`, acordando perfeitamente tanto por `pmset` quanto abrindo a tampa (com controle de brilho intacto).
* **Transições suaves (`0` VBlanks perdidos):** `-xegfxvmguard` (`192 MB` de pool) + `/Library/XeGfx-G15/sem-sonda` + daemon [`Utils/instalar_xegfx_boost_daemon.sh`](../instalar_xegfx_boost_daemon.sh) (`boost_us=1500`, `boost_hold_ms=600`).
* **Correção bônus no OpenCanopy `1.0.9`:** adicionados os 5 ícones obrigatórios (`CapsLock.icns`, `SdCard.icns`, `OpticalDrive.icns`, `NetworkBoot.icns`, `FirmwareSettings.icns`) em `EFI/OC/Resources/Image/Acidanthera/GoldenGateExt/` para evitar fallback para menu em texto.

Documentação completa passo a passo, `boot-args`, comandos `ffmpeg`/VideoProc e rollback em **[`Utils/Docs/GUIA_XEGFX_SAMSUNG_NP550XDA.md`](./GUIA_XEGFX_SAMSUNG_NP550XDA.md)**.

---

## 4. Configuração Pós-Instalação & Verificação

1. **Gerar SMBIOS único:** Preencha `SystemSerialNumber`, `SystemUUID`, `MLB` e `ROM` para `MacBookAir9,1` em `EFI/OC/config.plist` (os campos vêm sanitizados/vazios no repositório).
2. **Configurar `pmset` para S0ix Deep Idle:** Execute `./Utils/configurar_s0ix_pmset.sh`:

   ```bash
   sudo pmset -a disablesleep 0 hibernatemode 0 standby 0 autopoweroff 0 powernap 0 proximitywake 0 tcpkeepalive 0 womp 0 ttyskeepawake 0
   sudo pmset -b displaysleep 10 sleep 15
   sudo pmset -c displaysleep 15 sleep 30
   sudo rm -f /var/vm/sleepimage
   ```

3. **Instalar `WhateverXe-Graphics`:** Baixe o `.pkg` compatível em [`b00t0x/WhateverXe-Graphics`](https://github.com/b00t0x/WhateverXe-Graphics/releases), instale no macOS e reinicie.
4. **Verificação rápida após o boot:**

   ```sh
   nvram 4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102:opencore-version
   ioreg -rd1 -c IOPMrootDomain | grep -E 'IOPMDeepIdleSupported|IOPMSystemSleepType|Hibernate Mode'
   ioreg -rd1 -c S0ixStandby -w0 | grep -E 'Last C-state|SATA D3|LTR ignore'
   system_profiler SPSerialATADataType | grep -iE 'Model|TRIM|S.M.A.R.T'
   ```

   Resultado esperado: `REL-109-...`, `IOPMDeepIdleSupported = Yes`, `IOPMSystemSleepType = 7`, `PC10 = 99%` após sleep de 4+ minutos e `TRIM Support: Yes`.
