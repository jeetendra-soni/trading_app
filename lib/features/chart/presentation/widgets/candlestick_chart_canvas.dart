import 'dart:math';
import 'package:flutter/material.dart';
import 'package:trading_app/core/theme/app_colors.dart';
import 'package:trading_app/features/chart/domain/models/chart_indicator.dart';
import 'package:trading_app/features/chart/domain/models/chart_settings.dart';
import 'package:trading_app/features/chart/domain/models/indicator_value.dart';
import 'package:trading_app/features/market/domain/models/candle.dart';

/// Core interactive Candlestick & Technical Overlay Painter Canvas
class CandlestickChartCanvas extends StatelessWidget {
  final List<Candle> candles;
  final Map<String, List<IndicatorValue>> indicatorValues;
  final List<ChartIndicatorConfig> activeIndicators;
  final ChartSettings settings;
  final double height;
  final double candleWidth;
  final int? selectedIndex;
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
    this.onTouch,
    this.onPanScroll,
  });

  @override
  Widget build(BuildContext context) {
    if (candles.isEmpty) return SizedBox(height: height);

    int minPaise = candles.first.lowInPaise;
    int maxPaise = candles.first.highInPaise;

    for (final c in candles) {
      if (c.lowInPaise < minPaise) minPaise = c.lowInPaise;
      if (c.highInPaise > maxPaise) maxPaise = c.highInPaise;
    }

    final double totalWidth = candles.length * candleWidth;

    return SizedBox(
      height: height,
      width: totalWidth,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanUpdate: (details) {
          onPanScroll?.call(details.delta.dx);
        },
        onTapUp: (details) =>
            onTouch?.call(details.localPosition, totalWidth),
        child: CustomPaint(
          painter: _CanvasPainter(
            candles: candles,
            indicatorValues: indicatorValues,
            activeIndicators: activeIndicators,
            settings: settings,
            candleWidth: candleWidth,
            minPaise: minPaise,
            maxPaise: maxPaise,
            selectedIndex: selectedIndex,
          ),
        ),
      ),
    );
  }
}

class _CanvasPainter extends CustomPainter {
  final List<Candle> candles;
  final Map<String, List<IndicatorValue>> indicatorValues;
  final List<ChartIndicatorConfig> activeIndicators;
  final ChartSettings settings;
  final double candleWidth;
  final int minPaise;
  final int maxPaise;
  final int? selectedIndex;

