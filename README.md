# 📈 Stock Trading Simulation App

A production-grade, high-performance Flutter Stock Trading & Portfolio Simulation application. Built with **Feature-First Clean Architecture**, **Riverpod 2.x** state management, **Hive** offline persistence, integer-precision financial arithmetic (**Paise Engine**), and **swm_chart** (TradingView Lightweight Charts™ native port).

---

## Table of Contents

- [Key Features & Functional Overview](#key-features--functional-overview)
- [System Architecture & Project Structure](#system-architecture--project-structure)
- [Core Data Flow & Pipelines](#core-data-flow--pipelines)
  - [1. Market Data Stream Pipeline](#1-market-data-stream-pipeline)
  - [2. Order Execution & Portfolio Flow](#2-order-execution--portfolio-flow)
  - [3. Dynamic Portfolio P&L Calculation Flow](#3-dynamic-portfolio-pl-calculation-flow)
- [Integer Financial Precision Engine (Money)](#integer-financial-precision-engine-money)
- [Global Typography, Font & Theme Engine](#global-typography-font--theme-engine)
- [Centralized Route Management (AppRoutes)](#centralized-route-management-approutes)
- [Interactive TradingView Charts (swm_chart)](#interactive-tradingview-charts-swm_chart)
- [Data Persistence (Hive Boxes)](#data-persistence-hive-boxes)
- [How to Run the App](#how-to-run-the-app)
- [Running Unit & Widget Tests](#running-unit--widget-tests)

---

## Key Features & Functional Overview

### 1. Watchlist Management
- **Multiple Watchlists**: Create, rename, switch between, and delete custom watchlists.
- **Stock Picker**: Modal sheet listing all 10 available stocks (`RELIANCE`, `TCS`, `INFY`, `HDFCBANK`, `ICICIBANK`, `SBIN`, `BHARTIARTL`, `ITC`, `KOTAKBANK`, `LTIM`) with live search filter.
- **Drag & Drop Reordering**: Reorder stock tiles with drag handles; positions persist automatically.
- **Swipe to Delete**: Remove stocks from watchlist with swipe-to-dismiss gesture.
- **Persistence**: Active watchlist selection and list contents persist across app restarts via Hive.

### 2. Live Market Feed & Stress Mode
- **Centralized Feed**: `MockMarketFeed` streams real-time price ticks for all 10 stocks continuously.
- **Visual Tick Flashes**: `PriceFlashTile` animates green flashes for upward price movements and red flashes for downward price movements.
- **Selective Widget Rebuilds**: Built using `tickerProvider.family` value selectors so only affected stock rows re-render during high-frequency ticks.
- **Stress Mode (50+ Ticks/Sec)**: Toggleable load testing mode to verify jank-free 60fps rendering under heavy market tick volume.

### 3. Buy/Sell Order Ticket & Order Execution
- **Pre-filled Symbol**: Symbol and side (`BUY`/`SELL`) pre-fill when opening from watchlist, stock details, or portfolio rows.
- **Order Types & Product Types**: Supports Delivery (CNC) / Intraday (MIS) and Market / Limit price orders.
- **Fintech Action Slider**: Interactive Swipe-to-Execute slider component.
- **Inline Validation**:
  - Prevents non-positive or zero quantities.
  - Verifies wallet balance for BUY orders (`Required Funds <= Wallet Balance`).
  - Verifies available stock quantity for SELL orders (`Requested Qty <= Quantity Held`).
- **Atomic State Updates**: Order execution automatically updates Wallet Balance, Portfolio Holdings, and Order History in one atomic step.

### 4. Portfolio Holdings & Realtime P&L
- **Live P&L Tracking**: Real-time updating of Invested Value, Current Market Value, Total P&L (Rupees), and P&L Percentage (%).
- **Individual Holding Metrics**: Quantity, Average Cost, LTP, Current Value, and P&L for each stock.
- **Dynamic Live Sorting**:
  - Sort by P&L (High -> Low) *(Default - updates live as prices move)*
  - Sort by Market Value (High -> Low)
  - Sort by Symbol (A -> Z)
- **Automatic Holding Removal**: When a SELL order reduces quantity to zero, the holding tile is removed automatically.

### 5. Order History with Pagination & Pull-to-Refresh
- **Paginated Order History**: Page-based navigation with `Previous` and `Next` buttons, `Page X of Y` indicator, and items-per-page selector (`5`, `10`, `20`, `50`).
- **Pull to Refresh**: `RefreshIndicator` support on the orders screen to reload wallet balance and orders data.
- **Simulated Funds Addition**: Wallet card with "Add Funds" button (`+₹50,000`).

### 6. Production-Ready TradingView Charts (swm_chart)
- **Native Dart Lightweight Charts**: Powered by `swm_chart` (Dart port of TradingView Lightweight Charts™).
- **Technical Overlays & Indicators**:
  - Main Chart: Simple Moving Average (SMA), Exponential Moving Average (EMA), Bollinger Bands.
  - Sub-Panels: Relative Strength Index (RSI), Moving Average Convergence Divergence (MACD).
  - Volume Histogram Bar Chart with bullish/bearish color coding.
- **Candle Info Sheet**: Tapping any candlestick on the chart opens a detailed bottom sheet displaying Open, High, Low, Close, Indicator values, and Buy/Sell action buttons.

---

## System Architecture & Project Structure

The project follows a **Feature-First Clean Architecture** pattern:

```
lib/
├── app/                              # App entry points, Riverpod providers & router bootstrap
│   ├── app.dart                      # TradingApp ConsumerWidget (MaterialApp.router + Theme)
│   ├── bootstrap.dart                # Hive box initialization & pre-loading
│   └── providers.dart                # Global static stock definition providers
│
├── core/                             # Shared foundation infrastructure
│   ├── constants/
│   │   ├── app_constants.dart        # Box names, default balances, tick intervals
│   │   ├── app_routes.dart           # Centralized route name constants (/market, /trade, etc.)
│   │   └── stock_constants.dart      # 10 initial stock definitions & metadata
│   ├── errors/
│   │   └── app_exception.dart        # InsufficientBalance, InsufficientHolding exceptions
│   ├── money/
│   │   └── money.dart                # Immutable integer paise financial precision engine
│   ├── router/
│   │   └── app_router.dart           # GoRouter route definitions & main shell scaffold
│   ├── theme/
│   │   ├── app_colors.dart           # Dark Fintech color palette
│   │   ├── app_theme.dart            # MaterialApp ThemeData builder
│   │   └── app_typography.dart       # AppTypography, TextTheme generator & themeSettingsProvider
│   ├── utils/
│   │   └── formatters.dart           # Indian rupee currency & timestamp formatting
│   └── widgets/                      # Shared reusable UI widgets
│       ├── error_view.dart
│       ├── loading_view.dart
│       └── responsive_center.dart
│
└── features/                         # Feature Modules (Domain, Data, Presentation)
    ├── chart/                        # Stock Chart & Technical Analysis
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    │       ├── providers/
    │       ├── screens/              # stock_chart_screen.dart
    │       └── widgets/              # candlestick_chart_canvas.dart, volume_chart.dart, etc.
    │
    ├── market/                       # Market Feed & Stock Directory
    │   ├── data/
    │   │   ├── market_repository_impl.dart
    │   │   └── mock_market_feed.dart # Realtime price tick generator stream
    │   ├── domain/
    │   └── presentation/
    │       ├── providers/            # tickerProvider, marketStreamProvider, stressModeProvider
    │       ├── screens/              # market_screen.dart, stock_detail_screen.dart
    │       └── widgets/              # price_cell.dart, price_flash_tile.dart, candlestick_chart.dart
    │
    ├── portfolio/                    # Holdings & Portfolio P&L
    │   ├── data/                     # holdings_repository_impl.dart (Hive)
    │   ├── domain/                   # holding_model.dart
    │   └── presentation/
    │       ├── providers/            # sortedHoldingsProvider, portfolioSummaryProvider
    │       └── screens/              # holdings_screen.dart
    │
    ├── trading/                      # Buy/Sell Order Ticket & Wallet
    │   ├── data/                     # trading_repository_impl.dart (Hive)
    │   ├── domain/                   # order_model.dart
    │   └── presentation/
    │       ├── providers/            # walletBalanceProvider, paginatedOrdersProvider, orderExecutionProvider
    │       └── screens/              # trading_ticket_screen.dart, orders_screen.dart
    │
    └── watchlist/                    # Watchlist Management
        ├── data/                     # watchlist_repository_impl.dart (Hive)
        ├── domain/                   # watchlist.dart
        └── presentation/
            ├── providers/            # watchlistNotifierProvider
            ├── screens/              # watchlist_screen.dart
            └── widgets/              # watchlist_tile.dart, stock_picker_dialog.dart
```

---

## Core Data Flow & Pipelines

### 1. Market Data Stream Pipeline
```
[MockMarketFeed Timer (1000ms / 100ms)]
          │ Emits Map<String, TickerData>
          ▼
[StreamController.broadcast]
          │
          ▼
[marketStreamProvider (StreamProvider)]
          │
          ▼
[tickerProvider(symbol) (Provider.family)]  <-- Uses value equality comparison
          │
          ├──> PriceFlashTile (Flashes green/red only when symbol's price changed)
          ├──> PriceCell (Renders LTP, Change, Change %)
          ├──> WatchlistStockTile
          └──> HoldingTile
```

### 2. Order Execution & Portfolio Flow
```
[User Submits Order on TradingTicketScreen]
          │
          ▼
[OrderExecutionNotifier.executeOrder()]
          │
          ├── 1. Validate quantity > 0 & price > 0
          ├── 2. Check Wallet / Holding Balance
          ├── 3. Update Wallet Balance in Hive (_walletBox)
          ├── 4. Update Holdings in Hive (_holdingsBox)
          ├── 5. Save Order Model in Hive (_ordersBox)
          │
          ▼
[Trigger Riverpod State Refreshes]
          ├──> walletBalanceProvider.loadWallet()
          ├──> paginatedOrdersProvider.refresh()
          └──> holdingsListNotifierProvider.loadHoldings()
```

### 3. Dynamic Portfolio P&L Calculation Flow
```
[holdingsListProvider]  +  [marketStreamProvider / priceMap]
          │                               │
          └───────────────┬───────────────┘
                          ▼
             [portfolioSummaryProvider]
     (Calculates Sum of Invested & Current Values)
                          │
                          ▼
             [sortedHoldingsProvider]
     (Sorts holdings by P&L / Value / Symbol live)
```

---

## Integer Financial Precision Engine (Money)

To eliminate floating-point rounding errors common in monetary calculations (e.g. `0.1 + 0.2 = 0.30000000000000004`), monetary amounts and stock prices are stored as **64-bit integer paise** (1 INR = 100 paise).

### Mathematical Formulas:
- **Order Total Value**: Quantity * Execution Price (in Paise)
- **Holding Average Cost**: Round(Total Invested Amount (in Paise) / Quantity)
- **Holding Current Value**: Quantity * LTP (in Paise)
- **Holding P&L (Rupees)**: Current Value (Paise) - Total Invested Amount (Paise)
- **Holding P&L (%)**: (P&L (Paise) / Total Invested Amount (Paise)) * 100

All monetary operations use the immutable `Money` class:
```dart
void main() {
  final money = Money.fromPaise(150050); // Represents ₹1,500.50
  print(money.formatRupees());           // Prints "₹1,500.50"
}
```

---

## Global Typography, Font & Theme Engine

Centralized global typography configuration:

* **`AppTypography`** (`lib/core/theme/app_typography.dart`):
  * Manages global font family (`fontFamily`), scale multiplier (`fontSizeFactor`), and standardized Material 3 sizes (`display`, `headline`, `title`, `body`, `label`).
  * `createTextTheme()` generates unified `TextTheme` instances.
* **`themeSettingsProvider`**:
  * Riverpod state notifier to dynamically alter font family or text scale factor globally across the entire app at runtime.

---

## Centralized Route Management (AppRoutes)

All navigation route names and parameter helper functions are centralized in `lib/core/constants/app_routes.dart`:

```dart
abstract class AppRoutes {
  static const String market = '/market';
  static const String watchlist = '/watchlist';
  static const String holdings = '/holdings';
  static const String orders = '/orders';
  static const String stockDetail = '/stock_detail';
  static const String trade = '/trade';

  static String stockDetailPath(String symbol) => '$stockDetail?symbol=$symbol';
  static String tradePath({required String symbol, String type = 'buy'}) =>
      '$trade?symbol=$symbol&type=$type';
}
```

---

## Interactive TradingView Charts (swm_chart)

The application integrates `swm_chart` (a native Dart port of TradingView Lightweight Charts™) for professional financial chart rendering:

- **`JapaneseCandlestickChart`**: Rendered in stock details with OHLC status bar and volume histogram overlay.
- **`CandlestickChartCanvas`**: Main technical chart canvas supporting candlestick series, line series for overlay indicators (SMA, EMA, Bollinger Bands), crosshair subscription, and candle selection callbacks.
- **`VolumeChart`**: Standalone volume bar chart widget powered by `HistogramSeriesOptions`.

---

## Data Persistence (Hive Boxes)

Local persistence is powered by Hive key-value boxes initialized during app startup (`lib/app/bootstrap.dart`):

| Box Name | Key | Value Data |
| :--- | :--- | :--- |
| `trading_watchlists_box` | `w_id` / `_active_watchlist_id` | JSON Encoded `Watchlist` models & active watchlist ID string |
| `trading_wallet_box` | `'balance'` | Integer paise balance (`int`) |
| `trading_holdings_box` | `symbol` | JSON Encoded `HoldingModel` |
| `trading_orders_box` | `order.id` | JSON Encoded `OrderModel` |

---

## How to Run the App

### Prerequisites
- Flutter SDK `^3.11.3` (or latest stable release)
- Dart SDK `^3.11.3`
- Android Studio / VS Code with Flutter extension

### Steps to Run
1. **Clone Repository**:
   ```bash
   git clone https://github.com/jeetendra-soni/trading_app.git
   cd trading_app
   ```

2. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

3. **Launch App**:
   ```bash
   flutter run
   ```

---

## Running Unit & Widget Tests

To run the complete test suite:
```bash
flutter test
```

### Test Suite Summary:
- `money_test.dart`: Validates integer paise arithmetic, comparison, and currency formatting.
- `market_feed_test.dart`: Tests price tick generation, stream emission, and stress mode intervals.
- `watchlist_test.dart`: Tests watchlist creation, renaming, stock reordering, and Hive serialization.
- `trading_and_holdings_test.dart`: Tests order execution logic, wallet balance validation, holdings updates, and average cost math.
- `candlestick_test.dart`: Tests OHLC candle bullish/bearish evaluations.
- `widget_test.dart`: Smoke test ensuring widget tree mounts cleanly.
