import 'package:flutter_pod/flutter_pod.dart';
import 'package:shop/business/shop_pods.dart';
import 'package:shop/ui/shop_ui.dart';

import '../../models/customer_model.dart';
import '../../ui/format.dart';
import '../../ui/spacing.dart';
import '../widgets/app_back_button.dart';
import '../widgets/letter_badge.dart';
import '../widgets/search_field.dart';
import 'customer_editor_sheet.dart';

Future<ShopCustomer?> openPickCustomer(BuildContext context) {
  return Navigator.of(context).push<ShopCustomer>(
    ShopPageRoute(
      context: context,
      builder: (_) => const PickCustomerScreen(),
    ),
  );
}

class PickCustomerScreen extends StatefulWidget {
  const PickCustomerScreen({super.key});

  @override
  State<PickCustomerScreen> createState() => _PickCustomerScreenState();
}

class _PickCustomerScreenState extends State<PickCustomerScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final shopTheme = ShopTheme.of(context);
    final accounts = context.watch(shopCubitPod).customerAccounts;
    final q = _query.toLowerCase();
    final filtered = q.isEmpty
        ? accounts
        : accounts
              .where((a) => a.customer.name.toLowerCase().contains(q))
              .toList();

    return ShopPage(
      title: const Padding(
        padding: EdgeInsets.symmetric(horizontal: ShopSpacing.lg),
        child: Text('who is buying?'),
      ),
      padding: EdgeInsets.zero,
      scrollable: false,
      leading: const AppBackButton(),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              0,
            ),
            child: SearchField(
              query: _query,
              onChanged: (v) => setState(() => _query = v.trim()),
              hintText: 'search customers\u2026',
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              children: [
                ShopListTile(
                  title: const Text('New customer'),
                  subtitle: const Text('Create someone, then assign this sale'),
                  leading: Icon(
                    ShopIcons.person_add_alt_1_outlined,
                    color: shopTheme.colors.accent,
                  ),
                  onPressed: () async {
                    final created = await openCustomerEditor(context);
                    if (created != null && context.mounted) {
                      Navigator.of(context).pop(created);
                    }
                  },
                ),
                if (filtered.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Text(
                      accounts.isEmpty
                          ? 'No customers yet — add one above.'
                          : 'No matches for “$_query”.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: shopTheme.colors.mutedForeground,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  for (final account in filtered)
                    ShopListTile(
                      title: Text(account.customer.name),
                      subtitle: Text(
                        account.remaining > 0.005
                            ? 'Owes ${Format.money(account.remaining)}'
                            : account.remaining < -0.005
                            ? 'Credit ${Format.money(-account.remaining)}'
                            : 'Settled',
                      ),
                      leading: LetterBadge(
                        account.customer.name,
                        size: 40,
                      ),
                      onPressed: () =>
                          Navigator.of(context).pop(account.customer),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
