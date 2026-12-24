#!/usr/bin/env bash
# Pre-instala (como root) as dependencias de sistema do Chromium do Playwright
# na caixa dos runners. O usuario do runner (ghrunner) NAO tem sudo — por
# desenho (a caixa e compartilhada com o robo do Coinmaker) — entao o
# `playwright install --with-deps` nao funciona nos jobs; as deps ficam na
# caixa e os workflows usam so `playwright install chromium`.
# Instalacao pacote a pacote, guardada por existencia no apt (nomes variam
# entre Ubuntu noble (t64) e jammy/bookworm): o que nao existir e so avisado.
set -uo pipefail

PKGS="
libnspr4 libnss3 libatk1.0-0t64 libatk1.0-0 libatk-bridge2.0-0t64
libatk-bridge2.0-0 libatspi2.0-0t64 libatspi2.0-0 libcups2t64 libcups2
libdrm2 libxkbcommon0 libxcomposite1 libxdamage1 libxfixes3 libxrandr2
libgbm1 libasound2t64 libasound2 libpango-1.0-0 libcairo2 libx11-6
libxcb1 libxext6 libxi6 libxtst6 libxss1 libglib2.0-0t64 libglib2.0-0
libfontconfig1 libfreetype6 libharfbuzz0b libx11-xcb1 libxcursor1
libgtk-3-0t64 libgtk-3-0 libgdk-pixbuf-2.0-0 libdbus-1-3 libexpat1
"

apt-get update -qq
OK=0; FALTA=""
for p in $PKGS; do
  if apt-cache show "$p" >/dev/null 2>&1; then
    if apt-get install -y -qq "$p" >/dev/null 2>&1; then OK=$((OK+1)); else FALTA="$FALTA $p(erro)"; fi
  fi
done
echo "pacotes instalados nesta passada: $OK"
[ -n "$FALTA" ] && echo "com erro (revisar):$FALTA" || echo "sem erros de instalacao"
ldconfig
echo "DEPS_PLAYWRIGHT_OK"
