# 🛡️ ShieldNote RPG Box — Mobile

Aplicação móvel desenvolvida para a disciplina de **Programação para Dispositivos Móveis** (Curso de Sistemas de Informação — IF Goiano, Campus Urutaí), atuando como interface cliente (*front-end*) do ecossistema **ShieldNote RPG Box** para gerenciamento de campanhas e sessões de RPG de mesa.

### 👥 Membros do Grupo
* **Vinícius**
* **Khauan**
* **João Victor**

---

## 🎯 Descrição do Problema

Durante partidas presenciais ou online de RPG de mesa (especialmente em sistemas detalhados como *Dungeons & Dragons 5ª Edição*), Mestres (*Game Masters*) e Jogadores frequentemente lidam com informações dispersas em fichas de papel, cadernos, planilhas e múltiplos aplicativos desconectados. Essa fragmentação gera gargalos recorrentes durante o jogo:

* **Desorganização de campanhas e sessões:** dificuldade para controlar o status de múltiplas mesas, a capacidade de jogadores e o registro de sessões ativas.
* **Perda de anotações importantes:** informações de *lore*, missões (*quests*), NPCs, combates e itens (*loot*) misturam-se com facilidade, sem separação clara de visibilidade entre Mestre e Jogadores.
* **Lentidão no balanceamento de combates:** calcular manualmente o XP ajustado de encontros e compará-lo aos limites de dificuldade do grupo interrompe o ritmo narrativo da partida.
* **Consulta fragmentada de personagens e magias:** necessidade de alternar entre livros físicos e PDFs para consultar fichas de jogadores, NPCs, monstros, grimórios de magias, conjurações e espaços de magia (*spell slots*).

O **ShieldNote RPG Box — Mobile** resolve esse problema centralizando a gestão da mesa em um aplicativo móvel integrado a uma API RESTful, reduzindo a burocracia manual e tornando a condução das partidas mais ágil.

### 🎲 Público-Alvo
* **Mestres de RPG (Game Masters):** usuários que precisam organizar múltiplas campanhas, controlar o estado da aventura, registrar notas privadas ou compartilhadas, gerenciar fichas de NPCs/monstros e balancear combates rapidamente.
* **Jogadores de RPG de Mesa:** usuários que acompanham campanhas ativas, consultam anotações liberadas pelo mestre, mantêm seus personagens e verificam detalhes técnicos de suas magias e espaços de conjuração pelo celular.

---

## 📋 Requisitos, Casos de Uso e Diagramas

### Requisitos Funcionais (RF)
* **RF01 — Gestão de Campanhas:** criar, listar, filtrar por título, editar, excluir e controlar o ciclo de vida das campanhas (`ATIVA`, `PAUSADA`, `FINALIZADA`), além de iniciar novas sessões com geração de identificador único (UUID).
* **RF02 — Gestão de Anotações (Post-its):** criar, listar, filtrar por título e categoria (`LORE`, `QUEST`, `NPC`, `COMBATE`, `LOOT`), editar, excluir, definir nível de visibilidade (`ADMIN`, `MESTRE`, `JOGADOR`) e fixar/desafixar notas em destaque.
* **RF03 — Calculadora de Encontros:** adicionar e remover dinamicamente níveis de jogadores e valores de XP de monstros, enviando os dados à API para cálculo de dificuldade final (`FACIL`, `MEDIO`, `DIFICIL`, `MORTAL`), XP ajustado e limites de XP do grupo.
* **RF04 — Gestão de Personagens:** listar personagens em formato resumido, visualizar detalhes completos e cadastrar/editar fichas especializadas para **Jogadores** (`Player`), **NPCs** e **Monstros** (`Monster`).
* **RF05 — Gestão de Usuários:** consultar e gerenciar os usuários cadastrados na plataforma integrados às campanhas e personagens.
* **RF06 — Sistema de Magia:** listar e gerenciar magias (`Spell`), registros de conjuração (`SpellCasting`) e espaços de magia (`SpellSlot`) em um módulo integrado.

### Requisitos Não Funcionais (RNF)
* **RNF01 — Arquitetura em Camadas:** seguir o padrão **MVVM** organizado em camadas desacopladas (`ui`, `domain` e `data`).
* **RNF02 — Consumo de API RESTful:** delegar persistência e regras de cálculo pesado à API *back-end* em Spring Boot via protocolo HTTP/JSON.
* **RNF03 — Multiplataforma e Responsividade:** interface construída em Flutter com Material Design 3, compatível com Android, Web (Chrome) e Desktop.
* **RNF04 — Validação de Entrada:** validar campos obrigatórios, formatos de UUID, limites de caracteres e consistência numérica nos formulários antes do envio à API.

