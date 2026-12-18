import 'package:flutter/material.dart';
import 'package:swm_chart/swm_chart.dart';
import 'package:trading_app/core/theme/app_colors.dart';
import 'package:trading_app/features/market/domain/models/candle.dart';

/// Horizontally scrollable & interactive Japanese Candlestick Chart Widget
/// powered by swm_chart (TradingView Lightweight Charts port).
class JapaneseCandlestickChart extends StatefulWidget {
  final List<Candle> candles;
  final double height;

  const JapaneseCandlestickChart({
    super.key,
    required this.candles,
    this.height = 280,
  });

  @override
  State<JapaneseCandlestickChart> createState() =>
      _JapaneseCandlestickChartState();
}

class _JapaneseCandlestickChartState extends State<JapaneseCandlestickChart> {
  late ChartController _chartController;
  late CandlestickSeriesApi _candlestickSeries;
  late HistogramSeriesApi _volumeSeries;
  Candle? _hoveredCandle;

  @override
  void initState() {
    super.initState();
    _initChart();
  }

  void _initChart() {
    _chartController = ChartController(
      options: ChartOptions(
        layout: LayoutOptions(
          backgroundColor: AppColors.surface,
          textColor: AppColors.textSecondary,
        ),
        grid: GridOptions(
          vertLines: GridLineOptions(color: AppColors.border.withValues(alpha: 0.3)),
          horzLines: GridLineOptions(color: AppColors.border.withValues(alpha: 0.3)),
        ),
        rightPriceScale: const PriceScaleOptions(
          borderColor: AppColors.border,
          textColor: AppColors.textSecondary,
        ),
        timeScale: const TimeScaleOptions(
          borderColor: AppColors.border,
          timeVisible: true,
          secondsVisible: false,
        ),
        crosshair: const CrosshairOptions(
          mode: CrosshairMode.normal,
          vertLine: CrosshairLineOptions(color: AppColors.primary),
          horzLine: CrosshairLineOptions(color: AppColors.primary),
        ),
      ),
    );

    _candlestickSeries = _chartController.addCandlestickSeries(
      const CandlestickSeriesOptions(
        upColor: AppColors.gainGreen,
        downColor: AppColors.lossRed,
        wickUpColor: AppColors.gainGreen,
        wickDownColor: AppColors.lossRed,
        borderUpColor: AppColors.gainGreen,
        borderDownColor: AppColors.lossRed,
      ),
    );

    _volumeSeries = _chartController.addHistogramSeries(
      const HistogramSeriesOptions(
        priceScaleId: 'overlay_volume',
        priceFormat: PriceFormat.volume(),
      ),
    );

    // Set scale margins for volume overlay
    _chartController
        .priceScale('overlay_volume')
        .applyOptions(const PriceScaleOptions(
          scaleMargins: ScaleMargins(top: 0.7, bottom: 0),
          visible: false,
        ));

    _updateChartData();

    _chartController.subscribeCrosshairMove((params) {
      if (!mounted) return;
      if (params.time != null && widget.candles.isNotEmpty) {
        final candleTimeSeconds = params.time!;
        final match = widget.candles.firstWhere(
          (c) => (c.timestamp.millisecondsSinceEpoch ~/ 1000) == candleTimeSeconds,
          orElse: () => widget.candles.last,
        );
        setState(() {
          _hoveredCandle = match;
        });
      } else {
        setState(() {
          _hoveredCandle = null;
        });
      }
    });
  }

  @override
  void dispose() {
    _chartController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(JapaneseCandlestickChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.candles != oldWidget.candles) {
      _updateChartData();
    }
  }

  void _updateChartData() {
    if (widget.candles.isEmpty) return;

    final candlestickData = <CandlestickData>[];
    final volumeData = <HistogramData>[];

    for (int i = 0; i < widget.candles.length; i++) {
      final c = widget.candles[i];
      final timeSeconds = c.timestamp.millisecondsSinceEpoch ~/ 1000;

      candlestickData.add(CandlestickData(
        time: timeSeconds,
        open: c.openInPaise / 100.0,
        high: c.highInPaise / 100.0,
        low: c.lowInPaise / 100.0,
        close: c.closeInPaise / 100.0,
      ));

      volumeData.add(HistogramData(
        time: timeSeconds,
        value: c.volume.toDouble(),
        color: c.isBullish
            ? AppColors.gainGreen.withValues(alpha: 0.35)
            : AppColors.lossRed.withValues(alpha: 0.35),
      ));
    }

    _candlestickSeries.setData(candlestickData);
    _volumeSeries.setData(volumeData);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.candles.isEmpty) {
      return SizedBox(
        height: widget.height,
        child: const Center(
          child: Text(
            'No chart data available for timeframe',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    final activeCandle = _hoveredCandle ?? widget.candles.last;

    return Column(
      children: [
        // OHLC Top Status Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: AppColors.surface,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildOhlcItem('O', activeCandle.open.formatRupees()),
              _buildOhlcItem('H', activeCandle.high.formatRupees()),
              _buildOhlcItem('L', activeCandle.low.formatRupees()),
              _buildOhlcItem('C', activeCandle.close.formatRupees()),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // SwmChart Widget Container
        SizedBox(
          height: widget.height,
          child: SwmChart(
            controller: _chartController,
          ),
        ),
      ],
    );
  }

  Widget _buildOhlcItem(String label, String value) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: const TextStyle(
            color: AppColors.textMuted,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}