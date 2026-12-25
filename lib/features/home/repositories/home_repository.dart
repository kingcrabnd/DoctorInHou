import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:doctor_in_hou/core/config/app_config.dart';
import 'package:doctor_in_hou/core/constants/api_endpoints.dart';
import 'package:doctor_in_hou/core/error/app_exception.dart';
import 'package:doctor_in_hou/core/error/error_handler.dart';
import 'package:doctor_in_hou/core/error/result.dart';
import 'package:doctor_in_hou/core/network/dio_client.dart';
import 'package:doctor_in_hou/features/home/models/dashboard_item.dart';

/// Contract for loading Home feature data.
abstract interface class HomeRepository {
  Future<Result<List<DashboardItem>>> fetchDashboardItems();

  Future<Result<DashboardItem>> fetchItemById(String id);
}

/// Production implementation backed by [Dio].
class RemoteHomeRepository implements HomeRepository {
  const RemoteHomeRepository(this._dio);

  final Dio _dio;

  @override
  Future<Result<List<DashboardItem>>> fetchDashboardItems() async {
    try {
      final response = await _dio.get<List<dynamic>>(
        ApiEndpoints.dashboardItems,
      );
      final rawList = response.data ?? const <dynamic>[];
      final items = rawList
          .whereType<Map<String, dynamic>>()
          .map(DashboardItem.fromJson)
          .toList();
      return Success<List<DashboardItem>>(items);
    } catch (error) {
      return Failure<List<DashboardItem>>(ErrorHandler.handle(error));
    }
  }

  @override
  Future<Result<DashboardItem>> fetchItemById(String id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.dashboardItemDetail(id),
      );
      final data = response.data;
      if (data == null) {
        return const Failure<DashboardItem>(
          ServerException(message: 'Item not found', statusCode: 404),
        );
      }
      return Success<DashboardItem>(DashboardItem.fromJson(data));
    } catch (error) {
      return Failure<DashboardItem>(ErrorHandler.handle(error));
    }
  }
}

/// Offline demo implementation for rapid local development.
class MockHomeRepository implements HomeRepository {
  const MockHomeRepository();

  static final List<DashboardItem> _seedItems = <DashboardItem>[
    DashboardItem(
      id: 'item-1',
      title: 'MVVM + Riverpod Architecture',
      subtitle: 'Feature-first separation of Views, ViewModels, and Repositories.',
      category: 'Architecture',
      updatedAt: DateTime(2026, 12, 20),
    ),
    DashboardItem(
      id: 'item-2',
      title: 'Networking & Token Refresh',
      subtitle: 'Dio client with Auth, Logging, and Error interceptors.',
      category: 'Network',
      updatedAt: DateTime(2026, 12, 22),
    ),
    DashboardItem(
      id: 'item-3',
      title: 'Multi-Flavor & i18n Ready',
      subtitle: 'Supports dev/staging/prod configs, Light/Dark themes, and vi/en.',
      category: 'Core',
      updatedAt: DateTime(2026, 12, 24),
    ),
  ];

  @override
  Future<Result<List<DashboardItem>>> fetchDashboardItems() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return Success<List<DashboardItem>>(_seedItems);
  }

  @override
  Future<Result<DashboardItem>> fetchItemById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    for (final item in _seedItems) {
      if (item.id == id) {
        return Success<DashboardItem>(item);
      }
    }
    return const Failure<DashboardItem>(
      ServerException(message: 'Item not found', statusCode: 404),
    );
  }
}

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.useMockData) {
    return const MockHomeRepository();
  }
  return RemoteHomeRepository(ref.watch(dioProvider));
});
