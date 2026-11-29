# Projeto Lógico — Laboratório CT-12 (Sala 201) & Solução NuvemCore

> **Contexto Acadêmico:** Projeto desenvolvido para a disciplina de **Laboratório de Redes de Computadores (DCOMP/UFS)**, aplicado ao **estudo de caso real** da Sala 201 do Prédio CT-12 (UFES — Edital FEST nº 011/2025).

## 1. Diagrama de Arquitetura de Rede em Três Camadas

A topologia abaixo foi montada no **Cisco Packet Tracer** para representar a separação entre o link que chega do núcleo institucional (UFES), a camada de distribuição com roteamento e firewall de borda do laboratório e a camada de acesso onde ficam os computadores, o Wi-Fi e o servidor local da solução **NuvemCore**:

![Topologia Lógica em 3 Camadas no Cisco Packet Tracer](imagens/topologia-logica-cisco.png)

### Funcionamento das 3 Camadas na Sala 201:
1. **Camada de Núcleo (Core Institucional — UFES):**
   - Representa o backbone central do prédio CT-12, que chega até o **DIO (`U24`)** no rack da Sala 201 por um **cabo de Fibra Óptica** através de um eletroduto de `1½"` (Item 2.17.19 do TR).
2. **Camada de Distribuição (Roteador de Borda + Firewall Físico Dedicado):**
   - **Roteador de Borda (`ER7206` — `U22`):** Recebe a fibra óptica do DIO via módulo SFP multimodo (`TL-SM311LM`), realiza a terminação do enlace WAN (`10.0.0.0/30`), NAT de saída para a internet e entrega o tráfego ao Firewall Físico através de um enlace ponto a ponto de trânsito (`172.16.0.0/30`).
   - **Firewall Físico Dedicado de Borda (`U21`):** Atua **em linha (*inline*) como Gateway Padrão (`.1`) de todas as VLANs internas (`VLAN 10`, `VLAN 20` e `VLAN 30`)**, além de operar os serviços de **DHCP** e **encaminhamento DNS** da sala. Dessa forma, **todo o tráfego Inter-VLAN e todo o tráfego de entrada/saída para a internet passam obrigatoriamente pela inspeção stateful e pelas ACLs do Firewall**.
3. **Camada de Acesso (Switch Gerenciável 48 Portas PoE+ + 4 SFP+ — `U17`):**
   - Instalado no Rack de Piso 24U da sala, conectado ao Firewall Físico por enlace *Trunk IEEE 802.1Q*:
     - **Portas `1` a `47` (RJ-45 Gigabit PoE+):** Ligadas ao `PP-01` (`1201`–`1224`, incluindo a mesa do professor no ponto `1202` com Dual HDMI para o Projetor) e às portas `01`–`23` do `PP-02` (`1225`–`1247`).
     - **Porta `48` (RJ-45 Gigabit PoE+):** Dedicada ao **49º ponto de rede (`WF01`)**, no centro do forro mineral, alimentando o **Access Point Wi-Fi 6 (`EAP620 HD`)** com **PoE+ nativo (IEEE 802.3at)** pelo cabo de rede (já que portas SFP não fornecem energia PoE).
     - **Porta `SFP 1`:** Enlace *Trunk 802.1Q* conectando o Switch ao **Firewall Físico de Borda (`U21`)**.
     - **Porta `SFP 2` (Transceiver SFP+ Cobre RJ-45 `TL-SM5310-T`):** Dedicada ao **Servidor Físico 1U da Solução NuvemCore (`U12`)**, evitando gargalo quando os 47 alunos acessam e editam arquivos simultaneamente.
     - **Porta `SFP 3` (Transceiver SFP+ Cobre RJ-45 `TL-SM5310-T`):** Conectada à porta `24` do `PP-02` para atender o **ponto de bancada `1248`** (estação de trabalho com tomada elétrica própria na mesa, dispensando PoE).

---

## 2. Plano de Endereçamento IP e Alocação de VLANs

Para evitar que o tráfego das bancadas dos alunos se misture com a gerência dos equipamentos ou com o acesso direto ao servidor, a rede local foi dividida em **3 VLANs (padrão IEEE 802.1Q)** terminadas no **Firewall Físico (`U21`)**, além dos enlaces ponto a ponto da borda:

