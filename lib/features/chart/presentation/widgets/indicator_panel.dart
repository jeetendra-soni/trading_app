import 'dart:math';
import 'package:flutter/material.dart';
import 'package:trading_app/core/theme/app_colors.dart';
import 'package:trading_app/features/chart/domain/models/chart_indicator.dart';
import 'package:trading_app/features/chart/domain/models/indicator_value.dart';

/// Sub-chart panel rendering RSI and MACD oscillator indicators
class IndicatorPanel extends StatelessWidget {
  final ChartIndicatorConfig config;
  final List<IndicatorValue> values;
  final double height;
  final double candleWidth;

  const IndicatorPanel({
    super.key,
    required this.config,
    required this.values,
    this.height = 90,
    required this.candleWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: values.length * candleWidth,
      margin: const EdgeInsets.only(top: 4),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.8)),
      ),
      child: CustomPaint(
        painter: _IndicatorPanelPainter(
          config: config,
          values: values,
          candleWidth: candleWidth,
        ),
      ),
    );
  }
}

class _IndicatorPanelPainter extends CustomPainter {
  final ChartIndicatorConfig config;
  final List<IndicatorValue> values;
  final double candleWidth;

  _IndicatorPanelPainter({
    required this.config,
    required this.values,
    required this.candleWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || size.height <= 0) return;

    if (config.type == IndicatorType.rsi) {
      _paintRSI(canvas, size);
    } else if (config.type == IndicatorType.macd) {
      _paintMACD(canvas, size);
    }
  }

  void _paintRSI(Canvas canvas, Size size) {
    // RSI range 0 to 100
    final linePaint = Paint()
      ..color = config.primaryColor
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final guidePaint = Paint()
      ..color = AppColors.neutralGray
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    // 70 overbought and 30 oversold guide lines
    final double y70 = size.height * (1.0 - 0.70);
    final double y30 = size.height * (1.0 - 0.30);

    canvas.drawLine(Offset(0, y70), Offset(size.width, y70), guidePaint);
    canvas.drawLine(Offset(0, y30), Offset(size.width, y30), guidePaint);

    final path = Path();
    bool hasStarted = false;

    for (int i = 0; i < values.length; i++) {
      final val = values[i].primaryValue;
      if (val != null) {
        final double x = i * candleWidth + candleWidth / 2;
        final double y = size.height * (1.0 - (val / 100.0).clamp(0.0, 1.0));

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

  void _paintMACD(Canvas canvas, Size size) {
    double minVal = 0.0;
    double maxVal = 0.0;

    for (final v in values) {
      if (v.macdLine != null) {
        minVal = min(minVal, v.macdLine!);
        maxVal = max(maxVal, v.macdLine!);
      }
      if (v.macdSignal != null) {
        minVal = min(minVal, v.macdSignal!);
        maxVal = max(maxVal, v.macdSignal!);
      }
      if (v.macdHistogram != null) {
        minVal = min(minVal, v.macdHistogram!);
        maxVal = max(maxVal, v.macdHistogram!);
      }
    }

    final range = max(0.001, maxVal - minVal);
    final zeroY = size.height * (1.0 - (-minVal / range).clamp(0.0, 1.0));

    // Zero line
    canvas.drawLine(
      Offset(0, zeroY),
      Offset(size.width, zeroY),
      Paint()..color = AppColors.border,
    );

    final macdPath = Path();
    final signalPath = Path();
    bool macdStarted = false;
    bool signalStarted = false;

    final bodyWidth = max(2.0, candleWidth * 0.6);

    for (int i = 0; i < values.length; i++) {
      final v = values[i];
      final double x = i * candleWidth + candleWidth / 2;

      // Draw Histogram Bar
      if (v.macdHistogram != null) {
        final hist = v.macdHistogram!;
        final double y = size.height * (1.0 - ((hist - minVal) / range).clamp(0.0, 1.0));
        final Color barColor = hist >= 0 ? AppColors.gainGreen : AppColors.lossRed;

        canvas.drawRect(
          Rect.fromLTWH(x - bodyWidth / 2, min(zeroY, y), bodyWidth, (y - zeroY).abs()),
          Paint()..color = barColor.withValues(alpha: 0.6),
        );
      }

      // MACD Line
      if (v.macdLine != null) {
        final double y = size.height * (1.0 - ((v.macdLine! - minVal) / range).clamp(0.0, 1.0));
        if (!macdStarted) {
          macdPath.moveTo(x, y);
          macdStarted = true;
        } else {
          macdPath.lineTo(x, y);
        }
      }

      // Signal Line
      if (v.macdSignal != null) {
        final double y = size.height * (1.0 - ((v.macdSignal! - minVal) / range).clamp(0.0, 1.0));
        if (!signalStarted) {
          signalPath.moveTo(x, y);
          signalStarted = true;
        } else {
          signalPath.lineTo(x, y);
        }
      }
    }

    canvas.drawPath(macdPath, Paint()..color = config.primaryColor..strokeWidth = 1.5..style = PaintingStyle.stroke);
    if (config.secondaryColor != null) {
      canvas.drawPath(signalPath, Paint()..color = config.secondaryColor!..strokeWidth = 1.5..style = PaintingStyle.stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _IndicatorPanelPainter oldDelegate) => true;
}