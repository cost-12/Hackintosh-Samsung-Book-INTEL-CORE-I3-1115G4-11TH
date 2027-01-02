# Guia Técnico & Resultados — XeGfx v0.3.2 no Samsung Book NP550XDA (`8086:9A78`)

**Plataforma testada:** Samsung Book `NP550XDA` (`LH43STAR` / `SECCSD`) • Intel Core i3-1115G4 (Tiger Lake-U, 2C/4T, 12 GB RAM) • Intel UHD Graphics G4 (`8086:9A78` rev `0x01`, Gen12 Xe-LP, 48 EUs) • **macOS 15.8.5 Sequoia (`24H350`)** • **OpenCore 1.0.9** • **[XeGfx `v0.3.2`](https://github.com/rodgod-rr/XeGfx-intel-drivers)** + **[S0ixStandby `v0.13.1`](https://github.com/labrouss/S0ixStandby)**.

> [!NOTE]
> Este guia documenta a configuração **consolidada em pendrive USB de teste**, mantendo a **EFI interna (`XePlus 0.0.6`) intacta como fallback seguro**. Os kexts do `XeGfx` instalados em `/Library/Extensions` só casam com o `device-id` falso `FFFF0000` injetado pela EFI do pendrive — portanto, ao reiniciar sem o pendrive (pela EFI interna), o sistema sobe normalmente com `XePlus` e nenhum kext do `XeGfx` é carregado.

---

## 1. Comparativo Real Medido (`XePlus 0.0.6` vs. `XeGfx 0.3.2`)

Todos os dados abaixo foram validados em hardware real neste Samsung Book `NP550XDA`:

| Critério | `XePlus 0.0.6` (EFI Interna) | `XeGfx 0.3.2` (EFI Pendrive USB) |
| :--- | :--- | :--- |
| **Arquitetura** | Driver Apple donor (`16.0.0`, Host Scheduler, `-disablegfxfirmware`) | Linux `i915` (`1.6.0`) + firmware GuC/HuC + Mesa ANV Vulkan + `NVMTLDriverXe` |
| **Firmware Intel (GuC / HuC)** | Desativado (`-disablegfxfirmware`) | ✅ **`GuC 70.1.1`** (submission + SLPC + RC6, `100–1250 MHz`) + **`HuC 7.9.3` autenticado** |
| **Metal & 3D** | Metal 3 (nativo donor) | ✅ **Metal 3** (`9216 MB` VRAM), `mtlprobe` OK, `mtlbench`: clear `4,2 ms`, blit `3,4 ms`, draw `3,7–4,9 ms` |
| **Hardware Decode (VideoToolbox)** | H.264 (4K) | ✅ **H.264 (8K), HEVC (8K), VP9 (8K), AV1 8/10-bit (4K, `467,8 fps` em 720p), ProRes (8K)** |
| **Hardware Encode (VideoToolbox)** | H.264 (4K); HEVC indisponível | ✅ **H.264 4K (`84,5 fps` 1080p)** + **HEVC 4K (`95,5 fps` 1080p)** (`ABR`/`CBR`/`CRF`) |
| **Deep Idle Sleep (`S0ixStandby`)** | ✅ `CC7 = 99%`, `PC10 = 99%` | ✅ **`CC7 = 99%`, `PC10 = 99%`** com `xeintelfbpower=229376` (DC9 + painel off + link train `256 ms`) |
| **Estabilidade medida** | Excelente (`0` panics) | ✅ **`315.674+` quadros**, **`1.024.482+` execbuffers**, `0` hangs, `0` falhas, `0` `.gpuRestart`, `0` panics |
| **VBlanks perdidos em transições** | Fluidez nativa | `2,86%` no padrão → **`0,00%`** (`0` em `11.351` e `0` em `8.830` quadros) com boost `1500 µs / 600 ms` |
| **Brilho & Trackpad** | ✅ 100% | ✅ 100% (inclusive pós-wake de DC9) |
| **AMFI** | Ligado (`AMFIAnchor`) | `amfi_get_out_of_my_way=1` no teste `ADHOC=1` *(pode voltar a AMFI ligado via `XeGfx Setup.app`)* |

---

## 2. Preparação da EFI de Teste no Pendrive USB

Copie a EFI funcional (`v0.0.9`, OpenCore `1.0.9`) para um pendrive FAT32 e aplique as alterações **somente na cópia do pendrive** (`EFI/OC/config.plist`):

### 2.1. `DeviceProperties` → `Add` → `PciRoot(0x0)/Pci(0x2,0x0)`
- Remova `AAPL,ig-platform-id` e todas as propriedades de framebuffer/DVMT usadas pelo `XePlus`.
- Deixe **apenas**:
  - `device-id` (`Data`): `FFFF0000`

### 2.2. `Kernel` → `Add`
- **Desative (`Enabled = False`):** `XePlus.kext` (e nunca misture com `WhateverGreen`, `NootedBlue` ou `XeGuC`).
- **Adicione e ative (`Enabled = True`):** `XeGfxWebKit.kext` (extraído de `optional/XeGfxWebKit.kext` do pacote `XeGfx-0.3.2`), posicionado logo após `Lilu.kext` / `AMFIAnchorInjector.kext` — permite que o processo GPU do Safari carregue `NVMTLDriverXe` e decodifique vídeo em hardware.
- **Mantenha ativos:** `S0ixStandby.kext` (`0.13.1`), `DeepIdleInputWake.kext` (`1.1.1`), `AMFIAnchor.kext` (`0.1.2`), `VoodooI2C`/`VoodooPS2`, `ForbiddenItlwm`, etc.
- **Verifique `Kernel` → `Block`:** `com.apple.iokit.IONDRVSupport` **não** deve estar bloqueado.

### 2.3. `NVRAM` → `Delete` (Obrigatório em **ambas** as EFIs!)
- Confirme que `boot-args` está listado em `NVRAM -> Delete -> 7C436110-AB2A-4BBB-A880-FE41995C9F82` **tanto na EFI interna quanto na EFI do pendrive**, para que os argumentos do `XeGfx` nunca vazem para o boot normal com `XePlus`.
- **Nunca** coloque `xegfx-boot-starts` nem `xeintelfb-starts` em `NVRAM -> Delete` (isso desativaria a proteção contra boot-loop do `XeGfx`).

### 2.4. `NVRAM` → `Add` → `boot-args` Consolidados (Pendrive USB)

```text
-btleadv -btleadvnodupfilter -itlawdlamsdurx -itlawdlamsdutx -itlwmwpa3 -btleadvlocalkeys -btleadvirklist nvme=-1 -s0ixd3 -s0ixacnortc -s0ixecwake -s0ixecfilter -s0ixwifipm -s0ixhdapm s0ixhdapg=0 -s0ixlanpm -s0ixlpssd3 -s0ixl12 -s0ixclkpm s0ixecignore=66,f1 -s0ixsatad3 s0ixltrignore=0x44 -v debug=0x100 keepsyms=1 msgbuf=1048576 amfi_get_out_of_my_way=1 xegfxboot=1 -xefbsleep -s0ixnogpureset -xegfxvmguard xeintelfbpower=229376
```

**Significado de cada argumento específico do `XeGfx`:**

| Flag | Função |
| :--- | :--- |
| `amfi_get_out_of_my_way=1` | Permite carregar os binários `adhoc` durante os testes no pendrive *(remover ao migrar para assinatura local via `XeGfx Setup.app`)*. |
| `xegfxboot=1` | Ativa o driver `XeGfx` no boot nativo e aciona a guarda de confirmação de 3 minutos em NVRAM. |
| `-xefbsleep` | Libera o sleep do sistema no `XeGfxIntelFB` (sem ela o framebuffer bloqueia o sleep). |
| `-s0ixnogpureset` | **Obrigatório com `S0ixStandby`:** impede o `S0ixStandby` de executar o reset de GT do `XePlus` em cima do `i915` no wake. |
| `-xegfxvmguard` | Ajusta o pool de páginas pré-zeradas da GPU para `RAM / 64` (**`192 MB`** nos 12 GB em vez de `64 MB`), eliminando travamentos de `sg_pages` / `vp_shmem`. |
| `xeintelfbpower=229376` | Soma dos bits `0x8000` (painel eDP/PLL off) + `0x10000` (`refclk` off) + `0x20000` (display core uninit + **DC9** no sleep). Sem ela, o Tiger Lake fica preso em `PC2 = 99%`; com ela, atinge **`PC10 = 99%`** e acorda em `~2,0–2,4 s` com brilho preservado. |
| `-v debug=0x100 keepsyms=1 msgbuf=1048576` | Diagnóstico seguro em caso de panic (custo zero em uso normal). Evite manter `-nvaccelverbose` e `-s0ixdbg` no uso diário. |

> [!TIP]
> Valide o `config.plist` do pendrive antes de reiniciar:
> ```bash
> ./Utils/ocvalidate/ocvalidate /Volumes/USB/EFI/OC/config.plist
> ```

---

## 3. Instalação no macOS (Executada no Boot Normal / EFI Interna)

1. Baixe a release **`XeGfx-0.3.2.zip`** em [`rodgod-rr/XeGfx-intel-drivers`](https://github.com/rodgod-rr/XeGfx-intel-drivers/releases) e confira o checksum.
2. No boot normal (EFI interna com `XePlus`), faça primeiro o ensaio (*dry-run*) e depois a instalação:

```bash
cd ~/Downloads/XeGfx-0.3.2
shasum -a 256 -c SHA256SUMS
sudo bash instalar.sh ensaio
sudo ADHOC=1 bash instalar.sh instalar
```

O instalador:
- Faz backup automático da coleção atual em `/Library/XeGfx-G15/backup/AuxiliaryKernelExtensions.kc`;
- Instala `XeGfx.kext`, `XeGfxAccel.kext`, `XeGfxIntelFB.kext` e `XeGfxAGDC.kext` em `/Library/Extensions/`;
- Instala `NVMTLDriverXe.bundle` e `nvmtl-xe/` (`libvulkan_intel.dylib`, `libnvmtl_translate.dylib`, `libnmxvt.dylib`) em `/Library/GPUBundles/`;
- Instala `g15.xegfx.plist` (`guarda.sh`) e utilitários (`xgprobe`, `mtlprobe`, `mtlbench`) em `/Library/XeGfx-G15/`;
- Reconstrói `/Library/KernelCollections/AuxiliaryKernelExtensions.kc` verificando que todos os kexts pré-existentes (`AppleIntelTGL*`, etc.) continuam presentes.

3. **Reinicie primeiro pela EFI interna** (para confirmar que o uso normal continua intacto) e depois **reinicie selecionando o pendrive USB** no menu de boot da BIOS.
4. **Paciência no 1º boot:** na primeira inicialização (e na 1ª abertura de cada app), os shaders Metal são traduzidos para SPIR-V e compilados para ISA Intel (~400 MB acumulados em `~/Library/Caches/nvmtl-xe` e `mesa_shader_cache`). A partir do **2º boot**, o sistema carrega direto dos caches em disco e fica drasticamente mais fluido.

### Rollback Completo (se precisar desfazer tudo)
```bash
sudo bash /Library/XeGfx-G15/instalar.sh voltar
```
No macOS Recovery (caso o sistema não suba):
```bash
bash "/Volumes/<NomeDoVolumeDeDados>/Library/XeGfx-G15/instalar.sh" voltar "/Volumes/<NomeDoVolumeDeDados>"
```

---

## 4. Otimizações Pós-Instalação (Sonda Limpa + Boost de Transições)

Duas otimizações fizeram diferença direta na fluidez e nos logs reais:

1. **Desativar o polling contínuo do `guarda.sh` após a confirmação (`sem-sonda`):**
   Por padrão, `/Library/XeGfx-G15/guarda.sh` grava `dmesg` e executa `sync` no SSD SATA a cada 5 segundos por 1 hora. Criar `/Library/XeGfx-G15/sem-sonda` faz com que ele encerre imediatamente após confirmar os 3 minutos iniciais do boot (`CONFIRMADO`).
2. **Ajustar os limiares do boost de clock da GPU (`debug.xeaccel_boost_us=1500` e `debug.xeaccel_boost_hold_ms=600`):**
   O padrão (`4000 µs` / `200 ms`) deixava o SLPC derrubar o clock entre transições, causando `2,86%` de VBlanks perdidos. Com `1500 µs` e `600 ms`, os VBlanks perdidos caíram para **`0,00%`** (`0` em `11.351` quadros antes do reboot e `0` em `8.830` quadros após o reboot). Como esses dois parâmetros só existem via `sysctl`, um `LaunchDaemon` leve os aplica automaticamente apenas em boots com `xegfxboot=1`.

### Instalação rápida via script do repositório
Execute o script incluído em [`Utils/instalar_xegfx_boost_daemon.sh`](../instalar_xegfx_boost_daemon.sh):

```bash
sudo bash ./Utils/instalar_xegfx_boost_daemon.sh instalar
```

*(Para remover depois: `sudo bash ./Utils/instalar_xegfx_boost_daemon.sh remover`.)*

### Ou manualmente no Terminal
```bash
# 1. Encerrar sonda de 5 em 5 s apos a confirmacao de 3 min
sudo touch /Library/XeGfx-G15/sem-sonda

# 2. Testar boost ao vivo (reversivel com reboot)
sudo sysctl debug.xeaccel_boost_us=1500 debug.xeaccel_boost_hold_ms=600

# 3. Testar pool de GPU e DC9 ao vivo (ja permanentes via boot-args no pendrive)
sudo sysctl debug.xegfx_vm_pool=128
sudo sysctl debug.xefb_power=229376
```

---

## 5. Aceleração de Vídeo (VideoToolbox, `ffmpeg` e VideoProc Converter AI)

### 5.1. O que funciona nativamente
Qualquer app nativo que usa Metal + VideoToolbox no próprio processo (Safari com `XeGfxWebKit`, QuickTime, AVFoundation, players VideoToolbox) recebe automaticamente:
- **Decode HW:** H.264 (até 8K), HEVC Main/Main 10 (até 8K), VP9 (até 8K), AV1 Main 8/10-bit (até 4K — medido **`467,8 fps`** em 720p, `2,05 ms/frame`).
- **Encode HW:** H.264 (`org.xegfx.videoencoder.avc`, **`84,5 fps`** em 1080p) e HEVC (`org.xegfx.videoencoder.hevc`, **`95,5 fps`** em 1080p).

### 5.2. Ferramentas CLI (`ffmpeg`) e VideoProc Converter AI
Ferramentas de linha de comando puras que não tocam Metal (como `ffmpeg` ou o `ffmpeg` interno do VideoProc) não carregam o `NVMTLDriverXe.bundle` e recebem erro `-12908` nos encoders de hardware. Injetando `libnmxvt.dylib` via `DYLD_INSERT_LIBRARIES`, todos os decoders (incluindo AV1 4K) e encoders (H.264/HEVC 4K) ficam disponíveis:

```bash
# Encode HEVC em hardware via ffmpeg
DYLD_INSERT_LIBRARIES=/Library/GPUBundles/nvmtl-xe/libnmxvt.dylib \
  ffmpeg -i entrada.mp4 -c:v hevc_videotoolbox saida.mp4

# Abrir o VideoProc Converter AI (em boot com amfi_get_out_of_my_way=1)
# e clicar em Recheck para habilitar 7/7 decoders (incluindo AV1 4K) + Encoders H.264 e HEVC 4K:
DYLD_INSERT_LIBRARIES=/Library/GPUBundles/nvmtl-xe/libnmxvt.dylib \
  "/Applications/VideoProc Converter AI.app/Contents/MacOS/VideoProc Converter AI" &
```

> [!NOTE]
> Ao migrar para **AMFI ligado** (assinatura local via `XeGfx Setup.app`), binários de terceiros com *Hardened Runtime* (como o `ffmpeg` assinado da Digiarty) bloqueiam `DYLD_INSERT_LIBRARIES`. Aplicativos nativos que inicializam Metal no mesmo processo continuam usando todos os decoders e encoders normalmente sem precisar dessa variável.

---

## 6. Comandos de Diagnóstico & Verificação

> [!CAUTION]
> **Nunca execute `spindump` nem `stackshot` com o `XeGfx` carregado** — há relatos conhecidos de *kernel panic* (ver `KNOWN-ISSUES.md` do projeto XeGfx).

```bash
# Estado dos kexts, plugin e backup
bash /Library/XeGfx-G15/instalar.sh estado

# Provas de hardware: 4 rings i915, Metal compute/draw e benchmark
/Library/XeGfx-G15/xgprobe
/Library/XeGfx-G15/mtlprobe
/Library/XeGfx-G15/mtlbench

# Parametros ativos, pool VM, frames, VBlanks perdidos e boost
sysctl debug.xegfx_stage debug.xegfx_freq debug.xegfx_vm_pool \
       debug.xefb_power debug.xeaccel_boost_us debug.xeaccel_boost_hold_ms \
       debug.xeaccel_iop_ok debug.xeaccel_iop_fail debug.xeaccel_iop_vbl_late

# Diagnostico completo de Sleep (DC9, painel eDP, GPU down/up e S0ix PC10)
sysctl debug.xegfx_pm_info debug.xefb_power_info debug.xefb_sleep_info
ioreg -r -c S0ixStandby -d 2 -w 0 | grep -E "Last halt C-state|Last C-state|Recent log|EC replay"

# Log interno do kernel XeGfx (sem ruido de ioctl)
sysctl -b debug.xegfx_log | grep -v "xegfx: ioctl" | tail -n 40

# Verificar guarda de boot na NVRAM e servico de boost
nvram -p | grep -iE "xegfx|xeintelfb"
launchctl print system/local.xegfx.boost | grep -iE "state|runs|last exit"

# Limpar contadores de boot caso 2 reinicios rapidos desativem o XeGfx:
sudo nvram xegfx-boot-starts=%00
sudo nvram xeintelfb-starts=%00

# Gerar relatorio anonimizado para reportar ao projeto upstream:
bash ~/Downloads/XeGfx-0.3.2/report.sh > ~/xegfx-report-9a78.txt
```

---

## 7. Achados & Soluções de Problemas Durante os Testes

1. **Menu do OpenCore em modo texto ("em letras") após atualizar para o OpenCore `1.0.9`:**
   - **Causa:** O OpenCore `1.0.9` passou a exigir `CapsLock.icns` (e `SdCard.icns`) no `OpenCanopy.efi`. O tema customizado `Acidanthera\GoldenGateExt` não recebia esses arquivos no merge padrão do `OcBinaryData`.
   - **Solução:** Copiar `CapsLock.icns`, `SdCard.icns`, `OpticalDrive.icns`, `NetworkBoot.icns` e `FirmwareSettings.icns` de `Resources/Image/Acidanthera/GoldenGate/` para `Resources/Image/Acidanthera/GoldenGateExt/` (já corrigido na EFI deste repositório).
2. **Trackpad sem resposta em um boot isolado (`VoodooI2C 2.8`):**
   - **Causa:** Condição de corrida (*race condition*) conhecida no `VoodooI2C 2.8`: `VoodooI2CNativeEngine::start()` chama `super::start()` (que executa `registerService()`) *antes* de gravar a propriedade `"VoodooInputSupported" = Yes`. Em raros boots, o IOKit tenta fazer o matching alguns microssegundos antes e não anexa o `VoodooInput.kext`.
   - **Solução:** Um simples reinício resolve (o `XeGfx` não causa nem interfere nisso).
3. **Sleep travado em `PC2 = 99%` (`PC10 = 0%`) no padrão do `XeGfx`:**
   - **Causa:** Com `debug.xefb_power = 0`, os *power wells* do display permanecem ligados sem DC9.
   - **Solução:** `xeintelfbpower=229376` nos `boot-args` restaurou **`CC7 = 99%` e `PC10 = 99%`** tanto via `pmset sleepnow` quanto fechando a tampa.

---

## 8. Próximos Passos (Migração Opcional para Uso Diário)

Quando estiver satisfeito com a estabilidade no pendrive:
1. Usar o **`XeGfx Setup.app`** para assinar os kexts e o plugin Metal com um certificado local próprio (ancorado via `AMFIAnchor` / `XeGfxSetupAnchor.kext`), permitindo **remover `amfi_get_out_of_my_way=1`** e voltar a rodar com **AMFI ligado** (preservando permissões TCC de câmera/microfone).
2. Validar o boot com AMFI ligado no pendrive e, só então, migrar para a EFI interna (mantendo backup completo da EFI `XePlus` funcional).
