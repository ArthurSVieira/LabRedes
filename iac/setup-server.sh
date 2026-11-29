#!/usr/bin/env bash
# ==============================================================================
# Script de Provisionamento Automatizado (IaC) — Solução NuvemCore
# Plataforma Integrada de Nuvem Privada e Colaboração (Motor OpenCloud 9)
# ==============================================================================
# Uso:
#   sudo ./setup-server.sh           # Detecta automaticamente AWS EC2 vs LAN local
#   sudo ./setup-server.sh --public  # Força modo público (IP externo + Let's Encrypt)
#   sudo ./setup-server.sh --lan     # Força modo LAN interna (IP local + TLS local + SSH restrito)
# ==============================================================================

set -e

echo "======================================================================"
echo " Iniciando implantação da Solução NuvemCore (Ubuntu Server LTS)"
echo "======================================================================"

if [ "$EUID" -ne 0 ]; then
  echo "[ERRO] Por favor, execute este script com sudo: sudo ./setup-server.sh"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# ------------------------------------------------------------------------------
# Interpreta modo de implantação (--lan ou --public; caso omitido, autodetecta)
# ------------------------------------------------------------------------------
DEPLOY_MODE="${DEPLOY_MODE:-auto}"
for arg in "$@"; do
  case "$arg" in
    --lan) DEPLOY_MODE="lan" ;;
    --public|--aws) DEPLOY_MODE="public" ;;
  esac
done

# ------------------------------------------------------------------------------
# PASSO 1: Configurar Arquivo de Swap (4 GB) para estabilidade do Collabora
# ------------------------------------------------------------------------------
echo "[1/5] Verificando memória Swap..."
if [ ! -f /swapfile ]; then
  echo "  -> Criando arquivo de Swap de 4 GB (/swapfile)..."
  fallocate -l 4G /swapfile || dd if=/dev/zero of=/swapfile bs=1M count=4096
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  if ! grep -q "/swapfile" /etc/fstab; then
    echo "/swapfile none swap sw 0 0" >> /etc/fstab
  fi
  echo "  -> Swap de 4 GB ativado com sucesso!"
else
  echo "  -> Arquivo de Swap já existe. Pulando..."
fi

# ------------------------------------------------------------------------------
# PASSO 2: Instalar Docker, Docker Compose e UFW (independentemente)
# ------------------------------------------------------------------------------
echo "[2/5] Verificando instalação do Docker e do UFW..."
if ! command -v docker &> /dev/null; then
  echo "  -> Docker não encontrado. Instalando pacotes oficiais..."
  apt-get update -y
  apt-get install -y ca-certificates curl gnupg
  curl -fsSL https://get.docker.com | sh
  systemctl enable --now docker
  echo "  -> Docker instalado com sucesso!"
else
  echo "  -> Docker já está instalado."
fi

if ! command -v ufw &> /dev/null; then
  echo "  -> UFW não encontrado. Instalando pacote ufw..."
  apt-get update -y
  apt-get install -y ufw
fi

# ------------------------------------------------------------------------------
# PASSO 3: Detectar Ambiente (AWS EC2 / Público vs LAN Local) e configurar .env
# ------------------------------------------------------------------------------
echo "[3/5] Detectando ambiente de rede e endereço IP..."
LOCAL_IP=$(hostname -I | awk '{print $1}' | tr -d '[:space:]')

if [ "$DEPLOY_MODE" = "auto" ]; then
  # Identifica se o servidor é uma instância AWS EC2 (via DMI ou metadados IMDS)
  IS_EC2=false
  if grep -qi "amazon" /sys/devices/virtual/dmi/id/sys_vendor /sys/devices/virtual/dmi/id/board_vendor 2>/dev/null || \
     grep -qi "^ec2" /sys/devices/virtual/dmi/id/product_uuid 2>/dev/null; then
    IS_EC2=true
  fi

  if [ "$IS_EC2" = true ]; then
    DEPLOY_MODE="public"
  else
    DEPLOY_MODE="lan"
  fi
fi

mkdir -p "$SCRIPT_DIR/config/traefik/dynamic"

