/// "Sell" screen: portrait list rows with a compact floor counter.
library;

import 'package:flutter_pod/flutter_pod.dart';
import 'package:shop/business/shop_pods.dart';
import 'package:shop/ui/shop_ui.dart';
import 'package:shop/business/states/shop_state.dart';

import '../../models/shop_item_model.dart';
import '../../ui/format.dart';
import '../../ui/spacing.dart';
import '../widgets/app_back_button.dart';
import '../widgets/empty_views.dart';
import '../widgets/search_field.dart';
import '../widgets/sell_cart_bar.dart';
import '../widgets/sell_item_tile.dart';

enum _SellScope { ready, all }

class SellScreen extends StatefulWidget {
  const SellScreen({
    super.key,
    required this.onGoToStock,
    this.embedded = false,
  });

  final VoidCallback onGoToStock;

  /// When true, omit [Scaffold] so the screen can live inside a panorama column.
  final bool embedded;

  @override
  State<SellScreen> createState() => _SellScreenState();
}

class _SellScreenState extends State<SellScreen> {
  _SellScope _scope = _SellScope.ready;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final scheme = theme.colorScheme;
    final shopState = context.watch(shopCubitPod);
    final all = shopState.items;
    final items = _visibleItems(shopState);
    final inStock = all.where((i) => i.inStock);
    final readyCount = inStock.length;
    final floorUnits = inStock.fold<int>(0, (sum, i) => sum + i.quantity);
    final floorRetail = inStock.fold<double>(
      0,
      (sum, i) => sum + i.price * i.quantity,
    );

    final body = ShopRefreshIndicator(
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
                  if (all.isNotEmpty) ...[
                    _SellCounterHeader(
                      readySkus: readyCount,
                      floorUnits: floorUnits,
                      floorRetail: floorRetail,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  SearchField(
                    query: _query,
                    hintText: 'find something to sell\u2026',
                    onChanged: (value) => setState(() => _query = value),
                  ),
                  if (all.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        _scope == _SellScope.ready
                            ? ShopButton.accent(
                                onPressed: () => setState(
                                  () => _scope = _SellScope.ready,
                                ),
                                style: const ShopButtonStyle(
                                  minimumSize: Size(0, 32),
                                ),
                                child: Text('Ready ($readyCount)'),
                              )
                            : ShopButton(
                                onPressed: () => setState(
                                  () => _scope = _SellScope.ready,
                                ),
                                style: const ShopButtonStyle(
                                  minimumSize: Size(0, 32),
                                ),
                                child: Text('Ready ($readyCount)'),
                              ),
                        _scope == _SellScope.all
                            ? ShopButton.accent(
                                onPressed: () =>
                                    setState(() => _scope = _SellScope.all),
                                style: const ShopButtonStyle(
                                  minimumSize: Size(0, 32),
                                ),
                                child: Text('All (${all.length})'),
                              )
                            : ShopButton(
                                onPressed: () =>
                                    setState(() => _scope = _SellScope.all),
                                style: const ShopButtonStyle(
                                  minimumSize: Size(0, 32),
                                ),
                                child: Text('All (${all.length})'),
                              ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _sellHint(items.length, readyCount),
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
            SliverFillRemaining(
              hasScrollBody: false,
              child: _SellEmptyState(onGoToStock: widget.onGoToStock),
            )
          else if (items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _query.isNotEmpty
                  ? _SellNoSearch(
                      query: _query,
                      onClear: () => setState(() => _query = ''),
                    )
                  : _SellScopeEmpty(
                      onShowAll: () => setState(() => _scope = _SellScope.all),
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
                  return SellItemTile(
                    item: item,
                    onSell: () => context
                        .read(shopCubitPod.notifier)
                        .addToSellCartFlow(
                          item,
                          context.read(sellCartCubitPod.notifier),
                        ),
                    onQuickAdd: item.inStock
                        ? () => context
                              .read(sellCartCubitPod.notifier)
                              .addShopItem(item)
                        : null,
                    onRestock: () => context
                        .read(shopCubitPod.notifier)
                        .restockItemFlow(item),
                  );
                },
              ),
            ),
        ],
      ),
    );

    if (widget.embedded) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: body),
          const SellCartBar(),
        ],
      );
    }

    return ShopPage(
      padding: EdgeInsets.zero,
      scrollable: false,
      leading: const AppBackButton(),
      bottomBar: const SellCartBar(),
      child: body,
    );
  }

  List<ShopItem> _visibleItems(ShopState shopState) {
    var list = shopState.filteredItems;
    final q = _query.toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((i) => i.name.toLowerCase().contains(q)).toList();
    }
    if (_scope == _SellScope.ready) {
      list = list.where((i) => i.inStock).toList();
    } else {
      final inStock = <ShopItem>[];
      final out = <ShopItem>[];
      for (final item in list) {
        (item.inStock ? inStock : out).add(item);
      }
      list = [...inStock, ...out];
    }
    return list;
  }

  String _sellHint(int visible, int ready) {
    if (_scope == _SellScope.ready) {
      return visible == 0
          ? 'Nothing on the floor — show all or restock.'
          : 'Tap row for +1 at list · Sell to negotiate · Review when ready.';
    }
    return 'In-stock rows first · tap to sell or restock.';
  }
}

class _SellCounterHeader extends StatelessWidget {
  const _SellCounterHeader({
    required this.readySkus,
    required this.floorUnits,
    required this.floorRetail,
  });

  final int readySkus;
  final int floorUnits;
  final double floorRetail;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    const onAccent = MacosColors.white;

    return ColoredBox(
      color: ShopColors.cyan,
      child: Padding(
        padding: AppSpacing.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(ShopIcons.point_of_sale_outlined, color: onAccent),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'on the floor',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: onAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$readySkus',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w200,
                    color: onAccent,
                    height: 1,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'sku${readySkus == 1 ? '' : 's'} · $floorUnits units',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: onAccent.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                Format.money(floorRetail),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: onAccent,
                ),
              ),
            ),
            Text(
              'list value on hand',
              style: theme.textTheme.bodySmall?.copyWith(
                color: onAccent.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SellEmptyState extends StatelessWidget {
  const _SellEmptyState({required this.onGoToStock});

  final VoidCallback onGoToStock;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          EmptyStateBadge(
            icon: ShopIcons.point_of_sale,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Floor is empty',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Stock in from Buy bulk, then add items to a sale here.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          ShopButton.accent(
            onPressed: onGoToStock,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(ShopIcons.inventory_2_outlined, size: 18),
                SizedBox(width: ShopSpacing.xxs),
                Text('Go to inventory'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SellNoSearch extends StatelessWidget {
  const _SellNoSearch({required this.query, required this.onClear});

  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            EmptyStateBadge(
              icon: ShopIcons.search_off,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'No matches',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Nothing matches “$query”.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            ShopButton(
              onPressed: onClear,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(ShopIcons.clear),
                  SizedBox(width: AppSpacing.xs),
                  Text('Clear search'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SellScopeEmpty extends StatelessWidget {
  const _SellScopeEmpty({required this.onShowAll});

  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            EmptyStateBadge(
              icon: ShopIcons.remove_shopping_cart_outlined,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Nothing ready to sell',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Restock from Buy bulk, or browse all products.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            ShopButton(
              onPressed: onShowAll,
              child: const Text('Show all products'),
            ),
          ],
        ),
      ),
    );
  }
}
