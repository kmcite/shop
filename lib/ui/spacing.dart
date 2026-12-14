import 'package:shop/ui/shop_ui.dart';

/// Spacing aligned with [ShopSpacing].
abstract class AppSpacing {
  AppSpacing._();

  static const double xs = ShopSpacing.xxs;
  static const double sm = ShopSpacing.xs;
  static const double md = ShopSpacing.sm;
  static const double lg = ShopSpacing.lg;
  static const double xl = ShopSpacing.lg;
  static const double xxl = ShopSpacing.xl;

  static const EdgeInsets page = EdgeInsets.symmetric(
    horizontal: ShopSpacing.lg,
  );

  static const EdgeInsets sheet = EdgeInsets.fromLTRB(xl, sm, xl, lg);

  static const EdgeInsets card = EdgeInsets.all(ShopSpacing.sm);
}
