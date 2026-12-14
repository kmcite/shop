/// Portrait list row optimized for one-thumb selling.
library;

import 'package:shop/ui/shop_ui.dart';
import 'package:flutter/services.dart';

import '../../models/shop_item_model.dart';
import '../../ui/format.dart';
import '../../ui/item_photo.dart';
import '../../ui/spacing.dart';

class SellItemTile extends StatelessWidget {
  const SellItemTile({
    super.key,
    required this.item,
    required this.onSell,
    required this.onRestock,
    this.onQuickAdd,
  });

  final ShopItem item;
  final VoidCallback onSell;
  final VoidCallback onRestock;
  final VoidCallback? onQuickAdd;

  bool get _canSell => item.inStock;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final scheme = theme.colorScheme;

    return ShopSurface(
      color: _canSell
          ? scheme.surfaceContainerLow
          : scheme.surfaceContainerHigh,
      border: Border.all(color: scheme.outlineVariant),
      clipBehavior: Clip.antiAlias,
      child: ShopTap(
        onTap: () {
          HapticFeedback.lightImpact();
          if (_canSell) {
            onQuickAdd?.call();
          } else {
            onRestock();
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ItemPhotoBadge(item: item, size: 64),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      Format.money(item.price),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _statusLine(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: !_canSell
                            ? scheme.error
                            : item.quantity <= 3
                            ? scheme.tertiary
                            : scheme.onSurfaceVariant,
                        fontWeight: _canSell && item.quantity <= 3
                            ? FontWeight.w600
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ShopSpacing.xs,
                      vertical: ShopSpacing.xxs,
                    ),
                    color: _canSell ? ShopColors.cyan : scheme.errorContainer,
                    child: Text(
                      _canSell ? '×${item.quantity}' : '0',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: _canSell
                            ? MacosColors.white
                            : scheme.onErrorContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _canSell
                      ? ShopButton.accent(
                          onPressed: () {
                            HapticFeedback.mediumImpact();
                            onSell();
                          },
                          style: const ShopButtonStyle(
                            minimumSize: Size(72, 36),
                          ),
                          child: const Text('Add'),
                        )
                      : ShopButton(
                          onPressed: onRestock,
                          style: const ShopButtonStyle(
                            minimumSize: Size(72, 36),
                          ),
                          child: const Text('Stock'),
                        ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _statusLine() {
    if (!_canSell) return 'Out of stock — restock to sell';
    if (item.quantity <= 3) return 'Only ${item.quantity} left';
    return '${item.quantity} on the floor';
  }
}
