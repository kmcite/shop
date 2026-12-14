/// App UI layer backed by `macos_ui` and Flutter framework widgets only.
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:macos_ui/macos_ui.dart';
// ignore: implementation_imports
import 'package:macos_ui/src/library.dart' show CupertinoIcons;

export 'package:flutter/gestures.dart';
export 'package:flutter/painting.dart';
export 'package:flutter/services.dart';
export 'package:flutter/widgets.dart';
export 'package:macos_ui/macos_ui.dart';
// ignore: implementation_imports
export 'package:macos_ui/src/library.dart' show CupertinoIcons, ThemeMode;

/// macOS-aligned spacing scale retained for compact shop layouts.
abstract final class ShopSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 40;
}

/// Flat accent palette used by the shop's custom widgets.
abstract final class ShopColors {
  static const Color lime = Color(0xFFA4C400);
  static const Color green = Color(0xFF60A917);
  static const Color emerald = Color(0xFF008A00);
  static const Color teal = Color(0xFF00ABA9);
  static const Color cyan = Color(0xFF1BA1E2);
  static const Color cobalt = Color(0xFF0050EF);
  static const Color indigo = Color(0xFF6A00FF);
  static const Color violet = Color(0xFFAA00FF);
  static const Color pink = Color(0xFFF472D0);
  static const Color magenta = Color(0xFFD80073);
  static const Color crimson = Color(0xFFA20025);
  static const Color red = Color(0xFFE51400);
  static const Color orange = Color(0xFFFA6800);
  static const Color amber = Color(0xFFF0A30A);
  static const Color yellow = Color(0xFFE3C800);
  static const Color brown = Color(0xFF825A2C);
  static const Color olive = Color(0xFF6D8764);
  static const Color steel = Color(0xFF647687);
  static const Color mauve = Color(0xFF76608A);
  static const Color taupe = Color(0xFF87794E);
}

/// Theme preference used by shop state and settings.
enum ShopThemeMode { system, light, dark }

/// Resolved color tokens consumed by shop widgets.
@immutable
class ShopColorScheme {
  const ShopColorScheme({
    required this.accent,
    required this.onAccent,
    required this.mutedForeground,
    required this.surfaceVariant,
    required this.surface,
    required this.background,
    required this.foreground,
    required this.border,
    required this.error,
    required this.success,
    required this.disabledForeground,
    required this.isDark,
    required this.isHighContrast,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.onError,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
  });

  factory ShopColorScheme.light({Color accent = ShopColors.cyan}) {
    return ShopColorScheme._(
      accent: accent,
      isDark: false,
      background: const Color(0xFFF7F7F7),
      foreground: const Color(0xFF1B1B1B),
      muted: const Color(0xFF6E6E6E),
      surface: const Color(0xFFFFFFFF),
      surfaceVariant: const Color(0xFFECECEC),
      border: const Color(0xFFB9B9B9),
      error: const Color(0xFFC42B1C),
      success: const Color(0xFF1E7A34),
    );
  }

  factory ShopColorScheme.dark({Color accent = ShopColors.cyan}) {
    return ShopColorScheme._(
      accent: accent,
      isDark: true,
      background: const Color(0xFF1E1E1E),
      foreground: const Color(0xFFF2F2F2),
      muted: const Color(0xFFB8B8B8),
      surface: const Color(0xFF2B2B2B),
      surfaceVariant: const Color(0xFF353535),
      border: const Color(0xFF6E6E6E),
      error: const Color(0xFFFF7A70),
      success: const Color(0xFF7BD88F),
    );
  }

  ShopColorScheme._({
    required Color accent,
    required bool isDark,
    required Color background,
    required Color foreground,
    required Color muted,
    required Color surface,
    required Color surfaceVariant,
    required Color border,
    required Color error,
    required Color success,
  }) : accent = accent,
       onAccent = _onAccent(accent),
       mutedForeground = muted,
       surfaceVariant = surfaceVariant,
       surface = surface,
       background = background,
       foreground = foreground,
       border = border,
       error = error,
       success = success,
       disabledForeground = foreground.withValues(alpha: 0.38),
       isDark = isDark,
       isHighContrast = false,
       primary = accent,
       onPrimary = _onAccent(accent),
       secondary = accent,
       onSecondary = _onAccent(accent),
       onError = _onAccent(error),
       onSurface = foreground,
       onSurfaceVariant = muted,
       outline = border,
       outlineVariant = border.withValues(alpha: 0.55),
       surfaceContainerHigh = surfaceVariant,
       surfaceContainerHighest = surfaceVariant.withValues(alpha: 0.75);

  static Color _onAccent(Color color) {
    final luminance = color.computeLuminance();
    return luminance > 0.55 ? const Color(0xFF111111) : MacosColors.white;
  }

  final Color accent;
  final Color onAccent;
  final Color mutedForeground;
  final Color surfaceVariant;
  final Color surface;
  final Color background;
  final Color foreground;
  final Color border;
  final Color error;
  final Color success;
  final Color disabledForeground;
  final bool isDark;
  final bool isHighContrast;
  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color onSecondary;
  final Color onError;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color outline;
  final Color outlineVariant;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;

