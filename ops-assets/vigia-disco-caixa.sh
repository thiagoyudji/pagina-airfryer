#!/bin/bash
# vigia-disco-caixa.sh — poda automatica por gatilho de espaco (caixa Hetzner)
# Roda como root via vigia-disco-caixa.timer (20 min).
# Escopo UNICO: docker builder prune -af quando o livre de / cai abaixo de 6 GB.
# Nunca toca em imagens, volumes ou containers. Toda rodada registra no log.
set -u
LOG=/var/log/vigia-caixa.log
GATILHO_KB=$((6*1024*1024))
STAMP=$(date '+%Y-%m-%d %H:%M:%S %z')
LIVRE_KB=$(df --output=avail -k / | tail -1 | tr -d ' ')
if [ -z "$LIVRE_KB" ]; then
  echo "$STAMP vigia-disco: FALHA ao ler df" >> "$LOG"
  exit 1
fi
LIVRE_GB=$(awk -v k="$LIVRE_KB" 'BEGIN{printf "%.1f", k/1048576}')
if [ "$LIVRE_KB" -lt "$GATILHO_KB" ]; then
  echo "$STAMP vigia-disco: livre ${LIVRE_GB}G < 6G - PODA" >> "$LOG"
  docker builder prune -af >> "$LOG" 2>&1 || echo "$STAMP vigia-disco: poda FALHOU" >> "$LOG"
  NOVO_KB=$(df --output=avail -k / | tail -1 | tr -d ' ')
  NOVO_GB=$(awk -v k="$NOVO_KB" 'BEGIN{printf "%.1f", k/1048576}')
  echo "$STAMP vigia-disco: livre apos poda ${NOVO_GB}G" >> "$LOG"
else
  echo "$STAMP vigia-disco: livre ${LIVRE_GB}G - ok" >> "$LOG"
fi
