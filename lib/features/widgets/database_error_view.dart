import 'package:flutter_pod/flutter_pod.dart';
import 'package:shop/business/shop_pods.dart';
import 'package:shop/ui/shop_ui.dart';

import '../../ui/spacing.dart';

class DatabaseErrorView extends StatelessWidget {
  const DatabaseErrorView({super.key, required this.error});

  final String error;

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.of(context);

    return ShopPage(
      title: const Padding(
        padding: EdgeInsets.symmetric(horizontal: ShopSpacing.lg),
        child: Text('Shop'),
      ),
      padding: EdgeInsets.zero,
      scrollable: false,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                ShopIcons.storage_outlined,
                size: 56,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Database not connected',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                error,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'The database lives in Documents/dev.loner.shared_database/ on this device. '
                'Free storage space, then tap Retry.',
                style: theme.textTheme.bodySmall,
              ),
              const Spacer(),
              ShopButton.accent(
                onPressed: () =>
                    context.read(shopCubitPod.notifier).initialize(),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(ShopIcons.refresh, size: 18),
                    SizedBox(width: ShopSpacing.xxs),
                    Text('Retry connection'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
