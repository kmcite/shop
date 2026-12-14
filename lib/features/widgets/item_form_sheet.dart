import 'package:flutter_pod/flutter_pod.dart';
import 'package:shop/business/shop_pods.dart';
import 'package:shop/ui/shop_ui.dart';

import '../../models/shop_item_model.dart';
import '../../ui/spacing.dart';
import '../widgets/app_back_button.dart';
import 'item_form_sheet_fields.dart';

/// Opens the item form for a new item when [existing] is null, or for
/// editing a single existing item. Returns the draft, or null when cancelled.
Future<ShopItem?> openItemFormSheet(
  BuildContext context, {
  ShopItem? existing,
}) async {
  context.read(itemFormCubitPod.notifier).begin(existing);
  if (!context.mounted) return null;

  return Navigator.of(context).push<ShopItem>(
    ShopPageRoute(
      context: context,
      builder: (_) => ItemFormScreen(existing: existing),
    ),
  );
}

class ItemFormScreen extends StatelessWidget {
  const ItemFormScreen({super.key, this.existing});

  final ShopItem? existing;

  Future<void> _submit(BuildContext context) async {
    final formCubit = context.read(itemFormCubitPod.notifier);
    formCubit.validateForSubmit();
    if (!context.mounted) return;

    final form = context.read(itemFormCubitPod);
    if (form.isValid) Navigator.pop(context, form.draft(existing));
  }

  @override
  Widget build(BuildContext context) {
    return ShopPage(
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ShopSpacing.lg),
        child: Text(existing == null ? 'add item' : 'edit item'),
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
        child: SizedBox(
          width: double.infinity,
          child: ShopButton.accent(
            onPressed: () => _submit(context),
            style: const ShopButtonStyle(minimumSize: Size(0, 44)),
            child: Text(existing == null ? 'Add item' : 'Save changes'),
          ),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.xxl,
        ),
        children: [
          Text(
            existing == null
                ? 'Add a new selling item to your inventory.'
                : 'Update the details or correct the stock count.',
            style: ShopTheme.of(context).textTheme.bodySmall?.copyWith(
              color: ShopTheme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ItemFormSheetFields(isEdit: existing != null),
        ],
      ),
    );
  }
}
