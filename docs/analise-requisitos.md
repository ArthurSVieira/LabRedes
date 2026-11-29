# Análise de Requisitos — Laboratório CT-12 (Sala 201) & Solução NuvemCore

> **Contexto Acadêmico:** Este projeto foi desenvolvido na disciplina de **Laboratório de Redes de Computadores (DCOMP/UFS)**, adotando como **estudo de caso real** a planta física e o Termo de Referência (Edital FEST nº 011/2025) da reforma do Laboratório de Informática da **Sala 201 do Prédio CT-12 (UFES)**, voltado ao Grupo de Pesquisa e Ensino de Engenharia Industrial (**GPEI**).

## 1. Definição Inicial do Escopo e Principais Objetivos

### 1.1 Escopo Físico e Público-Alvo
- **Estudo de Caso / Público-Alvo:** Grupo de Pesquisa e Ensino de Engenharia Industrial (**GPEI**) — atendendo professores, pesquisadores de iniciação científica/pós-graduação e alunos de graduação.
- **Prédios:** 1 prédio — **Prédio CT-12** (Centro Tecnológico da UFES, Campus Goiabeiras — estudo de caso do Edital FEST nº 011/2025).
- **Andares:** 1 andar — **2º pavimento**.
- **Salas:** 1 sala — **Sala 201** (Laboratório de Informática CT-12), com área total de **72,63 m²** (`7,26 m × 10,06 m`).
- **Capacidade da Sala:** **48 posições** no total, sendo **47 computadores para alunos** (divididos entre as bancadas laterais e a ilha central dupla) e **1 computador para a mesa do professor** (ponto `1202`), além de espaço reservado para acessibilidade (**PNE**).

### 1.2 Objetivos Principais
1. **Reforma da Infraestrutura de Rede (100% Cat.6 e Embutida):** Retirar toda a instalação antiga aparente e refazer o cabeamento estruturado em padrão **100% Cat.6** totalmente embutido (forro, paredes, piso e dentro das bancadas), garantindo **49 pontos de rede certificados** (48 nas mesas + 1 no teto para Wi-Fi).
2. **Implantação da Solução NuvemCore (Baseada em Software Livre OpenCloud 9):** Subir um servidor local no próprio rack do laboratório rodando o serviço **NuvemCore** (plataforma de nuvem privada construída sobre o motor open-source **OpenCloud 9** via Docker Compose), oferecendo armazenamento em nuvem privada, edição colaborativa de documentos em tempo real (`.xlsx`, `.docx`, `.pptx`) e calendário compartilhado para as equipes.

---

## 2. Estudo de Viabilidade

### 2.1 Viabilidade Física e de Cabeamento (Conforme o TR / Edital FEST nº 011/2025)
A instalação física é viável aproveitando a reforma civil prevista no Termo de Referência da Sala 201:
- **Remoção do existente (Item 2.2.2):** Todas as canaletas e cabos aparentes antigos serão demolidos/retirados.
- **Aproveitamento no forro:** Será mantida a eletrocalha perfurada `200×100 mm` que já existe acima do forro mineral para o caminho principal dos cabos.
- **Caminhamento 100% embutido:**
  - **No forro mineral:** Eletrodutos de PVC rígido (`3/4"`, `1"` e `1½"`) ligando o Rack e o Quadro Elétrico (`QD-B`) às descidas de parede, ao projetor e ao ponto do Access Point (`WF01`).
  - **Nas paredes (alvenaria):** Abertura e fechamento de **20,00 m de rasgos em alvenaria** (Item 2.9.1) para descer os cabos até as caixas `4×4"` a `30 cm` do piso.
  - **No piso:** Eletrodutos de PVC rígido de `1"` embutidos no piso de granilite para levar rede e energia até a **ilha central dupla** sem deixar fios expostos no chão.
  - **No mobiliário:** As bancadas já contam com calhas internas próprias para passar os cabos de rede e energia até as tomadas da mesa.
