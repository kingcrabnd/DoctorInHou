import 'package:flutter/foundation.dart';

/// Peer endorsement & rating left by a fellow doctor after a shift handoff.
@immutable
class DoctorReview {
  const DoctorReview({
    required this.id,
    required this.reviewerName,
    required this.reviewerSpecialty,
    required this.rating,
    required this.comment,
    required this.dateLabel,
    required this.appointmentTitle,
  });

  factory DoctorReview.fromJson(Map<String, dynamic> json) {
    return DoctorReview(
      id: (json['id'] ?? '').toString(),
      reviewerName:
          (json['reviewer_name'] ?? json['reviewerName'] ?? '') as String,
      reviewerSpecialty: (json['reviewer_specialty'] ??
          json['reviewerSpecialty'] ??
          '') as String,
      rating: ((json['rating'] ?? 5.0) as num).toDouble(),
      comment: (json['comment'] ?? '') as String,
      dateLabel: (json['date_label'] ?? json['dateLabel'] ?? '') as String,
      appointmentTitle: (json['appointment_title'] ??
          json['appointmentTitle'] ??
          '') as String,
    );
  }

  final String id;
  final String reviewerName;
  final String reviewerSpecialty;
  final double rating;
  final String comment;
  final String dateLabel;
  final String appointmentTitle;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'reviewer_name': reviewerName,
      'reviewer_specialty': reviewerSpecialty,
      'rating': rating,
      'comment': comment,
      'date_label': dateLabel,
      'appointment_title': appointmentTitle,
    };
  }
}
