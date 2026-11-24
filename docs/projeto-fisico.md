# Projeto Físico — Laboratório CT-12 (Sala 201) & Solução NuvemCore

> **Contexto Acadêmico:** Projeto desenvolvido na disciplina de **Laboratório de Redes de Computadores (DCOMP/UFS)**, adotando como **estudo de caso real** a planta física e o Termo de Referência (Edital FEST nº 011/2025) da Sala 201 do Prédio CT-12 (UFES).

## 1. Planta Baixa de Infraestrutura e Lançamento de Cabos

A Sala 201 fica no **2º pavimento do CT-12** e possui área total de **72,63 m²** (`7,26 m × 10,06 m`), acomodando **48 posições nas bancadas** (47 computadores de alunos + 1 mesa do professor no ponto `1202`), espaço acessível para **PNE** e **1 Access Point Wi-Fi 6 no teto (`WF01`)**.

Abaixo está o diagrama físico montado no **Omada Design Hub**, mostrando o posicionamento do Rack no canto superior direito, o caminho das bandejas de cabos/eletrodutos até as três zonas de bancadas e a mancha de cobertura do sinal Wi-Fi 6 (`5 GHz`) cobrindo toda a sala:

![Planta Baixa e Cobertura Wi-Fi no TP-Link Omada](imagens/topologia-fisica-omada.png)

### 1.1 Infraestrutura de Encaminhamento (100% Embutida)
Conforme o Item 2.2.2 do Termo de Referência, todas as canaletas plásticas e instalações aparentes antigas serão demolidas/retiradas. O novo lançamento de cabos será **100% embutido**, dividido em quatro níveis:

1. **Acima do Forro Mineral (Caminhamento Principal):**
   - Aproveitamento da **eletrocalha metálica perfurada `200×100 mm`** existente acima do forro para a chegada principal dos cabos no Rack.
   - Distribuição por **eletrodutos de PVC rígido roscável anti-chama (`3/4"`, `1"` e `1½"`)** passando por cima do forro mineral, interligando o Rack e o Quadro Elétrico (`QD-B`) às descidas das paredes, ao ponto do **Access Point (`WF01`)** no centro do teto e ao **Projetor Multimídia** (Circuito `B13` + duto HDMI).
2. **Embutido nas Paredes (Alvenaria):**
   - Descidas pelas paredes laterais mediante abertura e fechamento de **20,00 m de rasgos em alvenaria** (Item 2.9.1) até caixas `4×4"` instaladas a `30 cm` do piso acabado, alimentando a **Bancada Esquerda** e a **Bancada Direita + Mesa do Professor**.
3. **Embutido no Piso (Granilite):**
   - Para atender a **Ilha Central Dupla** sem deixar fios aparentes no chão nem postes descendo do teto, os cabos passam por **eletrodutos de PVC rígido de `1"` embutidos diretamente no piso de granilite**.
4. **Embutido no Mobiliário (Bancadas):**
   - Todas as bancadas possuem eletrocalhas próprias internas na estrutura das mesas, levando os cabos de rede Cat.6 e de energia de forma oculta até as tomadas do tampo (**1 ponto RJ-45 + 2 tomadas elétricas por posto**, somando **96 tomadas elétricas** no laboratório).

---

## 2. Layout e Diagrama de Ocupação do Rack de Piso (24U)

Para acomodar com segurança estrutural o peso do **NoBreak Senoidal Online de 3 kVA (`2U`, ~25–35 kg)**, do servidor 1U e dos ativos de rede (que excederiam a carga recomendada de um rack suspenso de parede), especifica-se um **Rack de Piso Fechado padrão 19" de `24U × 570 mm` de profundidade** (com pés niveladores e rodízios traváveis), acompanhado dos seguintes acessórios passivos:
- **2 Patch Panels de 24 portas Cat.6** (totalizando 48 portas para as bancadas `1201` a `1248`)
- **8 Guias de Cabo Horizontais de 1U**
- **8 Placas Cegas de 1U** (para fechamento estético e direcionamento do fluxo de ar)
- **2 Bandejas Fixas de 1U** (capacidade `20 kg`)
- **1 Calha de 6 Tomadas de 20A (1U)**

