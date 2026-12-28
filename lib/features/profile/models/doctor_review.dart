import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

  final String id;
  final String reviewerName;
  final String reviewerSpecialty;
  final double rating;
  final String comment;
  final String dateLabel;
  final String appointmentTitle;
}

final doctorReviewsProvider = Provider<List<DoctorReview>>((ref) {
  return const <DoctorReview>[
    DoctorReview(
      id: 'rev_001',
      reviewerName: 'Dr. Linh Tran',
      reviewerSpecialty: 'Cardiology • FV Healthcare',
      rating: 5.0,
      comment:
          'Exceptionally thorough clinical handoff notes and seamless '
          'communication with our nursing team. Patients felt completely at ease.',
      dateLabel: '4 days ago',
      appointmentTitle: 'Diagnostic Echocardiography & Consultation',
    ),
    DoctorReview(
      id: 'rev_002',
      reviewerName: 'Dr. David Pham',
      reviewerSpecialty: 'Internal Medicine • Vinmec',
      rating: 4.9,
      comment:
          'Punctual, calm, and very clear follow-up summaries in the EHR. '
          'Would gladly collaborate on shift coverage again.',
      dateLabel: '2 weeks ago',
      appointmentTitle: 'Hypertension & Preventive Heart Clinic',
    ),
    DoctorReview(
      id: 'rev_003',
      reviewerName: 'Dr. Tuan Hoang',
      reviewerSpecialty: 'Orthopedics • Hanoi Intl. Hospital',
      rating: 4.8,
      comment:
          'Great pre-op cardiac clearance coverage on short notice. Saved '
          'several patients from rescheduling.',
      dateLabel: '1 month ago',
      appointmentTitle: 'Pre-Op Cardiovascular Clearance Block',
    ),
  ];
});
