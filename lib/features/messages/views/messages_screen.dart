import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:doctor_in_hou/core/router/route_paths.dart';
import 'package:doctor_in_hou/core/theme/app_colors.dart';
import 'package:doctor_in_hou/core/theme/app_spacing.dart';
import 'package:doctor_in_hou/core/utils/extensions/build_context_ext.dart';
import 'package:doctor_in_hou/core/widgets/doctor_avatar.dart';
import 'package:doctor_in_hou/core/widgets/empty_state_view.dart';
import 'package:doctor_in_hou/core/widgets/error_view.dart';
import 'package:doctor_in_hou/core/widgets/loading_shimmer.dart';
import 'package:doctor_in_hou/features/messages/models/conversation.dart';
import 'package:doctor_in_hou/features/messages/viewmodels/messages_viewmodel.dart';

/// Screen 6: Modern doctor-to-doctor messaging inbox backed by async API calls.
class MessagesScreen extends ConsumerStatefulWidget {
  const MessagesScreen({super.key});

  @override
  ConsumerState<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends ConsumerState<MessagesScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatTimestamp(BuildContext context, DateTime dt) {
    final l10n = context.l10n;
    final localeCode = Localizations.localeOf(context).languageCode;
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) {
      return l10n.justNow;
    }
    if (diff.inHours < 24 && dt.day == now.day) {
      return DateFormat('h:mm a', localeCode).format(dt);
    }
    if (diff.inDays < 2) {
      return l10n.yesterday;
    }
    return DateFormat('MMM d', localeCode).format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final asyncState = ref.watch(messagesViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.messagesTitle),
      ),
      body: asyncState.when(
        loading: () => const LoadingCardList(itemCount: 4, cardHeight: 112),
        error: (error, _) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(messagesViewModelProvider),
        ),
        data: (state) {
          final conversations = state.filteredConversations;
          final notifier = ref.read(messagesViewModelProvider.notifier);

          return Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: notifier.updateSearchQuery,
                  decoration: InputDecoration(
                    hintText: l10n.searchMessagesHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: state.searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              notifier.updateSearchQuery('');
                            },
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                  ),
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: notifier.refresh,
                  child: conversations.isEmpty
                      ? ListView(
                          children: <Widget>[
                            const SizedBox(height: 80),
                            EmptyStateView(
                              icon: Icons.chat_bubble_outline_rounded,
                              title: l10n.noConversationsTitle,
                              subtitle: l10n.noConversationsSubtitle,
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            AppSpacing.xs,
                            AppSpacing.md,
                            104,
                          ),
                          itemCount: conversations.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: AppSpacing.sm),
                          itemBuilder: (context, index) {
                            final conversation = conversations[index];
                            return _ConversationTile(
                              conversation: conversation,
                              currentDoctorId: state.currentDoctorId,
                              timeText: conversation.lastMessage != null
                                  ? _formatTimestamp(
                                      context,
                                      conversation.lastMessage!.sentAt,
                                    )
                                  : '',
                              onTap: () {
                                unawaited(
                                  notifier.markConversationRead(
                                    conversation.id,
                                  ),
                                );
                                context.push(
                                  RoutePaths.chatDetailLocation(
                                    conversation.id,
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({
    required this.conversation,
    required this.currentDoctorId,
    required this.timeText,
    required this.onTap,
  });

  final Conversation conversation;
  final String currentDoctorId;
  final String timeText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final peer = conversation.peerDoctor;
    final last = conversation.lastMessage;
    final isFromMe = last?.senderId == currentDoctorId;
    final hasUnread = conversation.unreadCount > 0;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              DoctorAvatar(
                initials: peer.initials,
                backgroundColor: peer.avatarColor,
                radius: 25,
                showOnlineDot: conversation.isPeerOnline,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Row(
                            children: <Widget>[
                              Flexible(
                                child: Text(
                                  peer.fullName,
                                  style: context.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (peer.isVerified) ...<Widget>[
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.verified_rounded,
                                  size: 15,
                                  color: AppColors.primary,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          timeText,
                          style: context.textTheme.labelSmall?.copyWith(
                            color: hasUnread
                                ? context.colorScheme.primary
                                : context.colorScheme.onSurfaceVariant,
                            fontWeight:
                                hasUnread ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    if (conversation.appointmentTitle != null) ...<Widget>[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: context.colorScheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Text(
                          context.l10n
                              .replyPrefix(conversation.appointmentTitle!),
                          style: context.textTheme.labelSmall?.copyWith(
                            color: context.colorScheme.primary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      children: <Widget>[
                        if (isFromMe) ...<Widget>[
                          Icon(
                            Icons.done_all_rounded,
                            size: 16,
                            color: (last?.isRead ?? false)
                                ? AppColors.primary
                                : context.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Expanded(
                          child: Text(
                            last?.text ?? context.l10n.startConversation,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: hasUnread
                                  ? context.colorScheme.onSurface
                                  : context.colorScheme.onSurfaceVariant,
                              fontWeight:
                                  hasUnread ? FontWeight.w600 : FontWeight.w400,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (hasUnread) ...<Widget>[
                          const SizedBox(width: AppSpacing.xs),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${conversation.unreadCount}',
                              style: context.textTheme.labelSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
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