  _CanvasPainter({
    required this.candles,
    required this.indicatorValues,
    required this.activeIndicators,
    required this.settings,
    required this.candleWidth,
    required this.minPaise,
    required this.maxPaise,
    this.selectedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.isEmpty || size.height <= 0) return;

    final priceRange = max(1, maxPaise - minPaise);
    final yMin = minPaise - (priceRange * 0.05).round();
    final yMax = maxPaise + (priceRange * 0.05).round();
    final totalYRange = max(1, yMax - yMin);

    // Draw Gridlines
    if (settings.showGridLines) {
      final gridPaint = Paint()
        ..color = AppColors.border
        ..strokeWidth = 0.8;

      const steps = 4;
      for (int i = 0; i <= steps; i++) {
        final y = size.height * (1.0 - (i / steps));
        canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      }
    }

    final bodyWidth = max(2.0, candleWidth * 0.7);

    // Draw Candlesticks
    for (int i = 0; i < candles.length; i++) {
      final candle = candles[i];
      final double xCenter = i * candleWidth + candleWidth / 2;

      final isBullish = candle.isBullish;
      final Color candleColor =
          isBullish ? settings.bullishColor : settings.bearishColor;

      final candlePaint = Paint()
        ..color = candleColor
        ..style = PaintingStyle.fill;

      final wickPaint = Paint()
        ..color = candleColor
        ..strokeWidth = 1.2;

      final double highY =
          size.height * (1.0 - (candle.highInPaise - yMin) / totalYRange);
      final double lowY =
          size.height * (1.0 - (candle.lowInPaise - yMin) / totalYRange);
      final double openY =
          size.height * (1.0 - (candle.openInPaise - yMin) / totalYRange);
      final double closeY =
          size.height * (1.0 - (candle.closeInPaise - yMin) / totalYRange);

      canvas.drawLine(Offset(xCenter, highY), Offset(xCenter, lowY), wickPaint);

      final double topY = min(openY, closeY);
      final double bottomY = max(openY, closeY);
      final double bodyHeight = max(1.5, bottomY - topY);

      canvas.drawRect(
        Rect.fromLTWH(xCenter - bodyWidth / 2, topY, bodyWidth, bodyHeight),
        candlePaint,
      );
    }

    // Draw Overlay Indicators (SMA, EMA, Bollinger Bands)
    for (final config in activeIndicators) {
      if (config.position != IndicatorPanelPosition.overlayOnPrice) continue;
      final series = indicatorValues[config.id];
      if (series == null || series.isEmpty) continue;

      if (config.type == IndicatorType.bollingerBands) {
        _paintBollingerBands(canvas, size, series, config, yMin, totalYRange);
      } else {
        _paintLineIndicator(canvas, size, series, config, yMin, totalYRange);
      }
    }

    // Draw Interactive Crosshair
    if (settings.showCrosshair &&
        selectedIndex != null &&
        selectedIndex! >= 0 &&
        selectedIndex! < candles.length) {
      final selectedCandle = candles[selectedIndex!];
      final double xCenter =
          selectedIndex! * candleWidth + candleWidth / 2;
      final double closeY = size.height *
          (1.0 - (selectedCandle.closeInPaise - yMin) / totalYRange);

      final crosshairPaint = Paint()
        ..color = AppColors.primary
        ..strokeWidth = 1.0;

      canvas.drawLine(
          Offset(xCenter, 0), Offset(xCenter, size.height), crosshairPaint);
      canvas.drawLine(
          Offset(0, closeY), Offset(size.width, closeY), crosshairPaint);
    }
  }

  void _paintLineIndicator(
    Canvas canvas,
    Size size,
    List<IndicatorValue> series,
    ChartIndicatorConfig config,
    int yMin,
    int totalYRange,
  ) {
    final linePaint = Paint()
      ..color = config.primaryColor
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final path = Path();
    bool hasStarted = false;

    for (int i = 0; i < series.length; i++) {
      final val = series[i].value;
      if (val != null) {
        final double x = i * candleWidth + candleWidth / 2;
        final int valPaise = (val * 100).round();
        final double y =
            size.height * (1.0 - (valPaise - yMin) / totalYRange);

        if (!hasStarted) {
          path.moveTo(x, y);
          hasStarted = true;
        } else {
          path.lineTo(x, y);
        }
      }
    }

    canvas.drawPath(path, linePaint);
  }

  void _paintBollingerBands(
    Canvas canvas,
    Size size,
    List<IndicatorValue> series,
    ChartIndicatorConfig config,
    int yMin,
    int totalYRange,
  ) {
    final upperPath = Path();
    final lowerPath = Path();
    bool upperStarted = false;
    bool lowerStarted = false;

    for (int i = 0; i < series.length; i++) {
      final v = series[i];
      final double x = i * candleWidth + candleWidth / 2;

      if (v.bbUpper != null) {
        final y = size.height *
            (1.0 - ((v.bbUpper! * 100).round() - yMin) / totalYRange);
        if (!upperStarted) {
          upperPath.moveTo(x, y);
          upperStarted = true;
        } else {
          upperPath.lineTo(x, y);
        }
      }

      if (v.bbLower != null) {
        final y = size.height *
            (1.0 - ((v.bbLower! * 100).round() - yMin) / totalYRange);
        if (!lowerStarted) {
          lowerPath.moveTo(x, y);
          lowerStarted = true;
        } else {
          lowerPath.lineTo(x, y);
        }
      }
    }

    final paint = Paint()
      ..color = config.primaryColor
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    canvas.drawPath(upperPath, paint);
    canvas.drawPath(lowerPath, paint);
  }

  @override
  bool shouldRepaint(covariant _CanvasPainter oldDelegate) => true;
}