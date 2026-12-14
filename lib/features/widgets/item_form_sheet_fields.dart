import 'package:flutter_pod/flutter_pod.dart';
import 'package:shop/business/shop_pods.dart';
import 'package:flutter/services.dart';
import 'package:shop/ui/shop_ui.dart';

import '../../repositories/item_photo_store.dart';
import '../../ui/item_photo.dart';
import '../../ui/spacing.dart';

/// Shared name / price / cost / qty / photo fields for item add & edit screens.
class ItemFormSheetFields extends StatelessWidget {
  const ItemFormSheetFields({super.key, required this.isEdit});

  final bool isEdit;

  Future<void> _pickPhoto(BuildContext context) async {
    final path = await ItemPhotoStore.pickAndStore(context);
    if (path != null && context.mounted) {
      context.read(itemFormCubitPod.notifier).setPhoto(path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = context.watch(itemFormCubitPod);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ItemPhoto(
              imagePath: form.imagePath,
              width: 64,
              height: 64,
              borderRadius: 0,
              fallback: _PhotoFallback(name: form.name),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  ShopButton(
                    onPressed: () => _pickPhoto(context),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          form.imagePath == null
                              ? ShopIcons.photo_camera_outlined
                              : ShopIcons.photo_camera,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          form.imagePath == null ? 'Take photo' : 'Retake',
                        ),
                      ],
                    ),
                  ),
                  if (form.imagePath != null)
                    ShopButton(
                      onPressed: () => context
                          .read(itemFormCubitPod.notifier)
                          .setPhoto(null),
                      style: const ShopButtonStyle(
                        minimumSize: Size(0, 36),
                      ),
                      child: const Text('Remove'),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        ShopTextField(
          initialValue: form.name,
          onChanged: (value) =>
              context.read(itemFormCubitPod.notifier).setName(value),
          label: const Text('Item name'),
          prefix: const Icon(ShopIcons.label_outline),
          errorText: form.nameError,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          autofocus: !isEdit,
        ),
        const SizedBox(height: AppSpacing.lg),
        ShopTextField(
          initialValue: form.price,
          onChanged: (value) =>
              context.read(itemFormCubitPod.notifier).setPrice(value),
          label: const Text('Sell price'),
          supportingText: const Text('What you expect to charge per unit'),
          prefix: const Icon(ShopIcons.sell_outlined),
          errorText: form.priceError,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
          ],
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.lg),
        ShopTextField(
          initialValue: form.costPrice,
          onChanged: (value) =>
              context.read(itemFormCubitPod.notifier).setCostPrice(value),
          label: const Text('Cost per unit'),
          supportingText: const Text('What you paid per unit in the bulk'),
          prefix: const Icon(ShopIcons.shopping_bag_outlined),
          errorText: form.costPriceError,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
          ],
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.lg),
        ShopTextField(
          initialValue: form.quantity,
          onChanged: (value) =>
              context.read(itemFormCubitPod.notifier).setQuantity(value),
          label: Text(isEdit ? 'Stock on hand' : 'Units received'),
          supportingText: Text(
            isEdit
                ? 'Total units currently on hand'
                : 'How many units this type added',
          ),
          prefix: const Icon(ShopIcons.inventory_2_outlined),
          errorText: form.quantityError,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }
}

class _PhotoFallback extends StatelessWidget {
  const _PhotoFallback({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final scheme = theme.colorScheme;
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';

    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.zero,
        color: scheme.primary.withValues(alpha: 0.12),
        border: Border.all(color: scheme.primary, width: 1.5),
      ),
      child: Center(
        child: Text(
          initial,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: scheme.primary,
          ),
        ),
      ),
    );
  }
}
