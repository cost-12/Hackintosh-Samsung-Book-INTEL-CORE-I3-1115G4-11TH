#!/bin/bash
# Configuração recomendada de gerenciamento de energia (pmset) para S0ix Deep Idle (PC10 = 99%)
# Samsung Book NP550XDA (Intel Core i3-1115G4 / Tiger Lake-U) com S0ixStandby + DeepIdleInputWake

set -e

echo "==> Aplicando configurações de energia para S0ix Deep Idle..."
sudo pmset -a disablesleep 0
sudo pmset -a hibernatemode 0
sudo pmset -a standby 0
sudo pmset -a autopoweroff 0
sudo pmset -a powernap 0
sudo pmset -a proximitywake 0
sudo pmset -a tcpkeepalive 0
sudo pmset -a womp 0
sudo pmset -a ttyskeepawake 0
sudo pmset -b displaysleep 10 sleep 15
sudo pmset -c displaysleep 15 sleep 30

if [ -f /var/vm/sleepimage ]; then
  echo "==> Removendo /var/vm/sleepimage antigo..."
  sudo rm -f /var/vm/sleepimage
fi

echo ""
echo "==> Configurações aplicadas com sucesso:"
pmset -g custom