Como o rack tem `570 mm` de profundidade, o **Servidor Físico da solução NuvemCore** escolhido é de chassi curto (**1U *Short-Depth* `≤ 430 mm`**), e o **NoBreak Senoidal Online (2U)** fica posicionado na base (`U01`–`U02`) por ser o equipamento mais pesado.

### 2.1 Elevação Vertical do Rack de Piso 19" (`24U × 570 mm`)

```text
  ======================================================================
                 SISTEMA DE EXAUSTÃO (TETO DO RACK 24U)
  ======================================================================
  [U24] [================ DIO / CHEGADA FIBRA ÓPTICA UFES ===============]
  [U23] [------------------ GUIA DE CABO HORIZONTAL 01 (1U) -------------]
  [U22] [=============== ROTEADOR DE BORDA ER7206 (WAN/NAT) =============]
  [U21] [============= FIREWALL FÍSICO DEDICADO DE BORDA (1U) ===========]
  [U20] [------------------ GUIA DE CABO HORIZONTAL 02 (1U) -------------]
  [U19] [=========== PATCH PANEL 01 - 24P CAT.6 (PONTOS 1201-1224) ======]
  [U18] [------------------ GUIA DE CABO HORIZONTAL 03 (1U) -------------]
  [U17] [===== SWITCH GERENCIÁVEL 48P PoE+ + 4 SFP+ (ACESSO) ============]
  [U16] [------------------ GUIA DE CABO HORIZONTAL 04 (1U) -------------]
  [U15] [=========== PATCH PANEL 02 - 24P CAT.6 (PONTOS 1225-1248) ======]
  [U14] [------------------ GUIA DE CABO HORIZONTAL 05 (1U) -------------]
  [U13] [------------------ GUIA DE CABO HORIZONTAL 06 (1U) -------------]
  [U12] [======== SERVIDOR FÍSICO 1U SHORT-DEPTH (NUVEMCORE) ============]
  [U11] [------------------ GUIA DE CABO HORIZONTAL 07 (1U) -------------]
  [U10] [====================== BANDEJA FIXA 01 (1U) ====================]
  [U09] [------------------ GUIA DE CABO HORIZONTAL 08 (1U) -------------]
  [U08] [====================== BANDEJA FIXA 02 (1U) ====================]
  [U07] [=================== PLACA CEGA DE FECHAMENTO 01 ================]
  [U06] [=================== PLACA CEGA DE FECHAMENTO 02 ================]
  [U05] [=================== PLACA CEGA DE FECHAMENTO 03 ================]
  [U04] [=================== PLACA CEGA DE FECHAMENTO 04 ================]
  [U03] [================= CALHA DE 6 TOMADAS 20A (PDU) =================]
  [U02] [     NO-BREAK (UPS) SENOIDAL ONLINE DUPLA CONVERSÃO 3KVA       ] (2U)
  [U01] [________________________________________________________________]
  ======================================================================
                  BASE DO RACK DE PISO (PÉS NIVELADORES)
  ======================================================================
                    ::: ORGANIZADORES LATERAIS :::
  (Passam verticalmente da base ao topo nas laterais esquerda e direita,
   acomodando também as 4 Placas Cegas 1U sobressalentes de reserva do kit)
```

