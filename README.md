# Projeto de Infraestrutura de Rede e Solução NuvemCore — Laboratório CT-12, Sala 201

![Banner NuvemCore](./landing-page/banner.png)

## Descrição Executiva do Projeto

- **Responsável Técnico:** Arthur Vieira
- **Disciplina:** Laboratório de Redes de Computadores — DCOMP/UFS, Turma 01, 2026.2
- **Estudo de Caso de Implantação:** Reforma do Laboratório de Informática da Sala 201, 2º Pavimento do Prédio CT-12 da UFES, com base na planta física e no Termo de Referência do Edital FEST nº 011/2025, cobrindo `72,63 m²` (`7,26 m × 10,06 m`) para atendimento ao Grupo de Pesquisa e Ensino em Engenharia Industrial — GPEI.
- **Serviço Proposto:** **NuvemCore**, uma plataforma integrada de armazenamento em nuvem privada, edição colaborativa de documentos em tempo real e agenda compartilhada, construída sobre o motor open-source **OpenCloud 9**.

---

### Contexto e Problema de Negócio
O laboratório da Sala 201 enfrentava dois problemas principais que atrapalhavam as aulas práticas de graduação e os projetos de pesquisa em Logística, Simulação e Manufatura:

- **Rede Física Antiga e Aparente:** O cabeamento anterior passava por canaletas externas já desgastadas, sem certificação e sem pontos suficientes para atender com qualidade as **48 posições de trabalho** da sala — sendo 47 computadores para alunos nas bancadas laterais e na ilha central, mais 1 computador na mesa do professor ligado ao projetor — além da rede sem fio.
- **Falta de um Servidor Local para Arquivos e Colaboração:** Sem um sistema centralizado na rede do laboratório, alunos e pesquisadores precisavam usar pendrives, enviar arquivos por e-mail ou depender de contas pessoais gratuitas na internet. Isso causava perda de versões em planilhas e artigos, lentidão para baixar bases de dados grandes e perda de arquivos importantes quando algum bolsista formava e saía do laboratório. Ao mesmo tempo, pagar assinaturas mensais por usuário em serviços comerciais como Microsoft 365 ou Google Workspace ficaria caro demais para o orçamento do projeto.

Por isso, o projeto aproveita a reforma civil prevista no Termo de Referência da Sala 201 para refazer toda a rede de forma embutida em padrão **Cat.6 certificado** e instalar um servidor próprio rodando a solução **NuvemCore**, sem custo de licenças de software.

---

### Objetivos do Projeto
- **Estruturar e certificar a rede física e lógica da Sala 201:** Retirar a fiação aparente antiga e passar cabeamento estruturado **100% Cat.6 embutido** pelo forro, paredes, piso e bancadas, entregando **49 pontos de rede certificados**, sendo 48 tomadas RJ-45 nas mesas e 1 ponto PoE+ no teto para o Access Point Wi-Fi 6 `WF01`.
- **Organizar e proteger a rede em três camadas:** Separar a topologia lógica em Core, Distribuição e Acesso, dividindo o tráfego em três VLANs isoladas — **VLAN 10** para Gerência, **VLAN 20** para o Servidor e **VLAN 30** para os Computadores e Wi-Fi — com um **Firewall Físico de Borda atuando em linha como gateway das VLANs** e o firewall `UFW` protegendo o servidor Ubuntu.
- **Implantar o serviço NuvemCore com automação IaC:** Configurar um **Servidor Físico 1U Short-Depth** dentro do Rack de Piso de 24U da sala para rodar o **NuvemCore** em containers Docker, entregando pastas compartilhadas por equipe, edição simultânea de arquivos Office direto no navegador e agenda integrada.

---

### Escopo Resumido

