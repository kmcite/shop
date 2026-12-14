import 'package:flutter_pod/flutter_pod.dart';
import 'package:shop/business/shop_pods.dart';
import 'package:shop/ui/shop_ui.dart';

import '../../models/customer_model.dart';
import '../../ui/format.dart';
import '../../ui/spacing.dart';
import '../widgets/app_back_button.dart';
import 'customer_editor_sheet.dart';
import 'record_credit_sale_screen.dart';
import 'record_payment_sheet.dart';

class CustomerDetailScreen extends StatelessWidget {
  const CustomerDetailScreen({super.key, required this.customerId});

  final String customerId;

  static Route<void> route(BuildContext context, String customerId) {
    return ShopPageRoute(
      context: context,
      builder: (_) => CustomerDetailScreen(customerId: customerId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final shopTheme = ShopTheme.of(context);
    final account = context.watch(shopCubitPod).accountFor(customerId);

    if (account == null) {
      return ShopPage(
        padding: EdgeInsets.zero,
        scrollable: false,
        leading: const AppBackButton(),
        child: const Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: Text('Customer not found', textAlign: TextAlign.center),
          ),
        ),
      );
    }

    final remaining = account.remaining;

    return ShopPage(
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ShopSpacing.lg),
        child: Text(account.customer.name.toLowerCase()),
      ),
      padding: EdgeInsets.zero,
      scrollable: false,
      leading: const AppBackButton(),
      actions: [
        ShopIconButton(
          icon: const Icon(ShopIcons.edit_outlined, size: 20),
          onPressed: () => openCustomerEditor(
            context,
            existing: account.customer,
          ),
          semanticLabel: 'Edit customer',
        ),
        ShopIconButton(
          icon: const Icon(ShopIcons.delete_outline, size: 20),
          onPressed: () => _confirmDelete(context, account),
          semanticLabel: 'Delete customer',
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        children: [
          Container(
            color: ShopTheme.of(context).colors.surfaceVariant,
            margin: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  remaining > 0.005
                      ? 'still owes'
                      : remaining < -0.005
                      ? 'credit on account'
                      : 'settled',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: shopTheme.colors.mutedForeground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  Format.money(remaining.abs()),
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w200,
                    color: remaining > 0.005
                        ? shopTheme.colors.accent
                        : remaining < -0.005
                        ? shopTheme.colors.success
                        : shopTheme.colors.foreground,
                  ),
                ),
                if (account.customer.note.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    account.customer.note,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: shopTheme.colors.mutedForeground,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: _StatBadge(
                        label: 'sold',
                        value: Format.money(account.totalSold),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _StatBadge(
                        label: 'paid',
                        value: Format.money(account.totalPaid),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: ShopButton.accent(
                  onPressed: () => openRecordCreditSale(
                    context,
                    customer: account.customer,
                  ),
                  style: const ShopButtonStyle(minimumSize: Size(0, 44)),
                  child: const Text('Credit sale'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: ShopButton(
                  onPressed: () => openRecordPayment(
                    context,
                    account: account,
                  ),
                  style: const ShopButtonStyle(minimumSize: Size(0, 44)),
                  child: const Text('Payment'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'ledger',
            style: theme.textTheme.labelLarge?.copyWith(
              color: shopTheme.colors.mutedForeground,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (account.entries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Center(
                child: Text(
                  'No sales or payments yet. Record a credit sale to start.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: shopTheme.colors.mutedForeground,
                  ),
                ),
              ),
            )
          else
            for (final entry in account.entries) ...[
              _LedgerTile(entry: entry),
              const SizedBox(height: AppSpacing.sm),
            ],
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    CustomerAccount account,
  ) async {
    final yes = await showShopDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      builder: (ctx) => ShopDialog(
        title: Text('Remove ${account.customer.name}?'),
        content: Text(
          account.entries.isEmpty
              ? 'This customer has no ledger history.'
              : 'This deletes ${account.entries.length} ledger '
                    'entries. Inventory sales history stays.',
        ),
        actions: [
          ShopButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep'),
          ),
          ShopButton.accent(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    await context
        .read(shopCubitPod.notifier)
        .deleteCustomer(account.customer.id);
    if (context.mounted) Navigator.of(context).pop();
  }
}

class _StatBadge extends StatelessWidget {
  const _StatBadge({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final shopTheme = ShopTheme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      color: shopTheme.colors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: shopTheme.colors.mutedForeground,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _LedgerTile extends StatelessWidget {
  const _LedgerTile({required this.entry});

  final CustomerLedgerEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final shopTheme = ShopTheme.of(context);
    final isSale = entry.isSale;
    final amount = isSale ? entry.saleTotal : entry.amount;

    return Container(
      color: ShopTheme.of(context).colors.surfaceVariant,
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isSale
                        ? shopTheme.colors.accent
                        : shopTheme.colors.success,
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(
                  isSale
                      ? ShopIcons.shopping_bag_outlined
                      : ShopIcons.payments_outlined,
                  size: 18,
                  color: isSale
                      ? shopTheme.colors.accent
                      : shopTheme.colors.success,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.headline,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      Format.bulkDate(entry.createdAt),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: shopTheme.colors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${isSale ? '+' : '−'}${Format.money(amount)}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isSale
                      ? shopTheme.colors.accent
                      : shopTheme.colors.success,
                ),
              ),
            ],
          ),
          if (isSale && entry.lines.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            for (final line in entry.lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${line.quantity}× ${line.itemName}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      Format.money(line.total),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: shopTheme.colors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          if (entry.note.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              entry.note,
              style: theme.textTheme.bodySmall?.copyWith(
                color: shopTheme.colors.mutedForeground,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
