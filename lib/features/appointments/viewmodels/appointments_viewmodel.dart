import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:doctor_in_hou/core/error/app_exception.dart';
import 'package:doctor_in_hou/core/error/result.dart';
import 'package:doctor_in_hou/features/appointments/models/app_notification.dart';
import 'package:doctor_in_hou/features/appointments/models/appointment_status.dart';
import 'package:doctor_in_hou/features/appointments/models/doctor_profile.dart';
import 'package:doctor_in_hou/features/appointments/models/medical_specialty.dart';
import 'package:doctor_in_hou/features/appointments/models/shared_appointment.dart';
import 'package:doctor_in_hou/features/appointments/repositories/appointment_repository.dart';
import 'package:doctor_in_hou/features/profile/repositories/profile_repository.dart';

/// Filter criteria for the Explore Appointments screen.
@immutable
class ExploreFilter {
  const ExploreFilter({
    this.query = '',
    this.specialty,
    this.city,
    this.date,
  });

  final String query;
  final MedicalSpecialty? specialty;
  final String? city;
  final DateTime? date;

  bool get hasActiveFilters =>
      query.trim().isNotEmpty ||
      specialty != null ||
      (city != null && city!.isNotEmpty) ||
      date != null;

  ExploreFilter copyWith({
    String? query,
    MedicalSpecialty? specialty,
    bool clearSpecialty = false,
    String? city,
    bool clearCity = false,
    DateTime? date,
    bool clearDate = false,
  }) {
    return ExploreFilter(
      query: query ?? this.query,
      specialty: clearSpecialty ? null : (specialty ?? this.specialty),
      city: clearCity ? null : (city ?? this.city),
      date: clearDate ? null : (date ?? this.date),
    );
  }
}

/// Complete state for all shared medical appointments & transfer notifications.
@immutable
class AppointmentsState {
  const AppointmentsState({
    required this.currentDoctor,
    required this.appointments,
    required this.notifications,
    this.exploreFilter = const ExploreFilter(),
  });

  final DoctorProfile currentDoctor;
  final List<SharedAppointment> appointments;
  final List<AppNotification> notifications;
  final ExploreFilter exploreFilter;

  int get unreadNotificationCount =>
      notifications.where((item) => !item.isRead).length;

  /// Appointments owned by the current doctor that still have pending requests.
  List<SharedAppointment> get incomingPendingAppointments => appointments
      .where(
        (item) =>
            item.ownerDoctor.id == currentDoctor.id &&
            item.pendingRequests.isNotEmpty &&
            item.status == AppointmentStatus.pendingReview,
      )
      .toList();

  /// Total count of individual incoming doctor requests waiting for review.
  int get totalPendingRequestCount => incomingPendingAppointments.fold<int>(
        0,
        (total, item) => total + item.pendingRequests.length,
      );

