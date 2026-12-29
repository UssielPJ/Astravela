import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/resilient_http_client.dart';
import '../../home/application/home_controller.dart';
import '../../location/domain/observer_location.dart';
import '../data/apod_repository.dart';
import '../data/iss_repository.dart';
import '../data/neo_repository.dart';
import '../domain/space_models.dart';

enum NasaLoadStatus { idle, loading, ready, error }

class NasaState {
  const NasaState({
    this.status = NasaLoadStatus.idle,
    this.apodItems = const [],
    this.apodPage = 0,
    this.apodTotalPages = 0,
    this.apodFreshness,
    this.apodError,
    this.iss,
    this.issFreshness,
    this.issError,
    this.neo,
    this.neoFreshness,
    this.neoError,
    this.loadingMoreApod = false,
  });

  final NasaLoadStatus status;
  final List<ApodEntry> apodItems;
  final int apodPage;
  final int apodTotalPages;
  final SpaceFreshness? apodFreshness;
  final String? apodError;
  final IssSnapshot? iss;
  final SpaceFreshness? issFreshness;
  final String? issError;
  final NeoCatalog? neo;
  final SpaceFreshness? neoFreshness;
  final String? neoError;
  final bool loadingMoreApod;

  bool get hasAnyData => apodItems.isNotEmpty || iss != null || neo != null;
  bool get canLoadMoreApod =>
      apodPage > 0 && apodPage < apodTotalPages && !loadingMoreApod;

  NasaState copyWith({
    NasaLoadStatus? status,
    List<ApodEntry>? apodItems,
    int? apodPage,
    int? apodTotalPages,
    Object? apodFreshness = _unset,
    Object? apodError = _unset,
    Object? iss = _unset,
    Object? issFreshness = _unset,
    Object? issError = _unset,
    Object? neo = _unset,
    Object? neoFreshness = _unset,
    Object? neoError = _unset,
    bool? loadingMoreApod,
  }) => NasaState(
    status: status ?? this.status,
    apodItems: apodItems ?? this.apodItems,
    apodPage: apodPage ?? this.apodPage,
    apodTotalPages: apodTotalPages ?? this.apodTotalPages,
    apodFreshness: identical(apodFreshness, _unset)
        ? this.apodFreshness
        : apodFreshness as SpaceFreshness?,
    apodError: identical(apodError, _unset)
        ? this.apodError
        : apodError as String?,
    iss: identical(iss, _unset) ? this.iss : iss as IssSnapshot?,
    issFreshness: identical(issFreshness, _unset)
        ? this.issFreshness
        : issFreshness as SpaceFreshness?,
    issError: identical(issError, _unset) ? this.issError : issError as String?,
    neo: identical(neo, _unset) ? this.neo : neo as NeoCatalog?,
    neoFreshness: identical(neoFreshness, _unset)
        ? this.neoFreshness
        : neoFreshness as SpaceFreshness?,
    neoError: identical(neoError, _unset) ? this.neoError : neoError as String?,
    loadingMoreApod: loadingMoreApod ?? this.loadingMoreApod,
  );
}

const _unset = Object();

final apodRepositoryProvider = Provider<ApodRepository>(
  (ref) => CachedApodRepository(
    ResilientHttpClient(ref.watch(rawHttpClientProvider)),
    ref.watch(keyValueStoreProvider),
  ),
);

final issRepositoryProvider = Provider<IssRepository>(
  (ref) => CachedCelestrakIssRepository(
    ResilientHttpClient(ref.watch(rawHttpClientProvider), maxAttempts: 1),
    ref.watch(keyValueStoreProvider),
  ),
);

final neoRepositoryProvider = Provider<NeoRepository>(
  (ref) => CachedJplNeoRepository(
    ResilientHttpClient(ref.watch(rawHttpClientProvider), maxAttempts: 1),
    ref.watch(keyValueStoreProvider),
  ),
);

final issPropagationServiceProvider = Provider<IssPropagationService>(
  (ref) => const IssPropagationService(),
);

final nasaControllerProvider = NotifierProvider<NasaController, NasaState>(
  NasaController.new,
);

class NasaController extends Notifier<NasaState> {
  bool _operationInFlight = false;

  @override
  NasaState build() => const NasaState();

  Future<void> loadAll({bool forceRefresh = false}) async {
    if (_operationInFlight) return;
    _operationInFlight = true;
    state = state.copyWith(
      status: NasaLoadStatus.loading,
      apodError: null,
      issError: null,
      neoError: null,
    );
    ObserverLocation? observer;
    try {
      observer = await ref.read(locationRepositoryProvider).currentLocation();
    } on Exception {
      observer = null;
    }
    await Future.wait([
      _loadApod(forceRefresh: forceRefresh),
      _loadIss(observer: observer, forceRefresh: forceRefresh),
      _loadNeo(forceRefresh: forceRefresh),
    ]);
    state = state.copyWith(
      status: state.hasAnyData ? NasaLoadStatus.ready : NasaLoadStatus.error,
    );
    _operationInFlight = false;
  }

  Future<void> loadMoreApod() async {
    if (!state.canLoadMoreApod) return;
    state = state.copyWith(loadingMoreApod: true, apodError: null);
    try {
      final result = await ref
          .read(apodRepositoryProvider)
          .loadPage(page: state.apodPage + 1);
      final byId = <String, ApodEntry>{
        for (final item in state.apodItems) item.stableId: item,
        for (final item in result.value.items) item.stableId: item,
      };
      final items = byId.values.toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      state = state.copyWith(
        apodItems: List.unmodifiable(items),
        apodPage: result.value.page,
        apodTotalPages: result.value.totalPages,
        apodFreshness: result.freshness,
        loadingMoreApod: false,
      );
    } on Exception catch (error) {
      state = state.copyWith(
        apodError: error.toString(),
        loadingMoreApod: false,
      );
    }
  }

  Future<void> _loadApod({required bool forceRefresh}) async {
    try {
      final result = await ref
          .read(apodRepositoryProvider)
          .loadPage(forceRefresh: forceRefresh);
      state = state.copyWith(
        apodItems: result.value.items,
        apodPage: result.value.page,
        apodTotalPages: result.value.totalPages,
        apodFreshness: result.freshness,
        apodError: result.refreshError,
      );
    } on Exception catch (error) {
      state = state.copyWith(apodError: error.toString());
    }
  }

  Future<void> _loadIss({
    required ObserverLocation? observer,
    required bool forceRefresh,
  }) async {
    try {
      final result = await ref
          .read(issRepositoryProvider)
          .loadElements(forceRefresh: forceRefresh);
      final snapshot = ref
          .read(issPropagationServiceProvider)
          .calculate(
            elements: result.value,
            atUtc: DateTime.now().toUtc(),
            observer: observer,
          );
      state = state.copyWith(
        iss: snapshot,
        issFreshness: result.freshness,
        issError: result.refreshError,
      );
    } on Exception catch (error) {
      state = state.copyWith(iss: null, issError: error.toString());
    }
  }

  Future<void> _loadNeo({required bool forceRefresh}) async {
    try {
      final result = await ref
          .read(neoRepositoryProvider)
          .load(forceRefresh: forceRefresh);
      state = state.copyWith(
        neo: result.value,
        neoFreshness: result.freshness,
        neoError: result.refreshError,
      );
    } on Exception catch (error) {
      state = state.copyWith(neoError: error.toString());
    }
  }
}
