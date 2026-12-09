import 'dart:math';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/core/constants/app_routes.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/theme/app_colors.dart';
import 'package:trading_app/core/widgets/loading_view.dart';
import 'package:trading_app/core/widgets/responsive_center.dart';
import 'package:trading_app/features/chart/domain/models/chart_indicator.dart';
import 'package:trading_app/features/chart/presentation/providers/chart_data_provider.dart';
import 'package:trading_app/features/chart/presentation/providers/chart_indicator_provider.dart';
import 'package:trading_app/features/chart/presentation/providers/chart_settings_provider.dart';
import 'package:trading_app/features/chart/presentation/providers/selected_timeframe_provider.dart';
import 'package:trading_app/features/chart/presentation/widgets/candle_info_sheet.dart';
import 'package:trading_app/features/chart/presentation/widgets/candle_ohlc_header.dart';
import 'package:trading_app/features/chart/presentation/widgets/candlestick_chart_canvas.dart';
import 'package:trading_app/features/chart/presentation/widgets/chart_toolbar.dart';
import 'package:trading_app/features/chart/presentation/widgets/indicator_panel.dart';
import 'package:trading_app/features/chart/presentation/widgets/timeframe_selector.dart';
import 'package:trading_app/features/chart/presentation/widgets/volume_chart.dart';

/// Production-Grade Professional Interactive Trading Terminal Chart Screen
class StockChartScreen extends ConsumerStatefulWidget {
  final String initialSymbol;

  const StockChartScreen({super.key, required this.initialSymbol});

  @override
  ConsumerState<StockChartScreen> createState() => _StockChartScreenState();
}

