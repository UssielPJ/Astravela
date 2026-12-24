import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../home/application/home_controller.dart';
import '../data/event_repository.dart';
import '../domain/astronomical_event.dart';

enum EventsStatus { loading, ready, empty, error }

class EventsState {
  const EventsState({
    required this.status,
    this.events = const [],
    this.favorites = const {},
    this.query = '',
    this.typeFilter,
    this.localOnly = false,
    this.isStale = false,
    this.providerErrors = const [],
    this.message,
    this.selectedMonth,
  });

  final EventsStatus status;
  final List<AstronomicalEvent> events;
  final Set<String> favorites;
  final String query;
  final AstronomicalEventType? typeFilter;
  final bool localOnly;
  final bool isStale;
  final List<String> providerErrors;
  final String? message;
  final DateTime? selectedMonth;

  List<AstronomicalEvent> get filteredEvents {
    final normalized = query.trim().toLowerCase();
    return events
        .where((event) {
          if (typeFilter != null && event.type != typeFilter) return false;
          if (localOnly &&
              event.localVisibility !=
                  EventLocalVisibility.potentiallyVisible &&
              event.localVisibility != EventLocalVisibility.global) {
            return false;
          }
          return normalized.isEmpty ||
              event.title.toLowerCase().contains(normalized) ||
              event.description.toLowerCase().contains(normalized) ||
              event.subtype.toLowerCase().contains(normalized);
        })
        .toList(growable: false);
  }

  EventsState copyWith({
    EventsStatus? status,
    List<AstronomicalEvent>? events,
    Set<String>? favorites,
    String? query,
    AstronomicalEventType? typeFilter,
    bool clearTypeFilter = false,
    bool? localOnly,
    bool? isStale,
    List<String>? providerErrors,
    String? message,
    DateTime? selectedMonth,
  }) => EventsState(
    status: status ?? this.status,
    events: events ?? this.events,
    favorites: favorites ?? this.favorites,
    query: query ?? this.query,
    typeFilter: clearTypeFilter ? null : (typeFilter ?? this.typeFilter),
    localOnly: localOnly ?? this.localOnly,
    isStale: isStale ?? this.isStale,
    providerErrors: providerErrors ?? this.providerErrors,
    message: message ?? this.message,
    selectedMonth: selectedMonth ?? this.selectedMonth,
  );
}

final eventsControllerProvider =
    NotifierProvider<EventsController, EventsState>(EventsController.new);

class EventsController extends Notifier<EventsState> {
  @override
  EventsState build() {
    Future<void>.microtask(load);
    final now = DateTime.now().toUtc();
    return EventsState(
      status: EventsStatus.loading,
      selectedMonth: DateTime.utc(now.year, now.month),
    );
  }

  Future<void> load({bool forceRefresh = false}) async {
    state = state.copyWith(status: EventsStatus.loading);
    try {
      final now = DateTime.now().toUtc();
      final result = await ref
          .read(eventRepositoryProvider)
          .query(
            now.subtract(const Duration(days: 1)),
            now.add(const Duration(days: 190)),
            forceRefresh: forceRefresh,
          );
      final observer = await ref
          .read(locationRepositoryProvider)
          .currentLocation();
      var events = result.events;
      if (observer != null) {
        final localizer = EventLocalizer(ref.read(astronomyEngineProvider));
        events = await Future.wait(
          events.map((event) => localizer.assess(event, observer)),
        );
      }
      final favorites = await ref.read(favoriteEventStoreProvider).load();
      state = state.copyWith(
        status: events.isEmpty ? EventsStatus.empty : EventsStatus.ready,
        events: List.unmodifiable(events),
        favorites: Set.unmodifiable(favorites),
        isStale: result.isStale,
        providerErrors: result.providerErrors,
      );
    } on Exception catch (error) {
      state = state.copyWith(
        status: EventsStatus.error,
        message: 'No fue posible cargar el calendario: $error',
      );
    }
  }

  void setSearch(String value) => state = state.copyWith(query: value);

  void setType(AstronomicalEventType? value) =>
      state = state.copyWith(typeFilter: value, clearTypeFilter: value == null);

  void setLocalOnly(bool value) => state = state.copyWith(localOnly: value);

  void setMonth(DateTime value) => state = state.copyWith(
    selectedMonth: DateTime.utc(value.year, value.month),
  );

  Future<void> toggleFavorite(String eventId) async {
    final values = await ref.read(favoriteEventStoreProvider).toggle(eventId);
    state = state.copyWith(favorites: Set.unmodifiable(values));
  }
}
