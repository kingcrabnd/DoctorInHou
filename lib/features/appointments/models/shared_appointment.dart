import 'package:flutter/material.dart';

import 'package:doctor_in_hou/features/appointments/models/appointment_status.dart';
import 'package:doctor_in_hou/features/appointments/models/doctor_profile.dart';
import 'package:doctor_in_hou/features/appointments/models/medical_specialty.dart';
import 'package:doctor_in_hou/features/appointments/models/transfer_request.dart';

/// Core domain entity representing a clinical appointment or outpatient shift
/// shared by one doctor for qualified coverage by another doctor.
@immutable
class SharedAppointment {
  const SharedAppointment({
    required this.id,
    required this.title,
    required this.specialty,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.locationName,
    required this.locationAddress,
    required this.city,
    required this.requiredQualifications,
    required this.description,
    required this.ownerDoctor,
    required this.status,
    required this.createdAt,
    this.compensationAmount,
    this.compensationCurrency = 'USD',
    this.additionalNotes = '',
    this.acceptedDoctor,
    this.requests = const <TransferRequest>[],
    this.patientCount = 8,
    this.isUrgent = false,
  });

  final String id;
  final String title;
  final MedicalSpecialty specialty;
  final DateTime date;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final String locationName;
  final String locationAddress;
  final String city;
  final List<String> requiredQualifications;
  final String description;
  final double? compensationAmount;
  final String compensationCurrency;
  final String additionalNotes;
  final DoctorProfile ownerDoctor;
  final DoctorProfile? acceptedDoctor;
  final AppointmentStatus status;
  final List<TransferRequest> requests;
  final DateTime createdAt;
  final int patientCount;
  final bool isUrgent;

  List<TransferRequest> get pendingRequests => requests
      .where((request) => request.status == TransferRequestStatus.pending)
      .toList();

  bool hasRequestFrom(String doctorId) {
    return requests.any((request) => request.requestingDoctor.id == doctorId);
  }

  String get formattedTimeRange {
    return '${_formatTime(startTime)} – ${_formatTime(endTime)}';
  }

  String get formattedCompensation {
    if (compensationAmount == null || compensationAmount == 0) {
      return 'Peer Exchange';
    }
    final amount = compensationAmount!.toStringAsFixed(0);
    return '\$$amount $compensationCurrency';
  }

  static String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  SharedAppointment copyWith({
    String? title,
    MedicalSpecialty? specialty,
    DateTime? date,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    String? locationName,
    String? locationAddress,
    String? city,
    List<String>? requiredQualifications,
    String? description,
    double? compensationAmount,
    String? additionalNotes,
    DoctorProfile? acceptedDoctor,
    AppointmentStatus? status,
    List<TransferRequest>? requests,
    bool? isUrgent,
  }) {
    return SharedAppointment(
      id: id,
      title: title ?? this.title,
      specialty: specialty ?? this.specialty,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      locationName: locationName ?? this.locationName,
      locationAddress: locationAddress ?? this.locationAddress,
      city: city ?? this.city,
      requiredQualifications:
          requiredQualifications ?? this.requiredQualifications,
      description: description ?? this.description,
      compensationAmount: compensationAmount ?? this.compensationAmount,
      compensationCurrency: compensationCurrency,
      additionalNotes: additionalNotes ?? this.additionalNotes,
      ownerDoctor: ownerDoctor,
      acceptedDoctor: acceptedDoctor ?? this.acceptedDoctor,
      status: status ?? this.status,
      requests: requests ?? this.requests,
      createdAt: createdAt,
      patientCount: patientCount,
      isUrgent: isUrgent ?? this.isUrgent,
    );
  }
}