| O que está incluso no escopo | O que não está incluso no escopo |
| :--- | :--- |
| • Retirada das canaletas e cabos aparentes antigos da Sala 201.<br>• Passagem embutida de `689,00 m` de cabo UTP Cat.6 CM e certificação de campo dos 49 pontos de rede.<br>• Montagem do Rack de Piso Fechado 19" de `24U × 570 mm` com DIO, Roteador de Borda, Firewall Físico 1U em linha, Switch Gerenciável de 48 Portas PoE+ com 4 portas SFP+, 2 Patch Panels de 24 portas, Servidor 1U Short-Depth em RAID 1 e NoBreak 3 kVA 2U.<br>• Instalação dos 48 computadores da sala, 1 Projetor Full HD de teto e 1 Impressora Laser Wi-Fi.<br>• Scripts de implantação automatizada e página de documentação e treinamento do **NuvemCore**. | • Reforma elétrica fora do Quadro `QD-B` do 2º pavimento ou cabeamento de outras salas do prédio CT-12.<br>• Pontos de telefonia fixa ou câmeras de CFTV, já que o Termo de Referência da sala não pede esses itens.<br>• Contratação de link externo de internet, pois o rack já recebe o link institucional em fibra óptica.<br>• Compra de licenças pagas de sistema operacional ou pacotes Office proprietários. |

---

### Solução Proposta

#### Resumo da Arquitetura e Funcionamento na Prática
A rede foi desenhada para que os 48 computadores das bancadas e os dispositivos conectados no Wi-Fi acessem o servidor interno e a internet com estabilidade, energia PoE+ real no teto e filtragem efetiva entre VLANs:

- **Topologia Física e Aproveitamento das Portas SFP+ no Rack:** A fibra óptica externa chega no **DIO**, entra no **Roteador de Borda** com módulo SFP de fibra multimodo `TL-SM311LM`, passa pelo **Firewall Físico** — que atua em linha como gateway de todas as VLANs — e desce em *Trunk 802.1Q* para a porta **`SFP 1`** do Switch principal. Nas portas RJ-45 do Switch, as portas `1` a `47` atendem 47 pontos de bancada e a **porta `48` PoE+ alimenta diretamente o Access Point Wi-Fi 6 `WF01` no teto**, já que portas SFP não fornecem PoE. As portas `SFP 2` e `SFP 3`, equipadas com transceivers SFP+ cobre RJ-45 `TL-SM5310-T`, conectam o **Servidor 1U do NuvemCore** em alta velocidade e o ponto de bancada `1248`, que possui tomada elétrica própria na mesa.
- **Uso Diário do NuvemCore:** De qualquer computador da sala, o usuário abre o navegador e acessa o painel web do **NuvemCore**. Lá ele encontra sua pasta individual e os espaços compartilhados da sua equipe, podendo criar e editar planilhas `.xlsx`, documentos `.docx` e apresentações `.pptx` ao mesmo tempo com outros colegas direto na aba do navegador, além de consultar o calendário de reservas e reuniões do laboratório. Todos os dados ficam salvos localmente em dois SSDs NVMe espelhados em RAID 1.

#### Benefícios Diretos
- **Segurança:** Todo tráfego entre VLANs passa pelo Firewall Físico de Borda com ACLs granulares, os containers internos ficam isolados na rede `opencloud-net` sem publicar portas no host, o Ubuntu roda `UFW` com acesso HTTPS gerenciado pelo Traefik, e os arquivos ficam protegidos em RAID 1 com NoBreak Senoidal 3 kVA.
- **Velocidade:** Como o servidor fica conectado direto no switch da sala via porta `SFP 2`, o envio e download de arquivos grandes entre as bancadas e o NuvemCore acontece na velocidade da rede local Gigabit/SFP+, sem depender da velocidade da internet externa.
- **Escalabilidade e Organização:** O núcleo em Go do OpenCloud trabalha direto no sistema de arquivos sem precisar de banco de dados relacional pesado, consumindo pouca memória RAM. Além disso, as pastas de projetos pertencem à equipe e não a uma conta individual, evitando perda de material quando alunos se formam.
- **Facilidade de Gerenciamento:** Toda a instalação do servidor foi automatizada no script `setup-server.sh`, que detecta automaticamente ambiente AWS EC2 ou LAN interna, configura o Ubuntu, o firewall e os **5 containers permanentes mais 1 container de inicialização** com um único comando e custo zero de licenciamento.

---

## Documentação de Engenharia e Diagramas em `/docs`

