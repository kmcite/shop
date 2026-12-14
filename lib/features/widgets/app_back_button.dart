import 'package:shop/ui/shop_ui.dart';

/// Standard "back" affordance for [ShopPage.leading] on pushed screens.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: ShopSpacing.xs),
      child: ShopIconButton(
        icon: const Icon(ShopIcons.arrow_back, size: 20),
        semanticLabel: 'Back',
        onPressed: () => Navigator.of(context).maybePop(),
        style: const ShopButtonStyle(
          minimumSize: Size.square(40),
          padding: EdgeInsets.zero,
        ),
      ),
    );
  }
}
