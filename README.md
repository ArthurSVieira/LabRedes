# NuvemCore — Engenharia de Rede Corporativa & Nuvem Privada Self-Hosted (IaC)

<p align="center">
  <img src="./landing-page/banner.png" alt="Banner NuvemCore" width="100%" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Network-VLAN%20802.1Q%20%7C%20ACLs%20%7C%20Cat.6-0f4c81?style=for-the-badge" alt="Network Architecture" />
  <img src="https://img.shields.io/badge/IaC-Bash%20%7C%20Docker%20Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white" alt="Docker Compose IaC" />
  <img src="https://img.shields.io/badge/Edge-Traefik%20v3%20%7C%20TLS%20%7C%20UFW-24A1C1?style=for-the-badge&logo=traefikproxy&logoColor=white" alt="Traefik Edge" />
  <img src="https://img.shields.io/badge/Cloud-OpenCloud%209%20%7C%20Collabora%20%7C%20Radicale-1b4fd8?style=for-the-badge" alt="NuvemCore Stack" />
  <img src="https://img.shields.io/badge/Deploy-Ubuntu%20LTS%20%7C%20AWS%20EC2%20%7C%20LAN-E95420?style=for-the-badge&logo=ubuntu&logoColor=white" alt="Ubuntu and AWS EC2" />
</p>

<p align="center">
  <a href="#visão-geral">Visão Geral</a> •
  <a href="#destaques-de-engenharia">Destaques de Engenharia</a> •
  <a href="#arquitetura-e-diagramas">Arquitetura</a> •
  <a href="#pilha-de-serviços-docker-compose">Microsserviços</a> •
  <a href="#implantação-automatizada-iac">Implantação IaC</a> •
  <a href="#documentação-técnica-e-artefatos">Documentação</a>
</p>

---

## Visão Geral

Projeto completo ponta a ponta de **Engenharia de Redes, Segurança de Infraestrutura e Nuvem Privada Self-Hosted**, cobrindo desde o **projeto executivo físico e lógico** (cabeamento estruturado Cat.6, rack de piso 24U, topologia em 3 camadas, segmentação por VLANs, firewall em linha e orçamento baseado em Atas PNCP) até a **automação como código (IaC)** e a **customização white-label** da plataforma **NuvemCore**.

A arquitetura foi projetada sobre um **estudo de caso real** — a reforma do Laboratório de Informática da **Sala 201 do Prédio CT-12 (UFES)**, com área de `72,63 m²` (`7,26 m × 10,06 m`) e **48 posições de trabalho** voltadas ao Grupo de Pesquisa e Ensino em Engenharia Industrial (**GPEI**), seguindo a planta física e o Termo de Referência do Edital FEST nº 011/2025.

| Indicador do Projeto | Especificação Entregue |
| :--- | :--- |
| **Cabeamento Estruturado** | `49` pontos Cat.6 certificados (`689,00 m` embutidos, padrão T568A, meta ANSI/TIA-568-C.2 @ `250 MHz`) |
| **Segmentação e Segurança** | `3` VLANs IEEE 802.1Q (`10`, `20`, `30`) + Firewall Físico em linha (`7` ACLs) + Isolamento Docker + `UFW` |
| **Infraestrutura de Rack** | Rack de Piso `24U × 570 mm`, Switch `48p PoE+ / 4× SFP+`, Servidor `1U Short-Depth` (RAID 1 NVMe), NoBreak `3 kVA` |
| **Plataforma Self-Hosted** | **NuvemCore** (OpenCloud 9 em Go + Collabora Online + Yjs WebSocket + Radicale CalDAV + Traefik v3) |
| **Automação & White-Label** | Provisionamento com 1 comando (`setup-server.sh` para AWS EC2 e LAN) + tema paralelo Claro/Escuro |
| **Custo de Licenciamento** | **`R$ 0,00`** (100% open-source) · Infraestrutura de Rede/Servidor orçada em `R$ 48.100,00` (Total c/ 48 PCs: `R$ 271.850,00`) |

---

## Destaques de Engenharia

