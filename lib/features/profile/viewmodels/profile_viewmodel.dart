import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:doctor_in_hou/features/appointments/models/doctor_profile.dart';
import 'package:doctor_in_hou/features/profile/models/doctor_review.dart';
import 'package:doctor_in_hou/features/profile/repositories/profile_repository.dart';

/// Immutable UI state for the Doctor Profile screen.
@immutable
class ProfileState {
  const ProfileState({
    required this.doctor,
    required this.reviews,
  });

  final DoctorProfile doctor;
  final List<DoctorReview> reviews;
}

/// ViewModel loading the current clinician's profile and peer reviews via API.
class ProfileViewModel extends AsyncNotifier<ProfileState> {
  @override
  Future<ProfileState> build() async {
    return _fetchProfileBundle();
  }

  Future<ProfileState> _fetchProfileBundle() async {
    final repository = ref.read(profileRepositoryProvider);
    final doctorResult = await repository.fetchCurrentDoctorProfile();

    final doctor = doctorResult.when(
      success: (profile) => profile,
      failure: (error) => throw error,
    );

    final reviewsResult = await repository.fetchDoctorReviews(doctor.id);
    final reviews = reviewsResult.when(
      success: (list) => list,
      failure: (_) => const <DoctorReview>[],
    );

    return ProfileState(doctor: doctor, reviews: reviews);
  }

  Future<void> refresh() async {
    state = const AsyncLoading<ProfileState>();
    state = await AsyncValue.guard(_fetchProfileBundle);
  }
}

final profileViewModelProvider =
    AsyncNotifierProvider<ProfileViewModel, ProfileState>(
  ProfileViewModel.new,
);