Os documentos detalhados do projeto foram elaborados seguindo a metodologia *Top-Down Network Design* de Priscilla Oppenheimer e os princípios de segurança e gerência de William Stallings, disponíveis na pasta [`/docs`](./docs):

### Documentos e Planilhas
- **[Análise de Requisitos e Estudo de Viabilidade — `docs/analise-requisitos.md`](./docs/analise-requisitos.md):** Levantamento das necessidades da Sala 201, viabilidade física do cabeamento embutido, distribuição das 50 conexões no switch de 48 portas PoE+ e SFP+, e organização dos grupos e permissões no sistema.
- **[Projeto Lógico de Rede — `docs/projeto-logico.md`](./docs/projeto-logico.md):** Topologia em três camadas, plano de endereçamento IP sem conflitos, Firewall Físico como gateway Inter-VLAN, matriz de ACLs com hardening da VLAN 10 e detalhamento completo dos containers do **NuvemCore**.
  - **Arquivo de Simulação do Cisco Packet Tracer:** [`docs/topologia-cisco.pkt`](./docs/topologia-cisco.pkt)
- **[Projeto Físico e Governança — `docs/projeto-fisico.md`](./docs/projeto-fisico.md):** Planta baixa de lançamento dos `689,00 m` de cabo Cat.6, mapa de cobertura Wi-Fi 5GHz, diagrama vertical de ocupação do Rack de Piso de 24U, plano de identificação e critérios esperados de certificação TIA-568-C.2 dos 49 pontos e inventário de ativos críticos.
- **[Lista de Materiais e Orçamento — `docs/bom-orcamento.md`](./docs/bom-orcamento.md):** Orçamento completo baseado em Atas de Registro de Preços vigentes no PNCP, somando `R$ 48.100,00` para a parte de rede, rack de piso e servidor 1U, e `R$ 271.850,00` no projeto completo com os 48 computadores, projetor e impressora.
  - **Planilha Exportada do TP-Link Omada com Atas PNCP:** [`docs/CT12- Sala201(GPEI).xlsx`](./docs/CT12-%20Sala201%28GPEI%29.xlsx)
  - **Planilha Resumo em CSV:** [`BOM-orcamento.csv`](./BOM-orcamento.csv)

---

### Diagramas Lógico e Físico em `/docs/imagens`

| Diagrama do Projeto Lógico — Cisco Packet Tracer | Planta Física e Cobertura Wi-Fi 5GHz — TP-Link Omada |
| :---: | :---: |
| ![Topologia Lógica Cisco](./docs/imagens/topologia-logica-cisco.png)<br>[Abrir imagem `topologia-logica-cisco.png`](./docs/imagens/topologia-logica-cisco.png) | ![Topologia Física Omada](./docs/imagens/topologia-fisica-omada.png)<br>[Abrir imagem `topologia-fisica-omada.png`](./docs/imagens/topologia-fisica-omada.png) |

---

## Como Implantar e Testar o Software em `/iac`

A pasta [`/iac`](./iac) guarda os arquivos de automação para subir o **NuvemCore** em qualquer servidor **Ubuntu Server 22.04 ou 24.04 LTS**, tanto em máquina física na rede local quanto em uma instância **AWS EC2** para os testes da turma.

- **Manual Completo de Implantação no Ubuntu e AWS EC2:** [`iac/README.md`](./iac/README.md)
- **Portal de Documentação e Treinamento da Solução:** [`landing-page/index.html`](./landing-page/index.html)

### Requisitos Mínimos para Teste
- **Sistema Operacional:** Ubuntu Server 22.04 ou 24.04 LTS;
- **Armazenamento em Disco:** Mínimo de **`20 GB` livres** — ao criar a instância na AWS EC2, aumente o volume EBS padrão de `8 GB` para `20 GB gp3`, que continua dentro do limite gratuito da AWS;
- **Portas Liberadas no Firewall e Security Group:** `22/TCP` para SSH, `80/TCP` para HTTP e validação do Let's Encrypt, e `443/TCP` para HTTPS.

### Comandos de Instalação
No terminal do servidor Ubuntu, execute:

```bash
git clone https://github.com/DCOMP-UFS/lab-redes-turma1-2026-2-repo-ArthurSVieira.git
cd lab-redes-turma1-2026-2-repo-ArthurSVieira/iac
chmod +x setup-server.sh
sudo ./setup-server.sh
```

