import 'package:flutter_pod/flutter_pod.dart';
import 'package:shop/business/shop_pods.dart';
import 'package:shop/ui/shop_ui.dart';
import 'package:shop/business/states/shop_state.dart';

import '../../models/bulk_shipment_model.dart';
import '../../ui/spacing.dart';
import '../widgets/app_back_button.dart';
import '../widgets/bulk/bulk_ui.dart';
import '../widgets/bulk_progress_stepper.dart';
import 'bulk_count_screen.dart';
import 'bulk_price_screen.dart';
import 'bulk_receive_screen.dart';
import 'bulk_step_access.dart';
import 'bulk_step_order_screen.dart';
import 'bulk_step_stock_screen.dart';

class BulkShipmentHubScreen extends StatefulWidget {
  const BulkShipmentHubScreen({
    required this.shipmentId,
    this.initialStep,
    super.key,
  });

  final String shipmentId;
  final int? initialStep;

  static Route<void> route(
    BuildContext context,
    String shipmentId, {
    int? initialStep,
  }) {
    return ShopPageRoute(
      context: context,
      builder: (_) => BulkShipmentHubScreen(
        shipmentId: shipmentId,
        initialStep: initialStep,
      ),
    );
  }

  @override
  State<BulkShipmentHubScreen> createState() => _BulkShipmentHubScreenState();
}

class _BulkShipmentHubScreenState extends State<BulkShipmentHubScreen> {
  late int _page;
  bool _didSyncInitialPage = false;

  @override
  void initState() {
    super.initState();
    _page = widget.initialStep?.clamp(0, 4) ?? 0;
  }

  void _syncInitialPage(BulkShipment bulk) {
    if (_didSyncInitialPage) return;
    _didSyncInitialPage = true;
    final target = (widget.initialStep ?? bulk.editableStepIndex).clamp(0, 4);
    if (target != _page) {
      setState(() => _page = target);
    }
  }

  BulkShipment? _bulk(ShopState state) {
    for (final b in state.bulkShipments) {
      if (b.id == widget.shipmentId) return b;
    }
    return null;
  }

  void _goToPage(int index) {
    setState(() => _page = index.clamp(0, 4));
  }

  Future<void> _advanceAfterStep() async {
    final updated = _bulk(context.read(shopCubitPod));
    if (updated == null) return;
    final next = updated.editableStepIndex.clamp(0, 4);
    _goToPage(next);
  }

  Future<void> _finalize(BuildContext context) async {
    await context
        .read(shopCubitPod.notifier)
        .finalizeBulkShipment(widget.shipmentId);
    if (!context.mounted) return;
    final updated = _bulk(context.read(shopCubitPod));
    if (updated?.status != BulkShipmentStatus.completed) {
      ShopScaffoldMessenger.of(context).showSnackBar(
        const ShopSnackBar(
          content: Text(
            'Could not stock in — complete listing prices and counts first.',
          ),
        ),
      );
      return;
    }
    Navigator.pop(context);
    ShopScaffoldMessenger.of(context).showSnackBar(
      const ShopSnackBar(content: Text('Bulk added to sellable inventory')),
    );
  }

