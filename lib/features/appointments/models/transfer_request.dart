import 'package:flutter/foundation.dart';

import 'package:doctor_in_hou/features/appointments/models/doctor_profile.dart';

enum TransferRequestStatus {
  pending,
  approved,
  declined;

  String toJson() => name;

  static TransferRequestStatus fromJson(String? value) {
    final normalized = (value ?? '').trim().toLowerCase();
    for (final item in TransferRequestStatus.values) {
      if (item.name == normalized) {
        return item;
      }
    }
    return TransferRequestStatus.pending;
  }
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

  factory TransferRequest.fromJson(Map<String, dynamic> json) {
    return TransferRequest(
      id: (json['id'] ?? '').toString(),
      appointmentId:
          (json['appointment_id'] ?? json['appointmentId'] ?? '').toString(),
      requestingDoctor: DoctorProfile.fromJson(
        (json['requesting_doctor'] ??
                json['requestingDoctor'] ??
                const <String, dynamic>{}) as Map<String, dynamic>,
      ),
      note: (json['note'] ?? '') as String,
      requestedAt: DateTime.tryParse(
            (json['requested_at'] ?? json['requestedAt'] ?? '') as String,
          ) ??
          DateTime.now(),
      status: TransferRequestStatus.fromJson(json['status'] as String?),
    );
  }

  final String id;
  final String appointmentId;
  final DoctorProfile requestingDoctor;
  final String note;
  final DateTime requestedAt;
  final TransferRequestStatus status;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'appointment_id': appointmentId,
      'requesting_doctor': requestingDoctor.toJson(),
      'note': note,
      'requested_at': requestedAt.toIso8601String(),
      'status': status.toJson(),
    };
  }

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
