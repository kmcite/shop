/// App shell: portrait bottom navigation across main shop screens.
library;

import 'package:shop/ui/shop_ui.dart';

import '../customers/customers_screen.dart';
import '../sales/sales_screen.dart';
import '../sell/sell_screen.dart';
import '../settings/settings_screen.dart';
import '../stock/stock_screen.dart';

enum ShopHomeTab { buyBulk, sell, sales, customers, settings }

class ShopHomeScreen extends StatefulWidget {
  const ShopHomeScreen({super.key});

  @override
  State<ShopHomeScreen> createState() => _ShopHomeScreenState();
}

class _ShopHomeScreenState extends State<ShopHomeScreen> {
  ShopHomeTab _tab = ShopHomeTab.buyBulk;

  static const _titles = {
    ShopHomeTab.buyBulk: 'buy bulk',
    ShopHomeTab.sell: 'sell',
    ShopHomeTab.sales: 'sales',
    ShopHomeTab.customers: 'customers',
    ShopHomeTab.settings: 'settings',
  };

  void _goTo(ShopHomeTab tab) {
    if (_tab == tab) return;
    setState(() => _tab = tab);
  }

  void _goToIndex(int index) => _goTo(ShopHomeTab.values[index]);

  @override
  Widget build(BuildContext context) {
    final shopTheme = ShopTheme.of(context);

    return ShopPage(
      scrollable: false,
      padding: EdgeInsets.zero,
      safeArea: false,
      bottomBar: ShopBottomNavBar(
        selectedIndex: _tab.index,
        onSelect: _goToIndex,
        destinations: const [
          ShopBottomNavDestination(
            icon: ShopIcons.inventory_2_outlined,
            label: 'bulk',
          ),
          ShopBottomNavDestination(
            icon: ShopIcons.point_of_sale_outlined,
            label: 'sell',
          ),
          ShopBottomNavDestination(
            icon: ShopIcons.receipt_long_outlined,
            label: 'sales',
          ),
          ShopBottomNavDestination(
            icon: ShopIcons.people_outline,
            label: 'customers',
          ),
          ShopBottomNavDestination(
            icon: ShopIcons.settings_outlined,
            label: 'settings',
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                ShopSpacing.lg,
                ShopSpacing.sm,
                ShopSpacing.lg,
                ShopSpacing.xs,
              ),
              child: Text(
                _titles[_tab]!,
                style: shopTheme.typography.header.copyWith(
                  fontWeight: FontWeight.w200,
                ),
              ),
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _tab.index,
              children: [
                const StockScreen(),
                SellScreen(
                  embedded: true,
                  onGoToStock: () => _goTo(ShopHomeTab.buyBulk),
                ),
                const SalesScreen(),
                const CustomersScreen(),
                const SettingsScreen(embedded: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