- **Balanceamento de 50 conexões em 1 Switch de 48 portas preservando PoE+ real:** Como portas SFP/SFP+ não fornecem energia PoE, as portas RJ-45 `1–47` atendem 47 bancadas (`1201`–`1247`), a **porta `48` PoE+ nativa (IEEE 802.3at)** alimenta diretamente o Access Point Wi-Fi 6 de teto (`WF01`), a **`SFP 1`** recebe o Trunk 802.1Q do Firewall, a **`SFP 2`** (`TL-SM5310-T`) conecta o Servidor 1U NuvemCore sem gargalo, a **`SFP 3`** (`TL-SM5310-T`) atende a bancada `1248` (que possui tomada própria) e a **`SFP 4`** fica livre para expansão — eliminando a compra de um segundo switch ou injetor PoE externo.
- **Defesa em Profundidade (3 barreiras complementares):**
  1. **Firewall Físico em Linha (`U21`):** Atua como gateway padrão (`.1`) de todas as VLANs, inspecionando todo o tráfego Inter-VLAN e aplicando *hardening* na própria `VLAN 10` (bloqueando SSH/SNMP do PC compartilhado do professor `192.168.10.10` e liberando administração exclusivamente para `192.168.10.5`).
  2. **Isolamento de Rede Docker (`opencloud-net`):** Como portas publicadas via `ports:` no Docker criam regras no `iptables` que contornam a chain `INPUT` do `UFW`, **nenhum serviço interno (`9200`, `9980`, `5232`, `1234`) publica portas no host** — apenas o `nuvemcore-traefik` expõe `80` e `443`.
  3. **Firewall Host (`UFW`) + TLS/HSTS:** Política `deny incoming`, SSH restrito à estação de TI em modo LAN, redirecionamento forçado HTTP→HTTPS e cabeçalho HSTS (`31536000s`).