class _StockChartScreenState extends ConsumerState<StockChartScreen> {
  int? _selectedIndex;
  double _candleWidth = 18.0;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(selectedStockSymbolProvider.notifier).state = widget.initialSymbol;
      _scrollToLatest();
    });
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showCandleDetailsModal(
      BuildContext context, ChartState chartState, int candleIndex) {
    if (candleIndex < 0 || candleIndex >= chartState.candles.length) return;
    final candle = chartState.candles[candleIndex];
    final activeIndicators = ref.read(chartIndicatorProvider);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => CandleInfoSheet(
        symbol: chartState.symbol,
        candle: candle,
        indicatorValues: chartState.indicatorValues,
        activeIndicators: activeIndicators,
        candleIndex: candleIndex,
        onClose: () => Navigator.pop(context),
        onTrade: () {
          Navigator.pop(context);
          context.push(AppRoutes.tradePath(symbol: chartState.symbol, type: 'buy'));
        },
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(selectedTimeframeProvider, (previous, next) {
      if (previous != next) {
        _scrollToLatest();
      }
    });

    ref.listen(selectedStockSymbolProvider, (previous, next) {
      if (previous != next) {
        _scrollToLatest();
      }
    });

    final chartStateAsync = ref.watch(chartDataProvider);
    final activeIndicators = ref.watch(chartIndicatorProvider);
    final settings = ref.watch(chartSettingsProvider);
    final currentSymbol = ref.watch(selectedStockSymbolProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Chart - $currentSymbol'),
      ),
      body: ResponsiveCenter(
        child: Column(
          children: [
            // Top Action Toolbar (Stock Switcher, Indicators, Settings, Go to Latest)
            ChartToolbar(onGoToLatest: _scrollToLatest),

            // Live Stock Header & Interactive OHLCV Bar
            CandleOhlcHeader(
              symbol: currentSymbol,
              selectedCandle: chartStateAsync.value?.latestCandle,
            ),

            // Timeframe Selector Chips Toolbar
            const TimeframeSelectorToolbar(),
            const Divider(),

            // Interactive Chart Canvas
            Expanded(
              child: chartStateAsync.when(
                data: (chartState) {
                  final candles = chartState.candles;
                  if (candles.isEmpty) {
                    return const Center(child: Text('No candle data available'));
                  }

                  int minPaise = candles.first.lowInPaise;
                  int maxPaise = candles.first.highInPaise;
                  for (final c in candles) {
                    if (c.lowInPaise < minPaise) minPaise = c.lowInPaise;
                    if (c.highInPaise > maxPaise) maxPaise = c.highInPaise;
                  }

                  final subChartPanels = activeIndicators
                      .where((i) =>
                          i.isEnabled &&
                          i.position == IndicatorPanelPosition.subChartPanel)
                      .toList();

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final totalAvailableHeight = constraints.maxHeight;
                      final volumeHeight = settings.showVolume ? 40.0 : 0.0;
                      final subPanelsHeight = subChartPanels.length * 60.0;
                      final mainPriceCanvasHeight = (totalAvailableHeight -
                              volumeHeight -
                              subPanelsHeight)
                          .clamp(120.0, 500.0);

                      final currentLtp =
                          chartState.latestCandle?.closeInPaise ?? maxPaise;
                      final isBullish =
                          chartState.latestCandle?.isBullish ?? true;
                      final badgeColor =
                          isBullish ? AppColors.gainGreen : AppColors.lossRed;

                      final priceRange = max(1, maxPaise - minPaise);
                      final ratioLtp = (currentLtp - minPaise) / priceRange;
                      final ltpY = mainPriceCanvasHeight *
                          (1.0 - ratioLtp.clamp(0.0, 1.0));

                      return Row(
                        children: [
                          // Horizontally Scrollable Multi-Panel Canvas
                          Expanded(
                            child: GestureDetector(
                              onScaleUpdate: (details) {
                                setState(() {
                                  _candleWidth = (_candleWidth * details.scale)
                                      .clamp(8.0, 45.0);
                                });
                              },
                              child: SingleChildScrollView(
                                controller: _scrollController,
                                scrollDirection: Axis.horizontal,
                                dragStartBehavior: DragStartBehavior.down,
                                physics: const BouncingScrollPhysics(),
                                child: SingleChildScrollView(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      // Main Price & Overlay Canvas
                                      CandlestickChartCanvas(
                                        candles: candles,
                                        indicatorValues: chartState.indicatorValues,
                                        activeIndicators: activeIndicators,
                                        settings: settings,
                                        candleWidth: _candleWidth,
                                        height: mainPriceCanvasHeight,
                                        selectedIndex: _selectedIndex,
                                        onPanScroll: (deltaX) {
                                          if (_scrollController.hasClients) {
                                            final newOffset = (_scrollController.offset - deltaX)
                                                .clamp(0.0, _scrollController.position.maxScrollExtent);
                                            _scrollController.jumpTo(newOffset);
                                          }
                                        },
                                        onTouch: (pos, width) {
                                          final index = (pos.dx / _candleWidth)
                                              .floor()
                                              .clamp(0, candles.length - 1);
                                          setState(() => _selectedIndex = index);
                                          _showCandleDetailsModal(
                                              context, chartState, index);
                                        },
                                      ),

                                      // Volume Chart Section
                                      if (settings.showVolume)
                                        VolumeChart(
                                          candles: candles,
                                          height: volumeHeight,
                                          candleWidth: _candleWidth,
                                        ),

                                      // Sub-Chart Indicators (RSI, MACD)
                                      ...subChartPanels.map((ind) {
                                        final values =
                                            chartState.indicatorValues[ind.id] ?? [];
                                        return IndicatorPanel(
                                          config: ind,
                                          values: values,
                                          height: 60,
                                          candleWidth: _candleWidth,
                                        );
                                      }),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Dynamic Right Y-Axis Price Scale with High, Low, and Live LTP Badges
                          Container(
                            width: 68,
                            height: totalAvailableHeight,
                            color: AppColors.background.withValues(alpha: 0.90),
                            child: Stack(
                              children: [
                                // Multi-level intermediate price tick values
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: List.generate(6, (index) {
                                    final ratio = (5 - index) / 5.0;
                                    final levelPrice = minPaise +
                                        ((maxPaise - minPaise) * ratio).round();
                                    return Text(
                                      Money.fromPaise(levelPrice)
                                          .formatRupees(showSymbol: false),
                                      style: const TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    );
                                  }),
                                ),

                                // Marked High Price Badge
                                Positioned(
                                  top: 0,
                                  right: 2,
                                  left: 2,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 2, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: AppColors.card,
                                      borderRadius: BorderRadius.circular(3),
                                      border: Border.all(color: AppColors.border),
                                    ),
                                    child: Text(
                                      'H: ${Money.fromPaise(maxPaise).formatRupees(showSymbol: false)}',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),

                                // Marked Low Price Badge
                                Positioned(
                                  bottom: 0,
                                  right: 2,
                                  left: 2,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 2, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: AppColors.card,
                                      borderRadius: BorderRadius.circular(3),
                                      border: Border.all(color: AppColors.border),
                                    ),
                                    child: Text(
                                      'L: ${Money.fromPaise(minPaise).formatRupees(showSymbol: false)}',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),

                                // Live Traded Price (LTP) Dynamic Badge
                                Positioned(
                                  top: (ltpY - 10)
                                      .clamp(16.0, mainPriceCanvasHeight - 20),
                                  right: 2,
                                  left: 2,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 4, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: badgeColor,
                                      borderRadius: BorderRadius.circular(4),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Colors.black45,
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      Money.fromPaise(currentLtp)
                                          .formatRupees(showSymbol: false),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: isBullish
                                            ? Colors.black
                                            : Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
                loading: () => const LoadingView(message: 'Loading financial chart...'),
                error: (err, _) => Center(child: Text('Error loading chart: $err')),
              ),
            ),

            // Bottom Action Bar: BUY / SELL Action Launchers
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        context.push(AppRoutes.tradePath(symbol: currentSymbol, type: 'buy'));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.gainGreen,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text(
                        'BUY',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        context.push(AppRoutes.tradePath(symbol: currentSymbol, type: 'sell'));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.lossRed,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text(
                        'SELL',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}