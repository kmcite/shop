import 'package:flutter_pod/flutter_pod.dart';
import 'package:shop/business/shop_pods.dart';
import 'package:shop/ui/shop_ui.dart';

import '../../ui/format.dart';
import '../../ui/spacing.dart';

/// Sticky checkout bar on the Sell tab while the cart has lines.
class SellCartBar extends StatelessWidget {
  const SellCartBar({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch(sellCartCubitPod);
    if (cart.isEmpty) return const SizedBox.shrink();

    var total = 0.0;
    for (final line in cart.lines) {
      total += line.unitPrice * line.quantity;
    }

    final theme = ShopTheme.of(context);
    return ShopSurface(
      color: theme.colorScheme.surfaceContainerHigh,
      border: Border(top: BorderSide(color: theme.colors.border)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${cart.itemTypeCount} type${cart.itemTypeCount == 1 ? '' : 's'} · ${cart.unitCount} units',
                    style: ShopTheme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    Format.money(total),
                    style: ShopTheme.of(context).textTheme.bodyMedium?.copyWith(
                      color: ShopTheme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            ShopButton.accent(
              onPressed: () => context
                  .read(shopCubitPod.notifier)
                  .completeSellCartFlow(
                    context.read(sellCartCubitPod.notifier),
                  ),
              style: const ShopButtonStyle(minimumSize: Size(0, 44)),
              child: const Text('Review & sell'),
            ),
          ],
        ),
      ),
    );
  }
}