- **Quantitativo de pontos e cabos (Itens 2.17.18 e 2.17.19):**
  - **48 pontos RJ-45 Cat.6 nas bancadas** (`1201` a `1248`, sendo o `1202` do professor) + **96 tomadas elétricas** (2 por computador).
  - **1 ponto RJ-45 Cat.6 PoE+ no teto** (`WF01`) para o Access Point Wi-Fi 6.
  - **0 pontos de telefonia (Voz) ou câmeras (CFTV)**, pois não são exigidos no escopo da sala.
  - **Total:** **49 pontos certificados** (densidade de `0,67 ponto/m²`), usando `689,00 m` de cabo UTP Cat.6 CM, `2` Patch Panels de 24 portas Cat.6 e `97` Patch Cords Cat.6 de `2,50 m`.
  - **Link de entrada (Uplink):** Chegada em **Fibra Óptica** institucional da UFES direto no **DIO (`U24`)** do rack por um eletroduto de `1½"`, passando pelo **Roteador de Borda (`U22`)** e pelo **Firewall Físico (`U21`)** antes de chegar à camada de acesso.

> [!IMPORTANT]
> **Decisão de Engenharia: Como ligar 50 conexões (incluindo PoE+ para o AP) em um Switch de 48 portas?**
>
> Durante a análise do projeto executivo, notamos dois requisitos práticos simultâneos: a sala tem **48 pontos de bancada (`1201`–`1248`) + 1 ponto de Wi-Fi (`WF01` que exige energia PoE+) + 1 Servidor Físico NuvemCore** (total de **50 conexões**, fora o uplink do Firewall), enquanto o rack prevê **1 Switch Gerenciável de 48 portas RJ-45 PoE+ com 4 portas SFP+** e **2 Patch Panels de 24 portas (48 portas)**. Como **portas SFP/SFP+ não fornecem energia PoE**, resolvemos o balanceamento sem comprar um segundo switch nem injetor PoE extra:
> - **Portas 1 a 47 (RJ-45 Gigabit PoE+):** Atendem **47 pontos de bancada** (`1201` a `1247`, incluindo a mesa do professor `1202`), vindos do `PP-01` e das portas `01`–`23` do `PP-02`.
> - **Porta 48 (RJ-45 Gigabit PoE+):** Atende diretamente o **49º cabo da sala (Access Point Wi-Fi 6 `WF01`)**, garantindo alimentação **PoE+ nativa (IEEE 802.3at)** pelo cabo de rede.
> - **Porta Uplink `SFP 1`:** Recebe o enlace *Trunk 802.1Q* vindo do **Firewall Físico de Borda (`U21`)** (que, por sua vez, recebe o tráfego do Roteador `U22` conectado à fibra óptica do `DIO U24`).
> - **Porta Uplink `SFP 2` (Transceiver SFP+ Cobre RJ-45 `TL-SM5310-T`):** Liga diretamente o **Servidor Físico 1U NuvemCore** em alta velocidade (10 Gbps / 1 Gbps dedicado).
> - **Porta Uplink `SFP 3` (Transceiver SFP+ Cobre RJ-45 `TL-SM5310-T`):** Liga a porta `24` do `PP-02` para atender o **ponto de bancada `1248`** (estação de trabalho com tomada elétrica própria na mesa, que não depende de PoE).

### 2.2 Viabilidade do Servidor e de Custos (Software Livre)
- **Espaço e Suporte Estrutural no Rack:** Para acomodar com segurança o peso do **NoBreak Senoidal Online 3 kVA (2U)** somado ao servidor e aos ativos de rede, especificamos um **Rack de Piso Fechado padrão 19" de `24U × 570 mm` de profundidade**. Como a profundidade útil é de `570 mm`, escolhemos **1 Servidor Físico de Rack 1U *Short-Depth* (`≤ 430 mm`)**, que cabe com folga para circulação de ar e passagem de cabos traseiros.
- **Custo de Software Zero:** Toda a solução **NuvemCore** utiliza ferramentas open-source (Ubuntu Server LTS, Docker Compose, Traefik, OpenCloud 9, Radicale, Yjs e Collabora Online), eliminando gastos com licenças proprietárias.

