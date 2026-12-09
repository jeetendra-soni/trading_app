import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/core/constants/stock_constants.dart';
import 'package:trading_app/core/theme/app_colors.dart';
import 'package:trading_app/features/chart/presentation/providers/chart_data_provider.dart';
import 'package:trading_app/features/chart/presentation/providers/chart_indicator_provider.dart';
import 'package:trading_app/features/chart/presentation/providers/chart_settings_provider.dart';

class ChartToolbar extends ConsumerWidget {
  final VoidCallback onGoToLatest;

  const ChartToolbar({super.key, required this.onGoToLatest});

  void _showIndicatorDialog(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final indicators = ref.watch(chartIndicatorProvider);
          return Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Technical Indicators',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Divider(),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: indicators.length,
                    itemBuilder: (context, index) {
                      final ind = indicators[index];
                      return CheckboxListTile(
                        title: Text(
                          ind.name,
                          style: const TextStyle(color: AppColors.textPrimary),
                        ),
                        subtitle: Text(
                          ind.position.name,
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 11),
                        ),
                        value: ind.isEnabled,
                        activeColor: ind.primaryColor,
                        onChanged: (_) {
                          ref
                              .read(chartIndicatorProvider.notifier)
                              .toggleIndicator(ind.id);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showSettingsDialog(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final settings = ref.watch(chartSettingsProvider);
          final notifier = ref.read(chartSettingsProvider.notifier);

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Chart Display Settings',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Show Grid Lines',
                      style: TextStyle(color: AppColors.textPrimary)),
                  value: settings.showGridLines,
                  onChanged: (_) => notifier.toggleGridLines(),
                ),
                SwitchListTile(
                  title: const Text('Show Volume Bars',
                      style: TextStyle(color: AppColors.textPrimary)),
                  value: settings.showVolume,
                  onChanged: (_) => notifier.toggleVolume(),
                ),
                SwitchListTile(
                  title: const Text('Show Crosshair Guides',
                      style: TextStyle(color: AppColors.textPrimary)),
                  value: settings.showCrosshair,
                  onChanged: (_) => notifier.toggleCrosshair(),
                ),
                SwitchListTile(
                  title: const Text('Auto-scroll to Latest Candle',
                      style: TextStyle(color: AppColors.textPrimary)),
                  value: settings.autoScrollToLatest,
                  onChanged: (_) => notifier.toggleAutoScroll(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSymbol = ref.watch(selectedStockSymbolProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      color: AppColors.surface,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Stock Selector Dropdown
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: currentSymbol,
              dropdownColor: AppColors.surface,
              icon: const Icon(Icons.arrow_drop_down, color: AppColors.primary),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              onChanged: (newSymbol) {
                if (newSymbol != null) {
                  ref.read(selectedStockSymbolProvider.notifier).state =
                      newSymbol;
                }
              },
              items: StockConstants.initialStocks.map((stock) {
                return DropdownMenuItem<String>(
                  value: stock.symbol,
                  child: Text(stock.symbol),
                );
              }).toList(),
            ),
          ),

          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.show_chart_rounded, size: 20),
                tooltip: 'Indicators',
                onPressed: () => _showIndicatorDialog(context, ref),
              ),
              IconButton(
                icon: const Icon(Icons.settings_outlined, size: 20),
                tooltip: 'Settings',
                onPressed: () => _showSettingsDialog(context, ref),
              ),
              IconButton(
                icon: const Icon(Icons.last_page_rounded, size: 20),
                tooltip: 'Go to Latest Candle',
                onPressed: onGoToLatest,
              ),
            ],
          ),
        ],
      ),
    );
  }
}