import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:doctor_in_hou/features/appointments/models/app_notification.dart';
import 'package:doctor_in_hou/features/appointments/models/appointment_status.dart';
import 'package:doctor_in_hou/features/appointments/models/doctor_profile.dart';
import 'package:doctor_in_hou/features/appointments/models/medical_specialty.dart';
import 'package:doctor_in_hou/features/appointments/models/shared_appointment.dart';
import 'package:doctor_in_hou/features/appointments/models/transfer_request.dart';
import 'package:doctor_in_hou/features/appointments/repositories/appointment_repository.dart';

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

  /// Upcoming confirmed appointments involving the current doctor.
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
    List<SharedAppointment>? appointments,
    List<AppNotification>? notifications,
    ExploreFilter? exploreFilter,
  }) {
    return AppointmentsState(
      currentDoctor: currentDoctor,
      appointments: appointments ?? this.appointments,
      notifications: notifications ?? this.notifications,
      exploreFilter: exploreFilter ?? this.exploreFilter,
    );
  }
}

/// Riverpod ViewModel orchestrating the 6-step Doctor Connect transfer flow.
class AppointmentsViewModel extends AsyncNotifier<AppointmentsState> {
  @override
  Future<AppointmentsState> build() async {
    final repository = ref.watch(appointmentRepositoryProvider);
    final result = await repository.fetchAppointments();
    return result.when(
      success: (appointments) => AppointmentsState(
        currentDoctor: repository.currentDoctor,
        appointments: appointments,
        notifications: repository.getInitialNotifications(),
      ),
      failure: (error) => throw error,
    );
  }

