import 'package:flutter_pod/flutter_pod.dart';
import 'package:shop/business/shop_pods.dart';
import 'package:shop/ui/shop_ui.dart';

import '../../models/customer_model.dart';
import '../../ui/spacing.dart';
import '../widgets/app_back_button.dart';

Future<ShopCustomer?> openCustomerEditor(
  BuildContext context, {
  ShopCustomer? existing,
}) {
  return Navigator.of(context).push<ShopCustomer>(
    ShopPageRoute(
      context: context,
      builder: (_) => CustomerEditorScreen(existing: existing),
    ),
  );
}

class CustomerEditorScreen extends StatefulWidget {
  const CustomerEditorScreen({super.key, this.existing});

  final ShopCustomer? existing;

  @override
  State<CustomerEditorScreen> createState() => _CustomerEditorScreenState();
}

class _CustomerEditorScreenState extends State<CustomerEditorScreen> {
  late final TextEditingController _name;
  late final TextEditingController _note;
  var _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.existing?.name ?? '');
    _note = TextEditingController(text: widget.existing?.note ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final saved = await context
        .read(shopCubitPod.notifier)
        .upsertCustomer(
          id: widget.existing?.id ?? '',
          name: _name.text,
          note: _note.text,
          createdAt: widget.existing?.createdAt,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved != null) Navigator.of(context).pop(saved);
  }

  @override
  Widget build(BuildContext context) {
    return ShopPage(
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ShopSpacing.lg),
        child: Text(_isEdit ? 'edit customer' : 'new customer'),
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
            child: Text(_isEdit ? 'Save' : 'Add customer'),
          ),
        ),
      ),
      child: ListView(
        padding: AppSpacing.sheet,
        children: [
          ShopTextField(
            controller: _name,
            label: const Text('Name'),
            placeholder: 'Who is buying on credit?',
            prefix: const Icon(ShopIcons.person_outline, size: 18),
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofocus: !_isEdit,
          ),
          const SizedBox(height: AppSpacing.lg),
          ShopTextField(
            controller: _note,
            label: const Text('Note'),
            placeholder: 'Phone, shop, or reminder (optional)',
            prefix: const Icon(ShopIcons.notes_outlined, size: 18),
            maxLines: 3,
          ),
        ],
      ),
    );
  }
}
