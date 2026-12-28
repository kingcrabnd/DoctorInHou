import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:doctor_in_hou/core/router/route_paths.dart';
import 'package:doctor_in_hou/core/theme/app_colors.dart';
import 'package:doctor_in_hou/core/theme/app_spacing.dart';
import 'package:doctor_in_hou/core/utils/extensions/build_context_ext.dart';
import 'package:doctor_in_hou/core/widgets/empty_state_view.dart';
import 'package:doctor_in_hou/features/appointments/models/app_notification.dart';
import 'package:doctor_in_hou/features/appointments/viewmodels/appointments_viewmodel.dart';

/// Activity & confirmation notifications feed for appointment transfers.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  IconData _iconFor(NotificationType type) {
    return switch (type) {
      NotificationType.requestReceived => Icons.how_to_reg_rounded,
      NotificationType.requestSubmitted => Icons.send_rounded,
      NotificationType.transferConfirmed => Icons.verified_rounded,
      NotificationType.appointmentPublished => Icons.publish_rounded,
    };
  }

  Color _tintFor(NotificationType type) {
    return switch (type) {
      NotificationType.requestReceived => AppColors.accentContainer,
      NotificationType.requestSubmitted => AppColors.primaryContainer,
      NotificationType.transferConfirmed => AppColors.successContainer,
      NotificationType.appointmentPublished => AppColors.secondaryContainer,
    };
  }

  Color _fgFor(NotificationType type) {
    return switch (type) {
      NotificationType.requestReceived => AppColors.onAccentContainer,
      NotificationType.requestSubmitted => AppColors.onPrimaryContainer,
      NotificationType.transferConfirmed => AppColors.onSuccessContainer,
      NotificationType.appointmentPublished => AppColors.onSecondaryContainer,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final localeCode = Localizations.localeOf(context).languageCode;
    final asyncState = ref.watch(appointmentsViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notificationsTitle),
        actions: <Widget>[
          TextButton(
            onPressed: () async {
              final result = await ref
                  .read(appointmentsViewModelProvider.notifier)
                  .markAllNotificationsRead();
              if (!context.mounted) {
                return;
              }
              result.when(
                success: (_) =>
                    context.showSnackBar(l10n.allNotificationsMarkedRead),
                failure: (error) =>
                    context.showSnackBar(error.message, isError: true),
              );
            },
            child: Text(l10n.markAllRead),
          ),
        ],
      ),
      body: asyncState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (data) {
          final notifications = data.notifications;
          if (notifications.isEmpty) {
            return EmptyStateView(
              icon: Icons.notifications_none_rounded,
              title: l10n.allCaughtUpTitle,
              subtitle: l10n.allCaughtUpSubtitle,
            );
          }

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(appointmentsViewModelProvider.notifier).refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: notifications.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
              final item = notifications[index];
              return Card(
                color: item.isRead
                    ? context.colorScheme.surface
                    : context.colorScheme.primaryContainer
                        .withValues(alpha: 0.28),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    if (item.appointmentId != null) {
                      context.push(
                        RoutePaths.appointmentDetailLocation(
                          item.appointmentId!,
                        ),
                      );
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: _tintFor(item.type),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: Icon(
                            _iconFor(item.type),
                            size: 20,
                            color: _fgFor(item.type),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: context.textTheme.titleSmall
                                          ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  if (!item.isRead)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.body,
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: context.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                DateFormat('MMM d • h:mm a', localeCode)
                                    .format(item.timestamp),
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: context.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          );
        },
      ),
    );
  }
}