  /// Upcoming confirmed or active appointments involving the current doctor.
  List<SharedAppointment> get upcomingMyAppointments {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return appointments.where((item) {
      final isMine = item.ownerDoctor.id == currentDoctor.id ||
          item.acceptedDoctor?.id == currentDoctor.id;
      final isUpcoming = !item.date.isBefore(today);
      return isMine &&
          isUpcoming &&
          item.status != AppointmentStatus.completed &&
          item.status != AppointmentStatus.cancelled;
    }).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  /// Appointments scheduled for today involving the current doctor.
  List<SharedAppointment> get todaysAppointments {
    final now = DateTime.now();
    return appointments.where((item) {
      final isMine = item.ownerDoctor.id == currentDoctor.id ||
          item.acceptedDoctor?.id == currentDoctor.id;
      return isMine && _isSameDay(item.date, now);
    }).toList();
  }

  /// Open appointments shared by other doctors (discoverable on Explore/Home).
  List<SharedAppointment> get openExploreAppointments {
    return appointments
        .where(
          (item) =>
              item.status == AppointmentStatus.open ||
              (item.status == AppointmentStatus.pendingReview &&
                  item.ownerDoctor.id != currentDoctor.id),
        )
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Filtered Explore list matching search query, specialty, city, and date.
  List<SharedAppointment> get filteredExploreAppointments {
    final normalizedQuery = exploreFilter.query.trim().toLowerCase();
    return openExploreAppointments.where((item) {
      if (exploreFilter.specialty != null &&
          item.specialty != exploreFilter.specialty) {
        return false;
      }
      if (exploreFilter.city != null &&
          exploreFilter.city!.isNotEmpty &&
          item.city != exploreFilter.city) {
        return false;
      }
      if (exploreFilter.date != null &&
          !_isSameDay(item.date, exploreFilter.date!)) {
        return false;
      }
      if (normalizedQuery.isNotEmpty) {
        final searchable = '${item.title} ${item.specialty.label} '
                '${item.ownerDoctor.fullName} ${item.locationName} '
                '${item.city} ${item.description}'
            .toLowerCase();
        if (!searchable.contains(normalizedQuery)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  List<String> get availableCities {
    final cities = appointments.map((item) => item.city).toSet().toList()
      ..sort();
    return cities;
  }

  List<SharedAppointment> get sharedByMe => appointments
      .where((item) => item.ownerDoctor.id == currentDoctor.id)
      .toList()
    ..sort((a, b) => b.date.compareTo(a.date));

  List<SharedAppointment> get acceptedByMe => appointments
      .where((item) => item.acceptedDoctor?.id == currentDoctor.id)
      .toList()
    ..sort((a, b) => b.date.compareTo(a.date));

  List<SharedAppointment> get pendingForMe => appointments.where((item) {
        final isMyPendingOffer = item.ownerDoctor.id == currentDoctor.id &&
            item.status == AppointmentStatus.pendingReview;
        final isMyPendingRequest = item.hasRequestFrom(currentDoctor.id) &&
            item.status == AppointmentStatus.pendingReview;
        return isMyPendingOffer || isMyPendingRequest;
      }).toList()
        ..sort((a, b) => a.date.compareTo(b.date));

  List<SharedAppointment> get completedByMe => appointments.where((item) {
        final isMine = item.ownerDoctor.id == currentDoctor.id ||
            item.acceptedDoctor?.id == currentDoctor.id;
        return isMine && item.status == AppointmentStatus.completed;
      }).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  SharedAppointment? findById(String id) {
    for (final item in appointments) {
      if (item.id == id) {
        return item;
      }
    }
    return null;
  }

  static bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  AppointmentsState copyWith({
    DoctorProfile? currentDoctor,
    List<SharedAppointment>? appointments,
    List<AppNotification>? notifications,
    ExploreFilter? exploreFilter,
  }) {
    return AppointmentsState(
      currentDoctor: currentDoctor ?? this.currentDoctor,
      appointments: appointments ?? this.appointments,
      notifications: notifications ?? this.notifications,
      exploreFilter: exploreFilter ?? this.exploreFilter,
    );
  }
}

/// Riverpod ViewModel orchestrating all Appointment & Notification API calls.
class AppointmentsViewModel extends AsyncNotifier<AppointmentsState> {
  @override
  Future<AppointmentsState> build() async {
    return _fetchInitialBundle();
  }

  Future<AppointmentsState> _fetchInitialBundle({
    ExploreFilter exploreFilter = const ExploreFilter(),
  }) async {
    final profileRepo = ref.read(profileRepositoryProvider);
    final appointmentRepo = ref.read(appointmentRepositoryProvider);

    final doctorFuture = profileRepo.fetchCurrentDoctorProfile();
    final appointmentsFuture = appointmentRepo.fetchAppointments(
      query: exploreFilter.query,
      specialty: exploreFilter.specialty,
      city: exploreFilter.city,
      date: exploreFilter.date,
    );
    final notificationsFuture = appointmentRepo.fetchNotifications();

    final doctorResult = await doctorFuture;
    final appointmentsResult = await appointmentsFuture;
    final notificationsResult = await notificationsFuture;

    final doctor = doctorResult.when(
      success: (profile) => profile,
      failure: (error) => throw error,
    );
    final appointments = appointmentsResult.when(
      success: (list) => list,
      failure: (error) => throw error,
    );
    final notifications = notificationsResult.when(
      success: (list) => list,
      failure: (_) => const <AppNotification>[],
    );

    return AppointmentsState(
      currentDoctor: doctor,
      appointments: appointments,
      notifications: notifications,
      exploreFilter: exploreFilter,
    );
  }

  /// Refreshes appointments and notifications from the backend API.
  Future<void> refresh() async {
    final currentFilter =
        state.valueOrNull?.exploreFilter ?? const ExploreFilter();
    state = await AsyncValue.guard(
      () => _fetchInitialBundle(exploreFilter: currentFilter),
    );
  }

  void updateSearchQuery(String query) {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData<AppointmentsState>(
      current.copyWith(
        exploreFilter: current.exploreFilter.copyWith(query: query),
      ),
    );
  }

  void selectSpecialty(MedicalSpecialty? specialty) {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData<AppointmentsState>(
      current.copyWith(
        exploreFilter: specialty == null
            ? current.exploreFilter.copyWith(clearSpecialty: true)
            : current.exploreFilter.copyWith(specialty: specialty),
      ),
    );
  }

  void selectCity(String? city) {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData<AppointmentsState>(
      current.copyWith(
        exploreFilter: city == null || city.isEmpty
            ? current.exploreFilter.copyWith(clearCity: true)
            : current.exploreFilter.copyWith(city: city),
      ),
    );
  }

  void selectDate(DateTime? date) {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData<AppointmentsState>(
      current.copyWith(
        exploreFilter: date == null
            ? current.exploreFilter.copyWith(clearDate: true)
            : current.exploreFilter.copyWith(date: date),
      ),
    );
  }

  void clearExploreFilters() {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData<AppointmentsState>(
      current.copyWith(exploreFilter: const ExploreFilter()),
    );
  }

  /// Step 1: Calls `POST /appointments` to publish a new shared appointment.
  Future<Result<SharedAppointment>> publishAppointment({
    required String title,
    required MedicalSpecialty specialty,
    required DateTime date,
    required TimeOfDay startTime,
    required TimeOfDay endTime,
    required String locationName,
    required String locationAddress,
    required String city,
    required List<String> requiredQualifications,
    required String description,
    double? compensationAmount,
    String additionalNotes = '',
    int patientCount = 6,
    bool isUrgent = false,
  }) async {
    final current = state.valueOrNull;
    if (current == null) {
      return const Failure<SharedAppointment>(
        UnknownException(message: 'Appointments state is not ready yet.'),
      );
    }

    final payload = CreateAppointmentPayload(
      title: title,
      specialty: specialty,
      date: date,
      startTime: startTime,
      endTime: endTime,
      locationName: locationName,
      locationAddress: locationAddress,
      city: city,
      requiredQualifications: requiredQualifications,
      description: description,
      compensationAmount: compensationAmount,
      additionalNotes: additionalNotes,
      patientCount: patientCount,
      isUrgent: isUrgent,
    );

    final repository = ref.read(appointmentRepositoryProvider);
    final result = await repository.createAppointment(payload);

    if (result case Success<SharedAppointment>(data: final created)) {
      final latestNotifs = await repository.fetchNotifications();
      state = AsyncData<AppointmentsState>(
        current.copyWith(
          appointments: <SharedAppointment>[created, ...current.appointments],
          notifications: latestNotifs.dataOrNull ?? current.notifications,
        ),
      );
    }

    return result;
  }

  /// Step 3: Calls `POST /appointments/:id/requests` to request takeover.
  Future<Result<SharedAppointment>> submitTakeoverRequest({
    required String appointmentId,
    required String note,
  }) async {
    final current = state.valueOrNull;
    if (current == null) {
      return const Failure<SharedAppointment>(
        UnknownException(message: 'Appointments state is not ready yet.'),
      );
    }

    final repository = ref.read(appointmentRepositoryProvider);
    final result = await repository.submitTakeoverRequest(
      appointmentId: appointmentId,
      note: note,
    );

    if (result case Success<SharedAppointment>(data: final updated)) {
      final latestNotifs = await repository.fetchNotifications();
      state = AsyncData<AppointmentsState>(
        current.copyWith(
          appointments: _replaceAppointment(current.appointments, updated),
          notifications: latestNotifs.dataOrNull ?? current.notifications,
        ),
      );
    }

    return result;
  }

  /// Steps 5 & 6: Calls `POST /appointments/:id/requests/:requestId/confirm`.
  Future<Result<SharedAppointment>> confirmTakeoverRequest({
    required String appointmentId,
    required String requestId,
  }) async {
    final current = state.valueOrNull;
    if (current == null) {
      return const Failure<SharedAppointment>(
        UnknownException(message: 'Appointments state is not ready yet.'),
      );
    }

    final repository = ref.read(appointmentRepositoryProvider);
    final result = await repository.confirmTakeoverRequest(
      appointmentId: appointmentId,
      requestId: requestId,
    );

    if (result case Success<SharedAppointment>(data: final updated)) {
      final latestNotifs = await repository.fetchNotifications();
      state = AsyncData<AppointmentsState>(
        current.copyWith(
          appointments: _replaceAppointment(current.appointments, updated),
          notifications: latestNotifs.dataOrNull ?? current.notifications,
        ),
      );
    }

    return result;
  }

  /// Calls `POST /appointments/:id/requests/:requestId/decline`.
  Future<Result<SharedAppointment>> declineTakeoverRequest({
    required String appointmentId,
    required String requestId,
  }) async {
    final current = state.valueOrNull;
    if (current == null) {
      return const Failure<SharedAppointment>(
        UnknownException(message: 'Appointments state is not ready yet.'),
      );
    }

    final repository = ref.read(appointmentRepositoryProvider);
    final result = await repository.declineTakeoverRequest(
      appointmentId: appointmentId,
      requestId: requestId,
    );

    if (result case Success<SharedAppointment>(data: final updated)) {
      state = AsyncData<AppointmentsState>(
        current.copyWith(
          appointments: _replaceAppointment(current.appointments, updated),
        ),
      );
    }

    return result;
  }

  /// Calls `PATCH /notifications/read-all`.
  Future<Result<void>> markAllNotificationsRead() async {
    final current = state.valueOrNull;
    if (current == null) {
      return const Success<void>(null);
    }

    final result =
        await ref.read(appointmentRepositoryProvider).markAllNotificationsRead();

    if (result.isSuccess) {
      state = AsyncData<AppointmentsState>(
        current.copyWith(
          notifications: current.notifications
              .map((item) => item.copyWith(isRead: true))
              .toList(),
        ),
      );
    }

    return result;
  }

  static List<SharedAppointment> _replaceAppointment(
    List<SharedAppointment> list,
    SharedAppointment updated,
  ) {
    return list
        .map((item) => item.id == updated.id ? updated : item)
        .toList();
  }
}

final appointmentsViewModelProvider =
    AsyncNotifierProvider<AppointmentsViewModel, AppointmentsState>(
  AppointmentsViewModel.new,
);
