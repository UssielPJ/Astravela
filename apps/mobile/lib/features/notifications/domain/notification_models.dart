import 'dart:convert';

enum NotificationCategory {
  meteorShowers,
  eclipses,
  conjunctions,
  lunarPhases,
  planets,
  comets,
  asteroids,
  satellites,
  iss,
  auroras,
  solarActivity,
  favorableConditions,
  seasons,
  systemTest,
}

enum NotificationPriority { low, normal, high }

enum NotificationOrigin { local, remote, simulated }

enum NotificationScheduleStatus { draft, scheduled, cancelled, expired, failed }

enum NotificationReadStatus { unread, read }

enum NotificationPermissionStatus {
  pending,
  granted,
  denied,
  disabledBySystem,
  unavailable,
}

enum NotificationSource { personalReminder, localRule, remoteProvider, test }

class NotificationDeepLink {
  const NotificationDeepLink._(this.uri);

  final Uri uri;

  String get value => uri.toString();

  static NotificationDeepLink? parse(String? raw) {
    if (raw == null || raw.length > 512) return null;
    final uri = Uri.tryParse(raw);
    if (uri == null || uri.hasScheme || uri.hasAuthority) return null;
    const paths = {'/alertas', '/eventos', '/evento', '/cielo', '/pronostico'};
    final allowed = paths.any(
      (path) => uri.path == path || uri.path.startsWith('$path/'),
    );
    if (!allowed) return null;
    if (uri.queryParameters.length > 4) return null;
    for (final entry in uri.queryParameters.entries) {
      if (entry.key.length > 32 || entry.value.length > 160) return null;
    }
    if (uri.path.startsWith('/evento/') && uri.pathSegments.length != 2) {
      return null;
    }
    return NotificationDeepLink._(uri);
  }

  static NotificationDeepLink event(String eventId) => NotificationDeepLink._(
    Uri(path: '/evento/${Uri.encodeComponent(eventId)}'),
  );

  static final center = NotificationDeepLink._(Uri(path: '/alertas'));
}

class ObservationContext {
  const ObservationContext({
    required this.locationId,
    required this.locationLabel,
    required this.ianaTimeZone,
  });

  final String locationId;
  final String locationLabel;
  final String ianaTimeZone;

  Map<String, Object?> toJson() => {
    'locationId': locationId,
    'locationLabel': locationLabel,
    'ianaTimeZone': ianaTimeZone,
  };

  factory ObservationContext.fromJson(Map<String, Object?> json) =>
      ObservationContext(
        locationId: json['locationId']! as String,
        locationLabel: json['locationLabel']! as String,
        ianaTimeZone: json['ianaTimeZone']! as String,
      );
}

class NotificationRecord {
  const NotificationRecord({
    required this.id,
    required this.platformId,
    required this.eventId,
    required this.category,
    required this.title,
    required this.body,
    required this.createdAtUtc,
    required this.scheduledAtUtc,
    required this.expiresAtUtc,
    required this.presentationTimeZone,
    required this.priority,
    required this.advanceMinutes,
    required this.source,
    required this.sourceRevision,
    required this.scheduleStatus,
    required this.readStatus,
    required this.origin,
    required this.deepLink,
    this.observationContext,
    this.observedAtUtc,
  });

  final String id;
  final int platformId;
  final String? eventId;
  final NotificationCategory category;
  final String title;
  final String body;
  final DateTime createdAtUtc;
  final DateTime scheduledAtUtc;
  final DateTime expiresAtUtc;
  final String presentationTimeZone;
  final ObservationContext? observationContext;
  final NotificationPriority priority;
  final int advanceMinutes;
  final NotificationSource source;
  final String sourceRevision;
  final NotificationScheduleStatus scheduleStatus;
  final NotificationReadStatus readStatus;
  final NotificationOrigin origin;
  final NotificationDeepLink deepLink;
  final DateTime? observedAtUtc;