  Color get onInverseSurface => isDark ? foreground : background;
  Color get inverseSurface => isDark ? foreground : background;
  Color get surfaceContainerLow => surfaceVariant.withValues(alpha: 0.55);
  Color get errorContainer => error.withValues(alpha: 0.12);
  Color get onErrorContainer => error;
  Color get tertiary => accent;
  Color get tertiaryContainer => accent.withValues(alpha: 0.18);
  Color get onTertiaryContainer => accent;
  Color get primaryContainer => accent.withValues(alpha: 0.18);
  Color get onPrimaryContainer => accent;
}

typedef ColorScheme = ShopColorScheme;

/// Text styles used throughout shop screens.
@immutable
class ShopTypography {
  const ShopTypography({
    required this.hero,
    required this.header,
    required this.subheader,
    required this.title,
    required this.body,
    required this.bodyStrong,
    required this.caption,
    required this.button,
    required this.tileTitle,
  });

  factory ShopTypography.fromColors(ShopColorScheme colors) {
    final base = TextStyle(
      color: colors.foreground,
      fontFamily: '.AppleSystemUIFont',
      fontWeight: FontWeight.w400,
      height: 1.25,
    );
    return ShopTypography(
      hero: base.copyWith(fontSize: 34, fontWeight: FontWeight.w300),
      header: base.copyWith(fontSize: 24, fontWeight: FontWeight.w300),
      subheader: base.copyWith(fontSize: 18, fontWeight: FontWeight.w300),
      title: base.copyWith(fontSize: 15, fontWeight: FontWeight.w500),
      body: base.copyWith(fontSize: 13, height: 1.35),
      bodyStrong: base.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
      caption: base.copyWith(
        color: colors.mutedForeground,
        fontSize: 11,
        height: 1.35,
      ),
      button: base.copyWith(fontSize: 13, fontWeight: FontWeight.w500),
      tileTitle: base.copyWith(fontSize: 13, fontWeight: FontWeight.w500),
    );
  }

  final TextStyle hero;
  final TextStyle header;
  final TextStyle subheader;
  final TextStyle title;
  final TextStyle body;
  final TextStyle bodyStrong;
  final TextStyle caption;
  final TextStyle button;
  final TextStyle tileTitle;
}

/// Text theme facade backed by [ShopTypography].
@immutable
class ShopTextTheme {
  const ShopTextTheme(this.typography);

  final ShopTypography typography;

  TextStyle? get displayLarge => typography.hero;
  TextStyle? get displayMedium => typography.header;
  TextStyle? get displaySmall => typography.header;
  TextStyle? get headlineLarge => typography.header;
  TextStyle? get headlineMedium => typography.subheader;
  TextStyle? get headlineSmall => typography.subheader;
  TextStyle? get titleLarge => typography.title;
  TextStyle? get titleMedium => typography.bodyStrong;
  TextStyle? get titleSmall => typography.bodyStrong;
  TextStyle? get bodyLarge => typography.body;
  TextStyle? get bodyMedium => typography.body;
  TextStyle? get bodySmall => typography.caption;
  TextStyle? get labelLarge => typography.button;
  TextStyle? get labelMedium => typography.caption;
  TextStyle? get labelSmall => typography.caption;
}

/// Complete shop theme data bridged into [MacosThemeData].
@immutable
class ShopThemeData {
  ShopThemeData({
    required this.colors,
    ShopTypography? typography,
  }) : typography = typography ?? ShopTypography.fromColors(colors);

  factory ShopThemeData.light({Color accentColor = ShopColors.cyan}) {
    final colors = ShopColorScheme.light(accent: accentColor);
    return ShopThemeData(colors: colors);
  }

  factory ShopThemeData.dark({Color accentColor = ShopColors.cyan}) {
    final colors = ShopColorScheme.dark(accent: accentColor);
    return ShopThemeData(colors: colors);
  }

  final ShopColorScheme colors;
  final ShopTypography typography;
  ShopTextTheme get textTheme => ShopTextTheme(typography);
  ShopColorScheme get colorScheme => colors;
  Brightness get brightness =>
      colors.isDark ? Brightness.dark : Brightness.light;

  MacosThemeData toMacosTheme() {
    return MacosThemeData(
      brightness: brightness,
      primaryColor: colors.accent,
      canvasColor: colors.background,
      dividerColor: colors.border,
      accentColor: AccentColor.blue,
      typography: MacosTypography(color: colors.foreground),
    );
  }
}

class _InheritedShopTheme extends InheritedWidget {
  const _InheritedShopTheme({required this.data, required super.child});

  final ShopThemeData data;

  @override
  bool updateShouldNotify(_InheritedShopTheme oldWidget) =>
      data.colors.isDark != oldWidget.data.colors.isDark;
}

/// Shop theme scope that also provides native macOS theme tokens.
class ShopTheme extends StatelessWidget {
  const ShopTheme({super.key, required this.data, required this.child});

  final ShopThemeData data;
  final Widget child;

