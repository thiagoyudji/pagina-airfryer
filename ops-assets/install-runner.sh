#!/usr/bin/env bash
# Instala UM runner self-hosted do GitHub Actions nesta caixa (um por repo).
# Uso: bash install-runner.sh <repo> <registration_token>
# Idempotente no download; seguro rodar de novo para outro repo.
set -euo pipefail

REPO="${1:?uso: install-runner.sh <repo> <token>}"
TOKEN="${2:?uso: install-runner.sh <repo> <token>}"
RUNNER_USER="ghrunner"
BASE="/opt/actions-runner"
DIST="$BASE/dist"
DIR="$BASE/$REPO"

echo "== runner para thiagoyudji/$REPO em $DIR"

# Usuario dedicado
if ! id "$RUNNER_USER" >/dev/null 2>&1; then
  useradd -m -s /bin/bash "$RUNNER_USER"
  echo "usuario $RUNNER_USER criado"
fi
usermod -aG docker "$RUNNER_USER"

mkdir -p "$DIST" "$DIR"

# Download do pacote (uma vez so; reaproveita nas proximas instalacoes)
if [ ! -f "$DIST/runner.tar.gz" ]; then
  LATEST=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/actions/runner/releases/latest)
  VER="${LATEST##*/v}"
  echo "baixando actions-runner v$VER"
  curl -fsSL -o "$DIST/runner.tar.gz" "https://github.com/actions/runner/releases/download/v${VER}/actions-runner-linux-x64-${VER}.tar.gz"
fi

chown -R "$RUNNER_USER:$RUNNER_USER" "$BASE"

# Extrai (pula se ja configurado)
if [ ! -f "$DIR/run.sh" ]; then
  sudo -u "$RUNNER_USER" tar -xzf "$DIST/runner.tar.gz" -C "$DIR"
fi

# Dependencias de sistema (uma vez por caixa)
if [ ! -f "$BASE/.deps-ok" ]; then
  (cd "$DIR" && ./bin/installdependencies.sh) || true
  touch "$BASE/.deps-ok"
fi

# Configura (pula se este repo ja tem runner configurado)
if [ ! -f "$DIR/.runner" ]; then
  (cd "$DIR" && sudo -u "$RUNNER_USER" ./config.sh --unattended \
    --url "https://github.com/thiagoyudji/$REPO" \
    --token "$TOKEN" \
    --name "hetzner-$REPO" \
    --labels "self-hosted,linux,x64,hetzner" \
    --work "_work")
else
  echo "ja configurado, pulando config.sh"
fi

# Servico systemd
(cd "$DIR" && ./svc.sh install "$RUNNER_USER" || true)
(cd "$DIR" && ./svc.sh start || true)
(cd "$DIR" && ./svc.sh status || true)

echo "== checagens pos-instalacao"
docker --version < /dev/null || true
docker buildx version < /dev/null || echo "BUILDX_AUSENTE"
df -h / | tail -1
free -m | head -2
echo "FIM_INSTALL_RUNNER_$REPO"
