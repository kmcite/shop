import 'package:flutter_pod/flutter_pod.dart';
import 'package:shop/business/shop_pods.dart';
import 'package:shop/ui/shop_ui.dart';

import '../../ui/app_theme.dart';
import 'shop_root_screen.dart';

class ShopApplication extends StatefulWidget {
  const ShopApplication({super.key});

  @override
  State<ShopApplication> createState() => _ShopApplicationState();
}

class _ShopApplicationState extends State<ShopApplication> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final shop = context.read(shopCubitPod.notifier);
      if (!shop.state.bootstraped) {
        shop.initialize();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final mode = context.watch(shopCubitPod).themeMode;
    final themeMode = switch (mode) {
      ShopThemeMode.system => ThemeMode.system,
      ShopThemeMode.light => ThemeMode.light,
      ShopThemeMode.dark => ThemeMode.dark,
    };
    return MacosApp(
      debugShowCheckedModeBanner: false,
      title: 'Shop',
      navigatorKey: context.read(appRouterPod).navigatorKey,
      home: const ShopRootScreen(),
      themeMode: themeMode,
      theme: buildShopTheme(Brightness.light).toMacosTheme(),
      darkTheme: buildShopTheme(Brightness.dark).toMacosTheme(),
      builder: (context, child) {
        final brightness = switch (mode) {
          ShopThemeMode.dark => Brightness.dark,
          ShopThemeMode.light => Brightness.light,
          ShopThemeMode.system => MediaQuery.platformBrightnessOf(context),
        };
        return ShopTheme(
          data: brightness == Brightness.dark
              ? ShopThemeData.dark(accentColor: ShopColors.cyan)
              : ShopThemeData.light(accentColor: ShopColors.cyan),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
