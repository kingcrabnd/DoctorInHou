import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:doctor_in_hou/core/theme/app_spacing.dart';
import 'package:doctor_in_hou/core/utils/extensions/build_context_ext.dart';
import 'package:doctor_in_hou/core/widgets/async_value_widget.dart';
import 'package:doctor_in_hou/features/home/models/dashboard_item.dart';
import 'package:doctor_in_hou/features/home/viewmodels/home_viewmodel.dart';

/// Detail page for a selected [DashboardItem].
class ItemDetailScreen extends ConsumerWidget {
  const ItemDetailScreen({
    required this.itemId,
    super.key,
  });

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(dashboardItemDetailProvider(itemId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.detailTitle),
      ),
      body: AsyncValueWidget<DashboardItem>(
        value: detailAsync,
        onRetry: () => ref.invalidate(dashboardItemDetailProvider(itemId)),
        data: (item) {
          final formattedDate = DateFormat.yMMMd().format(item.updatedAt);
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: Chip(label: Text(item.category)),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                item.title,
                style: context.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                formattedDate,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                item.subtitle,
                style: context.textTheme.bodyLarge,
              ),
            ],
          );
        },
      ),
    );
  }
}
