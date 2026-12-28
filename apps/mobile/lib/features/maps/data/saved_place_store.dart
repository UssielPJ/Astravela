import 'dart:convert';

import '../../../core/storage/key_value_store.dart';
import '../domain/map_models.dart';

class SavedPlaceStore {
  const SavedPlaceStore(this._store);

  static const _key = 'maps.saved_places.v1';
  final KeyValueStore _store;

  Future<List<SavedObservationPlace>> load() async {
    final encoded = await _store.readString(_key);
    if (encoded == null) return const [];
    try {
      final values = jsonDecode(encoded) as List<Object?>;
      return values
          .map(
            (value) => SavedObservationPlace.fromJson(
              (value as Map<Object?, Object?>).cast<String, Object?>(),
            ),
          )
          .toList(growable: false);
    } on Object {
      await _store.remove(_key);
      return const [];
    }
  }

  Future<List<SavedObservationPlace>> save(SavedObservationPlace place) async {
    final values = await load();
    final updated = [place, ...values.where((value) => value.id != place.id)];
    await _store.writeString(
      _key,
      jsonEncode(updated.map((value) => value.toJson()).toList()),
    );
    return updated;
  }

  Future<List<SavedObservationPlace>> remove(String id) async {
    final updated = (await load()).where((value) => value.id != id).toList();
    await _store.writeString(
      _key,
      jsonEncode(updated.map((value) => value.toJson()).toList()),
    );
    return updated;
  }
}