### 2.2 Detalhe de Ligação no Switch (`U17`) e Topo do Rack
Para conectar todos os **49 pontos da sala** (garantindo **alimentação PoE+ real para o Access Point `WF01`**), o **Servidor NuvemCore** e a **Borda da UFES** usando apenas 1 Switch de 48 portas PoE+ com 4 portas SFP+:
- **Topo do Rack (Chegada Óptica e Segurança):** A fibra da UFES chega no **DIO (`U24`)**, entra na porta SFP WAN do **Roteador de Borda `ER7206` (`U22`)** via cordão óptico OM3/OM4 e transceiver de fibra multimodo **`TL-SM311LM`**, segue para o **Firewall Físico Dedicado (`U21`)** (gateway das VLANs 10, 20 e 30) e desce em *Trunk IEEE 802.1Q* para a porta **`SFP 1`** do Switch (`U17`).
- **Portas `1` a `24` (RJ-45 PoE+):** Ligadas ao **Patch Panel 01 (`U19`)** com patch cords Cat.6 (Pontos `1201` a `1224`, incluindo o PC do Professor no `1202`).
- **Portas `25` a `47` (RJ-45 PoE+):** Ligadas às portas `01` a `23` do **Patch Panel 02 (`U15`)** (Pontos `1225` a `1247`).
- **Porta `48` (RJ-45 PoE+):** Ligada diretamente ao **49º cabo Cat.6** que vai pelo forro até o **Access Point Wi-Fi 6 (`WF01`)** no centro do teto — fornecendo **PoE+ nativo (IEEE 802.3at)** pelo próprio cabo de rede (evitando o erro de conectar um AP PoE em porta SFP sem alimentação).
- **Porta Uplink `SFP 2` (Transceiver SFP+ Cobre RJ-45 `TL-SM5310-T`):** Ligada diretamente ao **Servidor Físico 1U NuvemCore (`U12`)** em alta velocidade.
- **Porta Uplink `SFP 3` (Transceiver SFP+ Cobre RJ-45 `TL-SM5310-T`):** Ligada à porta `24` do **Patch Panel 02 (`U15`)** para atender o **ponto de bancada `1248`** (desktop de aluno que possui tomada elétrica própria na bancada e não necessita de PoE).

---

## 3. Plano de Identificação e Certificação de Cabos

Todo o cabeamento horizontal utiliza **100% cabo UTP Cat.6 CM anti-chama** (total de **689,00 m** lançados na sala, equivalentes a 3 caixas de 305 m), **48 módulos RJ-45 fêmea (Keystone) Cat.6** nas tomadas das bancadas, **1 conector RJ-45 macho Cat.6** no teto para o ponto `WF01` e **97 Patch Cords Cat.6 flexíveis de 2,50 m** (48 no rack + 48 nas bancadas + 1 para o AP). Todas as terminações seguem o padrão **T568A** (ABNT NBR 14565) de ponta a ponta.

### 3.1 Padrão de Etiquetagem e Mapeamento dos 49 Pontos

Cada cabo recebe identificação visual nas duas pontas (no espelho da tomada da bancada e na porta correspondente do Patch Panel no Rack):

| Zona Física na Sala 201 (Omada) | Pontos de Rede | Patch Panel (Rack) | Portas do Switch | VLAN Alocada | Destino / Equipamento |
| :--- | :---: | :---: | :---: | :---: | :--- |
| **Mesa do Professor (Frente Direita)** | **`1202`** | `PP-01` (Porta `02`) | Porta `02` | `VLAN 10 (Gerência)*` | Desktop do Professor (Dual HDMI → Monitor + Projetor de Teto; SSH/SNMP bloqueados por ACL de host) |
| **Bancada Lateral Direita** | **`1201`** e **`1203` a `1214`** (13 pontos) | `PP-01` (Portas `01` e `03`–`14`) | Portas `01` e `03`–`14` | `VLAN 30 (Usuários)` | 13 Desktops Compactos (SFF) de Alunos |
| **Ilha Central Dupla (Lado Direito)** | **`1215` a `1224`** (10 pontos) | `PP-01` (Portas `15`–`24`) | Portas `15`–`24` | `VLAN 30 (Usuários)` | 10 Desktops Compactos (SFF) de Alunos |
| **Ilha Central Dupla (Lado Esquerdo)** | **`1225` a `1236`** (12 pontos) | `PP-02` (Portas `01`–`12`) | Portas `25`–`36` | `VLAN 30 (Usuários)` | 12 Desktops Compactos (SFF) de Alunos |
| **Bancada Lateral Esquerda (Parte 1)** | **`1237` a `1247`** (11 pontos) | `PP-02` (Portas `13`–`23`) | Portas `37`–`47` | `VLAN 30 (Usuários)` | 11 Desktops Compactos (SFF) de Alunos |
| **Bancada Lateral Esquerda (Ponto Final)** | **`1248`** (1 ponto) | `PP-02` (Porta `24`) | Porta **`SFP 3`** (`TL-SM5310-T`) | `VLAN 30 (Usuários)` | 1 Desktop Compacto (SFF) de Aluno (sem necessidade de PoE) |
| **Centro do Forro Mineral (Teto)** | **`WF01`** (49º ponto) | Direto (Conector RJ-45 Cat.6) | Porta **`48`** (PoE+ Nativo) | `VLAN 10` (Ger.) / `VLAN 30` (SSID) | Access Point Wi-Fi 6 Corporativo de Teto (`EAP620 HD` — PoE+ 802.3at) |
| **Interno ao Rack (`U12`)** | **`SRV-01`** | Ligação Direta no Rack | Porta **`SFP 2`** (`TL-SM5310-T`) | `VLAN 20 (Servidores)` | Servidor Físico 1U Short-Depth (**NuvemCore**) |

