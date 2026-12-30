import 'package:astravela/features/events/data/eclipse_event_provider.dart';
import 'package:astravela/features/events/domain/astronomical_event.dart';
import 'package:astravela/features/astronomy/domain/observation_window_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'NASA eclipse catalog preserves global-only visibility boundary',
    () async {
      final result = await const NasaGlobalEclipseProvider(now: _now)
          .eventsBetween(DateTime.utc(2026), DateTime.utc(2028));
      expect(result.events, hasLength(9));
      for (final event in result.events) {
        expect(event.geographicScope, EventGeographicScope.global);
        expect(event.localVisibility, EventLocalVisibility.unknown);
        expect(event.localAssessmentNote, contains('protección solar'));
        expect(event.details, isA<EclipseEventDetails>());
      }
    },
  );

  test(
    'phenomenon profiles do not turn missing factors into favorable weather',
    () {
      final profile = PhenomenonObservationProfile.meteorShower
          .toTargetProfile();
      expect(profile.maximumCloudCoverPercent, 50);
      expect(profile.maximumPrecipitationMillimeters, 0.1);
      expect(profile.minimumMoonSeparationDegrees, 0);
    },
  );

  test('eclipse details survive event serialization', () {
    const details = EclipseEventDetails(
      kind: EclipseKind.solar,
      catalogYear: 2026,
      globalDuration: Duration(minutes: 2),
    );
    expect(details.toJson()['eclipseKind'], 'solar');
    expect(details.toJson()['globalDurationSeconds'], 120);
  });
}

DateTime _now() => DateTime.utc(2026, 1, 1);
