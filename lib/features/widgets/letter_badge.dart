import 'package:shop/ui/shop_ui.dart';

/// Square accent badge showing the first letter of [name].
class LetterBadge extends StatelessWidget {
  const LetterBadge(this.name, {super.key, this.size = 36});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final shopTheme = ShopTheme.of(context);
    final trimmed = name.trim();
    final letter = trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();
    return Container(
      width: size,
      height: size,
      color: shopTheme.colors.accent,
      alignment: Alignment.center,
      child: Text(
        letter,
        style: TextStyle(
          color: shopTheme.colors.onAccent,
          fontWeight: FontWeight.w600,
          fontSize: size * 0.38,
          height: 1,
        ),
      ),
    );
  }
}
