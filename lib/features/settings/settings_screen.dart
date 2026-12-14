import 'package:flutter_pod/flutter_pod.dart';
import 'package:shop/business/shop_pods.dart';
import 'package:shop/ui/shop_ui.dart';

import '../widgets/app_back_button.dart';

Route<void> createSettingsRoute(BuildContext context) {
  return ShopPageRoute(
    context: context,
    builder: (_) => const SettingsScreen(),
  );
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, this.embedded = false});

  /// When true, omit [Scaffold]/[AppBar] — used inside the home tab shell.
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final shopTheme = ShopTheme.of(context);
    final scheme = theme.colorScheme;
    final shopState = context.watch(shopCubitPod);
    final isDark = theme.brightness == Brightness.dark;

    final modeLabel = switch (shopState.themeMode) {
      ShopThemeMode.system => 'system',
      ShopThemeMode.light => 'light',
      ShopThemeMode.dark => 'dark',
    };

    final body = ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            ShopSpacing.lg,
            ShopSpacing.md,
            ShopSpacing.lg,
            ShopSpacing.xs,
          ),
          child: Text(
            'appearance',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: shopTheme.colors.mutedForeground,
              fontWeight: FontWeight.w300,
            ),
          ),
        ),
        ShopListTile(
          leading: Icon(
            isDark ? ShopIcons.dark_mode : ShopIcons.light_mode_outlined,
            color: ShopColors.cyan,
            size: 22,
          ),
          title: const Text('dark mode'),
          subtitle: Text(modeLabel),
          trailing: ShopToggleSwitch(
            value: isDark,
            onChanged: (value) => context
                .read(shopCubitPod.notifier)
                .setThemeMode(
                  value ? ShopThemeMode.dark : ShopThemeMode.light,
                ),
          ),
          onPressed: () => context
              .read(shopCubitPod.notifier)
              .setThemeMode(
                isDark ? ShopThemeMode.light : ShopThemeMode.dark,
              ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            ShopSpacing.lg,
            ShopSpacing.md,
            ShopSpacing.lg,
            ShopSpacing.xs,
          ),
          child: Text(
            'data',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: shopTheme.colors.mutedForeground,
              fontWeight: FontWeight.w300,
            ),
          ),
        ),
        ShopListTile(
          leading: Icon(
            ShopIcons.receipt_long_outlined,
            color: scheme.error,
            size: 22,
          ),
          title: const Text('clear all sales'),
          subtitle: Text(
            shopState.sales.isEmpty
                ? 'no sales recorded'
                : '${shopState.sales.length} sale'
                      '${shopState.sales.length == 1 ? '' : 's'} on device',
          ),
          onPressed: shopState.sales.isEmpty
              ? null
              : () => context.read(shopCubitPod.notifier).clearAllSalesFlow(),
        ),
        const ShopDivider(height: 1),
        ShopListTile(
          leading: Icon(
            ShopIcons.inventory_2_outlined,
            color: scheme.error,
            size: 22,
          ),
          title: const Text('clear all inventory'),
          subtitle: Text(
            shopState.items.isEmpty
                ? 'no products in stock'
                : '${shopState.items.length} product'
                      '${shopState.items.length == 1 ? '' : 's'} in stock',
          ),
          onPressed: shopState.items.isEmpty
              ? null
              : () =>
                    context.read(shopCubitPod.notifier).clearAllInventoryFlow(),
        ),
        const ShopDivider(height: 1),
        ShopListTile(
          leading: Icon(
            ShopIcons.local_shipping_outlined,
            color: scheme.error,
            size: 22,
          ),
          title: const Text('clear all bulks'),
          subtitle: Text(
            shopState.bulkShipments.isEmpty
                ? 'no bulk records'
                : '${shopState.bulkShipments.length} bulk'
                      '${shopState.bulkShipments.length == 1 ? '' : 's'} on device',
          ),
          onPressed: shopState.bulkShipments.isEmpty
              ? null
              : () => context.read(shopCubitPod.notifier).clearAllBulksFlow(),
        ),
      ],
    );

    if (embedded) return body;

    return ShopPage(
      title: const Padding(
        padding: EdgeInsets.symmetric(horizontal: ShopSpacing.lg),
        child: Text('settings'),
      ),
      padding: EdgeInsets.zero,
      scrollable: false,
      leading: const AppBackButton(),
      child: body,
    );
  }
}
