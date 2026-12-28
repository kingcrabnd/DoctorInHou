import 'package:flutter/foundation.dart';

import 'package:doctor_in_hou/features/appointments/models/doctor_profile.dart';

enum TransferRequestStatus {
  pending,
  approved,
  declined,
}

/// Request submitted by a covering doctor to take over a shared appointment.
@immutable
class TransferRequest {
  const TransferRequest({
    required this.id,
    required this.appointmentId,
    required this.requestingDoctor,
    required this.note,
    required this.requestedAt,
    this.status = TransferRequestStatus.pending,
  });

  final String id;
  final String appointmentId;
  final DoctorProfile requestingDoctor;
  final String note;
  final DateTime requestedAt;
  final TransferRequestStatus status;

  TransferRequest copyWith({
    TransferRequestStatus? status,
  }) {
    return TransferRequest(
      id: id,
      appointmentId: appointmentId,
      requestingDoctor: requestingDoctor,
      note: note,
      requestedAt: requestedAt,
      status: status ?? this.status,
    );
  }
}