| VLAN / Enlace | Nome da VLAN | Sub-rede IPv4 | Máscara | Gateway Padrão | Faixa de Uso e Equipamentos Alocados |
| :---: | :--- | :--- | :--- | :---: | :--- |
| **Enlace WAN** | `UPLINK_CORE` | `10.0.0.0/30` | `255.255.255.252` | `10.0.0.1` | Link óptico entre o Core institucional (`10.0.0.1`) e a interface WAN do Roteador `ER7206` (`10.0.0.2`). |
| **Trânsito Borda** | `TRANSITO_FW` | `172.16.0.0/30` | `255.255.255.252` | `172.16.0.1` | Enlace dedicado entre a LAN do Roteador (`172.16.0.1`) e a WAN do **Firewall Físico (`172.16.0.2`)**. |
| **VLAN 10** | `GERENCIA` | `192.168.10.0/24` | `255.255.255.0` | `192.168.10.1` *(Firewall)* | • **Firewall Físico (Gateway VLAN 10):** `192.168.10.1`<br>• **Switch 48p PoE+ (`U17`):** `192.168.10.2`<br>• **Gerência do AP Wi-Fi 6 (`WF01`):** `192.168.10.3`<br>• **Estação / Porta de Administração TI:** `192.168.10.5` *(única origem liberada para SSH/SNMP)*<br>• **Mesa do Professor (Ponto `1202` + Projetor via HDMI):** `192.168.10.10` *(mantida na VLAN 10 conforme o diagrama lógico, porém **bloqueada por ACL de host** contra SSH/SNMP administrativo)*. |
| **VLAN 20** | `SERVIDORES` | `192.168.20.0/24` | `255.255.255.0` | `192.168.20.1` *(Firewall)* | • **Servidor Físico 1U NuvemCore (Porta `SFP 2`):** `192.168.20.10` (IP estático).<br>• Rede isolada (DMZ interna) filtrada pelo Firewall Físico de Borda e pelo **Firewall Host (`UFW`)** no Ubuntu. |
| **VLAN 30** | `USUARIOS` | `192.168.30.0/24` | `255.255.255.0` | `192.168.30.1` *(Firewall)* | • **Impressora Laser Wi-Fi (`Brother`):** `192.168.30.10` *(IP fixo reservado **fora** da faixa DHCP)*.<br>• **47 PCs dos Alunos (`1201`, `1203`–`1248`):** `192.168.30.11` a `192.168.30.57` (via DHCP).<br>• **Clientes Móveis no Wi-Fi 6 (`WF01`):** `192.168.30.100` a `192.168.30.250` (via DHCP). |

---

## 3. Matriz de Fluxo de Tráfego e Regras de Firewall (ACLs)

Como o **Firewall Físico de Borda (`U21`)** é o gateway de todas as VLANs, ele aplica inspeção stateful em **todo tráfego Inter-VLAN e de saída**. Note também o controle granular na `VLAN 10` (Regras `03` e `04`), que restringe o SSH e o SNMP exclusivamente ao IP de manutenção de TI (`192.168.10.5`), protegendo os ativos mesmo em relação ao computador compartilhado da mesa do professor (`192.168.10.10`):