  Future<void> refresh() async {
    final current = state.valueOrNull;
    final repository = ref.read(appointmentRepositoryProvider);
    final result = await repository.fetchAppointments();
    result.when(
      success: (appointments) {
        if (current != null) {
          state = AsyncData<AppointmentsState>(current);
        } else {
          state = AsyncData<AppointmentsState>(
            AppointmentsState(
              currentDoctor: repository.currentDoctor,
              appointments: appointments,
              notifications: repository.getInitialNotifications(),
            ),
          );
        }
      },
      failure: (error) {
        state = AsyncError<AppointmentsState>(error, StackTrace.current);
      },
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

  /// Step 1: Doctor A publishes a new shared appointment.
  SharedAppointment? publishAppointment({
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
  }) {
    final current = state.valueOrNull;
    if (current == null) {
      return null;
    }

    final now = DateTime.now();
    final created = SharedAppointment(
      id: 'apt_${now.millisecondsSinceEpoch}',
      title: title.trim(),
      specialty: specialty,
      date: DateTime(date.year, date.month, date.day),
      startTime: startTime,
      endTime: endTime,
      locationName: locationName.trim(),
      locationAddress: locationAddress.trim(),
      city: city.trim(),
      requiredQualifications: requiredQualifications,
      description: description.trim(),
      compensationAmount: compensationAmount,
      additionalNotes: additionalNotes.trim(),
      ownerDoctor: current.currentDoctor,
      status: AppointmentStatus.open,
      createdAt: now,
      patientCount: patientCount,
      isUrgent: isUrgent,
    );

    final notification = AppNotification(
      id: 'notif_${now.millisecondsSinceEpoch}',
      title: 'Appointment published',
      body:
          '"${created.title}" is now visible to verified ${specialty.label} doctors.',
      timestamp: now,
      type: NotificationType.appointmentPublished,
      appointmentId: created.id,
    );

    state = AsyncData<AppointmentsState>(
      current.copyWith(
        appointments: <SharedAppointment>[created, ...current.appointments],
        notifications: <AppNotification>[notification, ...current.notifications],
      ),
    );
    return created;
  }

  /// Step 3: Doctor B submits a request to take over an open appointment.
  bool submitTakeoverRequest({
    required String appointmentId,
    required String note,
  }) {
    final current = state.valueOrNull;
    if (current == null) {
      return false;
    }

    final target = current.findById(appointmentId);
    if (target == null ||
        target.ownerDoctor.id == current.currentDoctor.id ||
        target.hasRequestFrom(current.currentDoctor.id)) {
      return false;
    }

    final now = DateTime.now();
    final newRequest = TransferRequest(
      id: 'req_${now.millisecondsSinceEpoch}',
      appointmentId: appointmentId,
      requestingDoctor: current.currentDoctor,
      note: note.trim().isEmpty
          ? 'Available and qualified to cover this clinic block.'
          : note.trim(),
      requestedAt: now,
    );

    final updatedAppointments = current.appointments.map((item) {
      if (item.id != appointmentId) {
        return item;
      }
      return item.copyWith(
        status: AppointmentStatus.pendingReview,
        requests: <TransferRequest>[...item.requests, newRequest],
      );
    }).toList();

    final notification = AppNotification(
      id: 'notif_${now.millisecondsSinceEpoch}',
      title: 'Takeover request submitted',
      body:
          '${target.ownerDoctor.fullName} has been notified of your request '
          'for "${target.title}".',
      timestamp: now,
      type: NotificationType.requestSubmitted,
      appointmentId: appointmentId,
    );

    state = AsyncData<AppointmentsState>(
      current.copyWith(
        appointments: updatedAppointments,
        notifications: <AppNotification>[notification, ...current.notifications],
      ),
    );
    return true;
  }

  /// Steps 5 & 6: Doctor A confirms the selected doctor; both doctors receive
  /// confirmation notifications.
  bool confirmTakeoverRequest({
    required String appointmentId,
    required String requestId,
  }) {
    final current = state.valueOrNull;
    if (current == null) {
      return false;
    }

    final target = current.findById(appointmentId);
    if (target == null) {
      return false;
    }

    TransferRequest? selected;
    for (final request in target.requests) {
      if (request.id == requestId) {
        selected = request;
        break;
      }
    }
    if (selected == null) {
      return false;
    }

    final now = DateTime.now();
    final updatedAppointments = current.appointments.map((item) {
      if (item.id != appointmentId) {
        return item;
      }
      final updatedRequests = item.requests.map((request) {
        if (request.id == requestId) {
          return request.copyWith(status: TransferRequestStatus.approved);
        }
        return request.copyWith(status: TransferRequestStatus.declined);
      }).toList();

      return item.copyWith(
        status: AppointmentStatus.confirmed,
        acceptedDoctor: selected!.requestingDoctor,
        requests: updatedRequests,
      );
    }).toList();

    final notification = AppNotification(
      id: 'notif_${now.millisecondsSinceEpoch}',
      title: 'Appointment transfer confirmed',
      body:
          '${selected.requestingDoctor.fullName} is confirmed to cover '
          '"${target.title}". Confirmation sent to both doctors.',
      timestamp: now,
      type: NotificationType.transferConfirmed,
      appointmentId: appointmentId,
    );

    state = AsyncData<AppointmentsState>(
      current.copyWith(
        appointments: updatedAppointments,
        notifications: <AppNotification>[notification, ...current.notifications],
      ),
    );
    return true;
  }

  /// Doctor A declines a candidate's takeover request.
  void declineTakeoverRequest({
    required String appointmentId,
    required String requestId,
  }) {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }

    final updatedAppointments = current.appointments.map((item) {
      if (item.id != appointmentId) {
        return item;
      }
      final updatedRequests = item.requests.map((request) {
        if (request.id == requestId) {
          return request.copyWith(status: TransferRequestStatus.declined);
        }
        return request;
      }).toList();

      final hasRemainingPending = updatedRequests.any(
        (request) => request.status == TransferRequestStatus.pending,
      );

      return item.copyWith(
        status: hasRemainingPending
            ? AppointmentStatus.pendingReview
            : AppointmentStatus.open,
        requests: updatedRequests,
      );
    }).toList();

    state = AsyncData<AppointmentsState>(
      current.copyWith(appointments: updatedAppointments),
    );
  }

  void markAllNotificationsRead() {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData<AppointmentsState>(
      current.copyWith(
        notifications: current.notifications
            .map((item) => item.copyWith(isRead: true))
            .toList(),
      ),
    );
  }
}

final appointmentsViewModelProvider =
    AsyncNotifierProvider<AppointmentsViewModel, AppointmentsState>(
  AppointmentsViewModel.new,
);
