import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:doctor_in_hou/core/router/route_paths.dart';
import 'package:doctor_in_hou/core/theme/app_colors.dart';
import 'package:doctor_in_hou/core/theme/app_spacing.dart';
import 'package:doctor_in_hou/core/utils/extensions/build_context_ext.dart';
import 'package:doctor_in_hou/core/widgets/empty_state_view.dart';
import 'package:doctor_in_hou/core/widgets/error_view.dart';
import 'package:doctor_in_hou/core/widgets/loading_shimmer.dart';
import 'package:doctor_in_hou/features/appointments/models/shared_appointment.dart';
import 'package:doctor_in_hou/features/appointments/viewmodels/appointments_viewmodel.dart';
import 'package:doctor_in_hou/features/appointments/views/widgets/appointment_card.dart';

enum _ScheduleTab {
  upcoming('Upcoming'),
  shared('Shared by Me'),
  accepted('Accepted'),
  pending('Pending'),
  completed('Completed');

  const _ScheduleTab(this.label);
  final String label;
}

/// Screen 5: My Schedule with interactive monthly calendar view and
/// status-grouped appointment filters.
class MyScheduleScreen extends ConsumerStatefulWidget {
  const MyScheduleScreen({super.key});

  @override
  ConsumerState<MyScheduleScreen> createState() => _MyScheduleScreenState();
}

class _MyScheduleScreenState extends ConsumerState<MyScheduleScreen> {
  _ScheduleTab _selectedTab = _ScheduleTab.upcoming;
  DateTime _focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? _selectedDate;

