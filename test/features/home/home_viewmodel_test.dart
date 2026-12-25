import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:doctor_in_hou/core/error/app_exception.dart';
import 'package:doctor_in_hou/core/error/result.dart';
import 'package:doctor_in_hou/features/home/models/dashboard_item.dart';
import 'package:doctor_in_hou/features/home/repositories/home_repository.dart';
import 'package:doctor_in_hou/features/home/viewmodels/home_viewmodel.dart';

class _MockHomeRepository extends Mock implements HomeRepository {}

void main() {
  late _MockHomeRepository mockRepository;

  final sampleItems = <DashboardItem>[
    DashboardItem(
      id: '1',
      title: 'Item 1',
      subtitle: 'Subtitle 1',
      category: 'Core',
      updatedAt: DateTime(2026, 12, 25),
    ),
  ];

  setUp(() {
    mockRepository = _MockHomeRepository();
  });

  test('HomeViewModel loads items from HomeRepository', () async {
    when(() => mockRepository.fetchDashboardItems()).thenAnswer(
      (_) async => Success<List<DashboardItem>>(sampleItems),
    );

    final container = ProviderContainer(
      overrides: <Override>[
        homeRepositoryProvider.overrideWithValue(mockRepository),
      ],
    );
    addTearDown(container.dispose);

    final items = await container.read(homeViewModelProvider.future);
    expect(items, sampleItems);
  });

  test('HomeViewModel enters error state when repository fails', () async {
    when(() => mockRepository.fetchDashboardItems()).thenAnswer(
      (_) async => const Failure<List<DashboardItem>>(
        NetworkException(message: 'No connection'),
      ),
    );

    final container = ProviderContainer(
      overrides: <Override>[
        homeRepositoryProvider.overrideWithValue(mockRepository),
      ],
    );
    addTearDown(container.dispose);

    await expectLater(
      container.read(homeViewModelProvider.future),
      throwsA(isA<NetworkException>()),
    );
  });
}
