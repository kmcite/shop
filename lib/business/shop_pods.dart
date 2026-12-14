import 'package:bloc_pod/bloc_pod.dart';

import '../features/app/app_router.dart';
import '../repositories/shop_repository.dart';
import 'bulk_order_draft_cubit.dart';
import 'item_form_cubit.dart';
import 'sell_cart_cubit.dart';
import 'shop_cubit.dart';
import 'states/bulk_order_draft_state.dart';
import 'states/item_form_state.dart';
import 'states/sell_cart_state.dart';
import 'states/shop_state.dart';

/// App-wide navigation service (toasts, dialogs, screen pushes).
final appRouterPod = pod<AppRouter>((_) => AppRouter());

/// Central data repository backed by the shared database.
final shopRepositoryPod = pod<ShopRepository>(
  (_) => SharedDbShopRepository(),
);

/// Root business cubit: inventory, sales, customers, bulks, settings.
final shopCubitPod = blocPod<ShopCubit, ShopState>(
  (ref) => ShopCubit(
    repository: ref.watch(shopRepositoryPod),
    router: ref.watch(appRouterPod),
  ),
);

/// Transient draft for the add/edit item form sheet.
final itemFormCubitPod = blocPod<ItemFormCubit, ItemFormState>(
  (_) => ItemFormCubit(),
);

/// Transient draft for the multi-step bulk order flow.
final bulkOrderDraftCubitPod =
    blocPod<BulkOrderDraftCubit, BulkOrderDraftState>(
      (_) => BulkOrderDraftCubit(),
    );

/// In-progress sale cart.
final sellCartCubitPod = blocPod<SellCartCubit, SellCartState>(
  (_) => SellCartCubit(),
);