  Widget? _flowBottomBar(BulkShipment bulk) {
    if (_page == 4 && bulk.status == BulkShipmentStatus.priced) {
      return BulkStickyPrimaryButton(
        label: 'add to inventory',
        onPressed: () => _finalize(context),
      );
    }
    if (!BulkStepAccess.isEditable(bulk.status, _page)) {
      return null;
    }

    return switch (_page) {
      1 => BulkStickyPrimaryButton(
        label: 'paid — bulk is at home',
        onPressed: () async {
          FocusScope.of(context).unfocus();
          await context
              .read(shopCubitPod.notifier)
              .saveBulkReceived(
                widget.shipmentId,
                context.read(bulkOrderDraftCubitPod.notifier),
              );
          if (!mounted) return;
          if (context.read(bulkOrderDraftCubitPod).error != null) {
            return;
          }
          ShopScaffoldMessenger.of(context).showSnackBar(
            const ShopSnackBar(
              content: Text('Marked received — open the box when ready'),
            ),
          );
          await _advanceAfterStep();
        },
      ),
      2 => BulkStickyPrimaryButton(
        label: 'save counts',
        onPressed: () async {
          FocusScope.of(context).unfocus();
          await context
              .read(shopCubitPod.notifier)
              .saveBulkCounted(
                widget.shipmentId,
                context.read(bulkOrderDraftCubitPod.notifier),
              );
          if (!mounted) return;
          if (context.read(bulkOrderDraftCubitPod).error != null) {
            return;
          }
          ShopScaffoldMessenger.of(context).showSnackBar(
            const ShopSnackBar(
              content: Text('Counts saved — set listing prices next'),
            ),
          );
          await _advanceAfterStep();
        },
      ),
      3 => BulkStickyPrimaryButton(
        label: 'save prices',
        onPressed: () async {
          await context
              .read(shopCubitPod.notifier)
              .saveBulkPriced(
                widget.shipmentId,
                context.read(bulkOrderDraftCubitPod.notifier),
              );
          if (!mounted) return;
          if (context.read(bulkOrderDraftCubitPod).error != null) {
            return;
          }
          ShopScaffoldMessenger.of(context).showSnackBar(
            const ShopSnackBar(content: Text('Listing prices saved')),
          );
          await _advanceAfterStep();
        },
      ),
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final bulk = _bulk(context.watch(shopCubitPod));
    if (bulk == null) {
      return ShopPage(
        padding: EdgeInsets.zero,
        scrollable: false,
        leading: const AppBackButton(),
        child: const Center(child: Text('Bulk not found')),
      );
    }

    _syncInitialPage(bulk);

    final shopTheme = ShopTheme.of(context);
    final bottom = _flowBottomBar(bulk);

    return ShopPage(
      padding: EdgeInsets.zero,
      scrollable: false,
      bottomBar: bottom == null
          ? null
          : Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: bottom,
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ShopSpacing.lg,
              ShopSpacing.xs,
              ShopSpacing.xs,
              0,
            ),
            child: Row(
              children: [
                ShopIconButton(
                  semanticLabel: 'Back',
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(ShopIcons.arrow_back, size: 20),
                  style: const ShopButtonStyle(
                    minimumSize: Size.square(40),
                    padding: EdgeInsets.zero,
                  ),
                ),
                Expanded(
                  child: Text(
                    bulk.status.label.toLowerCase(),
                    style: ShopTheme.of(context).textTheme.labelLarge?.copyWith(
                      color: shopTheme.colors.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ShopSpacing.lg,
              ShopSpacing.xs,
              ShopSpacing.lg,
              ShopSpacing.sm,
            ),
            child: BulkProgressStepper(
              current: bulk.status,
              shipmentId: bulk.id,
              selectedStepIndex: _page,
              onStepSelected: (i) => _goToPage(i),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    ShopSpacing.lg,
                    ShopSpacing.sm,
                    ShopSpacing.lg,
                    ShopSpacing.xs,
                  ),
                  child: Text(
                    bulk.sellerLabel,
                    style: ShopTheme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w200),
                  ),
                ),
                Expanded(
                  child: IndexedStack(
                    index: _page,
                    children: [
                      BulkStepOrderScreen(
                        shipmentId: widget.shipmentId,
                        embedded: true,
                      ),
                      BulkReceiveScreen(
                        shipmentId: widget.shipmentId,
                        readOnly: BulkStepAccess.isReadOnly(bulk.status, 1),
                        embedded: true,
                        onStepCompleted: _advanceAfterStep,
                      ),
                      BulkCountScreen(
                        shipmentId: widget.shipmentId,
                        readOnly: BulkStepAccess.isReadOnly(bulk.status, 2),
                        embedded: true,
                        onStepCompleted: _advanceAfterStep,
                      ),
                      BulkPriceScreen(
                        shipmentId: widget.shipmentId,
                        readOnly: BulkStepAccess.isReadOnly(bulk.status, 3),
                        embedded: true,
                        onStepCompleted: _advanceAfterStep,
                      ),
                      BulkStepStockScreen(
                        shipmentId: widget.shipmentId,
                        readOnly: BulkStepAccess.isReadOnly(bulk.status, 4),
                        embedded: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