### Principais Casos de Uso
| Caso de Uso | Ator Principal | Descrição Resumida |
| :--- | :--- | :--- |
| **Gerenciar Campanhas** | Mestre | Cadastra, edita, filtra, pausa, reativa, encerra ou remove campanhas e inicia sessões para geração do `sessionId`. |
| **Gerenciar Anotações** | Mestre / Jogador | Cria e organiza Post-its vinculados a uma campanha e sessão, filtrando por categoria e alternando fixação. |
| **Calcular Dificuldade de Encontro** | Mestre | Informa os níveis dos personagens e o XP base dos monstros para obter a classificação de dificuldade e limites do grupo. |
| **Gerenciar Personagens** | Mestre / Jogador | Lista, detalha e cadastra fichas específicas de Jogadores, NPCs e Monstros. |
| **Consultar Usuários e Magias** | Mestre / Jogador | Gerencia usuários e consulta magias, conjurações (*spell castings*) e espaços de magia (*spell slots*). |

### 📐 Diagrama de Classes da API
![Diagrama de Classes da API](Diagrama_De_Classes_API.png)

### 🗄️ Diagrama Entidade-Relacionamento (DER)
![Diagrama Entidade-Relacionamento](DER_API.png)

---

## 🏗️ Projeto e Arquitetura

O aplicativo foi projetado utilizando **Flutter** com a arquitetura **MVVM (Model-View-ViewModel)** estruturada em três camadas principais — **`ui`**, **`domain`** e **`data`**.

### Tecnologias Utilizadas
* **Framework:** Flutter (Dart / Material 3)
* **Gerenciamento de Estado e Injeção de Dependências:** `provider` (`ChangeNotifier`, `MultiProvider`, `Consumer`)
* **Comunicação HTTP:** `http` (consumo RESTful em JSON)
* **Back-end Integrado:** API RESTful em Java + Spring Boot com banco de dados relacional MySQL

### Estrutura de Pastas (`lib/`)
```text
lib/
├── data/                                    # Camada de Dados (acesso à API e serialização)
│   ├── dtos/                                # Objetos de Transferência de Dados (JSON <-> Entidade)
│   │   ├── campaign_dto.dart
│   │   ├── character_detail_dto.dart
│   │   ├── character_request_dto.dart
│   │   ├── character_summary_dto.dart
│   │   ├── encounter_dto.dart
│   │   ├── notes_dto.dart
│   │   ├── spell_casting_dto.dart
│   │   ├── spell_dto.dart
│   │   ├── spell_slot_dto.dart
│   │   └── user_dto.dart
│   ├── repositories/                        # Implementações concretas dos repositórios
│   │   ├── campaign_repository_impl.dart
│   │   ├── character_repository_impl.dart
│   │   ├── encounter_repository_impl.dart
│   │   ├── notes_repository_impl.dart
│   │   ├── spell_casting_repository_impl.dart
│   │   ├── spell_repository_impl.dart
│   │   ├── spell_slot_repository_impl.dart
│   │   └── user_repository_impl.dart
│   └── services/                            # Configuração da API e chamadas HTTP puras
│       ├── api_config.dart
│       ├── campaign_service.dart
│       ├── character_service.dart
│       ├── encounter_calculator_service.dart
│       ├── magic_http_service.dart
│       ├── notes_service.dart
│       ├── spell_casting_service.dart
│       ├── spell_service.dart
│       ├── spell_slot_service.dart
│       └── user_service.dart
├── domain/                                  # Camada de Domínio (núcleo independente de framework)
│   ├── entities/                            # Entidades puras e enums do negócio
│   │   ├── campaign.dart
│   │   ├── character.dart
│   │   ├── character_enums.dart
│   │   ├── encounter.dart
│   │   ├── enums.dart
│   │   ├── notes.dart
│   │   ├── spell.dart
│   │   ├── spell_casting.dart
│   │   ├── spell_slot.dart
│   │   └── user.dart
│   └── repositories/                        # Interfaces/contratos abstratos
│       ├── campaign_repository_interface.dart
│       ├── character_repository_interface.dart
│       ├── encounter_repository_interface.dart
│       ├── notes_repository_interface.dart
│       ├── spell_casting_repository_interface.dart
│       ├── spell_repository_interface.dart
│       ├── spell_slot_repository_interface.dart
│       └── user_repository_interface.dart
├── ui/                                      # Camada de Interface e Apresentação (MVVM)
│   ├── campaign_screen/                     # Listagem, formulário e ViewModel de Campanhas
│   │   ├── campaign_form_screen.dart
│   │   ├── campaign_list_screen.dart
│   │   └── campaign_view_model.dart
│   ├── character_screen/                    # Fichas (Player, NPC, Monster), detalhes, rotas e ViewModel
│   │   ├── character_detail_screen.dart
│   │   ├── character_form.dart
│   │   ├── character_list_screen.dart
│   │   ├── character_routes.dart
│   │   ├── character_view_model.dart
│   │   ├── monster_form_screen.dart
│   │   ├── npc_form_screen.dart
│   │   └── player_form_screen.dart
│   ├── encounter_screen/                    # Tela e ViewModel da Calculadora de Encontros
│   │   ├── encounter_calculator_screen.dart
│   │   └── encounter_view_model.dart
│   ├── home_screen/                         # Navegação principal do aplicativo
│   │   └── home_screen.dart
│   ├── magic_preview/                       # Preview e dados de demonstração do módulo de magias
│   │   ├── demo_api.dart
│   │   └── preview.dart
│   ├── magic_widgets/                       # Tela agregadora e ViewModel genérico de listas de magia
│   │   ├── magic_list_view_model.dart
│   │   └── magic_module_screen.dart
│   ├── notes_screen/                        # Listagem, formulário e ViewModel de Anotações
│   │   ├── notes_form_screen.dart
│   │   ├── notes_list_screen.dart
│   │   └── notes_view_model.dart
│   ├── spell_casting_screen/                # Listagem e ViewModel de Conjurações (SpellCasting)
│   │   ├── spell_casting_list_screen.dart
│   │   └── spell_casting_view_model.dart
│   ├── spell_screen/                        # Listagem e ViewModel de Magias (Spell)
│   │   ├── spell_list_screen.dart
│   │   └── spell_view_model.dart
│   ├── spell_slot_screen/                   # Listagem e ViewModel de Espaços de Magia (SpellSlot)
│   │   ├── spell_slot_list_screen.dart
│   │   └── spell_slot_view_model.dart
│   └── user_screen/                         # Listagem e ViewModel de Usuários (User)
│       ├── user_list_screen.dart
│       └── user_view_model.dart
└── main.dart                                # Ponto de entrada, MultiProvider e rotas
```

