import 'package:flutter_pod/flutter_pod.dart';
import 'package:shop/business/shop_pods.dart';
import 'package:shop/ui/shop_ui.dart';

import '../../models/customer_model.dart';
import '../../ui/format.dart';
import '../../ui/spacing.dart';
import '../widgets/letter_badge.dart';
import '../widgets/search_field.dart';
import 'customer_detail_screen.dart';
import 'customer_editor_sheet.dart';

/// Customers hub: people who buy on credit, with remaining balances.
class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  String _query = '';
  _CustomersFilter _filter = _CustomersFilter.owing;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final shopTheme = ShopTheme.of(context);
    final state = context.watch(shopCubitPod);
    final accounts = _filtered(state.customerAccounts);
    final receivables = state.totalCustomerReceivables;

    return ShopRefreshIndicator(
      onRefresh: () => context.read(shopCubitPod.notifier).reloadData(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    color: shopTheme.colors.surfaceVariant,
                    padding: const EdgeInsets.all(ShopSpacing.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'still owed',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: shopTheme.colors.mutedForeground,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          Format.money(receivables),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w300,
                            color: receivables > 0
                                ? shopTheme.colors.accent
                                : shopTheme.colors.foreground,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          state.customers.isEmpty
                              ? 'Add a customer to track credit sales & payments'
                              : '${state.customersWithBalance.length} owing · '
                                    '${state.customers.length} total',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: shopTheme.colors.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SearchField(
                    query: _query,
                    onChanged: (value) => setState(() => _query = value.trim()),
                    hintText: 'search customers\u2026',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      for (final (value, label, icon) in [
                        (
                          _CustomersFilter.owing,
                          'owing',
                          ShopIcons.account_balance_wallet_outlined,
                        ),
                        (_CustomersFilter.all, 'all', ShopIcons.people_outline),
                      ])
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(
                              right: ShopSpacing.xs,
                            ),
                            child: value == _filter
                                ? ShopButton.accent(
                                    onPressed: () =>
                                        setState(() => _filter = value),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(icon, size: 18),
                                        const SizedBox(
                                          width: ShopSpacing.xxs,
                                        ),
                                        Text(label),
                                      ],
                                    ),
                                  )
                                : ShopButton(
                                    onPressed: () =>
                                        setState(() => _filter = value),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(icon, size: 18),
                                        const SizedBox(
                                          width: ShopSpacing.xxs,
                                        ),
                                        Text(label),
                                      ],
                                    ),
                                  ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    width: double.infinity,
                    child: ShopButton.accent(
                      onPressed: () => openCustomerEditor(context),
                      style: const ShopButtonStyle(minimumSize: Size(0, 44)),
                      child: const Text('add customer'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (state.customers.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: _CustomersEmptyState(),
            )
          else if (accounts.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Center(
                  child: Text(
                    _filter == _CustomersFilter.owing
                        ? 'Nobody owes you right now.'
                        : 'No customers match “$_query”.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: shopTheme.colors.mutedForeground,
                    ),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final account = accounts[index];
                    return ShopListTile(
                      title: Text(account.customer.name),
                      subtitle: Text(_subtitle(account)),
                      leading: LetterBadge(
                        account.customer.name,
                        size: 40,
                      ),
                      trailing: Text(
                        Format.money(account.remaining),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: account.remaining > 0.005
                              ? shopTheme.colors.accent
                              : account.remaining < -0.005
                              ? shopTheme.colors.success
                              : shopTheme.colors.mutedForeground,
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          CustomerDetailScreen.route(
                            context,
                            account.customer.id,
                          ),
                        );
                      },
                    );
                  },
                  childCount: accounts.length,
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
        ],
      ),
    );
  }

  List<CustomerAccount> _filtered(List<CustomerAccount> all) {
    var list = switch (_filter) {
      _CustomersFilter.owing => all.where((a) => a.remaining > 0.005).toList(),
      _CustomersFilter.all => List<CustomerAccount>.from(all),
    };
    final q = _query.toLowerCase();
    if (q.isNotEmpty) {
      list = list
          .where((a) => a.customer.name.toLowerCase().contains(q))
          .toList();
    }
    list.sort((a, b) {
      final byRemaining = b.remaining.compareTo(a.remaining);
      if (byRemaining != 0) return byRemaining;
      return a.customer.name.toLowerCase().compareTo(
        b.customer.name.toLowerCase(),
      );
    });
    return list;
  }

  String _subtitle(CustomerAccount account) {
    final parts = <String>[];
    if (account.saleCount > 0) {
      parts.add(
        '${account.saleCount} sale${account.saleCount == 1 ? '' : 's'}',
      );
    }
    if (account.paymentCount > 0) {
      parts.add(
        '${account.paymentCount} payment${account.paymentCount == 1 ? '' : 's'}',
      );
    }
    if (account.lastActivity != null) {
      parts.add(Format.bulkDate(account.lastActivity));
    }
    if (parts.isEmpty) return 'no activity yet';
    return parts.join(' · ');
  }
}

enum _CustomersFilter { owing, all }

class _CustomersEmptyState extends StatelessWidget {
  const _CustomersEmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final shopTheme = ShopTheme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                border: Border.all(color: shopTheme.colors.accent, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Icon(
                ShopIcons.people_outline,
                size: 44,
                color: shopTheme.colors.accent,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'customers',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w300,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Track who bought on credit, what they took, '
              'what they paid, and what remains.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: shopTheme.colors.mutedForeground,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: ShopButton.accent(
                onPressed: () => openCustomerEditor(context),
                style: const ShopButtonStyle(minimumSize: Size(0, 44)),
                child: const Text('Add first customer'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
