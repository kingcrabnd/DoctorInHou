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
import 'package:doctor_in_hou/features/messages/viewmodels/messages_viewmodel.dart';

/// Direct doctor-to-doctor conversation thread linked to a shared appointment.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({
    required this.conversationId,
    super.key,
  });

  final String conversationId;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isSending = false;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) {
      return;
    }

    setState(() => _isSending = true);
    final result = await ref.read(messagesViewModelProvider.notifier).sendMessage(
          conversationId: widget.conversationId,
          text: text,
        );

    if (!mounted) {
      return;
    }
    setState(() => _isSending = false);

    result.when(
      success: (_) {
        _messageController.clear();
        Future<void>.delayed(const Duration(milliseconds: 80), () {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
            );
          }
        });
      },
      failure: (error) => context.showSnackBar(error.message, isError: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localeCode = Localizations.localeOf(context).languageCode;
    final asyncState = ref.watch(messagesViewModelProvider);

    return asyncState.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.chatTitle)),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.chatTitle)),
        body: ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(messagesViewModelProvider),
        ),
      ),
      data: (state) {
        final conversation = state.findById(widget.conversationId);

        if (conversation == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.chatTitle)),
            body: EmptyStateView(
              icon: Icons.chat_bubble_outline_rounded,
              title: l10n.conversationNotFoundTitle,
              subtitle: l10n.conversationNotFoundSubtitle,
            ),
          );
        }

        final peer = conversation.peerDoctor;

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 0,
            title: Row(
              children: <Widget>[
                DoctorAvatar(
                  initials: peer.initials,
                  backgroundColor: peer.avatarColor,
                  radius: 19,
                  isVerified: peer.isVerified,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        peer.fullName,
                        style: context.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${peer.specialty.localizedLabel(l10n)} • ${peer.hospital}',
                        style: context.textTheme.labelSmall?.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          body: Column(
            children: <Widget>[
              // Appointment Context Banner
              if (conversation.appointmentId != null &&
                  conversation.appointmentTitle != null)
                InkWell(
                  onTap: () => context.push(
                    RoutePaths.appointmentDetailLocation(
                      conversation.appointmentId!,
                    ),
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: context.colorScheme.primaryContainer
                          .withValues(alpha: 0.55),
                      border: Border(
                        bottom: BorderSide(
                          color: context.colorScheme.outlineVariant,
                        ),
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.event_note_rounded,
                          size: 18,
                          color: context.colorScheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            conversation.appointmentTitle!,
                            style: context.textTheme.labelMedium?.copyWith(
                              color: context.colorScheme.onPrimaryContainer,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: context.colorScheme.primary,
                        ),
                      ],
                    ),
                  ),
                ),

              // Message Stream
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: conversation.messages.length,
                  itemBuilder: (context, index) {
                    final message = conversation.messages[index];
                    final isMe = message.senderId == state.currentDoctorId;

                    return Align(
                      alignment:
                          isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.78,
                        ),
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm + 2,
                        ),
                        decoration: BoxDecoration(
                          color: isMe
                              ? AppColors.primary
                              : context.colorScheme.surface,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(20),
                            topRight: const Radius.circular(20),
                            bottomLeft: Radius.circular(isMe ? 20 : 6),
                            bottomRight: Radius.circular(isMe ? 6 : 20),
                          ),
                          border: isMe
                              ? null
                              : Border.all(
                                  color: context.colorScheme.outlineVariant,
                                ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            Text(
                              message.text,
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: isMe
                                    ? Colors.white
                                    : context.colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  DateFormat('h:mm a', localeCode)
                                      .format(message.sentAt),
                                  style: context.textTheme.labelSmall?.copyWith(
                                    fontSize: 11,
                                    color: isMe
                                        ? Colors.white.withValues(alpha: 0.8)
                                        : context.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                if (isMe) ...<Widget>[
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.done_all_rounded,
                                    size: 14,
                                    color: message.isRead
                                        ? AppColors.accent
                                        : Colors.white.withValues(alpha: 0.75),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Message Composer
              Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: context.colorScheme.surface,
                  border: Border(
                    top: BorderSide(color: context.colorScheme.outlineVariant),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          enabled: !_isSending,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendMessage(),
                          decoration: InputDecoration(
                            hintText: l10n.chatComposerHint,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(AppRadius.full),
                              borderSide: BorderSide(
                                color: context.colorScheme.outlineVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      IconButton.filled(
                        tooltip: l10n.sendTooltip,
                        onPressed: _isSending ? null : _sendMessage,
                        icon: _isSending
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