---

## ⚙️ Explicação da Implementação

O fluxo de dados percorre sempre o mesmo caminho unidirecional entre as camadas:

```text
Screen (View) ──► ViewModel (ChangeNotifier) ──► RepositoryInterface (Domain)
                                                         │
                                                         ▼
API Spring Boot ◄── Service + DTO (Data) ◄── RepositoryImpl (Data)
```

### 1. Camada de Domínio (`lib/domain/`)
* **Entidades (`entities/`):** classes Dart puras que representam o modelo do negócio — `Campaign`, `Notes`, `EncounterRequest`, `EncounterResponse`, `Character`, `User`, `Spell`, `SpellCasting`, `SpellSlot` e os arquivos de enumerações (`enums.dart` e `character_enums.dart`) — sem qualquer dependência de Flutter, HTTP ou JSON.
* **Contratos (`repositories/`):** interfaces abstratas (`*_repository_interface.dart`) que definem os contratos de acesso a dados de todos os 8 domínios da aplicação, permitindo que os ViewModels dependam de abstrações em vez de implementações concretas.

### 2. Camada de Dados (`lib/data/`)
* **DTOs (`dtos/`):** isolam os contratos JSON do *back-end* Spring Boot, realizando a tradução de respostas (`fromJson` → `toEntity`) e a montagem dos payloads de envio (`fromEntity` → `toRequestJson` / `toJson`), incluindo DTOs específicos de resumo, detalhe e requisição no módulo de personagens (`character_summary_dto.dart`, `character_detail_dto.dart` e `character_request_dto.dart`).
* **Serviços (`services/`):** encapsulam as chamadas REST (`GET`, `POST`, `PUT`, `PATCH` e `DELETE`) com base na URL centralizada em `api_config.dart`, incluindo o cliente `magic_http_service.dart` compartilhado pelos serviços de usuários e magias, sem armazenar estado em memória.
* **Repositórios (`repositories/`):** classes `*_repository_impl.dart` que implementam as interfaces do domínio, orquestram os serviços HTTP e convertem DTOs em entidades de domínio.