  void _changeMonth(int delta) {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + delta);
    });
  }

  List<SharedAppointment> _appointmentsForTab(AppointmentsState data) {
    final base = switch (_selectedTab) {
      _ScheduleTab.upcoming => data.upcomingMyAppointments,
      _ScheduleTab.shared => data.sharedByMe,
      _ScheduleTab.accepted => data.acceptedByMe,
      _ScheduleTab.pending => data.pendingForMe,
      _ScheduleTab.completed => data.completedByMe,
    };

    if (_selectedDate == null) {
      return base;
    }

    return base
        .where((item) => _isSameDay(item.date, _selectedDate!))
        .toList();
  }

  int _countForTab(AppointmentsState data, _ScheduleTab tab) {
    return switch (tab) {
      _ScheduleTab.upcoming => data.upcomingMyAppointments.length,
      _ScheduleTab.shared => data.sharedByMe.length,
      _ScheduleTab.accepted => data.acceptedByMe.length,
      _ScheduleTab.pending => data.pendingForMe.length,
      _ScheduleTab.completed => data.completedByMe.length,
    };
  }

  static bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final asyncState = ref.watch(appointmentsViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Schedule'),
        actions: <Widget>[
          if (_selectedDate != null)
            TextButton(
              onPressed: () => setState(() => _selectedDate = null),
              child: const Text('All Dates'),
            ),
        ],
      ),
      body: asyncState.when(
        loading: () => const LoadingCardList(),
        error: (error, _) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(appointmentsViewModelProvider),
        ),
        data: (data) {
          final doctorId = data.currentDoctor.id;
          final allMyDates = data.appointments
              .where(
                (item) =>
                    item.ownerDoctor.id == doctorId ||
                    item.acceptedDoctor?.id == doctorId ||
                    item.hasRequestFrom(doctorId),
              )
              .map((item) => DateTime(item.date.year, item.date.month, item.date.day))
              .toSet();

          final visibleAppointments = _appointmentsForTab(data);

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(appointmentsViewModelProvider.notifier).refresh(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                104,
              ),
              children: <Widget>[
                // Interactive Monthly Calendar Card
                _CalendarCard(
                  focusedMonth: _focusedMonth,
                  selectedDate: _selectedDate,
                  markedDates: allMyDates,
                  onPreviousMonth: () => _changeMonth(-1),
                  onNextMonth: () => _changeMonth(1),
                  onDateTapped: (date) {
                    setState(() {
                      if (_selectedDate != null &&
                          _isSameDay(_selectedDate!, date)) {
                        _selectedDate = null;
                      } else {
                        _selectedDate = date;
                      }
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.md),

                // Category Filter Chips
                SizedBox(
                  height: 42,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: <Widget>[
                      for (final tab in _ScheduleTab.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(
                              '${tab.label} (${_countForTab(data, tab)})',
                            ),
                            selected: _selectedTab == tab,
                            onSelected: (_) =>
                                setState(() => _selectedTab = tab),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Selected date indicator
                if (_selectedDate != null) ...<Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.filter_alt_rounded,
                        size: 16,
                        color: context.colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Showing ${DateFormat('EEE, MMM d').format(_selectedDate!)}',
                        style: context.textTheme.labelMedium?.copyWith(
                          color: context.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],

                // Appointment List or Empty State
                if (visibleAppointments.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: EmptyStateView(
                        icon: Icons.calendar_today_outlined,
                        title: 'No ${_selectedTab.label.toLowerCase()} shifts',
                        subtitle: _selectedDate != null
                            ? 'No appointments match this date in the selected tab.'
                            : 'Share an appointment or explore open cases to fill your schedule.',
                        actionLabel: _selectedDate != null
                            ? 'Show All Dates'
                            : 'Explore Cases',
                        onAction: () {
                          if (_selectedDate != null) {
                            setState(() => _selectedDate = null);
                          } else {
                            context.go(RoutePaths.explore);
                          }
                        },
                      ),
                    ),
                  )
                else
                  for (final item in visibleAppointments)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: AppointmentCard(
                        appointment: item,
                        showRoleTag: item.ownerDoctor.id == doctorId
                            ? 'Shared by you'
                            : item.acceptedDoctor?.id == doctorId
                                ? 'Accepted coverage'
                                : 'Requested by you',
                        onTap: () => context.push(
                          RoutePaths.appointmentDetailLocation(item.id),
                        ),
                      ),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CalendarCard extends StatelessWidget {
  const _CalendarCard({
    required this.focusedMonth,
    required this.selectedDate,
    required this.markedDates,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onDateTapped,
  });

  final DateTime focusedMonth;
  final DateTime? selectedDate;
  final Set<DateTime> markedDates;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onDateTapped;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final firstDayOfMonth = DateTime(focusedMonth.year, focusedMonth.month);
    final daysInMonth =
        DateTime(focusedMonth.year, focusedMonth.month + 1, 0).day;
    final leadingBlanks = firstDayOfMonth.weekday - 1; // Monday = 1
    const weekHeaders = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: <Widget>[
            // Month Header
            Row(
              children: <Widget>[
                Text(
                  DateFormat('MMMM yyyy').format(focusedMonth),
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Previous Month',
                  onPressed: onPreviousMonth,
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                IconButton(
                  tooltip: 'Next Month',
                  onPressed: onNextMonth,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),

            // Weekday Labels
            Row(
              children: <Widget>[
                for (final label in weekHeaders)
                  Expanded(
                    child: Center(
                      child: Text(
                        label,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),

            // Calendar Grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: leadingBlanks + daysInMonth,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemBuilder: (context, index) {
                if (index < leadingBlanks) {
                  return const SizedBox.shrink();
                }

                final day = index - leadingBlanks + 1;
                final date = DateTime(focusedMonth.year, focusedMonth.month, day);
                final isToday = date.year == today.year &&
                    date.month == today.month &&
                    date.day == today.day;
                final isSelected = selectedDate != null &&
                    date.year == selectedDate!.year &&
                    date.month == selectedDate!.month &&
                    date.day == selectedDate!.day;
                final hasEvent = markedDates.contains(date);

                return InkWell(
                  onTap: () => onDateTapped(date),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? context.colorScheme.primary
                          : isToday
                              ? context.colorScheme.primaryContainer
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          '$day',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: isSelected
                                ? context.colorScheme.onPrimary
                                : isToday
                                    ? context.colorScheme.primary
                                    : context.colorScheme.onSurface,
                            fontWeight: (isSelected || isToday || hasEvent)
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: hasEvent
                                ? (isSelected
                                    ? Colors.white
                                    : AppColors.secondary)
                                : Colors.transparent,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
