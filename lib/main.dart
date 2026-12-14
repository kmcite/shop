// import 'package:flutter_pod/flutter_pod.dart';
import 'package:flutter_pod/flutter_pod.dart';
import 'package:shop/ui/shop_ui.dart';
// import 'package:shop/ui/shop_ui.dart';
// import 'package:shop/ui/shop_router.dart';

// import 'package:shop/features/app/app_router.dart';
// import 'package:shop/ui/shop_router.dart';

import 'features/app/shop_application.dart';

void main() {
  runApp(const PodScope(child: ShopApplication()));
  // runApp(
  //   PodScope(
  //     child: Builder(
  //       builder: (context) {
  //         final dark = context.watch(darkProvider);
  //         return MaterialApp(
  //           debugShowCheckedModeBanner: false,
  //           theme: ThemeData(
  //             brightness: dark ? Brightness.dark : Brightness.light,
  //             materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
  //           ),
  //           home: AnimatedShopTheme(
  //             data: dark ? ShopThemeData.dark() : ShopThemeData.light(),
  //             child: context.watch(shopRouterProvider).last.build(context),
  //           ),
  //         );
  //       },
  //     ),
  //   ),
  // );
}
