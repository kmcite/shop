import 'package:flutter/services.dart';
import 'package:flutter_pod/flutter_pod.dart';
import 'package:shop/business/shop_pods.dart';
import 'package:shop/ui/shop_ui.dart';

import '../../models/customer_model.dart';
import '../../ui/format.dart';
import '../../ui/spacing.dart';
import '../widgets/app_back_button.dart';

Future<bool?> openRecordPayment(
  BuildContext context, {
  required CustomerAccount account,
}) {
  return Navigator.of(context).push<bool>(
    ShopPageRoute(
      context: context,
      builder: (_) => RecordPaymentScreen(account: account),
    ),
  );
}

class RecordPaymentScreen extends StatefulWidget {
  const RecordPaymentScreen({super.key, required this.account});

  final CustomerAccount account;

  @override
  State<RecordPaymentScreen> createState() => _RecordPaymentScreenState();
}

class _RecordPaymentScreenState extends State<RecordPaymentScreen> {
  late final TextEditingController _amount;
  late final TextEditingController _note;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    final owing = widget.account.remaining;
    _amount = TextEditingController(
      text: owing > 0
          ? owing.toStringAsFixed(owing == owing.roundToDouble() ? 0 : 2)
          : '',
    );
    _note = TextEditingController();
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final amount = double.tryParse(_amount.text.trim().replaceAll(',', ''));
    if (amount == null || amount <= 0) {
      ShopScaffoldMessenger.of(context).showSnackBar(
        const ShopSnackBar(content: Text('Enter a valid payment amount')),
      );
      return;
    }
    setState(() => _saving = true);
    final ok = await context
        .read(shopCubitPod.notifier)
        .recordCustomerPayment(
          customerId: widget.account.customer.id,
          amount: amount,
          note: _note.text,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);
    final shopTheme = ShopTheme.of(context);
    final owing = widget.account.remaining;

    return ShopPage(
      title: const Padding(
        padding: EdgeInsets.symmetric(horizontal: ShopSpacing.lg),
        child: Text('record payment'),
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
            onPressed: _saving ? null : _save,
            style: const ShopButtonStyle(minimumSize: Size(0, 44)),
            child: const Text('Save payment'),
          ),
        ),
      ),
      child: ListView(
        padding: AppSpacing.sheet,
        children: [
          Text(
            widget.account.customer.name,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            owing > 0.005
                ? 'Currently owes ${Format.money(owing)}'
                : owing < -0.005
                ? 'Has ${Format.money(-owing)} credit'
                : 'Balance is settled',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: shopTheme.colors.mutedForeground,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          ShopTextField(
            controller: _amount,
            label: const Text('Amount received'),
            placeholder: '0',
            prefix: const Icon(ShopIcons.payments_outlined, size: 18),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            autofocus: true,
          ),
          if (owing > 0.005) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerLeft,
              child: ShopButton(
                onPressed: () {
                  _amount.text = owing == owing.roundToDouble()
                      ? owing.toStringAsFixed(0)
                      : owing.toStringAsFixed(2);
                  _amount.selection = TextSelection.collapsed(
                    offset: _amount.text.length,
                  );
                },
                style: const ShopButtonStyle(minimumSize: Size(0, 36)),
                child: Text('Pay full · ${Format.money(owing)}'),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          ShopTextField(
            controller: _note,
            label: const Text('Note'),
            placeholder: 'Cash, transfer, partial… (optional)',
            prefix: const Icon(ShopIcons.notes_outlined, size: 18),
          ),
        ],
      ),
    );
  }
}