  NotificationRecord copyWith({
    NotificationScheduleStatus? scheduleStatus,
    NotificationReadStatus? readStatus,
    DateTime? observedAtUtc,
  }) => NotificationRecord(
    id: id,
    platformId: platformId,
    eventId: eventId,
    category: category,
    title: title,
    body: body,
    createdAtUtc: createdAtUtc,
    scheduledAtUtc: scheduledAtUtc,
    expiresAtUtc: expiresAtUtc,
    presentationTimeZone: presentationTimeZone,
    observationContext: observationContext,
    priority: priority,
    advanceMinutes: advanceMinutes,
    source: source,
    sourceRevision: sourceRevision,
    scheduleStatus: scheduleStatus ?? this.scheduleStatus,
    readStatus: readStatus ?? this.readStatus,
    origin: origin,
    deepLink: deepLink,
    observedAtUtc: observedAtUtc ?? this.observedAtUtc,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'platformId': platformId,
    'eventId': eventId,
    'category': category.name,
    'title': title,
    'body': body,
    'createdAtUtc': createdAtUtc.toUtc().toIso8601String(),
    'scheduledAtUtc': scheduledAtUtc.toUtc().toIso8601String(),
    'expiresAtUtc': expiresAtUtc.toUtc().toIso8601String(),
    'presentationTimeZone': presentationTimeZone,
    'observationContext': observationContext?.toJson(),
    'priority': priority.name,
    'advanceMinutes': advanceMinutes,
    'source': source.name,
    'sourceRevision': sourceRevision,
    'scheduleStatus': scheduleStatus.name,
    'readStatus': readStatus.name,
    'origin': origin.name,
    'deepLink': deepLink.value,
    'observedAtUtc': observedAtUtc?.toUtc().toIso8601String(),
  };

  factory NotificationRecord.fromJson(Map<String, Object?> json) {
    final link = NotificationDeepLink.parse(json['deepLink'] as String?);
    if (link == null) throw const FormatException('Invalid notification link');
    final context = (json['observationContext'] as Map?)
        ?.cast<String, Object?>();
    return NotificationRecord(
      id: json['id']! as String,
      platformId: json['platformId']! as int,
      eventId: json['eventId'] as String?,
      category: NotificationCategory.values.byName(json['category']! as String),
      title: json['title']! as String,
      body: json['body']! as String,
      createdAtUtc: DateTime.parse(json['createdAtUtc']! as String).toUtc(),
      scheduledAtUtc: DateTime.parse(json['scheduledAtUtc']! as String).toUtc(),
      expiresAtUtc: DateTime.parse(json['expiresAtUtc']! as String).toUtc(),
      presentationTimeZone: json['presentationTimeZone']! as String,
      observationContext: context == null
          ? null
          : ObservationContext.fromJson(context),
      priority: NotificationPriority.values.byName(json['priority']! as String),
      advanceMinutes: json['advanceMinutes']! as int,
      source: NotificationSource.values.byName(json['source']! as String),
      sourceRevision: json['sourceRevision']! as String,
      scheduleStatus: NotificationScheduleStatus.values.byName(
        json['scheduleStatus']! as String,
      ),
      readStatus: NotificationReadStatus.values.byName(
        json['readStatus']! as String,
      ),
      origin: NotificationOrigin.values.byName(json['origin']! as String),
      deepLink: link,
      observedAtUtc: json['observedAtUtc'] == null
          ? null
          : DateTime.parse(json['observedAtUtc']! as String).toUtc(),
    );
  }
}

class QuietHours {
  const QuietHours({
    this.enabled = false,
    this.startMinuteOfDay = 22 * 60,
    this.endMinuteOfDay = 7 * 60,
  });

  final bool enabled;
  final int startMinuteOfDay;
  final int endMinuteOfDay;

  Map<String, Object?> toJson() => {
    'enabled': enabled,
    'startMinuteOfDay': startMinuteOfDay,
    'endMinuteOfDay': endMinuteOfDay,
  };

  factory QuietHours.fromJson(Map<String, Object?> json) => QuietHours(
    enabled: json['enabled'] as bool? ?? false,
    startMinuteOfDay: json['startMinuteOfDay'] as int? ?? 1320,
    endMinuteOfDay: json['endMinuteOfDay'] as int? ?? 420,
  );
}

class AlertPreferences {
  const AlertPreferences({
    this.enabledCategories = const {
      NotificationCategory.lunarPhases,
      NotificationCategory.seasons,
    },
    this.defaultAdvanceMinutes = 60,
    this.quietHours = const QuietHours(),
    this.priority = NotificationPriority.normal,
    this.maxPerDay = 4,
    this.sound = true,
    this.vibration = true,
    this.remoteEnabled = false,
  });