O script detecta automaticamente se está em uma instância AWS EC2 ou em um servidor Ubuntu em rede local, podendo também ser forçado com `--public` ou `--lan`.

### Comandos Básicos para Testar o Funcionamento
Ao terminar a instalação, aguarde cerca de 15 segundos para o Traefik emitir o certificado HTTPS e rode os comandos abaixo para verificar se os containers subiram corretamente:

```bash
# Verifica se os 5 containers permanentes do NuvemCore estão ativos com status "Up"
sudo docker ps

# Mostra as últimas linhas de log do motor principal e do proxy reverso
sudo docker logs --tail 25 nuvemcore-opencloud
sudo docker logs --tail 20 nuvemcore-traefik

# Testa a resposta HTTPS local do servidor
curl -k -I https://localhost
```

### Acesso pelo Navegador Web
Abra no navegador o endereço mostrado no final da execução do script:
- **Painel Principal NuvemCore:** `https://nuvemcore.<IP-DO-SERVIDOR>.nip.io`
- **Agenda Compartilhada (Radicale Web / CalDAV):** `https://nuvemcore.<IP-DO-SERVIDOR>.nip.io/caldav/.web/` (interface web) e `/caldav/` (clientes CalDAV como Thunderbird)
- **Usuário Administrador:** `admin`
- **Senha Inicial de Teste:** `NuvemCore2026` — em ambiente de produção, altere esta credencial logo após o primeiro login.

---

## Organização das Pastas do Repositório

```text
.
├── README.md                          # Apresentação executiva do projeto e guia rápido de testes
├── BOM-orcamento.csv                  # Lista de materiais e orçamento em CSV com referências PNCP
├── docs/                              # Documentação técnica do projeto de rede
│   ├── analise-requisitos.md          # Análise de Requisitos e Estudo de Viabilidade
│   ├── projeto-logico.md              # Projeto Lógico, VLANs, Firewall e Arquitetura de Serviços
│   ├── projeto-fisico.md              # Projeto Físico, Planta Cat.6, Rack de Piso 24U e Certificação
│   ├── bom-orcamento.md               # Orçamento detalhado baseado em Atas de Compra Vigentes
│   ├── CT12- Sala201(GPEI).xlsx       # Planilha original do TP-Link Omada com colunas PNCP
│   ├── topologia-cisco.pkt            # Simulação da rede no Cisco Packet Tracer
│   └── imagens/
│       ├── topologia-logica-cisco.png # Diagrama da topologia lógica em 3 camadas
│       └── topologia-fisica-omada.png # Planta baixa física e mapa de calor Wi-Fi 5GHz
├── iac/                               # Automação de Infraestrutura como Código do NuvemCore
│   ├── README.md                      # Manual passo a passo de implantação para Ubuntu e AWS EC2
│   ├── setup-server.sh                # Script que configura Swap, Docker, UFW, TLS e sobe a pilha
│   ├── docker-compose.yml             # Definição dos 5 serviços permanentes + 1 init container do NuvemCore
│   └── config/                        # Arquivos de configuração do proxy, CSP, Radicale e Traefik
└── landing-page/                      # Página de treinamento e apresentação da solução NuvemCore
    ├── index.html                     # Página principal com abas por perfil de uso e vídeos integrados
    ├── logo.png                       # Logo do NuvemCore
    ├── banner.png                     # Banner de capa do NuvemCore
    ├── video-demo.mp4                 # Vídeo demonstrativo de implantação (AWS EC2 / IaC / Login)
    ├── video-equipes.mp4              # Tutorial: Spaces, Collabora Online, Versões e Agenda Radicale
    ├── video-admin.mp4                # Tutorial: Painel Admin, Usuários, Grupos, Cotas e Permissões
    ├── video-convidados.mp4           # Tutorial: Links Públicos protegidos por senha e Secret File Drop
    ├── css/
    │   └── style.css                  # Folha de estilos em layout de duas colunas
    └── js/
        └── script.js                  # Troca de abas, cópia de comandos e reprodução exclusiva dos vídeos
```