  static ShopThemeData of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<_InheritedShopTheme>()
            ?.data ??
        ShopThemeData.light();
  }

  @override
  Widget build(BuildContext context) {
    return _InheritedShopTheme(
      data: data,
      child: MacosTheme(
        data: data.toMacosTheme(),
        child: IconTheme(
          data: IconThemeData(color: data.colors.foreground, size: 18),
          child: DefaultTextStyle(
            style: data.typography.body,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Visual style retained for compatibility with existing call sites.
@immutable
class ShopButtonStyle {
  const ShopButtonStyle({
    this.minimumSize,
    this.padding,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.borderWidth,
    this.textStyle,
  });

  final Size? minimumSize;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final double? borderWidth;
  final TextStyle? textStyle;
}

enum ShopButtonVariant { standard, accent }

class ShopButton extends StatelessWidget {
  const ShopButton({
    required this.child,
    required this.onPressed,
    this.variant = ShopButtonVariant.standard,
    this.style,
    this.autofocus = false,
    this.focusNode,
    this.semanticLabel,
    super.key,
  });

  const ShopButton.accent({
    required this.child,
    required this.onPressed,
    this.style,
    this.autofocus = false,
    this.focusNode,
    this.semanticLabel,
    super.key,
  }) : variant = ShopButtonVariant.accent;

  final Widget child;
  final VoidCallback? onPressed;
  final ShopButtonVariant variant;
  final ShopButtonStyle? style;
  final bool autofocus;
  final FocusNode? focusNode;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final minimum = style?.minimumSize;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: minimum?.width ?? 0,
        minHeight: minimum?.height ?? 0,
      ),
      child: PushButton(
        controlSize: ControlSize.large,
        padding:
            style?.padding ??
            const EdgeInsets.symmetric(horizontal: ShopSpacing.sm, vertical: 7),
        color: variant == ShopButtonVariant.accent
            ? theme.colors.accent
            : style?.backgroundColor,
        disabledColor: theme.colors.surfaceVariant,
        secondary: variant == ShopButtonVariant.standard,
        onPressed: onPressed,
        semanticLabel: semanticLabel,
        mouseCursor: SystemMouseCursors.click,
        child: DefaultTextStyle.merge(
          style:
              style?.textStyle ??
              theme.typography.button.copyWith(
                color: variant == ShopButtonVariant.accent
                    ? theme.colors.onAccent
                    : theme.colors.foreground,
              ),
          child: IconTheme.merge(
            data: IconThemeData(
              color: variant == ShopButtonVariant.accent
                  ? theme.colors.onAccent
                  : theme.colors.foreground,
            ),
            child: Center(widthFactor: 1, heightFactor: 1, child: child),
          ),
        ),
      ),
    );
  }
}

class ShopIconButton extends StatelessWidget {
  const ShopIconButton({
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.variant = ShopButtonVariant.standard,
    this.style,
    this.autofocus = false,
    this.focusNode,
    super.key,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final ShopButtonVariant variant;
  final ShopButtonStyle? style;
  final bool autofocus;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final minimum = style?.minimumSize ?? const Size.square(32);
    final size = Size(
      minimum.width <= 0 ? 32 : minimum.width,
      minimum.height <= 0 ? 32 : minimum.height,
    );
    return MacosIconButton(
      icon: IconTheme.merge(
        data: IconThemeData(
          color: variant == ShopButtonVariant.accent
              ? theme.colors.onAccent
              : theme.colors.foreground,
        ),
        child: icon,
      ),
      semanticLabel: semanticLabel,
      onPressed: onPressed,
      backgroundColor: variant == ShopButtonVariant.accent
          ? theme.colors.accent
          : style?.backgroundColor ?? MacosColors.transparent,
      hoverColor: theme.colors.surfaceVariant,
      disabledColor: theme.colors.surfaceVariant,
      boxConstraints: BoxConstraints.tight(size),
      padding: style?.padding ?? const EdgeInsets.all(6),
      mouseCursor: SystemMouseCursors.click,
    );
  }
}

/// Page surface with macOS chrome and scrollable content, laid out for
/// portrait phone screens: a compact header, safe-area aware padding, and
/// an optional pinned bottom bar.
class ShopPage extends StatelessWidget {
  const ShopPage({
    required this.child,
    this.title,
    this.leading,
    this.actions = const <Widget>[],
    this.padding = const EdgeInsets.all(ShopSpacing.md),
    this.scrollable = true,
    this.safeArea = true,
    this.bottomBar,
    super.key,
  });

  final Widget child;
  final Widget? title;
  final Widget? leading;
  final List<Widget> actions;
  final EdgeInsetsGeometry padding;
  final bool scrollable;
  final bool safeArea;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    Widget contents = Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (leading != null || title != null || actions.isNotEmpty) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (leading != null) ...[
                  leading!,
                  if (title != null) const SizedBox(width: ShopSpacing.xs),
                ],
                if (title != null)
                  Expanded(
                    child: DefaultTextStyle.merge(
                      style: theme.typography.header,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                      child: title!,
                    ),
                  )
                else
                  const Spacer(),
                if (actions.isNotEmpty) ...[
                  const SizedBox(width: ShopSpacing.sm),
                  Wrap(spacing: ShopSpacing.xs, children: actions),
                ],
              ],
            ),
            const SizedBox(height: ShopSpacing.md),
          ],
          if (scrollable)
            Expanded(child: SingleChildScrollView(child: child))
          else
            Expanded(child: child),
        ],
      ),
    );
    if (safeArea) {
      contents = SafeArea(bottom: bottomBar == null, child: contents);
    }
    if (bottomBar != null) {
      Widget bar = bottomBar!;
      if (safeArea) bar = SafeArea(top: false, child: bar);
      contents = Column(
        children: [
          Expanded(child: contents),
          bar,
        ],
      );
    }
    if (keyboardInset > 0) {
      contents = Padding(
        padding: EdgeInsets.only(bottom: keyboardInset),
        child: contents,
      );
    }
    return ColoredBox(color: theme.colors.background, child: contents);
  }
}