  final Set<NotificationCategory> enabledCategories;
  final int defaultAdvanceMinutes;
  final QuietHours quietHours;
  final NotificationPriority priority;
  final int maxPerDay;
  final bool sound;
  final bool vibration;
  final bool remoteEnabled;

  AlertPreferences copyWith({
    Set<NotificationCategory>? enabledCategories,
    int? defaultAdvanceMinutes,
    QuietHours? quietHours,
    NotificationPriority? priority,
    int? maxPerDay,
    bool? sound,
    bool? vibration,
    bool? remoteEnabled,
  }) => AlertPreferences(
    enabledCategories: enabledCategories ?? this.enabledCategories,
    defaultAdvanceMinutes: defaultAdvanceMinutes ?? this.defaultAdvanceMinutes,
    quietHours: quietHours ?? this.quietHours,
    priority: priority ?? this.priority,
    maxPerDay: maxPerDay ?? this.maxPerDay,
    sound: sound ?? this.sound,
    vibration: vibration ?? this.vibration,
    remoteEnabled: remoteEnabled ?? this.remoteEnabled,
  );

  Map<String, Object?> toJson() => {
    'enabledCategories': enabledCategories.map((value) => value.name).toList(),
    'defaultAdvanceMinutes': defaultAdvanceMinutes,
    'quietHours': quietHours.toJson(),
    'priority': priority.name,
    'maxPerDay': maxPerDay,
    'sound': sound,
    'vibration': vibration,
    'remoteEnabled': remoteEnabled,
  };

  factory AlertPreferences.fromJson(Map<String, Object?> json) {
    final categories =
        (json['enabledCategories'] as List?)
            ?.whereType<String>()
            .map(NotificationCategory.values.byName)
            .toSet() ??
        const {NotificationCategory.lunarPhases, NotificationCategory.seasons};
    return AlertPreferences(
      enabledCategories: categories,
      defaultAdvanceMinutes: json['defaultAdvanceMinutes'] as int? ?? 60,
      quietHours: QuietHours.fromJson(
        (json['quietHours'] as Map?)?.cast<String, Object?>() ?? const {},
      ),
      priority: NotificationPriority.values.byName(
        json['priority'] as String? ?? NotificationPriority.normal.name,
      ),
      maxPerDay: json['maxPerDay'] as int? ?? 4,
      sound: json['sound'] as bool? ?? true,
      vibration: json['vibration'] as bool? ?? true,
      remoteEnabled: json['remoteEnabled'] as bool? ?? false,
    );
  }
}

class RemoteNotificationPayload {
  const RemoteNotificationPayload({
    required this.messageId,
    required this.title,
    required this.body,
    required this.createdAtUtc,
    required this.expiresAtUtc,
    required this.category,
    required this.deepLink,
  });

  final String messageId;
  final String title;
  final String body;
  final DateTime createdAtUtc;
  final DateTime expiresAtUtc;
  final NotificationCategory category;
  final NotificationDeepLink deepLink;

  static RemoteNotificationPayload? parse(
    Map<String, Object?> data,
    DateTime nowUtc,
  ) {
    try {
      final messageId = data['messageId']! as String;
      final title = data['title']! as String;
      final body = data['body']! as String;
      if (messageId.isEmpty || messageId.length > 128) return null;
      if (title.isEmpty || title.length > 120 || body.length > 500) return null;
      final created = DateTime.parse(data['createdAtUtc']! as String).toUtc();
      final expires = DateTime.parse(data['expiresAtUtc']! as String).toUtc();
      if (!expires.isAfter(nowUtc.toUtc()) || expires.isBefore(created)) {
        return null;
      }
      final link = NotificationDeepLink.parse(data['deepLink'] as String?);
      if (link == null) return null;
      return RemoteNotificationPayload(
        messageId: messageId,
        title: title,
        body: body,
        createdAtUtc: created,
        expiresAtUtc: expires,
        category: NotificationCategory.values.byName(
          data['category']! as String,
        ),
        deepLink: link,
      );
    } on Object {
      return null;
    }
  }
}

String encodeNotificationRecords(List<NotificationRecord> records) =>
    jsonEncode(records.map((record) => record.toJson()).toList());
