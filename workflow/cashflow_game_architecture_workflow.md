# 🏦 IIC Cashflow Game 2025 (Project Alpha) — End-to-End System Workflow & Technical Architecture Document

> **Platform**: IIC Cashflow Game 2025 (Digital Financial Literacy & Economic Board Game)  
> **Target Framework**: Flutter Web (CanvasKit / WebGL Engine) & Cross-Platform Client  
> **Source Repository**: [`alpha`](file:///D:/PROJECT_S/alpha/alpha)  
> **Live Web Application**: [http://localhost:8080](http://localhost:8080)  
> **Document Purpose**: Production-grade architectural specification and operational workflow covering the **Frontend UI/UX Tier**, the **Backend & Game Engine Services Tier**, and the **Database & State Persistence Tier**.

---

## 📑 Table of Contents

1. [High-Level Multi-Tier System Architecture](#1-high-level-multi-tier-system-architecture)
2. [Frontend Tier Architecture (Flutter Web UI/UX)](#2-frontend-tier-architecture-flutter-web-uiux)
   - [2.1 UI Component Tree & Design System](#21-ui-component-tree--design-system)
   - [2.2 Screen Matrix & Screen Navigation Map](#22-screen-matrix--screen-navigation-map)
   - [2.3 State Management & Reactive Binding](#23-state-management--reactive-binding)
   - [2.4 Web Rendering & CanvasKit Pipeline](#24-web-rendering--canvaskit-pipeline)
3. [Backend & Core Engine Services Tier](#3-backend--core-engine-services-tier)
   - [3.1 Service Locator & Singleton Manager Architecture](#31-service-locator--singleton-manager-architecture)
   - [3.2 14 Core Domain Engine Managers](#32-14-core-domain-engine-managers)
   - [3.3 Mathematical & Quantitative Simulation Engines](#33-mathematical--quantitative-simulation-engines)
   - [3.4 Decoupled Production RESTful & WebSocket API Blueprint](#34-decoupled-production-restful--websocket-api-blueprint)
4. [Database & Data Persistence Tier](#4-database--data-persistence-tier)
   - [4.1 In-Engine State Schema & Relational Models](#41-in-engine-state-schema--relational-models)
   - [4.2 Entity-Relationship (ER) Diagram](#42-entity-relationship-er-diagram)
   - [4.3 Comprehensive Data Dictionary](#43-comprehensive-data-dictionary)
   - [4.4 Storage Engines & Persistence Strategy](#44-storage-engines--persistence-strategy)
5. [End-to-End Operational Workflows](#5-end-to-end-operational-workflows)
   - [5.1 Game Initialization & Player Creation Workflow](#51-game-initialization--player-creation-workflow)
   - [5.2 Round & Turn Execution Lifecycle](#52-round--turn-execution-lifecycle)
   - [5.3 Stock Market & Economic Cycle Simulation Workflow](#53-stock-market--economic-cycle-simulation-workflow)
   - [5.4 Salary, CPF Contribution & Budget Allocation Flow](#54-salary-cpf-contribution--budget-allocation-flow)
   - [5.5 Asset Acquisition, Financing & Loan Underwriting Flow](#55-asset-acquisition-financing--loan-underwriting-flow)
   - [5.6 End-Game Scoring & Victory Determination Flow](#56-end-game-scoring--victory-determination-flow)
6. [Security, UNESCO Social Service Scaling & Production Modernization Roadmap](#6-security-unesco-social-service-scaling--production-modernization-roadmap)

---

## 1. High-Level Multi-Tier System Architecture

The **IIC Cashflow Game 2025** is architected as an event-driven, service-oriented financial board game simulation. The application operates with a clean separation of concerns across presentation, domain logic, and state management.

```mermaid
flowchart TB
    subgraph ClientTier["1. Frontend Tier (Flutter Web Single Page Application - Port 8080)"]
        UI_Tree["UI Component Hierarchy<br/>(AlphaScaffold, CustomCards, Modals)"]
        Screens["Screen Navigation Layer<br/>(19 Dedicated Screen Controllers)"]
        StateRx["Reactive Presentation Layer<br/>(Provider, ChangeNotifier, AnimatedValue)"]
        CanvasKit["Web Rendering Engine<br/>(CanvasKit / WebGL / Skia, CSS, Assets)"]
    end

    subgraph ServiceTier["2. Backend & Core Engine Services Tier (In-Memory Engine & API Gateway)"]
        Locator["Service Locator Gateway<br/>(GetIt Singleton Registry)"]
        
        subgraph MasterController["Core Orchestration"]
            GameMgr["GameManager<br/>(Turn Loop, Rounds, Scoring Formula)"]
            BoardMgr["BoardManager<br/>(Board Tiles, Spatial Positioning)"]
        end

        subgraph FinancialEngines["Financial Simulation Services"]
            MarketMgr["FinancialMarketManager<br/>(GBM Stock Simulator, Drift & Volatility)"]
            EconomyMgr["EconomyManager<br/>(4-Phase Macro Cycles & Compounding Inflation)"]
            AccountsMgr["AccountsManager<br/>(Savings, CPF, Investment Accounts)"]
            BudgetMgr["BudgetManager<br/>(5-Bucket Income Allocation)"]
            LoanMgr["LoanManager<br/>(Mortgage, Car Loans, Debt Amortization)"]
        end

        subgraph CareerAssets["Career, Enterprise & Asset Services"]
            CareerMgr["CareerManager<br/>(8 Industry Tracks, Skill Requirements, Promotions)"]
            BusinessMgr["BusinessManager<br/>(5 Sectors, Monopoly/Oligopoly Competition, R&D)"]
            RealEstateMgr["RealEstateManager<br/>(Property Appreciation & Rental Yield)"]
            CarMgr["CarManager<br/>(Vehicle Purchase & Depreciation)"]
            EducationMgr["EducationManager<br/>(Higher Education & Skill Growth)"]
        end

        subgraph PersonalEthics["Life & Ethics Engines"]
            StatsMgr["StatsManager<br/>(Happiness Index & ESG Score Tracking)"]
            PersonalLifeMgr["PersonalLifeManager<br/>(Life Stages: Single to Family)"]
            WorldEventMgr["WorldEventManager<br/>(Macro Shocks & Financial Literacy Quizzes)"]
            OpportunityMgr["OpportunityManager<br/>(Venture & Real Estate Deals)"]
        end
    end

    subgraph PersistenceTier["3. Database & Data Persistence Tier"]
        subgraph LocalState["Client-Side Session State"]
            MemState[("In-Memory Relational State<br/>(Active Session Collections)")]
            WebCache[("Browser Cache & IndexedDB<br/>(Offline Cache, Game Sessions)")]
        end
        subgraph ServerTarget["Enterprise Backend Persistence (Target Architecture)"]
            AuthDB[("User Auth & Profile Store<br/>(PostgreSQL / MongoDB)")]
            GameDB[("Game Sessions & Turn Ledger")]
            AnalyticsDB[("ESG & Financial Literacy Analytics")]
        end
    end

    UI_Tree --> StateRx
    Screens --> UI_Tree
    StateRx --> CanvasKit
    Screens -->|Calls Action| Locator
    Locator --> GameMgr
    GameMgr --> FinancialEngines
    GameMgr --> CareerAssets
    GameMgr --> PersonalEthics
    GameMgr --> BoardMgr

    FinancialEngines <--> MemState
    CareerAssets <--> MemState
    PersonalEthics <--> MemState
    MemState -.->|Local Sync| WebCache
    MemState -.->|REST / WebSocket Sync| ServerTarget
```

---

## 2. Frontend Tier Architecture (Flutter Web UI/UX)

The frontend tier is developed with **Flutter Web**, delivering an interactive 60fps responsive board game interface rendered through CanvasKit/WebGL.

### 2.1 UI Component Tree & Design System

The visual design system implements custom typography, brand palette, and reusable atomic widgets:

* **Entry Point**: [`lib/main.dart`](file:///D:/PROJECT_S/alpha/alpha/lib/main.dart) initializes logging, registers [`GameManager`](file:///D:/PROJECT_S/alpha/alpha/lib/logic/game_logic.dart) via `GetIt.instance.registerSingleton`, and mounts `MyApp`.
* **Design Token System**: Defined in [`lib/styles.dart`](file:///D:/PROJECT_S/alpha/alpha/lib/styles.dart):
  * **Typography**: Custom fonts configured in [`pubspec.yaml`](file:///D:/PROJECT_S/alpha/alpha/pubspec.yaml):
    * `MazzardH` (Primary game typography, Medium, Bold, ExtraBold)
    * `LexendMega` (Display headlines, Black, ExtraBold)
    * `PublicSans` (Tabular and financial numbers, Black)
  * **Color Palette**:
    * Canvas Scaffold Background: `#FCF7E8` (warm cream)
    * Primary Neutral: `#1E1E1E` (deep charcoal)
    * Accent Colors: `#F75C5C` (Red), `#7FC36A` (Green), `#6DBDFA` (Blue), `#F7F091` (Yellow)
* **Atomic Component Library** ([`lib/ui/common/`](file:///D:/PROJECT_S/alpha/alpha/lib/ui/common/)):
  * `AlphaScaffold`: Responsive top navigation bar, game status headers, player avatar badges, and audio/settings triggers.
  * `AlphaCard`: Container with drop shadows, border radiuses, and tactile feedback.
  * `AlphaButton`: Primary, secondary, and disabled interactive action triggers.
  * `AlphaAlertDialog`: Modal dialogs for confirmations, error alerts, and event prompts.
  * `AlphaSnackbar`: Non-intrusive game notification toasts (e.g., dice roll outputs, turn passes).
  * `AlphaAnimation` & `AnimatedValue`: Value tweens for smooth balance counters and score animations.

---

### 2.2 Screen Matrix & Screen Navigation Map

The frontend routing comprises 19 specialized game modules:

```mermaid
flowchart LR
    A["LandingScreen<br/>(Splash & Logo)"] --> B["MainMenuScreen<br/>(Start Game, Rules, Settings)"]
    B --> C["PlayerCreationScreen<br/>(Select Avatar, Color, Goal, Career)"]
    C --> D["DiceRollScreen<br/>(Interactive Turn Starter)"]
    D --> E["GameTileSelectionScreen<br/>(Tile Event Resolution)"]
    
    E --> F["DashboardScreen<br/>(Main HUD)"]
    F <--> G1["InvestmentsScreen<br/>(Stock Trading & History)"]
    F <--> G2["BusinessScreen<br/>(Venture Mgmt & R&D)"]
    F <--> G3["CareersScreen<br/>(Promotion & Job Tree)"]
    F <--> G4["EducationScreen<br/>(Degrees & Skills)"]
    F <--> G5["RealEstateScreen<br/>(Property Portfolio)"]
    F <--> G6["CarScreen<br/>(Vehicle Purchases)"]
    F <--> G7["BudgetingScreen<br/>(5-Category Allocation)"]
    F <--> G8["PersonalLifeScreen<br/>(Family & Milestones)"]
    F <--> G9["OpportunityScreen<br/>(Special Deals)"]
    F <--> G10["WorldEventScreen<br/>(Macro Shocks & Quiz)"]
    
    F --> H["NextTurnScreen<br/>(Player Handoff)"]
    H --> D
    
    H -->|Rounds Exceeded| I["GameEndScreen<br/>(Score Breakdown & Leaderboard)"]
```

| Screen Path | Class Name | Function & User Experience |
| :--- | :--- | :--- |
| `lib/ui/screens/landing/` | `LandingScreen` | Splash screen with animated IIC Cashflow logo and start triggers. |
| `lib/ui/screens/main_menu/` | `MainMenuScreen` | Main hub: New Game, Load Game, Rules, Instructions, and Options. |
| `lib/ui/screens/player_creation/` | `PlayerCreationScreen` | Multi-player setup (2–5 players): selects avatar, pawn color, life goal, and entry career. |
| `lib/ui/screens/dice_roll/` | `DiceRollScreen` | Physics-simulated dice rolling determining movement across board tiles. |
| `lib/ui/screens/game_tile/` | `GameTileSelectionScreen` | Resolves event for the landed board space (Payday, Market, Property, Opportunity, etc.). |
| `lib/ui/screens/dashboard/` | `DashboardScreen` | Central game dashboard: Total Assets, Net Worth, Cashflow, Happiness, ESG score, Round count. |
| `lib/ui/screens/investments/` | `InvestmentsScreen` | Real-time stock ticker, price charts, buy/sell trade execution, and portfolio return tracking. |
| `lib/ui/screens/business/` | `BusinessScreen` | Start enterprises, view sector competition (monopoly/oligopoly), fund R&D, view valuations. |
| `lib/ui/screens/careers/` | `CareerScreen` | View 8 career tracks, qualification requirements, promotions, and monthly wage tiers. |
| `lib/ui/screens/education/` | `EducationScreen` | Enroll in university degrees and skill courses to unlock high-tier corporate roles. |
| `lib/ui/screens/real_estate/` | `RealEstateScreen` | Purchase residential & commercial properties with cash or down payments + mortgage loans. |
| `lib/ui/screens/car/` | `CarScreen` | Purchase transportation assets (cars) with cash or auto loans; impacts happiness and expenses. |
| `lib/ui/screens/budgeting/` | `BudgetingScreen` | 5-bucket slider allocation (Daily Expenses, Self-Improvement, Recreation, Investments, Savings). |
| `lib/ui/screens/personal_life/` | `PersonalLifeScreen` | Progression from Single to Relationship, Marriage, and Children; impacts expenses & happiness. |
| `lib/ui/screens/opportunity/` | `OpportunityScreen` | High-reward investment opportunities requiring financial liquidity. |
| `lib/ui/screens/world_event/` | `WorldEventScreen` | Macro shocks (Pandemic, Green Revolution, Tech Boom) + interactive literacy quizzes. |
| `lib/ui/screens/next_turn/` | `NextTurnScreen` | Interstitial transition screen passing device control to the next player. |
| `lib/ui/screens/game_end/` | `GameEndScreen` | Final financial evaluation, goal completion check, debt penalty audit, and leaderboard. |

---

### 2.3 State Management & Reactive Binding

State management is handled through a hybrid reactive architecture:
* **`Provider` Pattern**: Wraps widget subtrees to listen to changes on data models (`PlayerAccount`, `PlayerDebt`, `BusinessVenture`, `PlayerStats`).
* **`ChangeNotifier`**: Models inherit from `ChangeNotifier` and trigger `notifyListeners()` on balance changes, stock purchases, or loan repayments, refreshing only affected widgets.
* **`GetIt` Service Locator** ([`lib/services.dart`](file:///D:/PROJECT_S/alpha/alpha/lib/services.dart)): Global singleton registry granting decoupled access to engine managers without prop-drilling:
  ```dart
  GameManager get gameManager => GetIt.I.get<GameManager>();
  PlayerManager get playerManager => GetIt.I.get<GameManager>().playerManager;
  FinancialMarketManager get marketManager => GetIt.I.get<GameManager>().marketManager;
  AccountsManager get accountsManager => GetIt.I.get<GameManager>().accountsManager;
  ```

---

### 2.4 Web Rendering & CanvasKit Pipeline

* **Engine Target**: Flutter Web compiled with CanvasKit/Skia WebAssembly backend.
* **Asset Loading**: High-resolution PNGs, vector animations (Lottie), and TrueType fonts loaded asynchronously through [`web/flutter_bootstrap.js`](file:///D:/PROJECT_S/alpha/alpha/web/flutter_bootstrap.js).
* **Viewport Handling**: Automatic viewport scaling adapting between widescreen desktop monitors and tablet/mobile viewports.

---

## 3. Backend & Core Engine Services Tier

The backend domain tier houses all game rules, quantitative mathematical models, and financial decision processing.

### 3.1 Service Locator & Singleton Manager Architecture

All services are orchestrated under [`GameManager`](file:///D:/PROJECT_S/alpha/alpha/lib/logic/game_logic.dart). When `gameManager.startGame()` executes, all domain sub-managers are instantiated and bound to the active player list.

```mermaid
flowchart TD
    GM["GameManager (Master Singleton)"]
    
    GM --> PM["PlayerManager"]
    GM --> BM["BoardManager"]
    GM --> AM["AccountsManager"]
    GM --> FM["FinancialMarketManager"]
    GM --> EM["EconomyManager"]
    GM --> CM["CareerManager"]
    GM --> BZ["BusinessManager"]
    GM --> LM["LoanManager"]
    GM --> RM["RealEstateManager"]
    GM --> CR["CarManager"]
    GM --> BG["BudgetManager"]
    GM --> ED["EducationManager"]
    GM --> SM["StatsManager"]
    GM --> PL["PersonalLifeManager"]
    GM --> WM["WorldEventManager"]
    GM --> OP["OpportunityManager"]
```

---

### 3.2 14 Core Domain Engine Managers

#### 1. [`GameManager`](file:///D:/PROJECT_S/alpha/alpha/lib/logic/game_logic.dart)
* Controls turn rotation (`turn`), round counters (`round`), and game completion (`endGame()`).
* Executes round-end salary credits, interest crediting, market updates, and debt repayments.

#### 2. [`PlayerManager`](file:///D:/PROJECT_S/alpha/alpha/lib/logic/players_logic.dart)
* Manages 1 to 5 players (`kMaxPlayers = 5`).
* Enforces unique player tokens: Avatars (8 unique designs), Pawn Colors (6 distinct hex codes), and Starting Career configurations.

#### 3. [`BoardManager`](file:///D:/PROJECT_S/alpha/alpha/lib/logic/board_logic.dart)
* Manages 24 circular board tiles ([`board_tiles.dart`](file:///D:/PROJECT_S/alpha/alpha/lib/logic/data/board_tiles.dart)):
  * `PayDay`: Triggers salary payout and budgeting.
  * `StockMarket`: Opens stock trading.
  * `RealEstate`: Prompts property acquisition.
  * `Business`: Prompts enterprise venture creation.
  * `Opportunity`: High-return venture deals.
  * `PersonalLife`: Family milestones.
  * `WorldEvent`: Macroeconomic shocks.
  * `Charity / Tax`: Donative ESG contributions or tax deductions.

#### 4. [`AccountsManager`](file:///D:/PROJECT_S/alpha/alpha/lib/logic/accounts_logic.dart)
* Implements Singapore's three-tier banking and retirement system:
  * **Savings Account**: 2.5% interest per round; liquid capital for daily purchases.
  * **Central Provident Fund (CPF) Account**: 12.0% high interest rate per round; locked retirement fund (non-liquid). Credited with 5.5% employee wage contribution per salary cycle.
  * **Investment Account**: 4.5% interest on idle cash; funds dedicated to equity purchases.
* Tracks positive cashflow per round and available purchasing power.

#### 5. [`FinancialMarketManager`](file:///D:/PROJECT_S/alpha/alpha/lib/logic/financial_market_logic.dart)
* Simulates 8 listed equity assets across industries: Technology, Banking, Real Estate, Healthcare, Energy, FMCG, Agriculture, and Logistics.
* Integrates market sentiment drift and sector trend shocks.

#### 6. [`EconomyManager`](file:///D:/PROJECT_S/alpha/alpha/lib/logic/economy_logic.dart)
* Manages 4 macroeconomic cycles:
  1. `Recession`: Neutral market sentiment ($0.0$).
  2. `Depression`: Negative market sentiment ($-0.5$).
  3. `Recovery`: Moderate positive market sentiment ($+0.5$).
  4. `Boom`: Strong positive market sentiment ($+1.0$).
* Applies compounding inflation at a constant rate of 2.5% per cycle:
  $$\text{Inflation Multiplier} = \prod (1 + 0.025)$$

#### 7. [`CareerManager`](file:///D:/PROJECT_S/alpha/alpha/lib/logic/career_logic.dart)
* Tracks 8 industries: Banking, Software Engineering, Healthcare, Law, Marketing, Culinary Arts, Civil Service, Food Delivery.
* Progression hierarchy: Entry-Level (Tier 0) $\rightarrow$ Senior / Associate (Tier 1) $\rightarrow$ Director / Executive (Tier 2).
* Evaluates skill requirements, awards $+5$ Happiness on promotion, and executes CPF wage deductions.

#### 8. [`BusinessManager`](file:///D:/PROJECT_S/alpha/alpha/lib/logic/business_logic.dart)
* Manages enterprises across 5 sectors: Tech Startup, F&B Cafe, Retail Boutique, Clean Energy, Bio-Pharma.
* **Competition Dynamic**:
  * 1 business in sector (Monopoly): **$1.25\times$ revenue growth**.
  * 2–3 businesses (Oligopoly): **$1.15\times$ revenue growth**.
  * $>3$ businesses (Perfect Competition): **$1.00\times$ revenue growth**.
* **Research & Development (R&D)**: Players can invest R&D capital to permanently boost revenue by $30\%$ (`kRndGrowthFactor = 0.30`).
* **Valuation Engine**: Uses discounted cash flow and sector multiples to establish enterprise value for end-game net worth.

#### 9. [`LoanManager`](file:///D:/PROJECT_S/alpha/alpha/lib/logic/loan_logic.dart)
* Provides mortgage financing and vehicle loan underwriting.
* Assesses Debt-to-Income (DTI) ratio before loan approval.
* Auto-deducts amortized loan repayments every round.

#### 10. [`RealEstateManager`](file:///D:/PROJECT_S/alpha/alpha/lib/logic/real_estate_logic.dart)
* Properties: HDB Flats, Condominiums, Landed Houses, Commercial Retail.
* Tracks appreciation over economic cycles and generates passive rental income.

#### 11. [`CarManager`](file:///D:/PROJECT_S/alpha/alpha/lib/logic/car_logic.dart)
* Vehicles: Compact Sedan, Family SUV, Luxury Sports Car, Electric Vehicle (EV).
* Calculates depreciation and operating maintenance costs while granting happiness boosts.

#### 12. [`BudgetManager`](file:///D:/PROJECT_S/alpha/alpha/lib/logic/budget_logic.dart)
* Enforces the 5-category income allocation system:
  1. *Daily Expenses*: Food, utilities, living standards.
  2. *Self-Improvement*: Skill courses, books, training.
  3. *Recreational*: Leisure and personal entertainment (boosts happiness).
  4. *Investments*: Automated transfer to Investment Account.
  5. *Savings*: Retained liquid cash in Savings Account.

#### 13. [`StatsManager`](file:///D:/PROJECT_S/alpha/alpha/lib/logic/stats_logic.dart)
* Tracks dual psychological and ethical dimensions:
  * **Happiness Index**: Base 100 points. Influences player productivity and end-game score multiplier.
  * **ESG (Environmental, Social, Governance) Score**: Tracks sustainability decisions, green business choices, EV adoption, and philanthropic actions.

#### 14. [`WorldEventManager`](file:///D:/PROJECT_S/alpha/alpha/lib/logic/world_event_logic.dart)
* Generates sector-specific macro disruptions (e.g., Tech Boom, Pandemic Lockdown, Supply Chain Crisis, Carbon Tax).
* Delivers interactive financial literacy trivia quizzes awarding cash and bonus XP.

---

### 3.3 Mathematical & Quantitative Simulation Engines

#### 1. Geometric Brownian Motion (GBM) Stock Pricing Model
The stock market simulation uses a discretized Geometric Brownian Motion stochastic differential equation:

$$S_{t+1} = S_t \times \exp\left( \left( \mu - \frac{\sigma^2}{2} + \text{Drift}_{\text{macro}} \right) \Delta t + \sigma \sqrt{\Delta t} \, Z \right)$$

Where:
* $S_t$ = Current stock price
* $\mu$ = Base asset drift (expected return rate)
* $\sigma$ = Asset volatility
* $Z \sim \mathcal{N}(0, 1)$ = Standard normal random variable (Box-Muller transform)
* $\text{Drift}_{\text{macro}} = 0.6 \times \text{MarketSentiment} + 0.8 \times \text{SectorTrend}$

#### 2. Comprehensive Scoring Formula
At game conclusion, final player scores are determined using a balanced multi-factor formula:

$$\text{Final Score} = (\text{Total Assets} \times \text{Happiness Factor} \times \text{ESG Multiplier} \times \text{Goal Multiplier}) \times \text{Debt Penalty Multiplier}$$

1. **Total Assets ($A_{\text{total}}$)**:
   $$A_{\text{total}} = \text{Cash} + \text{CPF} + \text{Equity Portfolio} + \text{Business Valuation} + (\text{Real Estate} - \text{Mortgage}) + \text{Vehicles}$$
2. **Happiness Factor ($H_{\text{factor}}$)**:
   $$H_{\text{factor}} = \max\left(1, \, \text{Happiness} - 100 + 1\right)$$
3. **ESG Bonus ($M_{\text{ESG}}$)**:
   $$M_{\text{ESG}} = \begin{cases} 1.10 & \text{if } \sum \text{ESG}_{\text{players}} > 80 \times N \\ 1.00 & \text{otherwise} \end{cases}$$
4. **Life Goal Bonus ($M_{\text{Goal}}$)**:
   $$M_{\text{Goal}} = \begin{cases} 1.20 & \text{if life goal fulfilled} \\ 1.00 & \text{otherwise} \end{cases}$$
5. **Debt-to-Asset Ratio (DAR) Penalty ($P_{\text{debt}}$)**:
   $$\text{DAR} = \frac{\text{Total Remaining Debt}}{A_{\text{total}}}$$
   $$P_{\text{debt}} = \begin{cases} 
   1.00 & \text{if } \text{DAR} \le 0.10 \text{ (No penalty)} \\
   0.95 & \text{if } 0.10 < \text{DAR} \le 0.25 \text{ (5\% penalty)} \\
   0.85 & \text{if } 0.25 < \text{DAR} \le 0.50 \text{ (15\% penalty)} \\
   0.75 & \text{if } 0.50 < \text{DAR} \le 0.75 \text{ (25\% penalty)} \\
   0.50 & \text{if } 0.75 < \text{DAR} \le 0.90 \text{ (50\% penalty)} \\
   0.20 & \text{if } \text{DAR} > 0.90 \text{ (80\% penalty)}
   \end{cases}$$

---

### 3.4 Decoupled Production RESTful & WebSocket API Blueprint

To scale the game into a multi-device UNESCO Social Service educational platform, the domain managers map directly into a cloud backend API:

```
┌────────────────────────────────────────────────────────────────────────────┐
│                    Decoupled Backend REST / WebSocket API                  │
├──────────────┬────────────────────────┬────────────────────────────────────┤
│ Method       │ Endpoint               │ Function                           │
├──────────────┼────────────────────────┼────────────────────────────────────┤
│ POST         │ /api/v1/games/start    │ Initialize multi-player game room  │
│ GET          │ /api/v1/games/{id}     │ Get current game state snapshot    │
│ POST         │ /api/v1/turns/roll     │ Roll dice & advance board position │
│ POST         │ /api/v1/market/trade   │ Execute buy/sell equity order      │
│ GET          │ /api/v1/market/history │ Fetch historical stock GBM prices  │
│ POST         │ /api/v1/business/create│ Register new venture company       │
│ POST         │ /api/v1/business/rnd   │ Reinvest in enterprise R&D         │
│ POST         │ /api/v1/loans/apply    │ Apply for mortgage / vehicle loan  │
│ POST         │ /api/v1/budget/save    │ Commit 5-bucket income allocation  │
│ GET          │ /api/v1/leaderboard/{id│ Retrieve final rankings & scores  │
│ WS           │ /ws/game/{room_id}     │ Real-time turn sync via WebSocket  │
└──────────────┴────────────────────────┴────────────────────────────────────┘
```

---

## 4. Database & Data Persistence Tier

### 4.1 In-Engine State Schema & Relational Models

The live session state is maintained in relational in-memory Dart collections with strict referential integrity keyed on `Player` entity instances.

### 4.2 Entity-Relationship (ER) Diagram

```mermaid
erDiagram
    PLAYER ||--|| PLAYER_ACCOUNT : "owns"
    PLAYER ||--|| PLAYER_STATS : "maintains"
    PLAYER ||--|| PLAYER_SKILL : "develops"
    PLAYER ||--o{ CAREER_EMPLOYMENT : "holds"
    PLAYER ||--o{ BUSINESS : "founds"
    PLAYER ||--o{ REAL_ESTATE : "acquires"
    PLAYER ||--o{ CAR : "owns"
    PLAYER ||--o{ LOAN_CONTRACT : "owes"
    PLAYER ||--|| BUDGET_ALLOCATION : "configures"

    PLAYER_ACCOUNT ||--|| SAVINGS_ACCOUNT : "includes"
    PLAYER_ACCOUNT ||--|| CPF_ACCOUNT : "includes"
    PLAYER_ACCOUNT ||--|| INVESTMENT_ACCOUNT : "includes"
    
    INVESTMENT_ACCOUNT ||--o{ SHARE_OWNERSHIP : "holds"
    SHARE_OWNERSHIP }o--|| STOCK_ITEM : "references"
    STOCK_ITEM ||--o{ STOCK_HISTORY : "records"

    GAME_SESSION ||--o{ PLAYER : "contains"
    GAME_SESSION ||--|| ECONOMIC_CYCLE : "reflects"
    GAME_SESSION ||--o{ WORLD_EVENT : "triggers"
    GAME_SESSION ||--o{ LEADERBOARD_ENTRY : "produces"

    PLAYER {
        string id PK
        string name
        string avatar
        string color
        string goal
        string startingCareer
    }

    PLAYER_ACCOUNT {
        string playerId FK
        float availableBalance
        float positiveCashFlow
    }

    SAVINGS_ACCOUNT {
        float balance
        float interestRate
        float unbudgeted
    }

    CPF_ACCOUNT {
        float balance
        float interestRate
    }

    INVESTMENT_ACCOUNT {
        float balance
        float interestRate
    }

    SHARE_OWNERSHIP {
        string stockItemId FK
        int roundBought
        int units
        float buyinPrice
    }

    STOCK_ITEM {
        string symbol PK
        string name
        string sector
        float basePrice
        float volatility
    }

    BUSINESS {
        string id PK
        string playerId FK
        string name
        string sector
        float currentRevenue
        int growthOpportunities
        int lastRndRound
        int esgRating
    }

    REAL_ESTATE {
        string id PK
        string playerId FK
        string propertyType
        float purchasePrice
        float rentalIncome
    }

    LOAN_CONTRACT {
        string id PK
        string playerId FK
        string reason
        float principalAmount
        float amountRemaining
        int repaymentPeriod
    }

    PLAYER_STATS {
        string playerId FK
        int happiness
        int esg
    }

    BUDGET_ALLOCATION {
        string playerId FK
        int dailyExpenses
        int selfImprovement
        int recreational
        int investments
        int savings
    }

    LEADERBOARD_ENTRY {
        string playerId FK
        float finalScore
        float totalAssets
        int rank
    }
```

---

### 4.3 Comprehensive Data Dictionary

#### 1. Entity: `PLAYER`
* `id` (`UUID / String`, PK): Unique player identifier.
* `name` (`String`): Display name.
* `avatar` (`Enum PlayerAvatar`): Selected visual avatar index (1 through 8).
* `playerColor` (`Enum PlayerColor`): Assigned token pawn color (Red, Green, Blue, Yellow, White, Black).
* `goal` (`Enum PlayerGoals`): Personal objective (`marriage` [150 happiness], `career` [Skill Level 12], `wealth` [$300,000 total assets]).
* `startingCareer` (`Enum Job`): Entry-level career assigned at setup.

#### 2. Entity: `SAVINGS_ACCOUNT`
* `balance` (`Double`): Available liquid funds for purchases.
* `interest` (`Double`, Constant: 2.5): Return rate per round.
* `unbudgeted` (`Double`): Incoming salary awaiting player allocation.

#### 3. Entity: `CPF_ACCOUNT`
* `balance` (`Double`): Locked retirement funds.
* `interest` (`Double`, Constant: 12.0): Compounding growth rate.
* `contributionRate` (`Double`, Constant: 0.055): Fraction of wage credited automatically.

#### 4. Entity: `SHARE_OWNERSHIP`
* `item` (`Enum StockItem`): Stock identifier.
* `units` (`Integer`): Quantity of shares owned.
* `buyinPrice` (`Double`): Execution price at purchase round.
* `round` (`Integer`): Game round when transaction occurred.

#### 5. Entity: `BUSINESS`
* `name` (`String`): Enterprise entity name.
* `sector` (`Enum BusinessSector`): Industry sector (Tech, F&B, Retail, CleanTech, Pharma).
* `currentRevenue` (`Double`): Revenue generated per round.
* `growthOpportunities` (`Integer`, Default: 4): Growth steps before saturation.
* `lastRndRound` (`Integer`): Most recent round R&D funding was executed.
* `esgRating` (`Integer`): Environmental/Social rating contributed by this venture.

#### 6. Entity: `LOAN_CONTRACT`
* `reason` (`Enum LoanReason`): Purpose (`mortgage` or `car`).
* `amount` (`Double`): Initial principal.
* `amountRemaining` (`Double`): Outstanding debt balance.
* `repaymentPeriod` (`Integer`): Number of rounds to amortize.
* `repaymentPerRound` (`Double`): Amortization deduction: $\frac{\text{amount}}{\text{repaymentPeriod}}$.

---

### 4.4 Storage Engines & Persistence Strategy

1. **Client In-Memory Storage**: Active state lives in Dart heap for zero-latency gameplay.
2. **Web Browser Persistence**: State serializable to JSON and cached in `window.localStorage` and `IndexedDB` to survive browser refreshes.
3. **Enterprise Database (Target)**: Production multi-player server can back state with PostgreSQL using ACID transactions for financial ledger integrity.

---

## 5. End-to-End Operational Workflows

### 5.1 Game Initialization & Player Creation Workflow

```mermaid
sequenceDiagram
    autonumber
    actor User as Player / Admin
    participant UI as PlayerCreationScreen
    participant PM as PlayerManager
    participant GM as GameManager
    participant BM as BoardManager
    participant AM as AccountsManager

    User->>UI: Select Player Count, Name, Avatar, Color, Goal, Career
    UI->>PM: createPlayer(name, avatar, color, goal, startingCareer)
    PM-->>UI: Player instance registered
    User->>UI: Click "Start Game"
    UI->>GM: startGame()
    GM->>BM: initialisePlayerLocations(players)
    GM->>AM: initialisePlayerAccounts(players)
    GM->>GM: nextTurn() (Set active player to Turn 0)
    GM-->>UI: Transition to DiceRollScreen
```

---

### 5.2 Round & Turn Execution Lifecycle

```mermaid
sequenceDiagram
    autonumber
    actor Player as Active Player
    participant DiceUI as DiceRollScreen
    participant GM as GameManager
    participant BM as BoardManager
    participant TileUI as GameTileSelectionScreen
    participant HUD as DashboardScreen

    Player->>DiceUI: Click "Roll Dice"
    DiceUI->>BM: advancePlayer(player, steps)
    BM-->>DiceUI: Return Landed Tile (e.g., PayDay, Stock, RealEstate)
    DiceUI->>TileUI: Open Tile Event Modal
    Player->>TileUI: Perform Tile Action (Trade, Buy, Allocate, Pass)
    TileUI->>GM: Complete Action
    GM->>HUD: Refresh Cashflow, Net Worth, Happiness, ESG
    Player->>HUD: Click "End Turn"
    HUD->>GM: nextTurn()
    alt Turn < Max Players
        GM-->>DiceUI: Next Player Dice Roll
    else Round Complete
        GM->>GM: incrementRound()
        GM->>GM: creditSalaries(), creditInterest(), updateMarket()
        GM-->>DiceUI: Start Round (Turn 0)
    end
```

---

### 5.3 Stock Market & Economic Cycle Simulation Workflow

```mermaid
sequenceDiagram
    autonumber
    participant GM as GameManager
    participant EM as EconomyManager
    participant WM as WorldEventManager
    participant FM as FinancialMarketManager
    participant Stock as Stock Simulation (GBM)

    GM->>EM: updateCycle() (Recession -> Depression -> Recovery -> Boom)
    EM-->>GM: Update Inflation Multiplier (compound +2.5%)
    GM->>WM: triggerRandomEvent() (Sector Shock + Quiz)
    WM-->>GM: Return Affected Sectors & Effect (+1.0 / -1.0)
    GM->>FM: updateMarket()
    loop For each Stock in StockList
        FM->>Stock: updateStockPrice(cycle, event)
        Stock->>Stock: Compute Drift = f(Sentiment, SectorTrend, Volatility)
        Stock->>Stock: Discretize GBM step S(t+1) = S(t) * exp(...)
        Stock-->>FM: Log new price & append to history
    end
    FM-->>GM: Market Update Complete
```

---

### 5.4 Salary, CPF Contribution & Budget Allocation Flow

```mermaid
sequenceDiagram
    autonumber
    actor Player as Active Player
    participant GM as GameManager
    participant CM as CareerManager
    participant AM as AccountsManager
    participant BudgetUI as BudgetingScreen
    participant BM as BudgetManager

    GM->>CM: creditSalary()
    CM->>CM: Compute Base Salary, 5.5% CPF, Net Salary
    CM->>AM: creditToCPF(player, cpfAmount)
    CM->>AM: creditToSavingsUnbudgeted(player, netSalary)
    AM-->>Player: Notify Salary Credited
    Player->>BudgetUI: Open Budget Allocation Sliders
    Player->>BudgetUI: Distribute Unbudgeted Funds across 5 Buckets
    BudgetUI->>BM: allocateBudget(expenses, selfImp, recreation, investments, savings)
    BM->>AM: deductUnbudgeted(player)
    BM->>AM: creditToInvestments(player, investAmount)
    BM->>AM: creditToSavings(player, savingsAmount)
    BM-->>Player: Budget Committed Successfully
```

---

### 5.5 Asset Acquisition, Financing & Loan Underwriting Flow

```mermaid
sequenceDiagram
    autonumber
    actor Player as Active Player
    participant PropUI as RealEstateScreen
    participant RM as RealEstateManager
    participant LM as LoanManager
    participant AM as AccountsManager

    Player->>PropUI: Select Property (Purchase Price $P)
    Player->>PropUI: Choose Financing: Cash or Mortgage (Down payment $D, Loan $L)
    alt Full Cash Payment
        PropUI->>AM: deductFromSavings(player, P)
        AM-->>RM: Funds Cleared
        RM->>RM: Add Property to Player Portfolio
    else Mortgage Application
        PropUI->>LM: applyLoan(player, amount=L, reason=mortgage)
        LM->>LM: Evaluate DTI Ratio & Existing Debt
        alt DTI Approved
            LM->>LM: Issue LoanContract(repaymentPerRound = L / N)
            PropUI->>AM: deductFromSavings(player, D)
            RM->>RM: Add Property to Player Portfolio
            LM-->>PropUI: Loan Approved & Disbursed
        else DTI Exceeded
            LM-->>PropUI: Loan Rejected (Insufficient Income)
        end
    end
```

---

### 5.6 End-Game Scoring & Victory Determination Flow

```mermaid
sequenceDiagram
    autonumber
    participant GM as GameManager
    participant AM as AccountsManager
    participant FM as FinancialMarketManager
    participant BZ as BusinessManager
    participant RM as RealEstateManager
    participant LM as LoanManager
    participant SM as StatsManager
    participant UI as GameEndScreen

    GM->>GM: endGame()
    loop For each Player in Game
        GM->>AM: Get Cash & CPF Balances
        GM->>FM: Get Equity Portfolio Valuation
        GM->>BZ: Get Total Business Valuations
        GM->>RM: Get Real Estate Net Equity (Value - Mortgage)
        GM->>GM: Sum Total Assets (A_total)
        GM->>SM: Get Happiness -> Compute Happiness Factor
        GM->>SM: Check Cumulative ESG -> Apply 10% Bonus if > 80*N
        GM->>GM: Check Life Goal Fulfillment -> Apply 20% Bonus
        GM->>LM: Calculate DAR = Remaining Debt / A_total
        GM->>GM: Apply DAR Penalty (0% to 80% reduction)
        GM->>GM: Calculate Final Points & Add to Leaderboard
    end
    GM->>GM: Sort Leaderboard by Final Points Descending
    GM->>UI: Display Winner, Asset Breakdown, ESG Scores & Badges
```

---

## 6. Security, UNESCO Social Service Scaling & Production Modernization Roadmap

In accordance with the project roadmap (transforming this into an accessible, futuristic UNESCO-standard educational platform):

1. **Enterprise Authentication Tier**:
   * Migrate local player setup to secure OAuth2 / OpenID Connect (Google, Microsoft Education, and Student ID verification).
   * Issue signed JWT tokens (`HttpOnly` cookies + Bearer auth headers) for multi-tenant game rooms.
2. **Multiplayer Synchronization Engine**:
   * Replace turn-passing on a single device with a WebSocket / gRPC state synchronizer hosted on a resilient cloud backend.
   * Real-time game room coordination with room IDs and spectating modes for classrooms and financial competitions.
3. **Green & ESG Analytics Telemetry**:
   * Expand the in-game ESG engine into real-world carbon calculation telemetry, measuring decision consequences against United Nations Sustainable Development Goals (SDG 4: Quality Education, SDG 8: Decent Work & Economic Growth, SDG 12: Responsible Consumption).
4. **Responsive Modern UI Redesign**:
   * Modernize dashboard layout with high-contrast accessibility themes, animated SVG charts, live ticker marquees, and responsive split-screen tablet/desktop layouts.

---

## 7. Implemented Enterprise Authentication & Zero-Trust Guard Architecture

The **Enterprise Authentication Tier** has been completely implemented and integrated into the frontend client layer without modifying any logic in the core engine (`lib/logic/`) or `GameManager`:

### 7.1 Architecture Overview
* **`AuthUser` & Role Clearances**: Models user identity with fields `sub`, `email`, `displayName`, `role` (Student, Educator, Analyst, Admin), `provider` (Google, Microsoft Edu, Custom JWT), and decoded RFC 7519 claims.
* **`JwtValidator` (RFC 7519 Engine)**: Pure Dart cryptographic parser and claim validator. Validates 3-segment structure (`header.payload.signature`), decodes base64Url headers & payloads, verifies algorithms (rejects `none`), checks `exp` (token expiration timestamps), `iat`, `aud` (`equinomix-unesco-2030`), and extracts institutional telemetry.
* **`AuthService` Singleton (`ChangeNotifier`)**: Manages active sessions, expiry monitoring timers, asynchronous SSO handshakes for Google Workspace for Education (OIDC), Microsoft Entra ID 365 Education, and Institutional Bearer JWT tokens. It seamlessly provisions and synchronizes active player state in `PlayerManager` upon login.
* **`AuthGuard` Zero-Trust Barrier**: Intercepts unauthenticated navigation attempts into critical simulation views (`DashboardScreen`, `BusinessOwnedScreen`, `RealEstateScreen`, `EducationSelectionScreen`, `InvestmentsScreen`, `AssetsScreen`, etc.). When unauthenticated, renders a cybernetic glassmorphic barrier modal with 1-click SSO triggers, preserving full system security.
* **`AuthSessionBadge` HUD Telemetry**: Integrated across all application headers in `AlphaScaffold`, providing real-time token TTL countdowns, active role badges, and an interactive RFC 7519 Claims Inspector modal.

### 7.2 Zero-Trust Authentication & Navigation Sequence

```mermaid
sequenceDiagram
    autonumber
    actor User as Scholar / Educator
    participant UI as Flutter Web (CanvasKit)
    participant Guard as AuthGuard / Navigation Layer
    participant Auth as AuthService (IAM Singleton)
    participant JWT as JwtValidator (RFC 7519)
    participant Engine as PlayerManager & GameManager (Core Engine)

    User->>UI: Selects "Executive Dashboard" / "Enter Sandbox"
    UI->>Guard: Route Request to Protected View
    Guard->>Auth: Check isAuthenticated & token validity
    alt Session Valid & Verified
        Guard->>UI: Render Protected CanvasKit Dashboard
    else Unauthenticated / Token Expired
        Guard->>UI: Display Zero-Trust Security Barrier (401 Unauthorized)
        User->>UI: Selects Google Edu / Microsoft 365 SSO or Inputs JWT
        UI->>Auth: loginWithGoogle() / loginWithMicrosoftEducation() / loginWithJwt()
        Auth->>JWT: validate(rawToken)
        JWT->>JWT: Check 3 segments, base64Url, alg != none, exp > now
        JWT-->>Auth: JwtValidationResult(isValid=true, user=AuthUser)
        Auth->>Engine: Non-invasively synchronize Player session in PlayerManager
        Auth->>Auth: Start session expiry monitoring timer
        Auth-->>Guard: notifyListeners() (isAuthenticated=true)
        Guard->>UI: Smoothly unlocks and transitions into Protected Simulation
    end
```

