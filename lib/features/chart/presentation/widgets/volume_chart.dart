import 'dart:math';
import 'package:flutter/material.dart';
import 'package:trading_app/core/theme/app_colors.dart';
import 'package:trading_app/features/market/domain/models/candle.dart';

class VolumeChart extends StatelessWidget {
  final List<Candle> candles;
  final double height;
  final double candleWidth;

  const VolumeChart({
    super.key,
    required this.candles,
    this.height = 60,
    required this.candleWidth,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: candles.length * candleWidth,
      child: CustomPaint(
        painter: _VolumePainter(
          candles: candles,
          candleWidth: candleWidth,
        ),
      ),
    );
  }
}

class _VolumePainter extends CustomPainter {
  final List<Candle> candles;
  final double candleWidth;

  _VolumePainter({required this.candles, required this.candleWidth});

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.isEmpty || size.height <= 0) return;

    int maxVolume = 1;
    for (final c in candles) {
      if (c.volume > maxVolume) maxVolume = c.volume;
    }

    final double bodyWidth = max(2.0, candleWidth * 0.7);

    for (int i = 0; i < candles.length; i++) {
      final candle = candles[i];
      final double xCenter = i * candleWidth + candleWidth / 2;

      final isBullish = candle.isBullish;
      final Color color = isBullish
          ? AppColors.gainGreen.withValues(alpha: 0.4)
          : AppColors.lossRed.withValues(alpha: 0.4);

      final double volumeHeight = (candle.volume / maxVolume) * size.height;
      final double volumeY = size.height - volumeHeight;

      canvas.drawRect(
        Rect.fromLTWH(
          xCenter - bodyWidth / 2,
          volumeY,
          bodyWidth,
          volumeHeight,
        ),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _VolumePainter oldDelegate) => true;
}