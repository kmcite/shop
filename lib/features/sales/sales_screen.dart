import 'package:flutter_pod/flutter_pod.dart';
import 'package:shop/business/shop_pods.dart';
import 'package:shop/ui/shop_ui.dart';

import '../../models/sale_model.dart';
import '../../ui/format.dart';
import '../../ui/spacing.dart';
import '../widgets/app_back_button.dart';
import '../widgets/empty_views.dart';
import '../widgets/sales_summary_card.dart';
import '../widgets/search_field.dart';

enum _SalesFilter { all, today, week }

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  _SalesFilter _filter = _SalesFilter.all;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final subtle = ShopTheme.of(context).colors.mutedForeground;
    final allSales = context.watch(shopCubitPod).sales;
    final filtered = _applyFilters(allSales);
    final groups = _groupByDay(filtered);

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
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SalesSummaryCard(),
                  const SizedBox(height: AppSpacing.lg),
                  SearchField(
                    query: _query,
                    onChanged: (value) => setState(() => _query = value.trim()),
                    hintText: 'search sales by item\u2026',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      for (final (value, label, icon) in [
                        (_SalesFilter.all, 'all', ShopIcons.history),
                        (_SalesFilter.today, 'today', ShopIcons.today_outlined),
                        (
                          _SalesFilter.week,
                          '7 days',
                          ShopIcons.date_range_outlined,
                        ),
                      ])
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(
                              right: ShopSpacing.xs,
                            ),
                            child: value == _filter
                                ? ShopButton.accent(
                                    onPressed: () =>
                                        setState(() => _filter = value),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(icon, size: 18),
                                        const SizedBox(
                                          width: ShopSpacing.xxs,
                                        ),
                                        Text(label),
                                      ],
                                    ),
                                  )
                                : ShopButton(
                                    onPressed: () =>
                                        setState(() => _filter = value),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(icon, size: 18),
                                        const SizedBox(
                                          width: ShopSpacing.xxs,
                                        ),
                                        Text(label),
                                      ],
                                    ),
                                  ),
                          ),
                        ),
                    ],
                  ),
                  if (allSales.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _filterSummary(allSales, filtered),
                      style: theme.textTheme.bodySmall?.copyWith(color: subtle),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (allSales.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _SalesEmptyState(),
            )
          else if (filtered.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _NoMatchingSales(
                onClear: () => setState(() {
                  _query = '';
                  _filter = _SalesFilter.all;
                }),
              ),
            )
          else
            ...groups.expand((group) sync* {
              yield SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                sliver: SliverToBoxAdapter(
                  child: _DaySectionHeader(
                    label: group.label,
                    saleCount: group.sales.length,
                    dayTotal: group.sales.fold<double>(
                      0,
                      (sum, s) => sum + s.total,
                    ),
                  ),
                ),
              );
              yield SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _SaleTile(sale: group.sales[index]),
                    childCount: group.sales.length,
                  ),
                ),
              );
            }),
          const SliverPadding(padding: EdgeInsets.only(bottom: 96)),
        ],
      ),
    );
  }

  List<ShopSale> _applyFilters(List<ShopSale> sales) {
    final now = DateTime.now();
    final q = _query.toLowerCase();

    return sales.where((sale) {
      if (q.isNotEmpty &&
          !sale.lines.any((l) => l.itemName.toLowerCase().contains(q))) {
        return false;
      }
      final at = sale.soldAt.toLocal();
      switch (_filter) {
        case _SalesFilter.all:
          return true;
        case _SalesFilter.today:
          return at.year == now.year &&
              at.month == now.month &&
              at.day == now.day;
        case _SalesFilter.week:
          final cutoff = now.subtract(const Duration(days: 7));
          return !at.isBefore(cutoff);
      }
    }).toList();
  }

  List<({String label, List<ShopSale> sales})> _groupByDay(
    List<ShopSale> sales,
  ) {
    if (sales.isEmpty) return [];
    final now = DateTime.now();
    final map = <String, List<ShopSale>>{};
    final order = <String>[];

    for (final sale in sales) {
      final label = Format.saleDayHeading(sale.soldAt, now);
      if (!map.containsKey(label)) {
        map[label] = [];
        order.add(label);
      }
      map[label]!.add(sale);
    }

    return [
      for (final label in order) (label: label, sales: map[label]!),
    ];
  }

  String _filterSummary(List<ShopSale> all, List<ShopSale> visible) {
    if (_filter == _SalesFilter.all && _query.isEmpty) {
      return 'showing all ${all.length} sale${all.length == 1 ? '' : 's'}';
    }
    final parts = <String>[];
    if (_filter != _SalesFilter.all) {
      parts.add(switch (_filter) {
        _SalesFilter.today => 'today only',
        _SalesFilter.week => 'last 7 days',
        _SalesFilter.all => '',
      });
    }
    if (_query.isNotEmpty) parts.add('matching “$_query”');
    return 'showing ${visible.length} of ${all.length} · ${parts.join(', ')}';
  }
}

class _DaySectionHeader extends StatelessWidget {
  const _DaySectionHeader({
    required this.label,
    required this.saleCount,
    required this.dayTotal,
  });

