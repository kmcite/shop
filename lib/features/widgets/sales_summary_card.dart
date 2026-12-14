/// "Sales so far" panel: today's take, all-time revenue, units and profit.
library;

import 'package:flutter_pod/flutter_pod.dart';
import 'package:shop/business/shop_pods.dart';
import 'package:shop/ui/shop_ui.dart';

import '../../ui/format.dart';

class SalesSummaryCard extends StatelessWidget {
  const SalesSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final subtle = ShopTheme.of(context).colors.mutedForeground;
    final sales = context.watch(shopCubitPod).sales;

    final now = DateTime.now();
    var revenue = 0.0;
    var profit = 0.0;
    var units = 0;
    var todayTotal = 0.0;
    var todayCount = 0;

    for (final sale in sales) {
      revenue += sale.total;
      units += sale.quantity;
      final p = sale.profit;
      if (p != null) profit += p;
      final at = sale.soldAt;
      if (at.year == now.year && at.month == now.month && at.day == now.day) {
        todayTotal += sale.total;
        todayCount++;
      }
    }

    return Container(
      color: ShopTheme.of(context).colors.surfaceVariant,
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(ShopIcons.payments_outlined, size: 18, color: subtle),
              const SizedBox(width: ShopSpacing.xs),
              Expanded(
                child: Text(
                  'sales',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ),
              if (sales.isNotEmpty)
                Text(
                  '${sales.length} sale${sales.length == 1 ? '' : 's'}',
                  style: theme.textTheme.bodySmall?.copyWith(color: subtle),
                ),
            ],
          ),
          const SizedBox(height: ShopSpacing.sm),
          if (sales.isEmpty)
            Text(
              'no sales yet — completed sales will add up here.',
              style: theme.textTheme.bodySmall?.copyWith(color: subtle),
            )
          else ...[
            Text(
              Format.money(revenue),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w200,
                color: ShopColors.cyan,
              ),
            ),
            Text(
              'all-time revenue',
              style: theme.textTheme.bodySmall?.copyWith(color: subtle),
            ),
            const SizedBox(height: ShopSpacing.sm),
            const ShopDivider(height: 1),
            const SizedBox(height: ShopSpacing.sm),
            Row(
              children: [
                _SalesStat(
                  label: 'today',
                  value: Format.money(todayTotal),
                  hint: '$todayCount sale${todayCount == 1 ? '' : 's'}',
                ),
                _SalesStat(
                  label: 'units sold',
                  value: '$units',
                ),
                _SalesStat(
                  label: 'est. profit',
                  value: profit != 0 ? Format.money(profit) : '—',
                  tint: profit < 0 ? theme.colorScheme.error : ShopColors.cyan,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SalesStat extends StatelessWidget {
  const _SalesStat({
    required this.label,
    required this.value,
    this.hint,
    this.tint,
  });

  final String label;
  final String value;
  final String? hint;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final subtle = ShopTheme.of(context).colors.mutedForeground;

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(color: subtle),
          ),
          const SizedBox(height: ShopSpacing.xxs),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: tint,
            ),
          ),
          if (hint != null)
            Text(
              hint!,
              style: theme.textTheme.bodySmall?.copyWith(color: subtle),
            ),
        ],
      ),
    );
  }
}