### 3.2 Plano de Certificação e Valores Esperados dos 49 Pontos Cat.6 (Item 2.17.18 do TR)

Conforme exigido no Item 2.17.18 do Termo de Referência, todos os **49 pontos de rede Cat.6** deverão passar por ensaio de certificação em campo com certificador homologado (ex.: Fluke Networks DSX) na etapa de entrega da obra, seguindo a norma **ANSI/TIA-568-C.2 / ISO/IEC 11801 (Categoria 6 / Classe E — *Permanent Link* @ `250 MHz`)**.

> **Nota Técnica:** Como este é um projeto executivo anterior à execução da obra civil, a tabela abaixo apresenta o **modelo de relatório de aceitação com os valores esperados** para os lances curtos da Sala 201 (comprimento médio de `~14,0 m` dentro dos `689,00 m` previstos), comparados aos **limites normativos exatos de *Permanent Link* (`90,0 m`) a `250 MHz` da TIA-568-C.2**.

| ID do Ponto | Etiqueta no Rack | Comprimento Previsto | Atenuação Esperada (IL @ 250 MHz) | NEXT Esperado (Pior Par @ 250 MHz) | ACR-F / ELFEXT Esperado (@ 250 MHz) | Mapa de Fios (T568A) | Critério de Aceitação |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| *Limite Norma Cat.6* | *TIA-568-C.2 (Perm. Link)* | *Máx. `90,0 m`* | *Máx. `31,1 dB`* | *Mín. `35,3 dB`* | *Mín. `16,2 dB`* | *Pinos 1–8 OK* | *Critério Obrigatório* |
| **`1201`** | `PP01-P01` | `11,5 m` | `≤ 6,5 dB` | `≥ 48,0 dB` | `≥ 32,0 dB` | `1-8 OK` | ✅ **PASS (Esperado)** |
| **`1202` (Prof)** | `PP01-P02` | `18,0 m` | `≤ 9,0 dB` | `≥ 46,0 dB` | `≥ 30,0 dB` | `1-8 OK` | ✅ **PASS (Esperado)** |
| **`1203` a `1214`** | `PP01-P03..P14` | `9,0 m – 17,5 m` | `≤ 8,8 dB` | `≥ 46,0 dB` | `≥ 30,0 dB` | `1-8 OK` | ✅ **PASS (12/12)** |
| **`1215` a `1224`** | `PP01-P15..P24` | `12,0 m – 19,5 m` | `≤ 9,5 dB` | `≥ 45,5 dB` | `≥ 29,5 dB` | `1-8 OK` | ✅ **PASS (10/10)** |
| **`1225` a `1236`** | `PP02-P01..P12` | `12,5 m – 20,0 m` | `≤ 9,8 dB` | `≥ 45,0 dB` | `≥ 29,0 dB` | `1-8 OK` | ✅ **PASS (12/12)** |
| **`1237` a `1247`** | `PP02-P13..P23` | `10,5 m – 21,0 m` | `≤ 10,2 dB` | `≥ 45,0 dB` | `≥ 28,5 dB` | `1-8 OK` | ✅ **PASS (11/11)** |
| **`1248`** | `PP02-P24 (SW-SFP3)` | `21,5 m` | `≤ 10,5 dB` | `≥ 45,0 dB` | `≥ 28,5 dB` | `1-8 OK` | ✅ **PASS (Esperado)** |
| **`WF01` (Teto)** | `SW-P48 (PoE+)` | `13,0 m` | `≤ 7,0 dB` | `≥ 47,5 dB` | `≥ 31,5 dB` | `1-8 OK (PoE+)` | ✅ **PASS (Esperado)** |
| **TOTAL** | **49 Pontos** | **689,00 m (Total)** | **Abaixo de 31,1 dB** | **Margem > 9 dB** | **Margem > 12 dB** | **100% T568A** | ✅ **49/49 META** |

