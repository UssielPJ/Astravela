import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/observatory_repository.dart';
import '../domain/observatory_models.dart';

enum HomeStatus { loading, ready, empty, offline, error }

class HomeState {
  const HomeState({
    required this.status,
    this.snapshot,
    this.selectedHourIndex = 3,
    this.message,
  });
  final HomeStatus status;
  final HomeSnapshot? snapshot;
  final int selectedHourIndex;
  final String? message;
  ObservationHour? get selectedHour {
    final data = snapshot;
    if (data == null || data.hours.isEmpty) return null;
    return data.hours[selectedHourIndex.clamp(0, data.hours.length - 1)];
  }

  HomeState copyWith({
    HomeStatus? status,
    HomeSnapshot? snapshot,
    int? selectedHourIndex,
    String? message,
  }) => HomeState(
    status: status ?? this.status,
    snapshot: snapshot ?? this.snapshot,
    selectedHourIndex: selectedHourIndex ?? this.selectedHourIndex,
    message: message ?? this.message,
  );
}

final observatoryRepositoryProvider = Provider<ObservatoryRepository>(
  (ref) => FakeObservatoryRepository(),
);
final homeControllerProvider = NotifierProvider<HomeController, HomeState>(
  HomeController.new,
);

class HomeController extends Notifier<HomeState> {
  @override
  HomeState build() {
    Future<void>.microtask(load);
    return const HomeState(status: HomeStatus.loading);
  }

  Future<void> load() async {
    state = state.copyWith(status: HomeStatus.loading);
    try {
      final snapshot = await ref.read(observatoryRepositoryProvider).loadHome();
      state = HomeState(
        status: snapshot.hours.isEmpty ? HomeStatus.empty : HomeStatus.ready,
        snapshot: snapshot,
      );
    } on Exception catch (error) {
      state = HomeState(status: HomeStatus.error, message: error.toString());
    }
  }

  void selectHour(int index) {
    final snapshot = state.snapshot;
    if (snapshot == null || index < 0 || index >= snapshot.hours.length) return;
    state = state.copyWith(selectedHourIndex: index);
  }
}
