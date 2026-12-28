import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doctor_in_hou/features/appointments/models/appointment_status.dart';
import 'package:doctor_in_hou/features/appointments/models/medical_specialty.dart';
import 'package:doctor_in_hou/features/appointments/models/transfer_request.dart';
import 'package:doctor_in_hou/features/appointments/viewmodels/appointments_viewmodel.dart';

void main() {
  test('Full 6-step appointment transfer workflow calls repository APIs cleanly',
      () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final initial = await container.read(appointmentsViewModelProvider.future);
    final notifier = container.read(appointmentsViewModelProvider.notifier);

    // Step 1: Doctor A publishes a new appointment (POST /appointments)
    final publishResult = await notifier.publishAppointment(
      title: 'Evening Cardiology Tele-Review',
      specialty: MedicalSpecialty.cardiology,
      date: DateTime(2026, 12, 28),
      startTime: const TimeOfDay(hour: 18, minute: 0),
      endTime: const TimeOfDay(hour: 20, minute: 0),
      locationName: 'University Medical Center',
      locationAddress: '215 Hong Bang, District 5',
      city: 'Ho Chi Minh City',
      requiredQualifications: const <String>['Board Certified Cardiology'],
      description: 'Evening review for 5 stable outpatient cardiology cases.',
      compensationAmount: 300,
    );

    expect(publishResult.isSuccess, isTrue);
    final published = publishResult.dataOrNull!;
    final afterPublish = container.read(appointmentsViewModelProvider).value!;
    expect(afterPublish.appointments.length, initial.appointments.length + 1);
    expect(afterPublish.findById(published.id)?.status, AppointmentStatus.open);

    // Steps 2 & 3: Doctor B discovers an open appointment & submits a request
    final openPeerAppointment = afterPublish.openExploreAppointments.firstWhere(
      (item) =>
          item.ownerDoctor.id != afterPublish.currentDoctor.id &&
          item.status == AppointmentStatus.open,
    );

    final requestResult = await notifier.submitTakeoverRequest(
      appointmentId: openPeerAppointment.id,
      note: 'Available to cover this shift seamlessly.',
    );
    expect(requestResult.isSuccess, isTrue);

    final afterRequest = container.read(appointmentsViewModelProvider).value!;
    final updatedPeer = afterRequest.findById(openPeerAppointment.id)!;
    expect(updatedPeer.status, AppointmentStatus.pendingReview);
    expect(updatedPeer.hasRequestFrom(afterRequest.currentDoctor.id), isTrue);

    // Steps 4, 5 & 6: Doctor A reviews incoming request & confirms selected doctor
    final myPendingAppointment = afterRequest.incomingPendingAppointments.first;
    final candidateRequest = myPendingAppointment.pendingRequests.first;
    final notifCountBeforeConfirm = afterRequest.notifications.length;

    final confirmResult = await notifier.confirmTakeoverRequest(
      appointmentId: myPendingAppointment.id,
      requestId: candidateRequest.id,
    );
    expect(confirmResult.isSuccess, isTrue);

    final afterConfirm = container.read(appointmentsViewModelProvider).value!;
    final confirmedAppointment = afterConfirm.findById(myPendingAppointment.id)!;
    expect(confirmedAppointment.status, AppointmentStatus.confirmed);
    expect(
      confirmedAppointment.acceptedDoctor?.id,
      candidateRequest.requestingDoctor.id,
    );
    expect(
      confirmedAppointment.requests
          .firstWhere((r) => r.id == candidateRequest.id)
          .status,
      TransferRequestStatus.approved,
    );
    expect(afterConfirm.notifications.length, notifCountBeforeConfirm + 1);
  });

  test('Explore filters narrow open appointments by specialty and search query',
      () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(appointmentsViewModelProvider.future);
    final notifier = container.read(appointmentsViewModelProvider.notifier);

    notifier.selectSpecialty(MedicalSpecialty.pediatrics);
    final pediatricsOnly =
        container.read(appointmentsViewModelProvider).value!;
    expect(pediatricsOnly.filteredExploreAppointments, isNotEmpty);
    expect(
      pediatricsOnly.filteredExploreAppointments
          .every((item) => item.specialty == MedicalSpecialty.pediatrics),
      isTrue,
    );

    notifier.clearExploreFilters();
    final cleared = container.read(appointmentsViewModelProvider).value!;
    expect(cleared.exploreFilter.hasActiveFilters, isFalse);
  });
}
