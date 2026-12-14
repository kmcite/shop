/// "Buy bulk" screen: scrollable portrait list for inventory management.
library;

import 'package:flutter_pod/flutter_pod.dart';
import 'package:shop/business/shop_pods.dart';
import 'package:shop/ui/shop_ui.dart';

import '../../models/shop_item_model.dart';
import '../../ui/spacing.dart';
import '../widgets/bulk_shipment_card.dart';
import '../widgets/empty_views.dart';
import '../widgets/search_field.dart';
import '../widgets/stock_item_tile.dart';

enum _StockFilter { all, low, out }

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  _StockFilter _filter = _StockFilter.all;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final scheme = theme.colorScheme;
    final shopState = context.watch(shopCubitPod);
    final activeBulks = shopState.activeBulkShipments;
    final all = shopState.items;
    final searched = shopState.filteredItems;
    final items = _applyStockFilter(searched);

    final lowCount = all.where((i) => i.inStock && i.quantity <= 3).length;
    final outCount = all.where((i) => !i.inStock).length;

    return ShopRefreshIndicator(
      onRefresh: () =>
          context.read(shopCubitPod.notifier).refreshInventoryFlow(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Bulks',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      ShopButton.accent(
                        onPressed: () => context
                            .read(shopCubitPod.notifier)
                            .startBulkFlow(
                              context.read(bulkOrderDraftCubitPod.notifier),
                            ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(ShopIcons.add_shopping_cart_outlined, size: 18),
                            SizedBox(width: ShopSpacing.xxs),
                            Text('new bulk'),
                          ],
                        ),
                      ),
                      ShopButton(
                        onPressed: () =>
                            context.read(shopCubitPod.notifier).addItemFlow(),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(ShopIcons.add, size: 18),
                            SizedBox(width: ShopSpacing.xxs),
                            Text('add item'),
                          ],
                        ),
                      ),
                      ShopButton(
                        onPressed: () => context
                            .read(shopCubitPod.notifier)
                            .openBulkHistory(),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(ShopIcons.history, size: 18),
                            SizedBox(width: ShopSpacing.xxs),
                            Text('history'),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (activeBulks.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'In progress',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ...activeBulks.map(
                      (b) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: BulkShipmentCard(
                          shipment: b,
                          onTap: () => context
                              .read(shopCubitPod.notifier)
                              .openBulkShipment(b.id),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  SearchField(
                    query: shopState.searchQuery,
                    onChanged: (v) =>
                        context.read(shopCubitPod.notifier).setSearchQuery(v),
                  ),
                  if (all.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    _StockFilterChips(
                      filter: _filter,
                      lowCount: lowCount,
                      outCount: outCount,
                      onChanged: (f) => setState(() => _filter = f),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _stockFilterHint(all.length, items.length),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (all.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(),
            )
          else if (items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: shopState.searchQuery.isNotEmpty
                  ? NoSearchResults(
                      query: shopState.searchQuery,
                      onClear: () => context
                          .read(shopCubitPod.notifier)
                          .setSearchQuery(''),
                    )
                  : _FilteredEmptyStock(
                      filter: _filter,
                      onShowAll: () =>
                          setState(() => _filter = _StockFilter.all),
                    ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                96,
              ),
              sliver: SliverList.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return StockItemTile(
                    item: item,
                    onEdit: () =>
                        context.read(shopCubitPod.notifier).editItemFlow(item),
                    onRestock: () => context
                        .read(shopCubitPod.notifier)
                        .restockItemFlow(item),
                    onDelete: () => context
                        .read(shopCubitPod.notifier)
                        .deleteItemFlow(item),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  List<ShopItem> _applyStockFilter(List<ShopItem> items) {
    return switch (_filter) {
      _StockFilter.all => items,
      _StockFilter.low =>
        items.where((i) => i.inStock && i.quantity <= 3).toList(),
      _StockFilter.out => items.where((i) => !i.inStock).toList(),
    };
  }

  String _stockFilterHint(int total, int visible) {
    if (_filter == _StockFilter.all && visible == total) {
      return 'List view for portrait — Buy or Edit on each row.';
    }
    final name = switch (_filter) {
      _StockFilter.all => 'items',
      _StockFilter.low => 'low-stock items',
      _StockFilter.out => 'out-of-stock items',
    };
    return 'Showing $visible $name';
  }
}

class _StockFilterChips extends StatelessWidget {
  const _StockFilterChips({
    required this.filter,
    required this.lowCount,
    required this.outCount,
    required this.onChanged,
  });

  final _StockFilter filter;
  final int lowCount;
  final int outCount;
  final ValueChanged<_StockFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (value, label) in [
          (_StockFilter.all, 'all'),
          (_StockFilter.low, 'low ($lowCount)'),
          (_StockFilter.out, 'out ($outCount)'),
        ])
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: ShopSpacing.xs),
              child: value == filter
                  ? ShopButton.accent(
                      onPressed: () => onChanged(value),
                      child: Text(label),
                    )
                  : ShopButton(
                      onPressed: () => onChanged(value),
                      child: Text(label),
                    ),
            ),
          ),
      ],
    );
  }
}

class _FilteredEmptyStock extends StatelessWidget {
  const _FilteredEmptyStock({
    required this.filter,
    required this.onShowAll,
  });

  final _StockFilter filter;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final message = switch (filter) {
      _StockFilter.low => 'No low-stock items — shelves look healthy.',
      _StockFilter.out => 'Nothing is out of stock right now.',
      _StockFilter.all => '',
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              ShopIcons.check_circle_outline,
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            ShopButton(
              onPressed: onShowAll,
              child: const Text('Show all inventory'),
            ),
          ],
        ),
      ),
    );
  }
}