/// Portrait push transition for shop pages: slides in from the trailing
/// edge with a short fade, matching mobile navigation conventions.
class ShopPageRoute<T> extends PageRouteBuilder<T> {
  ShopPageRoute({
    required BuildContext context,
    required WidgetBuilder builder,
    RouteSettings? settings,
    bool fullscreenDialog = false,
  }) : super(
         settings: settings,
         transitionDuration: const Duration(milliseconds: 300),
         reverseTransitionDuration: const Duration(milliseconds: 250),
         pageBuilder: (context, animation, secondaryAnimation) =>
             builder(context),
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           final curved = CurvedAnimation(
             parent: animation,
             curve: Curves.easeOutCubic,
             reverseCurve: Curves.easeInCubic,
           );
           return FadeTransition(
             opacity: curved,
             child: SlideTransition(
               position: Tween<Offset>(
                 begin: const Offset(1, 0),
                 end: Offset.zero,
               ).animate(curved),
               child: child,
             ),
           );
         },
       );
}

/// One destination in a [ShopBottomNavBar].
class ShopBottomNavDestination {
  const ShopBottomNavDestination({
    required this.icon,
    required this.label,
    this.semanticLabel,
  });

  final IconData icon;
  final String label;
  final String? semanticLabel;
}

/// Portrait bottom navigation bar: equal-width icon-over-label tabs pinned
/// to the bottom of the screen. Selected tab uses the accent color.
class ShopBottomNavBar extends StatelessWidget {
  const ShopBottomNavBar({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelect,
    this.backgroundColor,
    super.key,
  });

