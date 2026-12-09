# 021 Trading App - Stock Trading Simulation Application

A production-ready Flutter stock trading simulation app built with feature-first Clean Architecture, high-frequency live market feed streaming, real-time Japanese Candlestick charts, integer-precision financial calculations, and local persistence.

---

## 🌟 Key Features

1. **Watchlist Management**
   - Multiple customizable watchlists (Create, Rename, Delete).
   - Stock search & picker dialog to add/remove from the 10 supported stocks.
   - Drag-and-drop stock reordering with persistent ordering across app restarts.
   - Real-time price ticks with green/red visual flash indicators.

2. **Mock Live Market Feed & Stress Mode**
   - Single centralized `MockMarketFeed` broadcasting real-time bounded price fluctuations for all 10 stocks.
   - Debug **Stress Mode (50+ ticks/sec)** toggle for load testing and render performance validation.
   - Continuous price streaming across screen navigations.

3. **Japanese Candlestick Stock Charts**
   - Real-time custom-painted Japanese Candlestick charts with OHLC wicks, body fills, and volume bars.
   - Interactive touch crosshair inspection showing Open, High, Low, Close, and Timestamp details.
   - Timeframe toggles (`1D`, `1W`, `1M`, `1Y`, `ALL`) and Key Statistics (52W High/Low, Day High/Low).

4. **Buy/Sell Order Trading Ticket**
   - Simulated order ticket supporting instant Buy and Sell order execution.
   - Dynamic order value computation (`Quantity × Execution LTP`).
   - Strict validation: Integer quantity, wallet balance verification for BUY orders, and available quantity verification for SELL orders.
   - Atomic serialized execution updating Wallet Balance, Holdings, and Order History simultaneously.
   - Execution confirmation modal sheet.

5. **Holdings & Portfolio P&L**
   - Live Portfolio Summary: Total Invested Value, Current Market Value, Total P&L in Rupees, and Total P&L Percentage.
   - Individual holding metrics: Quantity, Average Cost, LTP, Current Value, and P&L.
   - Dynamic live sorting (P&L Descending, Current Value Descending, Symbol A-Z) that updates automatically when price ticks arrive.
   - Automatic holding removal when quantity reaches zero.

6. **Order History & Wallet**
   - Detailed history log of executed orders with timestamps and execution prices.
   - Wallet funds manager with simulated "Add Funds" functionality.

---

## 📐 Financial Precision Approach

To prevent floating-point rounding errors (e.g. `0.1 + 0.2 = 0.30000000000000004`), monetary values and stock prices are stored as 64-bit integer **paise** ($1\text{ INR} = 100\text{ paise}$).

- **Order Value**: $\text{Quantity} \times \text{Execution Price (paise)}$
- **Average Cost**: $\text{Round}(\text{Total Invested Cost (paise)} / \text{Total Quantity})$
- **Current Value**: $\text{Quantity} \times \text{LTP (paise)}$
- **P&L (Rupees)**: $\text{Current Value (paise)} - \text{Total Invested Cost (paise)}$
- **P&L (%)**: $(\text{P\&L (paise)} / \text{Total Invested Cost (paise)}) \times 100$

All monetary calculations use the immutable `Money` value object for exact integer arithmetic.

---

## 🏗️ Architecture & State Management

Built using **Feature-First Clean Architecture**:

```
lib/
├── app/                  # App initialization, bootstrap, entry points
├── core/                 # Shared constants, theme, money engine, router, utilities, widgets
│   ├── constants/
│   ├── errors/
│   ├── money/
│   ├── router/
│   ├── theme/
│   ├── utils/
│   └── widgets/
└── features/
    ├── market/           # Market feed, stocks, candlestick charts, detail screen
    ├── watchlist/        # Multiple watchlists, drag-and-drop, persistence
    ├── trading/          # Buy/Sell order ticket, wallet, order history
    └── portfolio/        # Holdings, summary card, dynamic sorting
```

### State Management Strategy
- **Riverpod 2.x**: Reactive state management.
- Fine-grained symbol-scoped providers (`tickerProvider(symbol)`) ensure only widgets listening to affected stock symbols re-render during high-frequency price ticks.
- **Hive**: Persistent local storage for watchlists, wallet balance, holdings, and order history.

---

## ⚡ How to Run

1. Clone repository:
   ```bash
   git clone https://github.com/your-username/021-trading-app.git
   cd 021-trading-app
   ```

2. Fetch dependencies:
   ```bash
   flutter pub get
   ```

3. Run application:
   ```bash
   flutter run
   ```

4. Enable Stress Mode:
   - Go to **Live Market Feed** screen.
   - Toggle **Stress (50+ Ticks/s)** switch in the app bar.

---

## 🧪 Testing

Run all unit and widget tests:
```bash
flutter test
```

### Test Coverage Includes:
- `money_test.dart`: Integer paise arithmetic, precision, Indian format string generation.
- `market_feed_test.dart`: Bounded random price ticks, initial stock values, stress mode toggle.
- `watchlist_test.dart`: Reordering preservation, stock addition/removal, watchlist serialization.
- `trading_and_holdings_test.dart`: Order validation, wallet balance deductions, average cost calculation, aggregate P&L accuracy.
- `candlestick_test.dart`: OHLC candle bullish/bearish evaluation and historical series generation.
- `widget_test.dart`: Flutter widget tree smoke test.

---

## 📝 Suggested Git Commit History

```bash
feat: initial architecture setup, Money precision model, dark fintech theme
feat: implement single centralized mock market feed with stress mode
feat: add persistent watchlists with drag and drop stock reordering
feat: implement real-time Japanese Candlestick chart custom painter
feat: build buy sell trading ticket with atomic wallet and holding updates
feat: add live portfolio holdings with dynamic PnL sorting
test: add comprehensive financial calculation and widget coverage
docs: add project documentation and architecture overview
```