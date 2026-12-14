import 'package:flutter/services.dart';
import 'package:flutter_pod/flutter_pod.dart';
import 'package:shop/business/shop_pods.dart';
import 'package:shop/ui/shop_ui.dart';
import 'package:shop/business/sell_cart_cubit.dart';

import '../../models/sale_line_request.dart';
import '../../models/sell_cart_line_model.dart';
import '../../models/shop_item_model.dart';
import '../../ui/format.dart';
import '../../ui/item_photo.dart';
import '../../ui/spacing.dart';
import '../customers/pick_customer_sheet.dart';
import '../widgets/app_back_button.dart';

/// Opens the review-sale screen. Returns `true` for cash checkout.
/// Credit sales complete inside this screen and return `false`.
Future<bool?> openReviewSaleScreen(BuildContext context) {
  return Navigator.of(context).push<bool>(
    ShopPageRoute(context: context, builder: (_) => const ReviewSaleScreen()),
  );
}

/// Review cart before completing a sale — edit qty, price, or remove lines.
class ReviewSaleScreen extends StatelessWidget {
  const ReviewSaleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch(sellCartCubitPod);
    final cartCubit = context.read(sellCartCubitPod.notifier);
    final items = {
      for (final i in context.watch(shopCubitPod).items) i.id: i,
    };
    final theme = ShopTheme.of(context);
    final shopTheme = ShopTheme.of(context);

    var grandTotal = 0.0;
    for (final line in cart.lines) {
      grandTotal += line.unitPrice * line.quantity;
    }

