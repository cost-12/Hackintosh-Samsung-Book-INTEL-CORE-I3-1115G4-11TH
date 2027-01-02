#!/bin/bash
# Instala ou remove as otimizacoes pos-instalacao do XeGfx 0.3.2 no Samsung Book NP550XDA:
#   1. /Library/XeGfx-G15/sem-sonda  -> encerra o loop de 5 s do guarda.sh logo apos confirmar o boot (3 min)
#   2. /Library/XeGfx-G15/boost.sh + /Library/LaunchDaemons/local.xegfx.boost.plist
#      -> aplica debug.xeaccel_boost_us=1500 e debug.xeaccel_boost_hold_ms=600 somente em boots com xegfxboot=1
#         (sai imediatamente sem fazer nada em boots normais com XePlus)
#
# Uso:
#   sudo bash ./Utils/instalar_xegfx_boost_daemon.sh instalar
#   sudo bash ./Utils/instalar_xegfx_boost_daemon.sh remover
#   bash ./Utils/instalar_xegfx_boost_daemon.sh estado

set -euo pipefail

ACAO="${1:-}"
BASE="/Library/XeGfx-G15"
SCRIPT="$BASE/boost.sh"
SONDA="$BASE/sem-sonda"
PLIST="/Library/LaunchDaemons/local.xegfx.boost.plist"
LABEL="local.xegfx.boost"

exige_root() {
  if [ "$(id -u)" -ne 0 ]; then
    echo "Execute com sudo: sudo bash $0 $ACAO"
    exit 1
  fi
}

case "$ACAO" in
  instalar)
    exige_root
    if [ ! -d "$BASE" ]; then
      echo "Erro: $BASE nao encontrado. Instale o XeGfx primeiro (sudo ADHOC=1 bash instalar.sh instalar)."
      exit 1
    fi

    touch "$SONDA"
    chmod 644 "$SONDA"
    chown root:wheel "$SONDA"

    cat <<'EOF' > "$SCRIPT"
#!/bin/bash
export PATH=/usr/sbin:/usr/bin:/bin:/sbin
case " $(sysctl -n kern.bootargs) " in
  *" xegfxboot=1 "*) ;;
  *) exit 0 ;;
esac
for _ in $(seq 1 30); do
  if sysctl -n debug.xeaccel_boost_us >/dev/null 2>&1; then
    sysctl -w debug.xeaccel_boost_us=1500 debug.xeaccel_boost_hold_ms=600 >/dev/null
    exit 0
  fi
  sleep 2
done
EOF
    chmod 755 "$SCRIPT"
    chown root:wheel "$SCRIPT"

    cat <<'EOF' > "$PLIST"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>local.xegfx.boost</string>
  <key>ProgramArguments</key>
  <array>
    <string>/bin/bash</string>
    <string>/Library/XeGfx-G15/boost.sh</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
</dict>
</plist>
EOF
    chmod 644 "$PLIST"
    chown root:wheel "$PLIST"

    launchctl bootout "system/$LABEL" 2>/dev/null || true
    launchctl bootstrap system "$PLIST"
    echo "Instalado com sucesso:"
    echo "  - $SONDA"
    echo "  - $SCRIPT"
    echo "  - $PLIST"
    ;;

  remover)
    exige_root
    launchctl bootout "system/$LABEL" 2>/dev/null || true
    rm -f "$PLIST" "$SCRIPT" "$SONDA"
    echo "Removido com sucesso ($PLIST, $SCRIPT, $SONDA)."
    ;;

  estado)
    echo "sem-sonda: $([ -f "$SONDA" ] && echo presente || echo ausente)"
    echo "boost.sh : $([ -f "$SCRIPT" ] && echo presente || echo ausente)"
    echo "plist    : $([ -f "$PLIST" ] && echo presente || echo ausente)"
    sysctl debug.xeaccel_boost_us debug.xeaccel_boost_hold_ms debug.xefb_power debug.xegfx_vm_pool 2>/dev/null || true
    launchctl print "system/$LABEL" 2>/dev/null | grep -iE "state|runs|last exit" || echo "LaunchDaemon nao carregado"
    ;;

  *)
    echo "Uso: sudo bash $0 {instalar|remover|estado}"
    exit 1
    ;;
esac