- **Nuvem *Database-less* + Edição Colaborativa + SSO de Agenda:** O motor **OpenCloud 9** (Go + DecomposedFS) dispensa banco de dados relacional externo e organiza arquivos em **Spaces** departamentais (evitando perda de dados quando colaboradores saem). A edição simultânea `.docx`/`.xlsx`/`.pptx` usa **Collabora Online** via protocolo **WOPI** com chave RSA de `4096 bits` (`collabora-proof-key`) + **Yjs** (CRDT WebSocket). A agenda **Radicale** (CalDAV/CardDAV) recebe autenticação transparente via cabeçalho `X-Remote-User` do proxy interno.
- **IaC Resiliente para Nuvem e On-Premises ([`iac/setup-server.sh`](./iac/setup-server.sh)):** Detecta automaticamente AWS EC2 (via DMI) ou LAN local, configura `4 GB` de Swap, instala Docker/UFW de forma idempotente, emite TLS automático (Let's Encrypt HTTP-01 ou certificado X.509 local com SAN), libera cirurgicamente apenas conflitos em `80/443` e atualiza o domínio interno (`.last_domain`) caso o IP público mude — preservando todos os *Spaces*, usuários e arquivos.
- **Identidade Visual White-Label Não-Destrutiva:** Tema paralelo montado em [`iac/config/opencloud/themes/nuvemcore/`](./iac/config/opencloud/themes/nuvemcore/theme.json) com paletas **NuvemCore Claro** e **NuvemCore Escuro**, logos, favicon e plano de fundo SVG de login configurados via variáveis de ambiente persistentes, mantendo o tema original intacto.

---

## Arquitetura e Diagramas

### Fluxo Lógico Ponta a Ponta

```mermaid
flowchart LR
    Core["Core Fibra Óptica<br/>10.0.0.0/30"] --> Router["Roteador ER7206 (U22)<br/>Trânsito 172.16.0.0/30"]
    Router --> FW["Firewall Físico em Linha (U21)<br/>Gateways .1 (VLANs 10, 20, 30) + ACLs"]
    FW -->|"Trunk 802.1Q → SFP 1"| SW["Switch 48p PoE+ / 4× SFP+ (U17)"]

    SW -->|"Portas 1–47 + SFP 3 + P48 PoE+"| Users["VLAN 30: 47 PCs + Wi-Fi 6 WF01 + Impressora .10<br/>VLAN 10: Gerência (.2/.3/.5) + PC Prof (.10 c/ ACL)"]
    SW -->|"SFP 2 (TL-SM5310-T)"| SRV

    subgraph SRV["VLAN 20 — Servidor 1U NuvemCore (192.168.20.10 | UFW + opencloud-net)"]
        Traefik["Traefik v3 (:80/:443)<br/>TLS + HSTS"] --> OC["OpenCloud 9 (:9200)<br/>IDP + Spaces + WOPI"]
        Traefik --> Collab["Collabora Online (:9980)<br/>+ WOPI RSA 4096"]
        OC <--> Collab
        OC --> Yjs["Yjs CRDT (:1234)<br/>/yjs"]
        OC --> Rad["Radicale (:5232)<br/>/caldav/ (X-Remote-User)"]
    end
```

### Diagramas Físico e Lógico

| Topologia Lógica em 3 Camadas — Cisco Packet Tracer | Planta Física Cat.6 & Cobertura Wi-Fi 5 GHz — TP-Link Omada |
| :---: | :---: |
| ![Topologia Lógica Cisco](./docs/imagens/topologia-logica-cisco.png)<br>[Abrir `topologia-logica-cisco.png`](./docs/imagens/topologia-logica-cisco.png) · [Baixar `.pkt`](./docs/topologia-cisco.pkt) | ![Topologia Física Omada](./docs/imagens/topologia-fisica-omada.png)<br>[Abrir `topologia-fisica-omada.png`](./docs/imagens/topologia-fisica-omada.png) · [Planilha `.xlsx`](./docs/CT12-%20Sala201%28GPEI%29.xlsx) |

---

## Pilha de Serviços (`docker-compose.yml`)

A automação em [`iac/docker-compose.yml`](./iac/docker-compose.yml) sobe **5 containers permanentes + 1 container de inicialização (*one-shot*)** com imagens fixadas (*pinned tags*) e `5` volumes persistentes:

| Container | Imagem | Porta | Função na Arquitetura |
| :--- | :--- | :---: | :--- |
| **`nuvemcore-traefik`** | `traefik:v3.7.16` | `80 / 443` *(Host)* | Proxy reverso de borda, redirecionamento HTTPS, HSTS e TLS (Let's Encrypt ou certificado local). |
| **`nuvemcore-opencloud`** | `opencloudeu/opencloud-rolling:9.0.0` | `9200` *(Interna)* | Motor principal em Go (*database-less*), IDP/RBAC, *Spaces*, tema NuvemCore e serviço WOPI embutido. |
| **`nuvemcore-collabora`** | `collabora/code:26.04.5.2.1` | `9980` *(Interna)* | Edição colaborativa em tempo real de `.docx`, `.xlsx` e `.pptx` diretamente no navegador. |
| **`nuvemcore-yjs`** | `opencloudeu/yjs:1.1.1` | `1234` *(Interna)* | Servidor WebSocket CRDT para sincronização colaborativa sem conflitos (`/yjs`). |
| **`nuvemcore-radicale`** | `opencloudeu/radicale:v3.9.2` | `5232` *(Interna)* | Servidor CalDAV/CardDAV autenticado pelo proxy (`/caldav/.web/` e `/caldav/`). |
| **`nuvemcore-collabora-proof-key`** | `alpine/openssl:3.5.9` | *one-shot* | Gera na primeira subida a chave RSA 4096 bits do protocolo WOPI (`restart: "no"`). |

---

## Implantação Automatizada (IaC)

### Pré-requisitos
- **SO:** Ubuntu Server `22.04` ou `24.04 LTS` (64-bit) — servidor físico local, VM ou instância **AWS EC2**;
- **Disco:** Mínimo de **`20 GB` livres** (na AWS EC2, aumente o volume EBS padrão de `8 GB` para `20 GB gp3` para acomodar SO + `4 GB` de Swap + imagens Docker + dados);
- **Rede / Security Group:** Portas `22/TCP` (SSH), `80/TCP` (HTTP redirect / ACME HTTP-01) e `443/TCP` (HTTPS).

### Instalação em 1 Comando

```bash
git clone https://github.com/ArthurSVieira/LabRedes.git
cd LabRedes/iac
chmod +x setup-server.sh
sudo ./setup-server.sh
```

> O script detecta automaticamente se está em **AWS EC2** (modo público com Let's Encrypt) ou em **rede interna** (modo LAN com certificado X.509 local e SSH restrito no UFW). Também aceita `sudo ./setup-server.sh --public` ou `sudo ./setup-server.sh --lan`.

### Verificação e Acesso

```bash
# Confere os 5 containers permanentes ativos ("Up")
sudo docker ps

# Inspeciona logs do motor NuvemCore e do proxy Traefik
sudo docker logs --tail 25 nuvemcore-opencloud
sudo docker logs --tail 20 nuvemcore-traefik

# Valida resposta HTTPS local
curl -k -I https://localhost
```

- **Painel Web NuvemCore:** `https://nuvemcore.<IP-DO-SERVIDOR>.nip.io`
- **Agenda Web (Radicale):** `https://nuvemcore.<IP-DO-SERVIDOR>.nip.io/caldav/.web/` (e `/caldav/` para clientes CalDAV como Thunderbird)
- **Credenciais iniciais de teste:** usuário `admin` · senha `NuvemCore2026` *(em produção, sobrescreva `INITIAL_ADMIN_PASSWORD` antes da primeira subida ou altere no primeiro login)*

---

## Documentação Técnica e Artefatos

Todos os documentos foram construídos com base na metodologia *Top-Down Network Design* (Priscilla Oppenheimer) e nos princípios de segurança e gerência de redes (William Stallings):

| Documento / Artefato | Conteúdo Principal |
| :--- | :--- |
| **[Análise de Requisitos e Viabilidade](./docs/analise-requisitos.md)** | Escopo físico da Sala 201, encaminhamento embutido, solução das 50 conexões no switch 48p + PoE+, grupos RBAC e matriz de *Spaces*. |
| **[Projeto Lógico de Rede](./docs/projeto-logico.md)** | Topologia em 3 camadas, plano IPv4 (`/30` na borda + 3 `/24`), Firewall em linha, 7 ACLs, defesa em profundidade e fluxo dos containers. |
| **[Projeto Físico e Governança](./docs/projeto-fisico.md)** | Lançamento dos `689 m` Cat.6, elevação vertical do Rack `24U × 570 mm`, etiquetagem, metas de certificação TIA-568-C.2, inventário e plano de *Recovery* (`RTO < 30 min`). |
| **[Lista de Materiais e Orçamento (BOM)](./docs/bom-orcamento.md)** | Orçamento completo com IDs de Atas PNCP ([`BOM-orcamento.csv`](./BOM-orcamento.csv) e [planilha Omada `.xlsx`](./docs/CT12-%20Sala201%28GPEI%29.xlsx)). |
| **[Manual de Implantação IaC](./iac/README.md)** | Guia detalhado de provisionamento no Ubuntu Server e checklist completo para AWS EC2. |
| **[Portal de Documentação e Treinamento](./landing-page/index.html)** | Landing page interativa em HTML/CSS/JS com abas por perfil de uso e 4 screencasts tutoriais integrados (`video-*.mp4`). |

---

## Estrutura do Repositório

```text
.
├── README.md                          # Apresentação executiva e guia rápido do projeto
├── BOM-orcamento.csv                  # Orçamento consolidado em CSV com referências PNCP
├── docs/                              # Engenharia de rede (Top-Down) e diagramas
│   ├── analise-requisitos.md          # Requisitos, viabilidade física e governança RBAC/Spaces
│   ├── projeto-logico.md              # 3 camadas, endereçamento IP, VLANs, ACLs e microsserviços
│   ├── projeto-fisico.md              # Cabeamento Cat.6 embutido, Rack 24U, certificação e Recovery
│   ├── bom-orcamento.md               # Orçamento detalhado baseado em Atas PNCP
│   ├── CT12- Sala201(GPEI).xlsx       # Exportação do TP-Link Omada Design Hub com colunas PNCP
│   ├── topologia-cisco.pkt            # Simulação da rede no Cisco Packet Tracer
│   └── imagens/
│       ├── topologia-logica-cisco.png # Diagrama da topologia lógica em 3 camadas
│       └── topologia-fisica-omada.png # Planta física e mapa de calor Wi-Fi 5 GHz
├── iac/                               # Infraestrutura como Código (Ubuntu Server / AWS EC2)
│   ├── README.md                      # Manual completo de implantação e operação
│   ├── setup-server.sh                # Script idempotente (Swap, Docker, UFW, TLS, autodetecção)
│   ├── docker-compose.yml             # Orquestração dos 5 serviços + 1 init container WOPI
│   └── config/                        # Configurações montadas nos containers
│       ├── opencloud/                 # proxy.yaml, csp.yaml, apps.yaml, senhas banidas e tema
│       │   └── themes/nuvemcore/      # Tema White-Label (Claro/Escuro, logos, favicon, fundo SVG)
│       ├── radicale/                  # Configuração CalDAV/CardDAV (auth via X-Remote-User)
│       └── traefik/                   # Entrypoint dinâmico (Let's Encrypt vs. TLS local)
└── landing-page/                      # Portal estático de documentação e treinamento
    ├── index.html                     # Documentação interativa com abas por perfil e FAQ
    ├── logo.png / banner.png          # Identidade visual do NuvemCore
    ├── video-{demo,equipes,admin,convidados}.mp4
    ├── css/style.css                  # Layout responsivo em duas colunas
    └── js/script.js                   # Cópia de comandos, abas e reprodução exclusiva de vídeos
```

---

## Contexto e Autor

Projeto concebido e desenvolvido por **[Arthur Vieira](https://github.com/ArthurSVieira)** a partir da disciplina de **Laboratório de Redes de Computadores (DCOMP/UFS)**, adotando como estudo de caso real a planta e o Termo de Referência do Edital FEST nº 011/2025 (Laboratório GPEI — Sala 201, Prédio CT-12/UFES).
