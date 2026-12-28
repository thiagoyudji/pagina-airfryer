#!/bin/bash
# install-vigia-disco.sh — instala a perna de disco do vigia de caixa (Hetzner)
# Rodar como root, no diretorio onde os 4 arquivos foram baixados.
set -eu
cd "$(dirname "$0")"
mkdir -p /opt/infra
install -m 750 -o root -g root vigia-disco-caixa.sh /opt/infra/vigia-disco-caixa.sh
install -m 644 -o root -g root vigia-disco-caixa.service /etc/systemd/system/vigia-disco-caixa.service
install -m 644 -o root -g root vigia-disco-caixa.timer /etc/systemd/system/vigia-disco-caixa.timer
systemctl daemon-reload
systemctl enable --now vigia-disco-caixa.timer
systemctl start vigia-disco-caixa.service
echo "== TIMER =="
systemctl list-timers vigia-disco-caixa.timer --no-pager
echo "== LOG =="
tail -5 /var/log/vigia-caixa.log
echo "== DF =="
df -h /
echo "FIM_VIGIA_DISCO"
