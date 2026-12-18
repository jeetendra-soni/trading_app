import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/core/constants/app_routes.dart';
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
import 'package:trading_app/features/chart/presentation/widgets/timeframe_selector.dart';

/// Production-Grade Professional Interactive Trading Terminal Chart Screen
class StockChartScreen extends ConsumerStatefulWidget {
  final String initialSymbol;

  const StockChartScreen({super.key, required this.initialSymbol});

  @override
  ConsumerState<StockChartScreen> createState() => _StockChartScreenState();
}

class _StockChartScreenState extends ConsumerState<StockChartScreen> {
  int? _selectedIndex;
  final double _candleWidth = 18.0;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref.read(selectedStockSymbolProvider.notifier).state = widget.initialSymbol;
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToLatest();
    });
  }

  @override
  void didUpdateWidget(StockChartScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSymbol != oldWidget.initialSymbol) {
      Future.microtask(() {
        if (mounted) {
          ref.read(selectedStockSymbolProvider.notifier).state = widget.initialSymbol;
        }
      });
    }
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
              child: Builder(
                builder: (context) {
                  final chartState = chartStateAsync.value;
                  if (chartState != null) {
                    final candles = chartState.candles;
                    if (candles.isEmpty) {
                      return const Center(child: Text('No candle data available'));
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

                        return Column(
                          children: [
                            // Main Price & Overlay Canvas
                            Expanded(
                              child: CandlestickChartCanvas(
                                candles: candles,
                                indicatorValues: chartState.indicatorValues,
                                activeIndicators: activeIndicators,
                                settings: settings,
                                candleWidth: _candleWidth,
                                height: mainPriceCanvasHeight,
                                selectedIndex: _selectedIndex,
                                onCandleSelected: (index) {
                                  setState(() => _selectedIndex = index);
                                  _showCandleDetailsModal(
                                      context, chartState, index);
                                },
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  }

                  if (chartStateAsync.isLoading) {
                    return const LoadingView(message: 'Loading financial chart...');
                  }

                  if (chartStateAsync.hasError) {
                    return Center(
                        child: Text('Error loading chart: ${chartStateAsync.error}'));
                  }

                  return const LoadingView(message: 'Loading financial chart...');
                },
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