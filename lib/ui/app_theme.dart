import 'package:shop/ui/shop_ui.dart';

/// Builds the app's [ShopThemeData] for the requested brightness.
ShopThemeData buildShopTheme(
  Brightness brightness, {
  Color accentColor = ShopColors.cyan,
}) {
  return brightness == Brightness.dark
      ? ShopThemeData.dark(accentColor: accentColor)
      : ShopThemeData.light(accentColor: accentColor);
}
