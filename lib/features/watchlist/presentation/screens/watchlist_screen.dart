import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/core/theme/app_colors.dart';
import 'package:trading_app/core/widgets/loading_view.dart';
import 'package:trading_app/core/widgets/responsive_center.dart';
import 'package:trading_app/features/watchlist/presentation/providers/watchlist_providers.dart';
import 'package:trading_app/features/watchlist/presentation/widgets/stock_picker_dialog.dart';
import 'package:trading_app/features/watchlist/presentation/widgets/watchlist_tile.dart';

class WatchlistScreen extends ConsumerWidget {
  const WatchlistScreen({super.key});

  void _showCreateWatchlistDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Create New Watchlist'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Watchlist Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                ref
                    .read(watchlistNotifierProvider.notifier)
                    .createWatchlist(controller.text.trim());
                Navigator.pop(context);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showRenameWatchlistDialog(
      BuildContext context, WidgetRef ref, String id, String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Rename Watchlist'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'New Watchlist Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                ref
                    .read(watchlistNotifierProvider.notifier)
                    .renameWatchlist(id, controller.text.trim());
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showStockPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const StockPickerDialog(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(watchlistNotifierProvider);

    if (state.isLoading) {
      return const Scaffold(body: LoadingView(message: 'Loading watchlists...'));
    }

    final activeWatchlist = state.activeWatchlist;
    final symbols = activeWatchlist?.symbols ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            if (state.watchlists.isNotEmpty)
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: state.activeWatchlistId,
                  dropdownColor: AppColors.surface,
                  icon: const Icon(Icons.arrow_drop_down, color: AppColors.primary),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  onChanged: (newId) {
                    if (newId != null) {
                      ref
                          .read(watchlistNotifierProvider.notifier)
                          .setActiveWatchlist(newId);
                    }
                  },
                  items: state.watchlists.map((w) {
                    return DropdownMenuItem<String>(
                      value: w.id,
                      child: Text(w.name),
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Create Watchlist',
            onPressed: () => _showCreateWatchlistDialog(context, ref),
          ),
          if (activeWatchlist != null)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              color: AppColors.surface,
              onSelected: (value) {
                if (value == 'rename') {
                  _showRenameWatchlistDialog(
                      context, ref, activeWatchlist.id, activeWatchlist.name);
                } else if (value == 'delete') {
                  ref
                      .read(watchlistNotifierProvider.notifier)
                      .deleteWatchlist(activeWatchlist.id);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'rename',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 20),
                      SizedBox(width: 8),
                      Text('Rename Watchlist'),
                    ],
                  ),
                ),
                if (state.watchlists.length > 1)
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, color: AppColors.lossRed, size: 20),
                        SizedBox(width: 8),
                        Text('Delete Watchlist', style: TextStyle(color: AppColors.lossRed)),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
      body: ResponsiveCenter(
        child: Column(
          children: [
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${symbols.length} Stocks',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showStockPicker(context),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add Stocks'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: symbols.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.bookmark_border_rounded,
                            size: 64,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Your watchlist is empty',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Add stocks to monitor live market prices',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: () => _showStockPicker(context),
                            child: const Text('Add Stocks Now'),
                          ),
                        ],
                      ),
                    )
                  : ReorderableListView.builder(
                      itemCount: symbols.length,
                      onReorder: (oldIndex, newIndex) {
                        ref
                            .read(watchlistNotifierProvider.notifier)
                            .reorderActiveWatchlist(oldIndex, newIndex);
                      },
                      itemBuilder: (context, index) {
                        final symbol = symbols[index];
                        return WatchlistStockTile(
                          key: ValueKey('watchlist_tile_$symbol'),
                          symbol: symbol,
                          index: index,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}