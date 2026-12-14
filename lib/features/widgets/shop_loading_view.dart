import 'package:shop/ui/shop_ui.dart';

import '../../ui/spacing.dart';

/// Shown while the scope boots and the shared database connects.
class ShopLoadingView extends StatelessWidget {
  const ShopLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final shopTheme = ShopTheme.of(context);

    return ShopPage(
      scrollable: false,
      padding: EdgeInsets.zero,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                border: Border.all(color: shopTheme.colors.accent, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Icon(
                ShopIcons.storefront_outlined,
                size: 48,
                color: shopTheme.colors.accent,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const SizedBox(
              width: 140,
              child: ShopProgressBar(),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'connecting to database\u2026',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: shopTheme.colors.mutedForeground,
                fontWeight: FontWeight.w300,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