    return ShopPage(
      title: const Padding(
        padding: EdgeInsets.symmetric(horizontal: ShopSpacing.lg),
        child: Text('review sale'),
      ),
      padding: EdgeInsets.zero,
      scrollable: false,
      leading: const AppBackButton(),
      bottomBar: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.sm,
          AppSpacing.xl,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: double.infinity,
              child: ShopButton.accent(
                onPressed: cart.isEmpty
                    ? null
                    : () => Navigator.pop(context, true),
                style: const ShopButtonStyle(minimumSize: Size(0, 44)),
                child: Text(
                  cart.isEmpty
                      ? 'Nothing to sell'
                      : 'Cash sale · ${Format.money(grandTotal)}',
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: ShopButton(
                onPressed: cart.isEmpty
                    ? null
                    : () => _sellOnCredit(context, cartCubit, items),
                style: const ShopButtonStyle(minimumSize: Size(0, 44)),
                child: const Text('Sell on credit'),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: ShopButton(
                onPressed: () => Navigator.pop(context, false),
                style: const ShopButtonStyle(minimumSize: Size(0, 44)),
                child: const Text('Back to cart'),
              ),
            ),
          ],
        ),
      ),
      child: cart.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: Text(
                  'Cart is empty — add items to sell.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.xxl,
              ),
              children: [
                Text(
                  '${cart.itemTypeCount} line${cart.itemTypeCount == 1 ? '' : 's'} · '
                  '${cart.unitCount} units',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: shopTheme.colors.mutedForeground,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                for (var index = 0; index < cart.lines.length; index++) ...[
                  if (index > 0) const SizedBox(height: AppSpacing.md),
                  _ReviewSaleLineTile(
                    index: index,
                    item: items[cart.lines[index].itemId],
                    line: cart.lines[index],
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                Container(
                  color: ShopTheme.of(context).colors.surfaceVariant,
                  margin: EdgeInsets.zero,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total', style: theme.textTheme.titleMedium),
                      Text(
                        Format.money(grandTotal),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: shopTheme.colors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _sellOnCredit(
    BuildContext context,
    SellCartCubit cart,
    Map<String, ShopItem> items,
  ) async {
    final customer = await openPickCustomer(context);
    if (customer == null || !context.mounted || cart.state.isEmpty) return;

    final requests = <SaleLineRequest>[];
    for (final line in cart.state.lines) {
      final item = items[line.itemId];
      if (item == null) {
        ShopScaffoldMessenger.of(context).showSnackBar(
          const ShopSnackBar(
            content: Text('An item left inventory — refresh cart'),
          ),
        );
        return;
      }
      requests.add(
        SaleLineRequest(
          item: item,
          count: line.quantity,
          unitPrice: line.unitPrice,
        ),
      );
    }

    final ok = await context
        .read(shopCubitPod.notifier)
        .sellToCustomer(
          customerId: customer.id,
          lines: requests,
        );
    if (!context.mounted) return;
    if (ok) {
      cart.clear();
      Navigator.pop(context, false);
    }
  }
}

/// One editable cart line — Shop settings-row layout (label · control).
class _ReviewSaleLineTile extends StatefulWidget {
  const _ReviewSaleLineTile({
    required this.index,
    required this.item,
    required this.line,
  });

  final int index;
  final ShopItem? item;
  final SellCartLine line;

  @override
  State<_ReviewSaleLineTile> createState() => _ReviewSaleLineTileState();
}

class _ReviewSaleLineTileState extends State<_ReviewSaleLineTile> {
  static const double _labelWidth = 64;
  static const double _qtyWidth = 128;

  late final TextEditingController _priceCtrl;
  late final FocusNode _priceFocus;

  @override
  void initState() {
    super.initState();
    _priceCtrl = TextEditingController(text: _priceText(widget.line.unitPrice));
    _priceFocus = FocusNode()..addListener(_onPriceFocus);
  }

  void _onPriceFocus() {
    if (!_priceFocus.hasFocus) _commitPrice(_priceCtrl.text);
  }

  @override
  void didUpdateWidget(covariant _ReviewSaleLineTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.line.unitPrice - widget.line.unitPrice).abs() >= 0.001 &&
        !_priceFocus.hasFocus) {
      final next = _priceText(widget.line.unitPrice);
      if (_priceCtrl.text != next) {
        _priceCtrl.value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: next.length),
        );
      }
    }
  }

  @override
  void dispose() {
    _priceFocus.removeListener(_onPriceFocus);
    _priceFocus.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  void _commitPrice(String raw) {
    final parsed = double.tryParse(raw.trim());
    if (parsed == null || parsed < 0) {
      _priceCtrl.text = _priceText(widget.line.unitPrice);
      return;
    }
    context.read(sellCartCubitPod.notifier).setUnitPrice(widget.index, parsed);
  }

  void _applyPrice(double price) {
    context.read(sellCartCubitPod.notifier).setUnitPrice(widget.index, price);
    _priceCtrl.text = _priceText(price);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final shopTheme = ShopTheme.of(context);
    final cart = context.read(sellCartCubitPod.notifier);
    final name = widget.item?.name ?? 'Unknown';
    final onHand = widget.item?.quantity ?? widget.line.quantity;
    final maxQty = cart.maxQuantityFor(widget.index, onHand);
    final qty = widget.line.quantity.clamp(1, maxQty);
    final lineTotal = widget.line.unitPrice * widget.line.quantity;
    final listPrice = widget.item?.price;
    final border = ShopTheme.of(context).colors.border;
    final labelStyle = theme.textTheme.bodySmall?.copyWith(
      color: shopTheme.colors.mutedForeground,
      fontWeight: FontWeight.w600,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        border: Border.all(color: border),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          ShopSpacing.md,
          ShopSpacing.sm,
          ShopSpacing.xs,
          ShopSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (widget.item != null)
                  ItemPhotoBadge(item: widget.item!, size: 36)
                else
                  Icon(
                    ShopIcons.inventory_2_outlined,
                    size: 22,
                    color: shopTheme.colors.mutedForeground,
                  ),
                const SizedBox(width: ShopSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        [
                          '$onHand on hand',
                          if (listPrice != null)
                            'list ${Format.money(listPrice)}',
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: shopTheme.colors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
                ShopIconButton(
                  icon: const Icon(ShopIcons.close, size: 18),
                  semanticLabel: 'Remove',
                  onPressed: () => cart.removeLine(widget.index),
                  style: const ShopButtonStyle(
                    minimumSize: Size.square(44),
                    padding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
            const SizedBox(height: ShopSpacing.md),
            Row(
              children: [
                SizedBox(
                  width: _labelWidth,
                  child: Text('Qty', style: labelStyle),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: SizedBox(
                      width: _qtyWidth,
                      child: ShopNumberBox<int>(
                        value: qty,
                        min: 1,
                        max: maxQty,
                        allowNull: false,
                        decimalPlaces: 0,
                        onChanged: (v) {
                          if (v != null) {
                            cart.setQuantity(widget.index, v);
                          }
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: ShopSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: _labelWidth,
                  child: Text('Price', style: labelStyle),
                ),
                Expanded(
                  child: ShopTextField(
                    controller: _priceCtrl,
                    focusNode: _priceFocus,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.done,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}'),
                      ),
                    ],
                    onChanged: (raw) {
                      final parsed = double.tryParse(raw.trim());
                      if (parsed != null && parsed >= 0) {
                        cart.setUnitPrice(widget.index, parsed);
                      }
                    },
                    onSubmitted: _commitPrice,
                  ),
                ),
              ],
            ),
            if (listPrice != null) ...[
              const SizedBox(height: ShopSpacing.xs),
              Padding(
                padding: const EdgeInsets.only(left: _labelWidth),
                child: Wrap(
                  spacing: ShopSpacing.xs,
                  runSpacing: ShopSpacing.xs,
                  alignment: WrapAlignment.end,
                  children: [
                    _PriceBadge(
                      label: 'list',
                      onTap: () => _applyPrice(listPrice),
                    ),
                    _PriceBadge(
                      label: '−10%',
                      onTap: () => _applyPrice(listPrice * 0.9),
                    ),
                    if (widget.item?.hasCost == true)
                      _PriceBadge(
                        label: 'at cost',
                        onTap: () => _applyPrice(widget.item!.costPrice),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: ShopSpacing.md),
            Container(height: 1, color: border),
            const SizedBox(height: ShopSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$qty × ${Format.money(widget.line.unitPrice)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: shopTheme.colors.mutedForeground,
                    ),
                  ),
                ),
                Text(
                  Format.money(lineTotal),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: shopTheme.colors.accent,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Quiet tap target for price presets (not a full ShopButton).
class _PriceBadge extends StatelessWidget {
  const _PriceBadge({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shopTheme = ShopTheme.of(context);
    final border = ShopTheme.of(context).colors.border;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: ShopSpacing.sm),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: border),
        ),
        child: Text(
          label,
          style: ShopTheme.of(context).textTheme.labelSmall?.copyWith(
            color: shopTheme.colors.foreground,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

String _priceText(double price) {
  final s = price.toStringAsFixed(2);
  if (s.endsWith('.00')) return s.substring(0, s.length - 3);
  if (s.endsWith('0')) return s.substring(0, s.length - 1);
  return s;
}