  final List<ShopBottomNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final background =
        backgroundColor ??
        (theme.colors.isDark ? MacosColors.black : const Color(0xFFF0F0F0));
    return Container(
      decoration: BoxDecoration(
        color: background,
        border: Border(top: BorderSide(color: theme.colors.border)),
      ),
      height: 60,
      child: Row(
        children: [
          for (var i = 0; i < destinations.length; i++)
            Expanded(
              child: _ShopBottomNavItem(
                destination: destinations[i],
                selected: i == selectedIndex,
                onTap: () => onSelect(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _ShopBottomNavItem extends StatelessWidget {
  const _ShopBottomNavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final ShopBottomNavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final color = selected
        ? theme.colors.accent
        : theme.colors.mutedForeground;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Semantics(
        button: true,
        selected: selected,
        label: destination.semanticLabel ?? destination.label,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(destination.icon, size: 22, color: color),
            const SizedBox(height: 2),
            Text(
              destination.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.typography.caption.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ShopTextFieldStyle {
  const ShopTextFieldStyle({this.textStyle});

  final TextStyle? textStyle;
}

class ShopTextField extends StatefulWidget {
  const ShopTextField({
    this.controller,
    this.initialValue,
    this.focusNode,
    this.label,
    this.placeholder,
    this.prefix,
    this.suffix,
    this.supportingText,
    this.errorText,
    this.style,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.obscureText = false,
    this.obscuringCharacter = '•',
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.autofillHints,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.textAlign = TextAlign.start,
    this.maxLines = 1,
    this.minLines,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.semanticLabel,
    super.key,
  });

  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;
  final Widget? label;
  final String? placeholder;
  final Widget? prefix;
  final Widget? suffix;
  final Widget? supportingText;
  final String? errorText;
  final ShopTextFieldStyle? style;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final bool obscureText;
  final String obscuringCharacter;
  final bool autocorrect;
  final bool enableSuggestions;
  final Iterable<String>? autofillHints;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final TextAlign textAlign;
  final int maxLines;
  final int? minLines;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onEditingComplete;
  final String? semanticLabel;

  @override
  State<ShopTextField> createState() => _ShopTextFieldState();
}

class _ShopTextFieldState extends State<ShopTextField> {
  late TextEditingController _controller;
  late bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller =
        widget.controller ?? TextEditingController(text: widget.initialValue);
  }

  @override
  void didUpdateWidget(covariant ShopTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      if (_ownsController) _controller.dispose();
      _ownsController = widget.controller == null;
      _controller =
          widget.controller ??
          TextEditingController(text: widget.initialValue);
    }
  }

  @override
  void dispose() {
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final field = MacosTextField(
      controller: _controller,
      focusNode: widget.focusNode,
      placeholder: widget.placeholder,
      prefix: widget.prefix,
      suffix: widget.suffix,
      style: widget.style?.textStyle ?? theme.typography.body,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      obscureText: widget.obscureText,
      obscuringCharacter: widget.obscuringCharacter,
      autocorrect: widget.autocorrect,
      enableSuggestions: widget.enableSuggestions,
      autofillHints: widget.autofillHints,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      textAlign: widget.textAlign,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      inputFormatters: widget.inputFormatters,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      enabled: widget.enabled,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          DefaultTextStyle(
            style: theme.typography.caption,
            child: widget.label!,
          ),
          const SizedBox(height: 4),
        ],
        field,
        if (widget.errorText != null) ...[
          const SizedBox(height: 4),
          Text(
            widget.errorText!,
            style: theme.typography.caption.copyWith(color: theme.colors.error),
          ),
        ] else if (widget.supportingText != null) ...[
          const SizedBox(height: 4),
          DefaultTextStyle(
            style: theme.typography.caption,
            child: widget.supportingText!,
          ),
        ],
      ],
    );
  }
}

class ShopListTileStyle {
  const ShopListTileStyle({this.padding, this.minimumHeight});

  final EdgeInsetsGeometry? padding;
  final double? minimumHeight;
}

class ShopListTile extends StatelessWidget {
  const ShopListTile({
    required this.title,
    required this.onPressed,
    this.subtitle,
    this.leading,
    this.trailing,
    this.selected = false,
    this.checked,
    this.style,
    this.autofocus = false,
    this.focusNode,
    this.semanticLabel,
    super.key,
  });

  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onPressed;
  final bool selected;
  final bool? checked;
  final ShopListTileStyle? style;
  final bool autofocus;
  final FocusNode? focusNode;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: MouseRegion(
        cursor: onPressed == null
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        child: Semantics(
          button: onPressed != null,
          selected: selected,
          checked: checked,
          label: semanticLabel,
          child: Container(
            constraints: BoxConstraints(
              minHeight: style?.minimumHeight ?? 52,
            ),
            padding:
                style?.padding ??
                const EdgeInsets.symmetric(
                  horizontal: ShopSpacing.sm,
                  vertical: ShopSpacing.xs,
                ),
            color: selected
                ? theme.colors.surfaceVariant
                : MacosColors.transparent,
            child: Row(
              children: [
                if (leading != null) ...[
                  IconTheme.merge(
                    data: IconThemeData(
                      color: theme.colors.foreground,
                      size: 20,
                    ),
                    child: leading!,
                  ),
                  const SizedBox(width: ShopSpacing.sm),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DefaultTextStyle.merge(
                        style: theme.typography.tileTitle,
                        child: title,
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        DefaultTextStyle.merge(
                          style: theme.typography.caption,
                          child: subtitle!,
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: ShopSpacing.sm),
                  IconTheme.merge(
                    data: IconThemeData(
                      color: theme.colors.foreground,
                      size: 18,
                    ),
                    child: trailing!,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ShopToggleSwitch extends StatelessWidget {
  const ShopToggleSwitch({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    return MacosSwitch(
      value: value,
      onChanged: onChanged,
      size: ControlSize.regular,
      activeColor: theme.colors.accent.toMacosColor(),
    );
  }
}

class ShopNumberBox<T extends num> extends StatefulWidget {
  const ShopNumberBox({
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.smallChange = 1,
    this.largeChange = 10,
    this.allowNull = true,
    this.decimalPlaces = 2,
    this.placeholder,
    this.prefix,
    this.focusNode,
    this.autofocus = false,
    this.enabled = true,
    this.semanticLabel,
    super.key,
  });

  final T? value;
  final ValueChanged<T?>? onChanged;
  final T? min;
  final T? max;
  final num smallChange;
  final num largeChange;
  final bool allowNull;
  final int decimalPlaces;
  final String? placeholder;
  final Widget? prefix;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool enabled;
  final String? semanticLabel;

  @override
  State<ShopNumberBox<T>> createState() => _ShopNumberBoxState<T>();
}

class _ShopNumberBoxState<T extends num> extends State<ShopNumberBox<T>> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _format(widget.value));
  }

  @override
  void didUpdateWidget(covariant ShopNumberBox<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value &&
        _controller.text != _format(widget.value)) {
      _controller.text = _format(widget.value);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String _format(T? value) {
    if (value == null) return '';
    if (T == int || value is int) return value.toInt().toString();
    var text = value.toDouble().toStringAsFixed(widget.decimalPlaces);
    if (text.contains('.')) {
      text = text
          .replaceFirst(RegExp(r'0+$'), '')
          .replaceFirst(RegExp(r'\.$'), '');
    }
    return text;
  }

  T? _parse(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return widget.allowNull ? null : widget.min;
    final parsed = T == int ? int.tryParse(trimmed) : double.tryParse(trimmed);
    if (parsed == null) return null;
    var value = parsed as T;
    final min = widget.min;
    final max = widget.max;
    if (min != null && value < min) value = min;
    if (max != null && value > max) value = max;
    return value;
  }

  void _step(num delta) {
    final current = _parse(_controller.text) ?? widget.value ?? widget.min ?? 0;
    final next = (current + delta).clamp(
      widget.min ?? double.negativeInfinity,
      widget.max ?? double.infinity,
    );
    final typed = T == int ? next.toInt() as T : next.toDouble() as T;
    widget.onChanged?.call(typed);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    return Row(
      children: [
        Expanded(
          child: MacosTextField(
            controller: _controller,
            focusNode: widget.focusNode ?? _focusNode,
            placeholder: widget.placeholder,
            prefix: widget.prefix,
            keyboardType: TextInputType.numberWithOptions(
              decimal: T != int,
              signed: false,
            ),
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                T == int ? RegExp(r'^\d*$') : RegExp(r'^\d*\.?\d*$'),
              ),
            ],
            onChanged: (text) => widget.onChanged?.call(_parse(text)),
            enabled: widget.enabled && widget.onChanged != null,
            textAlign: TextAlign.end,
            style: theme.typography.body,
          ),
        ),
        const SizedBox(width: 4),
        MacosIconButton(
          icon: const MacosIcon(CupertinoIcons.minus, size: 14),
          semanticLabel: 'Decrease',
          onPressed: widget.enabled && widget.onChanged != null
              ? () => _step(-widget.smallChange)
              : null,
          boxConstraints: const BoxConstraints.tightFor(width: 24, height: 24),
          backgroundColor: MacosColors.transparent,
          hoverColor: theme.colors.surfaceVariant,
        ),
        const SizedBox(width: 2),
        MacosIconButton(
          icon: const MacosIcon(CupertinoIcons.plus, size: 14),
          semanticLabel: 'Increase',
          onPressed: widget.enabled && widget.onChanged != null
              ? () => _step(widget.smallChange)
              : null,
          boxConstraints: const BoxConstraints.tightFor(width: 24, height: 24),
          backgroundColor: MacosColors.transparent,
          hoverColor: theme.colors.surfaceVariant,
        ),
      ],
    );
  }
}

class ShopProgressBar extends StatelessWidget {
  const ShopProgressBar({
    this.value,
    this.color,
    this.backgroundColor,
    this.height,
    this.active = true,
    this.semanticLabel,
    this.semanticValue,
    super.key,
  });

  final double? value;
  final Color? color;
  final Color? backgroundColor;
  final double? height;
  final bool active;
  final String? semanticLabel;
  final String? semanticValue;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final clamped = (value ?? 0).clamp(0.0, 1.0);
    return Semantics(
      label: semanticLabel,
      value: semanticValue,
      child: SizedBox(
        height: height ?? 6,
        width: double.infinity,
        child: CustomPaint(
          painter: _ShopProgressPainter(
            value: value == null ? null : clamped * 100,
            active: value == null ? active : true,
            color: color ?? theme.colors.accent,
            background: backgroundColor ?? theme.colors.surfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _ShopProgressPainter extends CustomPainter {
  const _ShopProgressPainter({
    required this.value,
    required this.active,
    required this.color,
    required this.background,
  });

  final double? value;
  final bool active;
  final Color color;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(size.height / 2);
    final track = RRect.fromRectAndRadius(Offset.zero & size, radius);
    canvas.drawRRect(track, Paint()..color = background);
    if (value == null) {
      if (!active) return;
      final width = size.width * 0.35;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, width, size.height),
          radius,
        ),
        Paint()..color = color,
      );
      return;
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width * value! / 100, size.height),
        radius,
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_ShopProgressPainter oldDelegate) =>
      oldDelegate.value != value ||
      oldDelegate.active != active ||
      oldDelegate.color != color ||
      oldDelegate.background != background;
}

/// macOS-style modal dialog surface.
class ShopDialog extends StatelessWidget {
  const ShopDialog({
    this.title,
    this.content,
    this.actions = const <Widget>[],
    this.semanticLabel,
    this.backgroundColor,
    this.borderColor,
    this.padding,
    this.maxWidth,
    super.key,
  });

  final Widget? title;
  final Widget? content;
  final List<Widget> actions;
  final String? semanticLabel;
  final Color? backgroundColor;
  final Color? borderColor;
  final EdgeInsetsGeometry? padding;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth ?? 520),
        child: Container(
          decoration: BoxDecoration(
            color: backgroundColor ?? theme.colors.surface,
            border: Border.all(
              color: borderColor ?? theme.colors.border,
              width: 1,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          padding: padding ?? const EdgeInsets.all(ShopSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null) ...[
                DefaultTextStyle.merge(
                  style: theme.typography.subheader,
                  child: title!,
                ),
                if (content != null || actions.isNotEmpty)
                  const SizedBox(height: ShopSpacing.sm),
              ],
              if (content != null)
                Flexible(
                  child: SingleChildScrollView(
                    child: DefaultTextStyle.merge(
                      style: theme.typography.body,
                      child: content!,
                    ),
                  ),
                ),
              if (content != null && actions.isNotEmpty)
                const SizedBox(height: ShopSpacing.md),
              if (actions.isNotEmpty)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Wrap(
                    spacing: ShopSpacing.xs,
                    runSpacing: ShopSpacing.xs,
                    children: actions,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<T?> showShopDialog<T extends Object?>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = false,
  String? barrierLabel,
  Color? barrierColor,
  bool dismissOnEscape = true,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  return navigator.push<T>(
    _ShopDialogRoute<T>(
      builder: builder,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      barrierColor: barrierColor ?? const Color(0x99000000),
      dismissOnEscape: dismissOnEscape,
      settings: routeSettings,
    ),
  );
}

class _ShopDialogRoute<T> extends RawDialogRoute<T> {
  _ShopDialogRoute({
    required WidgetBuilder builder,
    required bool barrierDismissible,
    required String? barrierLabel,
    required Color barrierColor,
    required bool dismissOnEscape,
    RouteSettings? settings,
  }) : super(
         pageBuilder: (context, animation, secondaryAnimation) {
           Widget child = Builder(builder: builder);
           if (dismissOnEscape) {
             child = CallbackShortcuts(
               bindings: {
                 const SingleActivator(LogicalKeyboardKey.escape): () =>
                     Navigator.of(context).maybePop(),
               },
               child: Focus(autofocus: true, skipTraversal: true, child: child),
             );
           }
           return child;
         },
         barrierDismissible: barrierDismissible,
         barrierColor: barrierColor,
         barrierLabel: barrierLabel,
         transitionDuration: const Duration(milliseconds: 140),
         transitionBuilder: (context, animation, secondaryAnimation, child) {
           return FadeTransition(
             opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
             child: ScaleTransition(
               scale: Tween<double>(begin: 0.96, end: 1).animate(
                 CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
               ),
               child: child,
             ),
           );
         },
         settings: settings,
       );
}

/// Themed surface used for cards, tiles and sticky bars.
class ShopSurface extends StatelessWidget {
  const ShopSurface({
    super.key,
    this.color,
    this.child,
    this.borderRadius,
    this.border,
    this.clipBehavior = Clip.none,
  });

  final Color? color;
  final Widget? child;
  final BorderRadiusGeometry? borderRadius;
  final BoxBorder? border;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: borderRadius,
        border: border,
      ),
      clipBehavior: clipBehavior,
      child: child ?? const SizedBox.shrink(),
    );
  }
}

/// Tappable region with pointer cursor and opaque hit testing.
class ShopTap extends StatelessWidget {
  const ShopTap({
    super.key,
    this.onTap,
    this.onDoubleTap,
    this.onLongPress,
    this.child,
  });

  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;
  final VoidCallback? onLongPress;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onDoubleTap: onDoubleTap,
      onLongPress: onLongPress,
      behavior: HitTestBehavior.opaque,
      child: MouseRegion(
        cursor: onTap == null && onDoubleTap == null && onLongPress == null
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        child: child,
      ),
    );
  }
}

class ShopDivider extends StatelessWidget {
  const ShopDivider({
    super.key,
    this.height = 1,
    this.thickness,
    this.color,
    this.indent = 0,
    this.endIndent = 0,
  });

  final double? height;
  final double? thickness;
  final Color? color;
  final double indent;
  final double endIndent;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Center(
        child: Container(
          height: thickness ?? 1,
          margin: EdgeInsets.only(left: indent, right: endIndent),
          color: color ?? ShopTheme.of(context).colors.border,
        ),
      ),
    );
  }
}

/// Pull-to-refresh wrapper that shows a macOS progress circle while
/// [onRefresh] runs.
class ShopRefreshIndicator extends StatefulWidget {
  const ShopRefreshIndicator({
    required this.onRefresh,
    required this.child,
    super.key,
    this.edgeOffset = 0,
  });

  final Future<void> Function() onRefresh;
  final Widget child;
  final double edgeOffset;

  @override
  State<ShopRefreshIndicator> createState() => _ShopRefreshIndicatorState();
}

class _ShopRefreshIndicatorState extends State<ShopRefreshIndicator> {
  bool _refreshing = false;

  bool _onNotification(ScrollNotification notification) {
    if (_refreshing || notification is! ScrollUpdateNotification) {
      return false;
    }
    final metrics = notification.metrics;
    if (metrics.extentBefore <= 0 && metrics.pixels < -72) {
      _refreshing = true;
      widget.onRefresh().whenComplete(() {
        if (mounted) setState(() => _refreshing = false);
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: _onNotification,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          widget.child,
          if (_refreshing)
            Positioned(
              top: widget.edgeOffset + ShopSpacing.sm,
              left: 0,
              right: 0,
              child: Center(
                child: ProgressCircle(
                  radius: 12,
                  semanticLabel: 'Refreshing',
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ShopTooltip extends StatelessWidget {
  const ShopTooltip({required this.message, required this.child, super.key});
  final String message;
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      MacosTooltip(message: message, child: child);
}

class ShopChip extends StatelessWidget {
  const ShopChip({
    required this.label,
    this.backgroundColor,
    this.padding,
    this.side,
    super.key,
  });

  final Widget label;
  final Color? backgroundColor;
  final EdgeInsetsGeometry? padding;
  final BorderSide? side;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    return Container(
      padding:
          padding ??
          const EdgeInsets.symmetric(horizontal: ShopSpacing.sm, vertical: 2),
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.colors.surfaceVariant,
        border: side == null ? null : Border.fromBorderSide(side!),
        borderRadius: BorderRadius.circular(6),
      ),
      child: DefaultTextStyle(
        style: theme.textTheme.bodySmall ?? const TextStyle(),
        child: label,
      ),
    );
  }
}

class ShopSnackBar extends StatelessWidget {
  const ShopSnackBar({
    required this.content,
    this.backgroundColor,
    this.duration = const Duration(seconds: 4),
    super.key,
  });

  final Widget content;
  final Color? backgroundColor;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    return Container(
      margin: const EdgeInsets.all(ShopSpacing.md),
      padding: const EdgeInsets.symmetric(
        horizontal: ShopSpacing.md,
        vertical: ShopSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.colors.surface,
        border: Border.all(color: theme.colors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DefaultTextStyle(
        style: theme.textTheme.bodyMedium ?? const TextStyle(),
        child: content,
      ),
    );
  }
}

class ShopScaffoldMessenger {
  const ShopScaffoldMessenger._(this._context);

  final BuildContext _context;

  static ShopScaffoldMessenger of(BuildContext context) =>
      ShopScaffoldMessenger._(context);

  void showSnackBar(ShopSnackBar snackBar) {
    final overlay = Overlay.of(_context);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => Positioned(
        left: ShopSpacing.md,
        right: ShopSpacing.md,
        bottom: ShopSpacing.xl,
        child: snackBar,
      ),
    );
    overlay.insert(entry);
    Future<void>.delayed(snackBar.duration, () => entry.remove());
  }
}

/// Shows a lightweight snackbar using the app overlay.
void showShopSnackBar(BuildContext context, String message) {
  final overlay = Overlay.of(context, rootOverlay: true);
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => _ShopSnackBarOverlay(message: message, entry: entry),
  );
  overlay.insert(entry);
}

class _ShopSnackBarOverlay extends StatefulWidget {
  const _ShopSnackBarOverlay({required this.message, required this.entry});

  final String message;
  final OverlayEntry entry;

  @override
  State<_ShopSnackBarOverlay> createState() => _ShopSnackBarOverlayState();
}

class _ShopSnackBarOverlayState extends State<_ShopSnackBarOverlay> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) widget.entry.remove();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    return Positioned(
      left: ShopSpacing.md,
      right: ShopSpacing.md,
      bottom: MediaQuery.paddingOf(context).bottom + ShopSpacing.lg,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: ShopSpacing.md,
            vertical: ShopSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: theme.colors.foreground,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            widget.message,
            style: theme.typography.body.copyWith(
              color: theme.colors.background,
            ),
          ),
        ),
      ),
    );
  }
}

/// Icon names used by shop screens, backed by the macOS icon set.
abstract final class ShopIcons {
  static const IconData account_balance_wallet_outlined =
      CupertinoIcons.creditcard;
  static const IconData add = CupertinoIcons.add;
  static const IconData add_a_photo_outlined =
      CupertinoIcons.photo_on_rectangle;
  static const IconData add_box_outlined = CupertinoIcons.square_grid_2x2;
  static const IconData add_shopping_cart_outlined =
      CupertinoIcons.cart_badge_plus;
  static const IconData arrow_back = CupertinoIcons.arrow_left;
  static const IconData check_circle = CupertinoIcons.checkmark;
  static const IconData check_circle_outline = CupertinoIcons.checkmark;
  static const IconData chevron_right = CupertinoIcons.chevron_right;
  static const IconData clear = CupertinoIcons.xmark;
  static const IconData close = CupertinoIcons.xmark;
  static const IconData dark_mode = CupertinoIcons.moon;
  static const IconData date_range_outlined = CupertinoIcons.calendar;
  static const IconData delete_outline = CupertinoIcons.trash;
  static const IconData edit_outlined = CupertinoIcons.pencil;
  static const IconData error = CupertinoIcons.exclamationmark_circle;
  static const IconData filter_alt_off_outlined = CupertinoIcons.xmark_circle;
  static const IconData grade_outlined = CupertinoIcons.star;
  static const IconData handshake_outlined = CupertinoIcons.person_2;
  static const IconData history = CupertinoIcons.clock;
  static const IconData inventory_2_outlined = CupertinoIcons.square_grid_2x2;
  static const IconData inventory_outlined = CupertinoIcons.square_grid_2x2;
  static const IconData label_outline = CupertinoIcons.tag;
  static const IconData light_mode = CupertinoIcons.sun_max;
  static const IconData light_mode_outlined = CupertinoIcons.sun_max;
  static const IconData local_offer_outlined = CupertinoIcons.tag;
  static const IconData local_shipping_outlined = CupertinoIcons.cart;
  static const IconData lock_outline = CupertinoIcons.lock;
  static const IconData minus = CupertinoIcons.minus;
  static const IconData notes_outlined = CupertinoIcons.doc_text;
  static const IconData payments_outlined = CupertinoIcons.creditcard;
  static const IconData people_outline = CupertinoIcons.person_2;
  static const IconData person_add_alt_1_outlined = CupertinoIcons.person_add;
  static const IconData person_outline = CupertinoIcons.person;
  static const IconData photo_camera = CupertinoIcons.photo_camera;
  static const IconData photo_camera_outlined = CupertinoIcons.photo_camera;
  static const IconData plus = CupertinoIcons.plus;
  static const IconData point_of_sale = CupertinoIcons.cart;
  static const IconData point_of_sale_outlined = CupertinoIcons.cart;
  static const IconData receipt_long_outlined = CupertinoIcons.doc_text;
  static const IconData refresh = CupertinoIcons.refresh;
  static const IconData remove = CupertinoIcons.minus;
  static const IconData remove_circle_outline = CupertinoIcons.minus_circled;
  static const IconData remove_shopping_cart_outlined =
      CupertinoIcons.cart_badge_minus;
  static const IconData search = CupertinoIcons.search;
  static const IconData search_off = CupertinoIcons.xmark_circle;
  static const IconData sell_outlined = CupertinoIcons.tag;
  static const IconData settings_outlined = CupertinoIcons.settings;
  static const IconData shopping_bag_outlined = CupertinoIcons.bag;
  static const IconData storage_outlined = CupertinoIcons.square_grid_2x2;
  static const IconData store_outlined = CupertinoIcons.house;
  static const IconData storefront_outlined = CupertinoIcons.house;
  static const IconData today_outlined = CupertinoIcons.calendar;
  static const IconData trending_up = CupertinoIcons.arrow_up;
  static const IconData warning_amber_rounded = CupertinoIcons.exclamationmark;
}
