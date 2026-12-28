import 'package:flutter/material.dart';

import 'package:doctor_in_hou/features/appointments/models/appointment_status.dart';
import 'package:doctor_in_hou/features/appointments/models/doctor_profile.dart';
import 'package:doctor_in_hou/features/appointments/models/medical_specialty.dart';
import 'package:doctor_in_hou/features/appointments/models/transfer_request.dart';
import 'package:doctor_in_hou/l10n/app_localizations.dart';

/// Request DTO sent when publishing a new shared appointment (`POST /appointments`).
@immutable
class CreateAppointmentPayload {
  const CreateAppointmentPayload({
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
    this.compensationAmount,
    this.compensationCurrency = 'USD',
    this.additionalNotes = '',
    this.patientCount = 6,
    this.isUrgent = false,
  });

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
  final int patientCount;
  final bool isUrgent;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'title': title.trim(),
      'specialty': specialty.toJson(),
      'date':
          '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
      'start_time': SharedAppointment.formatIsoTime(startTime),
      'end_time': SharedAppointment.formatIsoTime(endTime),
      'location_name': locationName.trim(),
      'location_address': locationAddress.trim(),
      'city': city.trim(),
      'required_qualifications': requiredQualifications,
      'description': description.trim(),
      'compensation_amount': compensationAmount,
      'compensation_currency': compensationCurrency,
      'additional_notes': additionalNotes.trim(),
      'patient_count': patientCount,
      'is_urgent': isUrgent,
    };
  }
}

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

  factory SharedAppointment.fromJson(Map<String, dynamic> json) {
    final rawQuals =
        json['required_qualifications'] ?? json['requiredQualifications'];
    final qualifications = rawQuals is List<dynamic>
        ? rawQuals.map((item) => item.toString()).toList()
        : const <String>[];

    final rawRequests = json['requests'];
    final requests = rawRequests is List<dynamic>
        ? rawRequests
            .whereType<Map<String, dynamic>>()
            .map(TransferRequest.fromJson)
            .toList()
        : const <TransferRequest>[];

    final acceptedJson = json['accepted_doctor'] ?? json['acceptedDoctor'];
    final rawCompensation =
        json['compensation_amount'] ?? json['compensationAmount'];

    return SharedAppointment(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '') as String,
      specialty: MedicalSpecialty.fromJson(json['specialty'] as String?),
      date: DateTime.tryParse((json['date'] ?? '') as String) ?? DateTime.now(),
      startTime: parseIsoTime(
        (json['start_time'] ?? json['startTime']) as String?,
      ),
      endTime: parseIsoTime(
        (json['end_time'] ?? json['endTime']) as String?,
        fallbackHour: 12,
      ),
      locationName:
          (json['location_name'] ?? json['locationName'] ?? '') as String,
      locationAddress:
          (json['location_address'] ?? json['locationAddress'] ?? '') as String,
      city: (json['city'] ?? '') as String,
      requiredQualifications: qualifications,
      description: (json['description'] ?? '') as String,
      compensationAmount:
          rawCompensation is num ? rawCompensation.toDouble() : null,
      compensationCurrency:
          (json['compensation_currency'] ?? json['compensationCurrency'] ?? 'USD')
              as String,
      additionalNotes:
          (json['additional_notes'] ?? json['additionalNotes'] ?? '') as String,
      ownerDoctor: DoctorProfile.fromJson(
        (json['owner_doctor'] ??
                json['ownerDoctor'] ??
                const <String, dynamic>{}) as Map<String, dynamic>,
      ),
      acceptedDoctor: acceptedJson is Map<String, dynamic>
          ? DoctorProfile.fromJson(acceptedJson)
          : null,
      status: AppointmentStatus.fromJson(json['status'] as String?),
      requests: requests,
      createdAt: DateTime.tryParse(
            (json['created_at'] ?? json['createdAt'] ?? '') as String,
          ) ??
          DateTime.now(),
      patientCount:
          ((json['patient_count'] ?? json['patientCount'] ?? 8) as num).toInt(),
      isUrgent: (json['is_urgent'] ?? json['isUrgent'] ?? false) as bool,
    );
  }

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

  String localizedCompensation(AppLocalizations l10n) {
    if (compensationAmount == null || compensationAmount == 0) {
      return l10n.peerExchange;
    }
    final amount = compensationAmount!.toStringAsFixed(0);
    return '\$$amount $compensationCurrency';
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'specialty': specialty.toJson(),
      'date': date.toIso8601String(),
      'start_time': formatIsoTime(startTime),
      'end_time': formatIsoTime(endTime),
      'location_name': locationName,
      'location_address': locationAddress,
      'city': city,
      'required_qualifications': requiredQualifications,
      'description': description,
      'compensation_amount': compensationAmount,
      'compensation_currency': compensationCurrency,
      'additional_notes': additionalNotes,
      'owner_doctor': ownerDoctor.toJson(),
      'accepted_doctor': acceptedDoctor?.toJson(),
      'status': status.toJson(),
      'requests': requests.map((item) => item.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'patient_count': patientCount,
      'is_urgent': isUrgent,
    };
  }

  static String formatIsoTime(TimeOfDay time) {
    final hh = time.hour.toString().padLeft(2, '0');
    final mm = time.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  static TimeOfDay parseIsoTime(
    String? value, {
    int fallbackHour = 9,
  }) {
    if (value == null || !value.contains(':')) {
      return TimeOfDay(hour: fallbackHour, minute: 0);
    }
    final parts = value.split(':');
    final hour = int.tryParse(parts[0]) ?? fallbackHour;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return TimeOfDay(hour: hour.clamp(0, 23), minute: minute.clamp(0, 59));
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
