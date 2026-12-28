import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:doctor_in_hou/core/router/route_paths.dart';
import 'package:doctor_in_hou/core/theme/app_spacing.dart';
import 'package:doctor_in_hou/core/utils/extensions/build_context_ext.dart';
import 'package:doctor_in_hou/core/widgets/empty_state_view.dart';
import 'package:doctor_in_hou/core/widgets/error_view.dart';
import 'package:doctor_in_hou/core/widgets/loading_shimmer.dart';
import 'package:doctor_in_hou/features/appointments/models/medical_specialty.dart';
import 'package:doctor_in_hou/features/appointments/viewmodels/appointments_viewmodel.dart';
import 'package:doctor_in_hou/features/appointments/views/widgets/appointment_card.dart';

/// Screen 2: Explore shared medical appointments with search, specialty,
/// date, and location filters.
class ExploreAppointmentsScreen extends ConsumerStatefulWidget {
  const ExploreAppointmentsScreen({super.key});

  @override
  ConsumerState<ExploreAppointmentsScreen> createState() =>
      _ExploreAppointmentsScreenState();
}

class _ExploreAppointmentsScreenState
    extends ConsumerState<ExploreAppointmentsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(DateTime? currentDate) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: currentDate ?? now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 90)),
    );
    if (picked != null) {
      ref.read(appointmentsViewModelProvider.notifier).selectDate(picked);
    }
  }

  Future<void> _pickCity(List<String> cities, String? selectedCity) async {
    final l10n = context.l10n;
    final chosen = await showModalBottomSheet<String?>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.filterByLocation,
                style: sheetContext.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                leading: const Icon(Icons.public_rounded),
                title: Text(l10n.allLocations),
                trailing: selectedCity == null
                    ? Icon(
                        Icons.check_circle_rounded,
                        color: sheetContext.colorScheme.primary,
                      )
                    : null,
                onTap: () => Navigator.of(sheetContext).pop(''),
              ),
              for (final city in cities)
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  leading: const Icon(Icons.location_city_rounded),
                  title: Text(city),
                  trailing: selectedCity == city
                      ? Icon(
                          Icons.check_circle_rounded,
                          color: sheetContext.colorScheme.primary,
                        )
                      : null,
                  onTap: () => Navigator.of(sheetContext).pop(city),
                ),
            ],
          ),
        ),
      ),
    );

    if (chosen != null) {
      ref
          .read(appointmentsViewModelProvider.notifier)
          .selectCity(chosen.isEmpty ? null : chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localeCode = Localizations.localeOf(context).languageCode;
    final asyncState = ref.watch(appointmentsViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.exploreCasesTitle),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.shareAnAppointment,
            onPressed: () => context.push(RoutePaths.shareAppointment),
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
      body: asyncState.when(
        loading: () => const LoadingCardList(itemCount: 4),
        error: (error, _) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(appointmentsViewModelProvider),
        ),
        data: (data) {
          final filter = data.exploreFilter;
          final filtered = data.filteredExploreAppointments;
          final notifier = ref.read(appointmentsViewModelProvider.notifier);

          return RefreshIndicator(
            onRefresh: notifier.refresh,
            child: CustomScrollView(
              slivers: <Widget>[
                // Search Bar + Date & Location Filters + Specialty Chips
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.xs,
                      AppSpacing.md,
                      AppSpacing.sm,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        TextField(
                          controller: _searchController,
                          onChanged: notifier.updateSearchQuery,
                          decoration: InputDecoration(
                            hintText: l10n.searchExploreHint,
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: filter.query.isNotEmpty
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
                        const SizedBox(height: AppSpacing.sm),

                        // Date & Location quick filters
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: <Widget>[
                              FilterChip(
                                avatar: const Icon(
                                  Icons.calendar_month_rounded,
                                  size: 18,
                                ),
                                selected: filter.date != null,
                                label: Text(
                                  filter.date != null
                                      ? DateFormat('MMM d', localeCode)
                                          .format(filter.date!)
                                      : l10n.anyDate,
                                ),
                                onSelected: (_) => _pickDate(filter.date),
                                onDeleted: filter.date != null
                                    ? () => notifier.selectDate(null)
                                    : null,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              FilterChip(
                                avatar: const Icon(
                                  Icons.location_on_rounded,
                                  size: 18,
                                ),
                                selected: filter.city != null,
                                label: Text(filter.city ?? l10n.allLocations),
                                onSelected: (_) =>
                                    _pickCity(data.availableCities, filter.city),
                                onDeleted: filter.city != null
                                    ? () => notifier.selectCity(null)
                                    : null,
                              ),
                              if (filter.hasActiveFilters) ...<Widget>[
                                const SizedBox(width: AppSpacing.xs),
                                ActionChip(
                                  avatar: const Icon(
                                    Icons.restart_alt_rounded,
                                    size: 18,
                                  ),
                                  label: Text(l10n.resetFilters),
                                  onPressed: () {
                                    _searchController.clear();
                                    notifier.clearExploreFilters();
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),

                        // Specialty horizontal filter chips
                        SizedBox(
                          height: 40,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: <Widget>[
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(l10n.allSpecialties),
                                  selected: filter.specialty == null,
                                  onSelected: (_) =>
                                      notifier.selectSpecialty(null),
                                ),
                              ),
                              for (final specialty in MedicalSpecialty.values)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    avatar: Icon(
                                      specialty.icon,
                                      size: 16,
                                      color: filter.specialty == specialty
                                          ? context.colorScheme.primary
                                          : context
                                              .colorScheme.onSurfaceVariant,
                                    ),
                                    label: Text(specialty.localizedLabel(l10n)),
                                    selected: filter.specialty == specialty,
                                    onSelected: (_) => notifier.selectSpecialty(
                                      filter.specialty == specialty
                                          ? null
                                          : specialty,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          l10n.casesAvailable(filtered.length),
                          style: context.textTheme.labelMedium?.copyWith(
                            color: context.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Appointment List or Empty State
                if (filtered.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyStateView(
                      icon: Icons.medical_services_outlined,
                      title: l10n.noMatchingAppointmentsTitle,
                      subtitle: l10n.noMatchingAppointmentsSubtitle,
                      actionLabel: filter.hasActiveFilters
                          ? l10n.clearAllFilters
                          : null,
                      onAction: filter.hasActiveFilters
                          ? () {
                              _searchController.clear();
                              notifier.clearExploreFilters();
                            }
                          : null,
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      0,
                      AppSpacing.md,
                      104,
                    ),
                    sliver: SliverList.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        return AppointmentCard(
                          appointment: item,
                          onTap: () => context.push(
                            RoutePaths.appointmentDetailLocation(item.id),
                          ),
                        );
                      },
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
