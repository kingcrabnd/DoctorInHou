import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:doctor_in_hou/features/home/models/dashboard_item.dart';
import 'package:doctor_in_hou/features/home/repositories/home_repository.dart';

/// ViewModel managing the Home dashboard item list.
class HomeViewModel extends AsyncNotifier<List<DashboardItem>> {
  @override
  Future<List<DashboardItem>> build() => _loadItems();

  Future<void> refresh() async {
    state = const AsyncLoading<List<DashboardItem>>();
    state = await AsyncValue.guard(_loadItems);
  }

  Future<List<DashboardItem>> _loadItems() async {
    final result = await ref.read(homeRepositoryProvider).fetchDashboardItems();
    return result.when(
      success: (items) => items,
      failure: (error) => throw error,
    );
  }
}

final homeViewModelProvider =
    AsyncNotifierProvider<HomeViewModel, List<DashboardItem>>(
  HomeViewModel.new,
);

/// Family provider loading a single [DashboardItem] by its ID.
final dashboardItemDetailProvider =
    FutureProvider.autoDispose.family<DashboardItem, String>((ref, id) async {
  final result = await ref.read(homeRepositoryProvider).fetchItemById(id);
  return result.when(
    success: (item) => item,
    failure: (error) => throw error,
  );
});