### 3. Camada de Interface (`lib/ui/`)
* **ViewModels (`*_view_model.dart`):** estendem `ChangeNotifier`, recebem as interfaces de repositório no construtor, controlam estados de carregamento (`isLoading`), mensagens de erro (`errorMessage`) e listas imutáveis (`List.unmodifiable`), notificando a interface via `notifyListeners()`.
* **Telas (`*_screen.dart`):** responsáveis exclusivamente pela renderização e captura de eventos do usuário, observando o estado com `Consumer` / `context.watch` e disparando ações via `context.read`:
  * **Navegação (`home_screen/`):** organiza o acesso aos módulos via `AppBar`, `Drawer`, `IndexedStack` e `BottomNavigationBar`, preservando o estado de cada aba.
  * **Campanhas e Anotações (`campaign_screen/` e `notes_screen/`):** listagens filtráveis, controle de ciclo de vida das campanhas, geração e cópia do `sessionId`, destaque visual de Post-its fixados e formulários com validação de UUIDs, limites de texto e autopreenchimento rápido.
  * **Calculadora de Encontros (`encounter_screen/`):** listas dinâmicas de jogadores e monstros com validação individual e exibição estilizada da dificuldade final, XP ajustado e limites do grupo.
  * **Personagens (`character_screen/`):** listagem, tela de detalhes (`character_detail_screen.dart`), gerenciamento de rotas dedicadas (`character_routes.dart`) e formulários especializados para **Jogadores** (`player_form_screen.dart`), **NPCs** (`npc_form_screen.dart`) e **Monstros** (`monster_form_screen.dart`).
  * **Usuários e Sistema de Magia (`user_screen/`, `spell_screen/`, `spell_casting_screen/`, `spell_slot_screen/`, `magic_widgets/` e `magic_preview/`):** telas de listagem e gerenciamento de usuários, grimório de magias, conjurações e espaços de magia unificadas pelo módulo `magic_module_screen.dart` e `magic_list_view_model.dart`, com ambiente auxiliar de pré-visualização em `magic_preview/`.

### 4. Composição e Rotas (`lib/main.dart`)
O arquivo `main.dart` atua como raiz de composição do aplicativo: instancia os serviços HTTP, injeta-os nas implementações de repositório, registra os `ViewModels` no topo da árvore de widgets via `MultiProvider` e configura o `MaterialApp` com tema Material 3 e as rotas nomeadas da aplicação.

---

## ✅ Conclusão

O desenvolvimento do **ShieldNote RPG Box — Mobile** permitiu aplicar na prática conceitos essenciais de desenvolvimento móvel moderno com Flutter, incluindo consumo de APIs RESTful, gerenciamento de estado reativo com `Provider`, validação de formulários, roteamento modular e separação de responsabilidades com **MVVM em camadas (`ui`, `domain` e `data`)**.

A arquitetura padronizada facilitou diretamente o trabalho colaborativo em equipe via Git/GitHub, permitindo que os módulos de **Campanhas**, **Anotações**, **Calculadora de Encontros**, **Personagens**, **Usuários** e **Sistema de Magia** fossem desenvolvidos em paralelo e integrados de forma consistente, deixando o aplicativo preparado para evoluções futuras como autenticação JWT, sincronização em tempo real via WebSockets e suporte offline com cache local.

---

## 📌 Demais Informações Importantes

### Pré-requisitos
* **Flutter SDK** instalado e configurado no PATH (`flutter doctor` sem pendências críticas).
* **API Back-end do ShieldNote RPG Box** (Spring Boot + MySQL) em execução na porta `8080`.
  * *Importante para execução no navegador (Chrome):* a API deve estar com a política de **CORS** habilitada (`CorsConfig.java`) para aceitar requisições da origem local do Flutter Web.

### Como Executar o Projeto Localmente

1. **Clone o repositório:**
   ```bash
   git clone [https://github.com/vinicius-br-1301/Projeto-da-Disciplina---Programacao-de-Dispositivos-Moveis.git](https://github.com/vinicius-br-1301/Projeto-da-Disciplina---Programacao-de-Dispositivos-Moveis.git)
   cd Projeto-da-Disciplina---Programacao-de-Dispositivos-Moveis
   ```

2. **Instale as dependências do Flutter:**
   ```bash
   flutter pub get
   ```

3. **Ajuste a URL da API conforme o ambiente de teste:**
   No arquivo `lib/data/services/api_config.dart`, verifique a constante `baseUrl`:
   * **Chrome (Web):** `http://localhost:8080`
   * **Emulador Android:** `http://10.0.2.2:8080`
   * **Dispositivo físico (mesma rede Wi-Fi):** `http://<SEU_IP_LOCAL>:8080`

4. **Verifique a integridade estática do código (opcional):**
   ```bash
   flutter analyze
   ```

5. **Execute a aplicação:**
   ```bash
   flutter run
   ```
