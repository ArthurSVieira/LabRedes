# Manual de Implantação Automatizada (IaC) — Solução NuvemCore

Este diretório contém todos os arquivos de **Infraestrutura como Código (IaC)** necessários para levantar, do zero e de forma 100% reproduzível, a solução **NuvemCore** em um servidor **Ubuntu Server LTS**.

O **NuvemCore** é um serviço integrado de nuvem privada, edição colaborativa de documentos e agenda corporativa desenvolvido sobre o motor open-source **OpenCloud 9**. A ideia desta automação foi eliminar o trabalho manual de configuração: o script [`setup-server.sh`](./setup-server.sh) prepara o sistema operacional, configura o firewall local, gera as variáveis de ambiente e sobe todos os microsserviços orquestrados no Docker Compose.

---

## Estrutura dos Arquivos deste Diretório

```text
iac/
├── README.md                  # Este manual de implantação e testes
├── setup-server.sh            # Script Bash de provisionamento automatizado (Ubuntu Server)
├── docker-compose.yml         # Orquestração dos containers do NuvemCore na rede 'opencloud-net'
└── config/                    # Arquivos de configuração montados nos containers
    ├── opencloud/
    │   ├── apps.yaml                 # Configuração de extensões web
    │   ├── banned-password-list.txt  # Lista básica de senhas fracas bloqueadas
    │   ├── csp.yaml                  # Políticas de Segurança de Conteúdo (CSP para o Collabora)
    │   └── proxy.yaml                # Rotas internas do proxy (/caldav, /carddav e /yjs)
    ├── radicale/
    │   └── config                    # Configuração do servidor de calendário (autenticação via proxy)
    └── traefik/
        ├── docker-entrypoint-override.sh  # Inicialização do Traefik + certificado HTTPS
        └── dynamic/                       # Diretório montado para certificados TLS em modo LAN
```

### Quais containers compõem o NuvemCore?
A pilha definida no [`docker-compose.yml`](./docker-compose.yml) possui **5 serviços permanentes** e **1 container de inicialização (*one-shot*)**, todos conectados na rede bridge privada `opencloud-net`:

1. **`nuvemcore-traefik` (`traefik:v3.7.16`):** Proxy reverso de borda. É o **único container que publica portas (`80` e `443`) no host Ubuntu**, redirecionando HTTP para HTTPS e gerenciando os certificados TLS.
2. **`nuvemcore-opencloud` (`opencloudeu/opencloud-rolling:9.0.0`):** Motor principal em Go da plataforma (arquitetura *database-less*), que inclui o provedor de identidade (IDP), os *Spaces* de equipes e o serviço interno de integração `collaboration` (WOPI).
3. **`nuvemcore-collabora` (`collabora/code:26.04.5.2.1`):** Servidor de edição colaborativa online (planilhas `.xlsx`, textos `.docx` e apresentações `.pptx`) aberto diretamente dentro do navegador.
4. **`nuvemcore-yjs` (`opencloudeu/yjs:1.1.1`):** Servidor WebSocket auxiliar para sincronização em tempo real de documentos e notas.
5. **`nuvemcore-radicale` (`tomsquest/docker-radicale:3.9.2.0`):** Servidor leve de agendas e contatos (CalDAV/CardDAV), integrado ao login único pela rota `/caldav/`.
6. **`nuvemcore-collabora-proof-key` (`alpine/openssl:3.5.9` — *one-shot*):** Executa apenas uma vez na inicialização para gerar a chave RSA de prova criptográfica do protocolo WOPI e encerra em seguida (`restart: "no"`).

---

## Pré-requisitos no Servidor Ubuntu (Hardware e Armazenamento)

Para implantar a pilha completa do **NuvemCore** no Ubuntu Server, considere o seguinte dimensionamento de armazenamento e recursos:

- **Sistema Operacional:** Ubuntu Server 22.04 LTS ou 24.04 LTS (64-bit);
- **Armazenamento em Disco (Storage):**
  - **Mínimo para subir e testar o ambiente:** **`20 GB` de espaço em disco livre** (as imagens Docker ocupam cerca de `~3,5 GB` extraídas, o arquivo de Swap criado pelo script ocupa `4 GB`, o Ubuntu ocupa `~3 GB`, sobrando `~9,5 GB` livres para arquivos de teste e logs);
  - **Em produção no Servidor Físico 1U Short-Depth:** **`2 TB` úteis em RAID 1** (`2x SSD NVMe de 2 TB` espelhados), garantindo alta velocidade de leitura/escrita e tolerância a falhas de disco;
