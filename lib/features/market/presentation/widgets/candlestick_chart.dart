import 'dart:math';
import 'package:flutter/material.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/theme/app_colors.dart';
import 'package:trading_app/core/utils/formatters.dart';
import 'package:trading_app/features/market/domain/models/candle.dart';

/// Horizontally scrollable Japanese Candlestick Chart Widget with fixed candle width,
/// volume indicators, grid lines, interactive touch crosshair, and sticky price axis.
class JapaneseCandlestickChart extends StatefulWidget {
  final List<Candle> candles;
  final double height;
  final double candleWidth;

  const JapaneseCandlestickChart({
    super.key,
    required this.candles,
    this.height = 300,
    this.candleWidth = 18.0,
  });

  @override
  State<JapaneseCandlestickChart> createState() =>
      _JapaneseCandlestickChartState();
}

class _JapaneseCandlestickChartState extends State<JapaneseCandlestickChart> {
  int? _selectedIndex;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToEnd());
  }

  @override
  void didUpdateWidget(JapaneseCandlestickChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.candles.length != oldWidget.candles.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToEnd());
    }
  }

  void _scrollToEnd() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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

    final selectedCandle = _selectedIndex != null &&
            _selectedIndex! >= 0 &&
            _selectedIndex! < widget.candles.length
        ? widget.candles[_selectedIndex!]
        : widget.candles.last;

    final double contentWidth =
        max(MediaQuery.of(context).size.width - 60, widget.candles.length * widget.candleWidth);

    // Compute min and max price for Y-Axis labels
    int minPaise = widget.candles.first.lowInPaise;
    int maxPaise = widget.candles.first.highInPaise;
    for (final c in widget.candles) {
      if (c.lowInPaise < minPaise) minPaise = c.lowInPaise;
      if (c.highInPaise > maxPaise) maxPaise = c.highInPaise;
    }

    return Column(
      children: [
        // OHLC Top Toolbar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: AppColors.surface,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildOhlcItem('O', selectedCandle.open.formatRupees()),
              _buildOhlcItem('H', selectedCandle.high.formatRupees()),
              _buildOhlcItem('L', selectedCandle.low.formatRupees()),
              _buildOhlcItem('C', selectedCandle.close.formatRupees()),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Horizontally Scrollable Candlestick Canvas + Sticky Price Axis Overlay
        SizedBox(
          height: widget.height,
          child: Stack(
            children: [
              // Scrollable Chart Canvas
              SingleChildScrollView(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: SizedBox(
                  width: contentWidth,
                  height: widget.height,
                  child: GestureDetector(
                    onPanUpdate: (details) =>
                        _handleTouch(details.localPosition, contentWidth),
                    onTapDown: (details) =>
                        _handleTouch(details.localPosition, contentWidth),
                    child: CustomPaint(
                      painter: _CandlestickPainter(
                        candles: widget.candles,
                        selectedIndex: _selectedIndex,
                        candleWidth: widget.candleWidth,
                        minPaise: minPaise,
                        maxPaise: maxPaise,
                      ),
                    ),
                  ),
                ),
              ),

              // Sticky Price Y-Axis Overlay on Right
              Positioned(
                right: 0,
                top: 0,
                bottom: 30,
                width: 60,
                child: Container(
                  color: AppColors.background.withValues(alpha: 0.85),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        Money.fromPaise(maxPaise).formatRupees(showSymbol: false),
                        style: const TextStyle(
                            color: AppColors.textMuted, fontSize: 10),
                      ),
                      Text(
                        Money.fromPaise((minPaise + maxPaise) ~/ 2)
                            .formatRupees(showSymbol: false),
                        style: const TextStyle(
                            color: AppColors.textMuted, fontSize: 10),
                      ),
                      Text(
                        Money.fromPaise(minPaise).formatRupees(showSymbol: false),
                        style: const TextStyle(
                            color: AppColors.textMuted, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ),
            ],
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

  void _handleTouch(Offset localPosition, double contentWidth) {
    final candleWidth = contentWidth / widget.candles.length;
    final index = (localPosition.dx / candleWidth).floor().clamp(
          0,
          widget.candles.length - 1,
        );

    setState(() {
      _selectedIndex = index;
    });
  }
}

class _CandlestickPainter extends CustomPainter {
  final List<Candle> candles;
  final int? selectedIndex;
  final double candleWidth;
  final int minPaise;
  final int maxPaise;

  _CandlestickPainter({
    required this.candles,
    this.selectedIndex,
    required this.candleWidth,
    required this.minPaise,
    required this.maxPaise,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const double bottomPadding = 30.0;
    final double chartWidth = size.width;
    final double chartHeight = size.height - bottomPadding;

    if (candles.isEmpty || chartWidth <= 0 || chartHeight <= 0) return;

    int maxVolume = 1;
    for (final c in candles) {
      if (c.volume > maxVolume) maxVolume = c.volume;
    }

    final priceRange = max(1, maxPaise - minPaise);
    final yMin = minPaise - (priceRange * 0.05).round();
    final yMax = maxPaise + (priceRange * 0.05).round();
    final totalYRange = max(1, yMax - yMin);

    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    // Horizontal Grid lines
    const steps = 4;
    for (int i = 0; i <= steps; i++) {
      final yRatio = i / steps;
      final y = chartHeight * (1 - yRatio);
      canvas.drawLine(Offset(0, y), Offset(chartWidth, y), gridPaint);
    }

    final double calculatedCandleWidth = chartWidth / candles.length;
    final double bodyWidth = max(2.0, calculatedCandleWidth * 0.7);

    // Draw Volume bars and Candles
    for (int i = 0; i < candles.length; i++) {
      final candle = candles[i];
      final double xCenter = i * calculatedCandleWidth + calculatedCandleWidth / 2;

      final isBullish = candle.isBullish;
      final Color candleColor =
          isBullish ? AppColors.gainGreen : AppColors.lossRed;

      final candlePaint = Paint()
        ..color = candleColor
        ..style = PaintingStyle.fill;

      final wickPaint = Paint()
        ..color = candleColor
        ..strokeWidth = 1.2;

      // Draw Volume Bar at Bottom
      final double volumeHeight =
          (candle.volume / maxVolume) * (chartHeight * 0.2);
      final double volumeY = chartHeight - volumeHeight;
      final volumePaint = Paint()
        ..color = candleColor.withValues(alpha: 0.3)
        ..style = PaintingStyle.fill;

      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(xCenter, volumeY + volumeHeight / 2),
          width: bodyWidth,
          height: volumeHeight,
        ),
        volumePaint,
      );

      // Y Positions for High, Low, Open, Close
      final double highY =
          chartHeight * (1 - (candle.highInPaise - yMin) / totalYRange);
      final double lowY =
          chartHeight * (1 - (candle.lowInPaise - yMin) / totalYRange);
      final double openY =
          chartHeight * (1 - (candle.openInPaise - yMin) / totalYRange);
      final double closeY =
          chartHeight * (1 - (candle.closeInPaise - yMin) / totalYRange);

      // Draw Wick Line
      canvas.drawLine(Offset(xCenter, highY), Offset(xCenter, lowY), wickPaint);

      // Draw Body Rect
      final double topY = min(openY, closeY);
      final double bottomY = max(openY, closeY);
      final double bodyHeight = max(1.5, bottomY - topY);

      canvas.drawRect(
        Rect.fromLTWH(
          xCenter - bodyWidth / 2,
          topY,
          bodyWidth,
          bodyHeight,
        ),
        candlePaint,
      );
    }

    // Draw Crosshair on Selection
    if (selectedIndex != null &&
        selectedIndex! >= 0 &&
        selectedIndex! < candles.length) {
      final selectedCandle = candles[selectedIndex!];
      final double xCenter =
          selectedIndex! * calculatedCandleWidth + calculatedCandleWidth / 2;
      final double closeY =
          chartHeight * (1 - (selectedCandle.closeInPaise - yMin) / totalYRange);

      final crosshairPaint = Paint()
        ..color = AppColors.primary
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;

      canvas.drawLine(Offset(xCenter, 0), Offset(xCenter, chartHeight), crosshairPaint);
      canvas.drawLine(Offset(0, closeY), Offset(chartWidth, closeY), crosshairPaint);

      final textPainter = TextPainter(textDirection: TextDirection.ltr);
      final timeStr = Formatters.formatTimestamp(selectedCandle.timestamp);
      textPainter.text = TextSpan(
        text: timeStr,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      );
      textPainter.layout();
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(xCenter, chartHeight + 12),
          width: textPainter.width + 12,
          height: textPainter.height + 6,
        ),
        Paint()..color = AppColors.primary,
      );
      textPainter.paint(
        canvas,
        Offset(xCenter - textPainter.width / 2, chartHeight + 9),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CandlestickPainter oldDelegate) => true;
}