import 'package:astravela/features/events/data/event_repository.dart';
import 'package:astravela/features/events/domain/astronomical_event.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('small IMO 2027 extract keeps attribution and ZHR semantics', () async {
    final result = await const ImoMeteorShowerProvider().eventsBetween(
      DateTime.utc(2027),
      DateTime.utc(2028),
    );
    expect(result.events, hasLength(5));
    final perseids = result.events.singleWhere(
      (event) => event.subtype == '007 PER',
    );
    expect(perseids.provenance.sourceName, contains('International Meteor'));
    expect(perseids.catalogVersion, contains('2027'));
    expect(perseids.description, contains('no la cantidad'));
    final details = perseids.details! as MeteorShowerEventDetails;
    expect(details.referenceZhr, 110);
    expect(details.zhrQualifier, '+');
    expect(details.radiantRightAscensionDegrees, 48);
    expect(
      AstronomicalEvent.fromJson(perseids.toJson()).details,
      isA<MeteorShowerEventDetails>(),
    );
  });
}
