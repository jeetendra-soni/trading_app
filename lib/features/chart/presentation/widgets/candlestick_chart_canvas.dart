import 'package:flutter/material.dart';
import 'package:swm_chart/swm_chart.dart';
import 'package:trading_app/core/theme/app_colors.dart';
import 'package:trading_app/features/chart/domain/models/chart_indicator.dart';
import 'package:trading_app/features/chart/domain/models/chart_settings.dart';
import 'package:trading_app/features/chart/domain/models/indicator_value.dart';
import 'package:trading_app/features/market/domain/models/candle.dart';

/// Interactive TradingView-style Candlestick & Technical Overlay Chart Canvas powered by swm_chart.
class CandlestickChartCanvas extends StatefulWidget {
  final List<Candle> candles;
  final Map<String, List<IndicatorValue>> indicatorValues;
  final List<ChartIndicatorConfig> activeIndicators;
  final ChartSettings settings;
  final double height;
  final double candleWidth;
  final int? selectedIndex;
  final ValueChanged<int>? onCandleSelected;
  final Function(Offset localPosition, double totalWidth)? onTouch;
  final Function(double deltaX)? onPanScroll;

  const CandlestickChartCanvas({
    super.key,
    required this.candles,
    required this.indicatorValues,
    required this.activeIndicators,
    required this.settings,
    this.height = 320,
    required this.candleWidth,
    this.selectedIndex,
    this.onCandleSelected,
    this.onTouch,
    this.onPanScroll,
  });

  @override
  State<CandlestickChartCanvas> createState() => _CandlestickChartCanvasState();
}

class _CandlestickChartCanvasState extends State<CandlestickChartCanvas> {
  late ChartController _chartController;
  late CandlestickSeriesApi _candlestickSeries;
  HistogramSeriesApi? _volumeSeries;
  final Map<String, LineSeriesApi> _indicatorSeriesMap = {};

  @override
  void initState() {
    super.initState();
    _initChart();
  }