| Regra | Origem | Destino | Protocolo / Porta | Ação | Justificativa no Projeto |
| :---: | :--- | :--- | :---: | :---: | :--- |
| **01** | `VLAN 10 (Gerência)` e<br>`VLAN 30 (Usuários)` | `Servidor NuvemCore`<br>(`192.168.20.10`) | `TCP 80` (HTTP) e<br>`TCP 443` (HTTPS) | ✅ **PERMITIR** | Permite acesso web seguro ao NuvemCore, Collabora Online e agenda Radicale (`/caldav/`) via proxy Traefik. |
| **02** | `VLAN 10`, `VLAN 20` e<br>`VLAN 30` | `Gateway / Firewall` (`192.168.x.1`) e<br>`DNS Institucional / Externo` | `UDP/TCP 53` (DNS) | ✅ **PERMITIR** | Resolução de nomes (incluindo `nuvemcore.192.168.20.10.nip.io` ou zona interna no encaminhador DNS do Firewall). O servidor NuvemCore não executa servidor DNS próprio. |
| **03** | `Estação Admin TI`<br>(`192.168.10.5/32`) | `Servidor NuvemCore` (`192.168.20.10`) e<br>`Ativos` (`192.168.10.2–.3`) | `TCP 22` (SSH) e<br>`UDP 161` (SNMP) | ✅ **PERMITIR** | Libera administração remota via SSH no servidor Ubuntu e monitoramento SNMP do Switch/AP exclusivamente a partir do IP de manutenção de TI. |
| **04** | `PC do Professor`<br>(`192.168.10.10/32`) | `Servidor NuvemCore` (`192.168.20.10`) e<br>`Ativos` (`192.168.10.1–.3`) | `TCP 22` (SSH) e<br>`UDP 161` (SNMP) | ❌ **BLOQUEAR** | Hardening na VLAN 10: impede acesso administrativo aos ativos de rede ou ao SSH do servidor a partir da mesa docente de uso compartilhado. |
| **05** | `VLAN 30 (Usuários)` | `VLAN 10 (Gerência)` | `Qualquer (ALL)` | ❌ **BLOQUEAR** | Impede que computadores das bancadas de alunos ou celulares no Wi-Fi acessem os ativos de gerência ou o PC do professor. |
| **06** | `VLAN 30 (Usuários)` | `Servidor NuvemCore`<br>(`192.168.20.10`) | `TCP 22` (SSH) e portas internas (`9200`, `9980`, `5232`, `1234`) | ❌ **BLOQUEAR** | Garante que as bancadas acessem o servidor exclusivamente pelas portas web (`80/443`), bloqueando SSH ou sondagem a serviços internos. |
| **07** | `VLAN 10`, `VLAN 20` e `VLAN 30` | `Core / Internet` | `TCP 80, 443` / `UDP 123` (NTP) | ✅ **PERMITIR** | Acesso à internet acadêmica, atualizações de pacotes Linux/Docker e sincronização de relógio (NTP). |

### 3.1 Defesa em Profundidade: Firewall Físico + Isolamento Docker + Firewall Local (`UFW`)

Como a `VLAN 30` (Usuários) precisa alcançar a `VLAN 20` (Servidores) na porta `443`, apenas segmentar em Camada 2 não basta. O projeto aplica **Defesa em Profundidade (*Defense in Depth*)** em três barreiras complementares:
1. **Firewall Físico Dedicado em Linha (`U21`):** Atuando como gateway Inter-VLAN entre o Roteador de Borda e o Switch, filtra em hardware todo o tráfego externo e entre as VLANs `10`, `20` e `30`.
2. **Isolamento de Rede no Docker (`opencloud-net`):** Como o Docker insere suas próprias regras de encaminhamento diretamente no `iptables` do kernel Linux (contornando a chain `INPUT` do UFW para portas explicitamente publicadas), **nenhum serviço interno (`9200`, `9980`, `5232`, `1234`) tem a diretiva `ports:` publicada no host** no `docker-compose.yml` — apenas o `nuvemcore-traefik` publica `80/443`.
3. **Firewall Local do Host Ubuntu (`UFW`):** Protege o próprio sistema operacional do servidor (`192.168.20.10`), bloqueando conexões de entrada por padrão (`deny incoming`) e liberando no modo LAN o SSH (`22/TCP`) exclusivamente para a estação de administração TI (`192.168.10.5`), além das portas `80/443` do proxy reverso.

---

## 4. Arquitetura do Serviço de Software Livre (Solução NuvemCore)

Dentro do **Servidor Físico 1U Short-Depth (`192.168.20.10`)** instalado no Rack de Piso 24U da Sala 201, o sistema operacional base é o **Ubuntu Server LTS** rodando **Docker** e **Docker Compose**.

Os serviços rodam isolados dentro da rede virtual interna **`opencloud-net`**, composta por **5 containers permanentes + 1 container de inicialização (*one-shot*)**, exatamente conforme automatizado em [`iac/docker-compose.yml`](../iac/docker-compose.yml):

### 4.1 Containers da Pilha NuvemCore

