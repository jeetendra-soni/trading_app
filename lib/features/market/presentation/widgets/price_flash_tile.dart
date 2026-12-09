import 'package:flutter/material.dart';
import 'package:trading_app/core/theme/app_colors.dart';
import 'package:trading_app/features/market/domain/models/ticker_data.dart';

/// Flashes green background when price ticks up, red when price ticks down.
class PriceFlashTile extends StatefulWidget {
  final TickerData? ticker;
  final Widget child;

  const PriceFlashTile({
    super.key,
    required this.ticker,
    required this.child,
  });

  @override
  State<PriceFlashTile> createState() => _PriceFlashTileState();
}

class _PriceFlashTileState extends State<PriceFlashTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Color?> _colorAnimation;
  int? _previousLtp;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _colorAnimation = ColorTween(
      begin: Colors.transparent,
      end: Colors.transparent,
    ).animate(_controller);

    if (widget.ticker != null) {
      _previousLtp = widget.ticker!.ltpInPaise;
    }
  }

  @override
  void didUpdateWidget(PriceFlashTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    final currentLtp = widget.ticker?.ltpInPaise;
    if (currentLtp != null && _previousLtp != null && currentLtp != _previousLtp) {
      final Color flashColor = currentLtp > _previousLtp!
          ? AppColors.gainGreenBackground
          : AppColors.lossRedBackground;

      _colorAnimation = ColorTween(
        begin: flashColor,
        end: Colors.transparent,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

      _controller.forward(from: 0.0);
    }
    _previousLtp = currentLtp;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          color: _colorAnimation.value,
          child: child,
        );
      },
      child: widget.child,
    );
  }
}