  void _initChart() {
    _chartController = ChartController(
      options: ChartOptions(
        layout: const LayoutOptions(
          backgroundColor: AppColors.background,
          textColor: AppColors.textSecondary,
        ),
        grid: GridOptions(
          vertLines: GridLineOptions(
            color: widget.settings.showGridLines
                ? AppColors.border.withValues(alpha: 0.3)
                : Colors.transparent,
          ),
          horzLines: GridLineOptions(
            color: widget.settings.showGridLines
                ? AppColors.border.withValues(alpha: 0.3)
                : Colors.transparent,
          ),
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
        crosshair: CrosshairOptions(
          mode: widget.settings.showCrosshair ? CrosshairMode.normal : CrosshairMode.hidden,
          vertLine: const CrosshairLineOptions(color: AppColors.primary),
          horzLine: const CrosshairLineOptions(color: AppColors.primary),
        ),
      ),
    );

    _candlestickSeries = _chartController.addCandlestickSeries(
      CandlestickSeriesOptions(
        upColor: widget.settings.bullishColor,
        downColor: widget.settings.bearishColor,
        wickUpColor: widget.settings.bullishColor,
        wickDownColor: widget.settings.bearishColor,
        borderUpColor: widget.settings.bullishColor,
        borderDownColor: widget.settings.bearishColor,
      ),
    );

    if (widget.settings.showVolume) {
      _volumeSeries = _chartController.addHistogramSeries(
        const HistogramSeriesOptions(
          priceScaleId: 'volume_scale',
          priceFormat: PriceFormat.volume(),
        ),
      );
      _chartController.priceScale('volume_scale').applyOptions(
            const PriceScaleOptions(
              scaleMargins: ScaleMargins(top: 0.75, bottom: 0),
              visible: false,
            ),
          );
    }

    _updateData();

    _chartController.subscribeClick((params) {
      if (!mounted) return;
      if (params.time != null && widget.candles.isNotEmpty) {
        final candleTimeSeconds = params.time!;
        final index = widget.candles.indexWhere(
          (c) => (c.timestamp.millisecondsSinceEpoch ~/ 1000) == candleTimeSeconds,
        );
        if (index != -1) {
          widget.onCandleSelected?.call(index);
        }
      } else if (params.logical != null && widget.candles.isNotEmpty) {
        final index = params.logical!.clamp(0, widget.candles.length - 1);
        widget.onCandleSelected?.call(index);
      }
    });
  }

  @override
  void dispose() {
    _chartController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(CandlestickChartCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.candles != oldWidget.candles ||
        widget.activeIndicators != oldWidget.activeIndicators ||
        widget.settings != oldWidget.settings) {
      _updateData();
    }
  }

  void _updateData() {
    if (widget.candles.isEmpty) return;

    final candlestickData = <CandlestickData>[];
    final volumeData = <HistogramData>[];

    for (final c in widget.candles) {
      final t = c.timestamp.millisecondsSinceEpoch ~/ 1000;
      candlestickData.add(CandlestickData(
        time: t,
        open: c.openInPaise / 100.0,
        high: c.highInPaise / 100.0,
        low: c.lowInPaise / 100.0,
        close: c.closeInPaise / 100.0,
      ));

      if (widget.settings.showVolume) {
        volumeData.add(HistogramData(
          time: t,
          value: c.volume.toDouble(),
          color: c.isBullish
              ? widget.settings.bullishColor.withValues(alpha: 0.3)
              : widget.settings.bearishColor.withValues(alpha: 0.3),
        ));
      }
    }

    _candlestickSeries.setData(candlestickData);

    if (widget.settings.showVolume && _volumeSeries != null) {
      _volumeSeries!.setData(volumeData);
    }

    // Technical Indicators (SMA, EMA, Bollinger Bands Overlay)
    for (final config in widget.activeIndicators) {
      if (config.position != IndicatorPanelPosition.overlayOnPrice) continue;
      final seriesValues = widget.indicatorValues[config.id];
      if (seriesValues == null || seriesValues.isEmpty) continue;

      if (config.type == IndicatorType.bollingerBands) {
        final upperData = <LineData>[];
        final lowerData = <LineData>[];
        for (int i = 0; i < seriesValues.length && i < widget.candles.length; i++) {
          final t = widget.candles[i].timestamp.millisecondsSinceEpoch ~/ 1000;
          final v = seriesValues[i];
          if (v.bbUpper != null) upperData.add(LineData(time: t, value: v.bbUpper!));
          if (v.bbLower != null) lowerData.add(LineData(time: t, value: v.bbLower!));
        }

        final upperKey = '${config.id}_upper';
        final lowerKey = '${config.id}_lower';

        final upperSeries = _indicatorSeriesMap.putIfAbsent(
          upperKey,
          () => _chartController.addLineSeries(
            LineSeriesOptions(
              color: config.primaryColor,
              lineWidth: 1.2,
              priceLineVisible: false,
              lastValueVisible: false,
            ),
          ),
        );
        upperSeries.setData(upperData);

        final lowerSeries = _indicatorSeriesMap.putIfAbsent(
          lowerKey,
          () => _chartController.addLineSeries(
            LineSeriesOptions(
              color: config.primaryColor,
              lineWidth: 1.2,
              priceLineVisible: false,
              lastValueVisible: false,
            ),
          ),
        );
        lowerSeries.setData(lowerData);
      } else {
        final lineData = <LineData>[];
        for (int i = 0; i < seriesValues.length && i < widget.candles.length; i++) {
          final t = widget.candles[i].timestamp.millisecondsSinceEpoch ~/ 1000;
          final v = seriesValues[i];
          if (v.value != null) lineData.add(LineData(time: t, value: v.value!));
        }

        final lineSeries = _indicatorSeriesMap.putIfAbsent(
          config.id,
          () => _chartController.addLineSeries(
            LineSeriesOptions(
              color: config.primaryColor,
              lineWidth: 1.5,
              priceLineVisible: false,
              lastValueVisible: false,
            ),
          ),
        );
        lineSeries.setData(lineData);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.candles.isEmpty) return SizedBox(height: widget.height);

    return SizedBox(
      height: widget.height,
      child: SwmChart(
        controller: _chartController,
      ),
    );
  }
}