| Container | Imagem Docker (Versão Fixada) | Porta Interna | Função na Solução NuvemCore |
| :--- | :--- | :---: | :--- |
| **`nuvemcore-traefik`** | `traefik:v3.7.16` | `80 / 443` *(Host)* | **Proxy Reverso e TLS:** Único serviço com portas expostas no host. Gerencia redirecionamento HTTPS, cabeçalhos HSTS e certificados TLS (Let's Encrypt em modo público ou certificado local em modo LAN). |
| **`nuvemcore-opencloud`** | `opencloudeu/opencloud-rolling:9.0.0` | `9200/tcp` | **Motor Principal em Go (*Database-less*):** Grava arquivos direto em RAID 1 (DecomposedFS), provê autenticação (IDP), RBAC, *Spaces* e executa o serviço **WOPI (`collaboration`) embutido** no próprio binário. |
| **`nuvemcore-collabora`** | `collabora/code:26.04.5.2.1` | `9980/tcp` | **Collabora Online:** Suíte LibreOffice na web integrada via protocolo WOPI para edição simultânea de planilhas (`.xlsx`), documentos (`.docx`) e apresentações (`.pptx`) no navegador. |
| **`nuvemcore-yjs`** | `opencloudeu/yjs:1.1.1` | `1234/tcp` | **Sincronização WebSocket (CRDT):** Servidor auxiliar de colaboração em tempo real acessado pelo proxy do NuvemCore na rota `/yjs`. |
| **`nuvemcore-radicale`** | `opencloudeu/radicale:v3.9.2` | `5232/tcp` | **Agenda e Contatos (CalDAV/CardDAV):** Integrado ao proxy do NuvemCore na rota `/caldav/` (via cabeçalho `X-Remote-User`) e interface web `/caldav/.web/`, mantendo calendários de reuniões e reservas do laboratório. |
| **`nuvemcore-collabora-proof-key`** | `alpine/openssl:3.5.9` *(one-shot)* | — | **Gerador de Chave WOPI:** Executa uma única vez na primeira subida para gerar a chave RSA 4096 bits compartilhada entre o OpenCloud e o Collabora e encerra (`restart: "no"`). |

### 4.2 Diagrama do Fluxo Interno no Servidor (`192.168.20.10`)

```mermaid
flowchart TD
    Clients["💻 47 PCs Alunos (VLAN 30) / PC Professor (VLAN 10) / Wi-Fi WF01"]
    FW["🧱 Firewall Físico em Linha (U21)<br/>Gateways .1 das VLANs 10, 20 e 30 + ACLs"]

    subgraph Host["🖥️ VLAN 20: Servidor Físico 1U Short-Depth — Solução NuvemCore (192.168.20.10 - SFP 2)"]
        UFW["🛡️ Firewall Host (UFW)<br/>Controla 80/443 e SSH restrito a 192.168.10.5"]
        
        subgraph Docker["🐳 Docker Compose (Rede bridge isolada: opencloud-net)"]
            Traefik["1. nuvemcore-traefik (v3.7.16)<br/>Único com portas 80/443 publicadas no host"]
            OpenCloud["2. nuvemcore-opencloud (v9.0.0 :9200)<br/>• Login / IDP + Spaces RBAC<br/>• Serviço WOPI (collaboration) embutido"]
            Collabora["3. nuvemcore-collabora (:9980)<br/>+ init nuvemcore-collabora-proof-key<br/>• Edição simultânea (.xlsx, .docx, .pptx)"]
            Yjs["4. nuvemcore-yjs (v1.1.1 :1234)<br/>• WebSocket CRDT (/yjs)"]
            Radicale["5. nuvemcore-radicale (v3.9.2 :5232)<br/>• Calendários e Contatos (CalDAV /caldav/)"]
        end
    end

    Clients -->|"Switch U17 → Trunk SFP 1"| FW
    FW -->|"ACLs OK → Switch SFP 2"| UFW
    UFW -->|"HTTPS (Porta 443)"| Traefik
    Traefik -->|"Tráfego Web / Arquivos"| OpenCloud
    Traefik -->|"Sessão WebSocket / Office"| Collabora
    OpenCloud <-->|"Protocolo WOPI"| Collabora
    OpenCloud -->|"Proxy interno /yjs"| Yjs
    OpenCloud -->|"Proxy interno /caldav/<br/>(Header X-Remote-User)"| Radicale
```