if [ "$DEPLOY_MODE" = "public" ]; then
  PUBLIC_IP=$(curl -s --max-time 3 https://checkip.amazonaws.com | tr -d '[:space:]' || true)
  DETECTED_IP="${PUBLIC_IP:-${LOCAL_IP:-192.168.20.10}}"
  TRAEFIK_SERVICES_TLS_CONFIG="tls.certresolver=letsencrypt"
  INSECURE_MODE="false"
  COLLABORA_SSL_VERIFICATION="true"
  rm -f "$SCRIPT_DIR/config/traefik/dynamic/certs.yml"
  echo "  -> Modo Público/AWS ativo | IP Público: ${DETECTED_IP} (Let's Encrypt ativado)"
else
  DETECTED_IP="${LOCAL_IP:-192.168.20.10}"
  TRAEFIK_SERVICES_TLS_CONFIG="tls=true"
  INSECURE_MODE="true"
  COLLABORA_SSL_VERIFICATION="false"
  echo "  -> Modo LAN Interna ativo | IP Local: ${DETECTED_IP} (Certificado TLS local)"
fi

OC_DOMAIN="nuvemcore.${DETECTED_IP}.nip.io"
COLLABORA_DOMAIN="collabora.${DETECTED_IP}.nip.io"
INITIAL_ADMIN_PASSWORD="${INITIAL_ADMIN_PASSWORD:-NuvemCore2026}"
COLLABORA_ADMIN_PASSWORD="${COLLABORA_ADMIN_PASSWORD:-$INITIAL_ADMIN_PASSWORD}"
TRAEFIK_ACME_MAIL="${TRAEFIK_ACME_MAIL:-}"

# Em modo LAN, gera certificado local para os domínios nuvemcore/collabora e registra no Traefik
if [ "$DEPLOY_MODE" = "lan" ]; then
  if [ ! -f "$SCRIPT_DIR/config/traefik/dynamic/nuvemcore.crt" ]; then
    echo "  -> Gerando certificado TLS autoassinado local para ${OC_DOMAIN} e ${COLLABORA_DOMAIN}..."
    docker run --rm -v "$SCRIPT_DIR/config/traefik/dynamic:/out" alpine/openssl:3.5.9 \
      req -x509 -nodes -days 365 -newkey rsa:2048 \
      -keyout /out/nuvemcore.key -out /out/nuvemcore.crt \
      -subj "/CN=${OC_DOMAIN}" \
      -addext "subjectAltName=DNS:${OC_DOMAIN},DNS:${COLLABORA_DOMAIN},IP:${DETECTED_IP}" >/dev/null 2>&1 || true
  fi
  cat > "$SCRIPT_DIR/config/traefik/dynamic/certs.yml" <<EOF
tls:
  certificates:
    - certFile: /etc/traefik/dynamic/nuvemcore.crt
      keyFile: /etc/traefik/dynamic/nuvemcore.key
      stores:
        - default
EOF
fi

cat > "$SCRIPT_DIR/.env" <<EOF
# Arquivo gerado automaticamente pelo setup-server.sh (NuvemCore)
DEPLOY_MODE=${DEPLOY_MODE}
DETECTED_IP=${DETECTED_IP}
OC_DOMAIN=${OC_DOMAIN}
COLLABORA_DOMAIN=${COLLABORA_DOMAIN}
INITIAL_ADMIN_PASSWORD=${INITIAL_ADMIN_PASSWORD}
COLLABORA_ADMIN_PASSWORD=${COLLABORA_ADMIN_PASSWORD}
INSECURE=${INSECURE_MODE}
COLLABORA_SSL_VERIFICATION=${COLLABORA_SSL_VERIFICATION}
TRAEFIK_SERVICES_TLS_CONFIG=${TRAEFIK_SERVICES_TLS_CONFIG}
TRAEFIK_ACME_MAIL=${TRAEFIK_ACME_MAIL}
EOF

chmod +x "$SCRIPT_DIR/config/traefik/docker-entrypoint-override.sh"

echo "  -> Domínio NuvemCore: https://${OC_DOMAIN}"
echo "  -> Domínio Collabora: https://${COLLABORA_DOMAIN}"

# ------------------------------------------------------------------------------
# PASSO 4: Configurar Firewall Local do Host (UFW - Defesa em Profundidade)
# Nota: As portas internas (9200, 9980, 5232, 1234) não são publicadas no host
# pelo docker-compose.yml (ficam isoladas na bridge 'opencloud-net').
# ------------------------------------------------------------------------------
echo "[4/5] Configurando Firewall do Servidor (UFW)..."
ufw default deny incoming
ufw default allow outgoing
if [ "$DEPLOY_MODE" = "lan" ]; then
  # Em produção na LAN, restringe SSH apenas à estação de Administração TI (VLAN 10)
  SSH_ADMIN_SRC="${SSH_ADMIN_SRC:-192.168.10.5}"
  ufw allow from "${SSH_ADMIN_SRC}" to any port 22 proto tcp comment 'SSH Admin TI VLAN 10'
  echo "  -> SSH (22/TCP) restrito à origem ${SSH_ADMIN_SRC} (Modo LAN)."
else
  ufw allow 22/tcp comment 'SSH Gerencia Remota AWS'
fi
ufw allow 80/tcp comment 'Traefik HTTP Redirect e ACME Let_s Encrypt'
ufw allow 443/tcp comment 'Traefik HTTPS NuvemCore'
ufw --force enable
echo "  -> Firewall UFW ativo (Portas 22, 80 e 443 controladas)."

# ------------------------------------------------------------------------------
# PASSO 5: Liberar Portas 80/443, Atualizar Domínio e Subir os Containers
# ------------------------------------------------------------------------------
echo "[5/5] Preparando ambiente Docker e liberando portas 80/443..."

systemctl stop apache2 nginx caddy 2>/dev/null || true

# Para apenas containers que estejam ocupando as portas 80 ou 443 (sem afetar outros serviços)
CONFLICT_CONTAINERS=$(
  { docker ps --filter "publish=80" -q; docker ps --filter "publish=443" -q; } | sort -u
)
if [ -n "$CONFLICT_CONTAINERS" ]; then
  echo "  -> Parando containers que ocupam as portas 80/443..."
  docker stop $CONFLICT_CONTAINERS >/dev/null 2>&1 || true
fi

PREV_DOMAIN=""
if [ -f "$SCRIPT_DIR/.last_domain" ]; then
  PREV_DOMAIN=$(cat "$SCRIPT_DIR/.last_domain")
fi

docker compose down >/dev/null 2>&1 || true

if [ -n "$PREV_DOMAIN" ] && [ "$PREV_DOMAIN" != "$OC_DOMAIN" ]; then
  echo "  -> Mudança de IP/Domínio detectada ($PREV_DOMAIN -> $OC_DOMAIN)."
  echo "  -> Atualizando domínio nas configurações internas e preservando todos os seus Spaces, usuários e arquivos..."
  CONFIG_VOL=$(docker volume ls -q | grep -E "opencloud-config$" | head -n 1 || true)
  if [ -n "$CONFIG_VOL" ]; then
    docker run --rm -v "${CONFIG_VOL}:/cfg" alpine:3.20 sh -c \
      "find /cfg -type f -exec sed -i 's|${PREV_DOMAIN}|${OC_DOMAIN}|g' {} +" >/dev/null 2>&1 || true
  fi
fi
echo "$OC_DOMAIN" > "$SCRIPT_DIR/.last_domain"

echo "  -> Subindo a pilha NuvemCore (5 serviços permanentes + 1 init WOPI proof-key)..."
docker compose up -d

echo ""
echo "======================================================================"
echo " ✅ IMPLANTAÇÃO DO NUVEMCORE CONCLUÍDA COM SUCESSO!"
echo "======================================================================"
echo " 🌐 Acesse o NuvemCore no navegador: https://${OC_DOMAIN}"
echo " 📅 Interface Web Agenda (Radicale): https://${OC_DOMAIN}/caldav/.web/"
echo " 📅 Endpoint CalDAV (Thunderbird):   https://${OC_DOMAIN}/caldav/"
echo " 📄 Collabora Online (Edição Web):   https://${COLLABORA_DOMAIN}"
echo "----------------------------------------------------------------------"
echo " 👤 Usuário Administrador: admin"
echo " 🔑 Senha Inicial:         ${INITIAL_ADMIN_PASSWORD}"
echo " ⚠️  Em produção, altere a senha padrão após o primeiro acesso!"
echo "----------------------------------------------------------------------"
if [ "$DEPLOY_MODE" = "public" ]; then
  echo " 💡 Aguarde cerca de 15 segundos no primeiro acesso para o Traefik"
  echo "    emitir o certificado HTTPS válido junto ao Let's Encrypt!"
else
  echo " 💡 Modo LAN ativo: certificado TLS local gerado em config/traefik/dynamic/."
fi
echo "======================================================================"