---

## 3. Necessidades dos Usuários e da Organização

No dia a dia do laboratório de Engenharia Industrial, três grupos diferentes utilizam a rede. A solução **NuvemCore** (motor **OpenCloud 9**) organiza esses usuários através de controle de acesso por papéis (**RBAC**) no seu IDP embutido e pastas compartilhadas independentes (**Spaces**):

### 3.1 Grupos de Usuários no Sistema
| Grupo no NuvemCore | Quem faz parte | O que precisa fazer na rede e no sistema |
| :--- | :--- | :--- |
| **`professores`** | Docentes na mesa do professor (ponto `1202`, PC com Dual HDMI ligado ao monitor e ao projetor do teto) e via Wi-Fi | • Gerenciar as turmas e disciplinas.<br>• Publicar *datasets* industriais, modelos de simulação e materiais de aula.<br>• Receber e avaliar entregas dos alunos. |
| **`pesquisadores`** | Pesquisadores do GPEI (**Logística, Simulação e Manufatura** — Iniciação Científica, Mestrado/Doutorado) | • Ter *Spaces* isolados para cada área de pesquisa.<br>• Editar relatórios (`.docx`), planilhas (`.xlsx`) e apresentações (`.pptx`) ao mesmo tempo pelo navegador.<br>• Usar controle automático de versão e agenda compartilhada de reuniões. |
| **`alunos`** | Alunos de graduação nos **47 desktops compactos (SFF)** das bancadas (`1201` e `1203`–`1248`) e no Wi-Fi | • Baixar materiais de aula e *datasets*.<br>• Fazer trabalhos em grupo editando documentos juntos pelo navegador.<br>• Salvar arquivos na sua pasta individual (ou entregar via links protegidos/*File Drop*), **sem permissão de acesso** às áreas restritas de pesquisa ou dos professores. |

### 3.2 Divisão de *Spaces* (Pastas Compartilhadas) e Permissões
| Space no NuvemCore | `professores` | `pesquisadores` | `alunos` | Finalidade no Laboratório |
| :--- | :---: | :---: | :---: | :--- |
| **Coordenação / Docentes** | Gerente (Total) | ❌ Sem acesso | ❌ Sem acesso | Provas, gabaritos, pautas e administração das disciplinas. |
| **Spaces de Pesquisa:**<br>• *GPEI - Logística*<br>• *GPEI - Simulação*<br>• *GPEI - Manufatura* | Gerente (Total) | Editor (Leitura/Escrita + Collabora) | ❌ Sem acesso | Artigos, planilhas de dados (`.xlsx`), modelos de simulação e calendário da equipe no Radicale. |
| **Materiais de Aula** | Editor (Publica arquivos) | Leitor | Leitor (Apenas baixa/visualiza) | Apostilas, slides e *datasets* industriais para as aulas práticas (protegido contra exclusão acidental). |
| **Trabalhos e Entregas** | Gerente (Avalia) | — | Editor (Edição colaborativa / *File Drop*) | Espaço onde os grupos de alunos criam e editam juntos relatórios (`.docx`) e planilhas (`.xlsx`) via Collabora Online. |
| **Personal Space (Individual)** | Apenas o próprio usuário | Apenas o próprio usuário | Apenas o próprio usuário | Pasta privada de cada usuário logado para salvar seus rascunhos e arquivos pessoais. |

---

## 4. Requisitos de Aplicações e Tráfego (Metodologia Top-Down)

Para atender aos usuários sem lentidão, o servidor roda a pilha **NuvemCore** em **5 serviços permanentes + 1 container de inicialização (*one-shot*)** no **Docker Compose** (conectados na rede bridge interna `opencloud-net`):

1. **Traefik (`traefik:v3.7.16` — `nuvemcore-traefik`):** Proxy reverso de borda; único serviço com portas publicadas no host (`80/443`), responsável pela terminação TLS/HTTPS e roteamento interno.
2. **Motor OpenCloud 9 (`opencloudeu/opencloud-rolling:9.0.0` — `nuvemcore-opencloud`):** Núcleo em Go *database-less*. Cuida do login dos usuários (IDP embutido), divisão dos grupos, *Spaces* e executa o serviço **WOPI (`collaboration`) embutido** no próprio processo principal.
3. **Collabora Online (`collabora/code:26.04.5.2.1` — `nuvemcore-collabora`) + `nuvemcore-collabora-proof-key` (`alpine/openssl:3.5.9`, *one-shot*):** Permite abrir e editar planilhas, textos e apresentações direto no navegador de forma simultânea, autenticado com chave RSA gerada na inicialização.
4. **Yjs WebSocket (`opencloudeu/yjs:1.1.1` — `nuvemcore-yjs`):** Motor auxiliar CRDT via WebSockets (`/yjs`) para sincronização colaborativa em tempo real sem conflitos.
5. **Radicale (`opencloudeu/radicale:v3.9.2` — `nuvemcore-radicale`):** Servidor leve de calendário e contatos (CalDAV/CardDAV), integrado ao proxy do NuvemCore pela rota `/caldav/` (com cabeçalho `X-Remote-User`) e interface web em `/caldav/.web/`.

**Requisitos de Desempenho na Rede Local:**
- Cada um dos 48 computadores terá conexão de **1 Gbps** via cabo Cat.6.
- Como os **47 alunos podem abrir arquivos ou editar planilhas ao mesmo tempo** durante uma aula, o **Servidor Físico NuvemCore** fica conectado na **Porta `SFP 2` (10 Gbps SFP+ / 1 Gbps dedicado)** do switch, evitando gargalo na rede local e garantindo baixa latência na edição em tempo real.

---

## 5. Requisitos de Segurança e Gerência (Stallings)

Com base nos conceitos de segurança e governança de redes:
- **Acesso Seguro (HTTPS):** Todo o acesso ao NuvemCore, calendário e edição de documentos é criptografado via SSL/TLS pelo `nuvemcore-traefik` (portas `80/443`).
- **Divisão em 3 VLANs (IEEE 802.1Q):** O switch gerenciável e o **Firewall Físico de Borda** (gateway Inter-VLAN) separam o tráfego em **3 redes virtuais distintas**: **VLAN 10 (Gerência)**, **VLAN 20 (Servidor NuvemCore)** e **VLAN 30 (Usuários — 47 bancadas, Impressora e clientes Wi-Fi do AP `WF01`)**, impedindo que computadores de alunos ou dispositivos móveis acessem diretamente as interfaces de gerência dos ativos ou o SSH do servidor.
- **Isolamento de Containers e Firewall do Host:** Os serviços internos (`opencloud`, `radicale`, `collabora`, `yjs`) ficam isolados na rede `opencloud-net` **sem publicar portas no host** (`ports:` existe apenas no `nuvemcore-traefik`), enquanto o firewall local `UFW` protege o Ubuntu Server controlando SSH (`22/TCP`, restrito ao IP de administração TI na LAN) e tráfego web (`80/443`).
- **Disponibilidade Elétrica e de Dados:** O rack de piso conta com um **NoBreak Senoidal Online 3 kVA (2U)** para manter os ativos e o servidor ligados por até 30 minutos em caso de queda de energia, e o servidor possui 2 discos SSD NVMe de 2 TB em **RAID 1 (espelhamento)** para tolerância a falhas de disco.
