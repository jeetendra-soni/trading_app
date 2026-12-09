import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/core/theme/app_colors.dart';
import 'package:trading_app/features/chart/domain/models/chart_timeframe.dart';
import 'package:trading_app/features/chart/presentation/providers/selected_timeframe_provider.dart';

class TimeframeSelectorToolbar extends ConsumerWidget {
  const TimeframeSelectorToolbar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTf = ref.watch(selectedTimeframeProvider);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: ChartTimeframe.values.map((tf) {
          final isSelected = currentTf == tf;
          return Padding(
            padding: const EdgeInsets.only(right: 6.0),
            child: ChoiceChip(
              label: Text(tf.label),
              selected: isSelected,
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
                side: BorderSide(
                  color: isSelected ? AppColors.primary : AppColors.border,
                ),
              ),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              onSelected: (_) {
                ref
                    .read(selectedTimeframeProvider.notifier)
                    .selectTimeframe(tf);
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}