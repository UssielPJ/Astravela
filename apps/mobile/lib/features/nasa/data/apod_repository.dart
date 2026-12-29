import 'dart:convert';

import '../../../core/network/resilient_http_client.dart';
import '../../../core/storage/key_value_store.dart';
import '../domain/space_models.dart';

abstract interface class ApodRepository {
  Future<SpaceLoadResult<ApodPage>> loadPage({
    int page = 1,
    bool forceRefresh = false,
  });
}

class CachedApodRepository implements ApodRepository {
  CachedApodRepository(this._http, this._store, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  static const _cachePrefix = 'nasa.apod-basic.v1.page.';
  static const _ttl = Duration(hours: 6);
  static const _userAgent =
      'Astravela/1.0 APOD client (github.com/UssielPJ/Astravela)';

  final ResilientHttpClient _http;
  final KeyValueStore _store;
  final DateTime Function() _now;

  @override
  Future<SpaceLoadResult<ApodPage>> loadPage({
    int page = 1,
    bool forceRefresh = false,
  }) async {
    if (page < 1) {
      throw const SpaceDataException(
        SpaceFailureKind.invalidPayload,
        'La página APOD solicitada no es válida.',
      );
    }
    final cached = await _readCache(page);
    final now = _now().toUtc();
    if (!forceRefresh && cached != null && now.isBefore(cached.validUntilUtc)) {
      return SpaceLoadResult(value: cached, freshness: SpaceFreshness.cached);
    }

    try {
      final uri = Uri.https('science.nasa.gov', '/wp-json/wp/v2/apod-basic', {
        'page': '$page',
        'per_page': '10',
      });
      final response = await _http.get(
        uri,
        headers: const {
          'Accept': 'application/json',
          'Accept-Encoding': 'gzip',
          'User-Agent': _userAgent,
        },
      );
      final decoded = jsonDecode(response.body);
      if (decoded is! List<Object?>) {
        throw const SpaceDataException(
          SpaceFailureKind.invalidPayload,
          'NASA APOD devolvió un esquema inesperado.',
        );
      }
      final entries = decoded.map(_parseEntry).toList(growable: false)
        ..sort((a, b) => b.date.compareTo(a.date));
      final totalPages =
          int.tryParse(response.headers['x-wp-totalpages'] ?? '') ?? page;
      final result = ApodPage(
        page: page,
        totalPages: totalPages < page ? page : totalPages,
        fetchedAtUtc: now,
        validUntilUtc: now.add(_ttl),
        items: entries,
      );
      await _store.writeString(_cacheKey(page), jsonEncode(result.toJson()));
      return SpaceLoadResult(value: result, freshness: SpaceFreshness.live);
    } on Exception catch (error) {
      if (cached != null) {
        return SpaceLoadResult(
          value: cached,
          freshness: SpaceFreshness.stale,
          refreshError: error.toString(),
        );
      }
      throw _spaceError(error, 'No fue posible consultar NASA APOD.');
    }
  }

  ApodEntry _parseEntry(Object? raw) {
    if (raw is! Map<String, Object?>) {
      throw const SpaceDataException(
        SpaceFailureKind.invalidPayload,
        'Una publicación APOD no es un objeto válido.',
      );
    }
    final rawDate = _requiredString(raw, 'date');
    final date = DateTime.tryParse('${rawDate}T00:00:00Z');
    final id = raw['post_id'];
    final permalink = _httpsUri(raw['permalink'] ?? raw['url']);
    final title = _plainText(_requiredString(raw, 'title'));
    final explanation = _plainText(_requiredString(raw, 'explanation'));
    if (date == null || id is! int || title.isEmpty || explanation.isEmpty) {
      throw const SpaceDataException(
        SpaceFailureKind.invalidPayload,
        'NASA APOD omitió fecha, identificador, título o explicación.',
      );
    }
    final mediaName = (raw['media_type'] as String?)?.toLowerCase();
    final mediaType = switch (mediaName) {
      'image' => ApodMediaType.image,
      'video' => ApodMediaType.video,
      'iframe' => ApodMediaType.iframe,
      _ => ApodMediaType.other,
    };
    final hdUrl = _optionalHttpsUri(raw['hdurl']);
    return ApodEntry(
      id: id,
      date: date,
      title: title,
      permalink: permalink,
      mediaType: mediaType,
      explanation: explanation,
      credit: _optionalPlainText(raw['credit']),
      copyright: _optionalPlainText(raw['copyright']),
      altText: _optionalPlainText(raw['alt']),
      mediaUrl: mediaType == ApodMediaType.image ? hdUrl : null,
      hdUrl: hdUrl,
    );
  }

  Future<ApodPage?> _readCache(int page) async {
    final raw = await _store.readString(_cacheKey(page));
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) throw const FormatException();
      final cached = ApodPage.fromJson(decoded);
      return cached.page == page ? cached : null;
    } on Exception {
      await _store.remove(_cacheKey(page));
      return null;
    }
  }

  String _cacheKey(int page) => '$_cachePrefix$page';
}

String _requiredString(Map<String, Object?> map, String key) {
  final value = map[key];
  if (value is! String || value.trim().isEmpty) {
    throw SpaceDataException(
      SpaceFailureKind.invalidPayload,
      'NASA APOD omitió el campo $key.',
    );
  }
  return value.trim();
}

String _plainText(String value) => value
    .replaceAll(RegExp('<[^>]*>'), ' ')
    .replaceAll('&amp;', '&')
    .replaceAll('&quot;', '"')
    .replaceAll('&#8217;', '’')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

String? _optionalPlainText(Object? value) {
  if (value is! String || value.trim().isEmpty) return null;
  final cleaned = _plainText(value);
  return cleaned.isEmpty ? null : cleaned;
}

Uri _httpsUri(Object? value) {
  final uri = _optionalHttpsUri(value);
  if (uri == null) {
    throw const SpaceDataException(
      SpaceFailureKind.invalidPayload,
      'NASA APOD devolvió un enlace no seguro o inválido.',
    );
  }
  return uri;
}

Uri? _optionalHttpsUri(Object? value) {
  if (value is! String) return null;
  final uri = Uri.tryParse(value.trim());
  return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty
      ? uri
      : null;
}

SpaceDataException _spaceError(Object error, String fallback) {
  if (error is SpaceDataException) return error;
  if (error is NetworkException) {
    final kind = error.statusCode == 429
        ? SpaceFailureKind.rateLimited
        : SpaceFailureKind.network;
    return SpaceDataException(kind, error.message);
  }
  return SpaceDataException(SpaceFailureKind.unavailable, fallback);
}