---

## 4. Inventário de Ativos Críticos, Responsáveis e Plano de Recuperação (Recovery)

Seguindo as boas práticas de documentação operacional de infraestrutura de TI (rastreabilidade de ativos, responsáveis por escalação e recuperação de desastres), a tabela abaixo consolida os equipamentos críticos da Sala 201:

### 4.1 Inventário de Ativos Principais e Escalação
| Ativo / Equipamento | Posição Física / Local | IP de Gerência / Rede | VLAN | Responsável / Escalação |
| :--- | :---: | :---: | :---: | :--- |
| **Roteador de Borda (`ER7206`)** | Rack 24U — `U22` | `10.0.0.2` (WAN) / `172.16.0.1` (Trânsito) | `WAN` / `Trânsito` | STI (Nível 2) + Coordenação Lab GPEI |
| **Firewall Físico de Borda** | Rack 24U — `U21` | `172.16.0.2` / `192.168.{10,20,30}.1` | `Gateway VLANs 10, 20, 30` | Coordenação Lab GPEI / Administrador da Rede |
| **Switch 48p PoE+ + 4 SFP+** | Rack 24U — `U17` | `192.168.10.2` | `VLAN 10` | Coordenação Lab GPEI / Bolsistas de TI |
| **Access Point Wi-Fi 6 (`WF01`)** | Centro do Teto (Porta `48` PoE+) | `192.168.10.3` (Gerência) | `VLAN 10` (Ger.) / `VLAN 30` (SSID) | Bolsistas de TI do Lab GPEI |
| **Servidor Físico 1U NuvemCore** | Rack 24U — `U12` (Porta `SFP 2`) | `192.168.20.10` | `VLAN 20` | Coordenação Lab GPEI / Bolsistas de TI |
| **NoBreak Senoidal Online 3 kVA (2U)** | Rack 24U — `U01–U02` | Monitoramento USB/Serial no Servidor | — | Manutenção Predial CT-12 / Lab GPEI |
| **Desktop do Professor + Projetor** | Mesa `1202` + Teto (`B13`) | `192.168.10.10` *(ACLs sem SSH/SNMP)* | `VLAN 10` | Bolsistas de TI do Lab GPEI |
| **Impressora do Laboratório** | Bancada Apoio (Wi-Fi) | `192.168.30.10` *(IP fixo fora do DHCP)* | `VLAN 30` | Bolsistas de TI do Lab GPEI |

### 4.2 Procedimento de Backup, Manutenção e Recovery (Continuidade)
1. **Queda de Energia Elétrica:** O **NoBreak Senoidal Online de 3 kVA (`U01–U02`)** mantém o Roteador, o Firewall Físico, o Switch PoE+ (junto com o AP `WF01`) e o Servidor **NuvemCore** operando por até **30 minutos**, realizando o desligamento seguro (*graceful shutdown*) do Ubuntu Server caso a falta de energia se prolongue.
2. **Falha de Disco no Servidor:** Os dados dos *Spaces* do NuvemCore e calendários do Radicale ficam armazenados em **2 discos SSD NVMe de 2 TB em RAID 1 (espelhamento)**. Se um SSD apresentar defeito, o servidor continua funcionando normalmente pelo segundo disco sem perda de arquivos.
3. **Backup de Configurações e Infraestrutura como Código (IaC):**
   - Toda a configuração da pilha **NuvemCore** (`docker-compose.yml`, arquivos em `config/` e script `setup-server.sh`) fica versionada no repositório oficial do projeto no **GitHub** (pasta `/iac`), permitindo recriar o ambiente completo em poucos minutos (**RTO < 30 minutos**).
   - Os arquivos de configuração das VLANs e ACLs do Switch, Roteador e Firewall são exportados e salvos a cada alteração na pasta de gerência do laboratório.