- **Memória RAM e CPU:** Mínimo de `2 vCPUs` e `2 GB de RAM` (para testes com o Swap de 4 GB ativado) ou `4 GB+ de RAM` recomendados para uso simultâneo confortável do Collabora Online;
- **Acesso e Rede:** Usuário com permissão de `sudo`, acesso à internet para baixar as imagens Docker e portas **`80/TCP`** e **`443/TCP`** livres no host.

---

## Passo a Passo de Implantação no Ubuntu Server

### Clonar o repositório e entrar na pasta `iac/`
No terminal do Ubuntu Server, execute:

```bash
git clone https://github.com/DCOMP-UFS/lab-redes-turma1-2026-2-repo-ArthurSVieira.git
cd lab-redes-turma1-2026-2-repo-ArthurSVieira/iac
```

### Executar o script de provisionamento
Garanta a permissão de execução e rode o script com `sudo`:

```bash
chmod +x setup-server.sh
sudo ./setup-server.sh
```

O script detecta automaticamente se está rodando em uma instância **AWS EC2** (modo público com IP externo e Let's Encrypt) ou em um servidor **Ubuntu local/LAN** (atrás de NAT). Você também pode forçar o modo manualmente se desejar:
- `sudo ./setup-server.sh --lan` — força o modo de rede interna (IP local, certificado TLS local em `config/traefik/dynamic/` e SSH restrito no UFW à estação administrativa `192.168.10.5`);
- `sudo ./setup-server.sh --public` — força o modo público (IP externo e certificado Let's Encrypt com `INSECURE=false`).

### O que o `setup-server.sh` faz por baixo dos panos?
1. **`[1/5]` Memória Swap (4 GB):** Verifica se existe um `/swapfile`. Se não existir, cria e ativa 4 GB de Swap para evitar falta de memória no Collabora Online em máquinas de teste.
2. **`[2/5]` Docker, Docker Compose e UFW:** Instala o Docker e o UFW de forma independente caso algum deles não esteja instalado no sistema.
3. **`[3/5]` Detecção de Ambiente (EC2 vs LAN) e `.env`:** Identifica se o servidor está na AWS EC2 (via DMI) ou em rede local. Em modo público/EC2 usa o IP público + Let's Encrypt (`INSECURE=false`); em modo LAN usa o IP local (`192.168.20.10`), gera um certificado TLS autoassinado local para o Traefik e gera o arquivo `.env` com os domínios `nuvemcore.<IP>.nip.io` e `collabora.<IP>.nip.io`.
4. **`[4/5]` Firewall Local (`UFW`) e Isolamento de Portas:** Configura o UFW no host controlando as portas `22/TCP` (restrita ao IP de administração `192.168.10.5` em modo LAN, ou aberta para administração remota na AWS), `80/TCP` e `443/TCP`. Como o Docker gerencia suas próprias regras de encaminhamento no `iptables`, o isolamento das portas internas dos serviços (`9200`, `9980`, `5232`, `1234`) é garantido pelo próprio `docker-compose.yml`, que **não publica** essas portas no host — apenas o `nuvemcore-traefik` expõe `80` e `443`.
5. **`[5/5]` Liberação de Conflitos e Subida:** Para eventuais servidores web locais (Apache/Nginx) e apenas containers que estejam ocupando especificamente as portas `80` ou `443` (sem derrubar outros containers do host), preservando os volumes do NuvemCore e executando `docker compose up -d`.

---

## Como Acessar e Testar o Software Após a Instalação

Quando o script terminar, ele exibirá no terminal a URL exata gerada para a sua máquina.

### Credenciais Padrão para Teste (Navegador)
- **URL do Painel NuvemCore:** `https://nuvemcore.<IP-DO-SERVIDOR>.nip.io`
- **URL da Agenda (CalDAV):** `https://nuvemcore.<IP-DO-SERVIDOR>.nip.io/caldav/`
- **Usuário Administrador:** `admin`
- **Senha Inicial:** `NuvemCore2026` *(credencial padrão apenas para testes acadêmicos; em ambiente de produção, defina `INITIAL_ADMIN_PASSWORD` e `COLLABORA_ADMIN_PASSWORD` próprios antes da primeira subida ou altere a senha imediatamente após o primeiro login)*

### Comandos Básicos de Verificação no Terminal
Se quiser testar pelo terminal do Ubuntu se todos os serviços estão saudáveis:

```bash
# 1. Verificar se os 5 containers permanentes estão com status "Up"
sudo docker ps

# 2. Acompanhar os logs de inicialização do motor NuvemCore e do Traefik
sudo docker logs --tail 30 nuvemcore-opencloud
sudo docker logs --tail 20 nuvemcore-traefik

# 3. Testar a resposta HTTP/HTTPS do proxy reverso localmente
curl -k -I https://localhost
```

### Como Reiniciar ou Resetar o Ambiente do Zero
- **Apenas reiniciar os containers (mantendo os Spaces, arquivos e usuários salvos):**
  ```bash
  sudo docker compose restart
  ```
- **Apagar tudo (incluindo volumes/usuários) e recriar do zero:**
  ```bash
  sudo docker compose down -v
  sudo ./setup-server.sh
  ```

---

## Adendo: Rodando na AWS EC2 (Para Testes da Turma)

Como na disciplina cada aluno testa a infraestrutura dos colegas usando uma máquina virtual na **AWS EC2**, o script `setup-server.sh` traz duas adaptações pensadas especificamente para a nuvem da AWS:

1. **Detecção Automática da EC2 + Certificado Let's Encrypt Real (`INSECURE=false`):**
   - Ao identificar que está rodando em uma instância Amazon EC2, o script consulta `https://checkip.amazonaws.com` para descobrir o IP público e ativa o **Let's Encrypt (`tls.certresolver=letsencrypt`)** no Traefik com validação TLS completa (`INSECURE=false`). Se quiser associar um e-mail à conta ACME do Let's Encrypt, basta informar `TRAEFIK_ACME_MAIL=seu@email.com sudo -E ./setup-server.sh`. Em cerca de **15 segundos** após o script terminar, `https://nuvemcore.<IP-PUBLICO-EC2>.nip.io` já abre com cadeado HTTPS válido no navegador.
2. **Preservação dos Spaces quando a instância EC2 muda de IP:**
   - Na AWS (sem Elastic IP fixo), desligar e religar a instância gera um novo IP público.
   - O `setup-server.sh` salva o domínio anterior em `.last_domain`. Se você rodar `sudo ./setup-server.sh` após o IP mudar, ele **não apaga** os seus volumes: ele apenas substitui o domínio antigo pelo novo nos arquivos de configuração internos (`opencloud-config`), preservando todos os *Spaces*, usuários e documentos já criados!

### Checklist Rápido na AWS EC2 antes de rodar o script:
- **Imagem (AMI):** Ubuntu Server 22.04 LTS ou 24.04 LTS.
- **Tipo de Instância:** Funciona em `t2.micro` / `t3.micro` (com os 4 GB de Swap criados pelo script), mas `t3.small` ou `t3.medium` iniciam o Collabora mais rápido.
- **Armazenamento na AWS (Volume EBS):** Altere o disco padrão de `8 GB` para pelo menos **`20 GB` (`gp3`)** (continua dentro dos `30 GB` gratuitos do *AWS Free Tier*). Com apenas `8 GB`, o disco enche ao somar Ubuntu (`~3 GB`) + Swap (`4 GB`) + imagens Docker (`~3,5 GB`).
- **Security Group da AWS:** Libere nas regras de entrada (*Inbound Rules*):
  - **`SSH` (Porta `22/TCP`)** — Origem: `0.0.0.0/0` (ou Meu IP)
  - **`HTTP` (Porta `80/TCP`)** — Origem: `0.0.0.0/0` *(Obrigatório estar aberto para o Let's Encrypt validar o certificado HTTPS!)*
  - **`HTTPS` (Porta `443/TCP`)** — Origem: `0.0.0.0/0`