  final String label;
  final int saleCount;
  final double dayTotal;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final subtle = ShopTheme.of(context).colors.mutedForeground;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Text(
            label.toLowerCase(),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w200,
              color: subtle,
            ),
          ),
        ),
        Text(
          Format.money(dayTotal),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: ShopColors.cyan,
          ),
        ),
        const SizedBox(width: ShopSpacing.xs),
        Text(
          '· $saleCount',
          style: theme.textTheme.bodySmall?.copyWith(color: subtle),
        ),
      ],
    );
  }
}

class _SaleTile extends StatelessWidget {
  const _SaleTile({required this.sale});

  final ShopSale sale;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final subtle = ShopTheme.of(context).colors.mutedForeground;
    final profit = sale.profit;
    final hasDiscount = sale.lines.any(
      (l) => l.listPrice > 0 && l.unitPrice < l.listPrice - 0.001,
    );

    return ShopListTile(
      onPressed: () => Navigator.of(context).push(
        ShopPageRoute(
          context: context,
          builder: (_) => SaleDetailScreen(sale: sale),
        ),
      ),
      leading: Icon(ShopIcons.shopping_bag_outlined, size: 22, color: subtle),
      title: Text(sale.headline),
      subtitle: Text(
        [
          if (sale.isMultiItem)
            sale.lines.map((l) => '${l.itemName} ×${l.quantity}').join(' · '),
          Format.saleClock(sale.soldAt),
        ].whereType<String>().where((s) => s.isNotEmpty).join('\n'),
      ),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            Format.money(sale.total),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sale.isMultiItem
                ? '${sale.lineCount} lines · ${sale.quantity} units'
                : '×${sale.quantity} · ${Format.money(sale.unitPrice)}',
            style: theme.textTheme.labelMedium?.copyWith(color: subtle),
          ),
          if (hasDiscount || profit != null) ...[
            const SizedBox(height: ShopSpacing.xxs),
            Wrap(
              spacing: ShopSpacing.xs,
              runSpacing: 2,
              alignment: WrapAlignment.end,
              children: [
                if (hasDiscount)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        ShopIcons.local_offer_outlined,
                        size: 14,
                        color: subtle,
                      ),
                      const SizedBox(width: ShopSpacing.xxs),
                      Text(
                        'below list',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: subtle,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                if (profit != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        ShopIcons.trending_up,
                        size: 14,
                        color: profit >= 0
                            ? ShopTheme.of(context).colors.accent
                            : ShopTheme.of(context).colors.error,
                      ),
                      const SizedBox(width: ShopSpacing.xxs),
                      Text(
                        '${profit >= 0 ? '+' : ''}${Format.money(profit)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: profit >= 0
                              ? ShopTheme.of(context).colors.accent
                              : ShopTheme.of(context).colors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class SaleDetailScreen extends StatelessWidget {
  const SaleDetailScreen({super.key, required this.sale});

  final ShopSale sale;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final profit = sale.profit;
    final title = (sale.isMultiItem ? 'multi-item sale' : sale.headline)
        .toLowerCase();

    return ShopPage(
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ShopSpacing.lg),
        child: Text(title),
      ),
      padding: EdgeInsets.zero,
      scrollable: false,
      leading: const AppBackButton(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.xxl,
        ),
        children: [
          _DetailRow(label: 'when', value: sale.soldAt.toLocal().toString()),
          if (sale.isMultiItem)
            ...sale.lines.map(
              (l) => _DetailRow(
                label: l.itemName.toLowerCase(),
                value:
                    '×${l.quantity} @ ${Format.money(l.unitPrice)} = ${Format.money(l.total)}',
              ),
            )
          else ...[
            _DetailRow(
              label: 'quantity',
              value: '${sale.quantity} unit${sale.quantity == 1 ? '' : 's'}',
            ),
            _DetailRow(
              label: 'unit price',
              value: Format.money(sale.unitPrice),
            ),
            if (sale.listPrice > 0)
              _DetailRow(
                label: 'list price',
                value: Format.money(sale.listPrice),
              ),
          ],
          _DetailRow(label: 'total', value: Format.money(sale.total)),
          if (profit != null)
            _DetailRow(
              label: 'est. profit',
              value: Format.money(profit),
              valueColor: profit >= 0
                  ? ShopColors.cyan
                  : theme.colorScheme.error,
            ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final subtle = ShopTheme.of(context).colors.mutedForeground;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(color: subtle),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _SalesEmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final subtle = ShopTheme.of(context).colors.mutedForeground;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          EmptyStateBadge(
            icon: ShopIcons.receipt_long_outlined,
            color: subtle,
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'no sales yet',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w200,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'build a sale on the sell tab, then complete it — '
            'each receipt shows here.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: subtle),
          ),
        ],
      ),
    );
  }
}

class _NoMatchingSales extends StatelessWidget {
  const _NoMatchingSales({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final subtle = ShopTheme.of(context).colors.mutedForeground;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            EmptyStateBadge(
              icon: ShopIcons.filter_alt_off_outlined,
              color: subtle,
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'nothing matches',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w300,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'try another time range or clear your search.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: subtle),
            ),
            const SizedBox(height: AppSpacing.xl),
            ShopButton(
              onPressed: onClear,
              child: const Text('reset filters'),
            ),
          ],
        ),
      ),
    );
  }
}
