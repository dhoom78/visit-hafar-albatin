import 'package:flutter_test/flutter_test.dart';
import 'package:visit_hafar_albatin_1/core/app_language.dart';
import 'package:visit_hafar_albatin_1/models/place.dart';

void main() {
  test('preserves both names and uses the address as a fallback', () {
    final place = Place.fromMap('local', {
      'nameAr': 'الحديقة',
      'nameEn': 'The Park',
      'address': 'Hafar Al-Batin',
    });
    expect(place.name(AppLanguage.ar), 'الحديقة');
    expect(place.name(AppLanguage.en), 'The Park');
    expect(place.summary(AppLanguage.en), 'Hafar Al-Batin');
  });

  test('favorites survive migration to a Google place ID', () {
    final place = Place.fromMap('local', {'googlePlaceId': ' external '});
    expect(place.favoriteKey, 'external');
    expect(place.matchesFavoriteId('local'), isTrue);
    expect(place.matchesFavoriteId('external'), isTrue);
    expect(place.matchesFavoriteId(' '), isFalse);
  });

  test('uses coordinates only when a complete pair is available', () {
    expect(Place.fromMap('a', {'lat': 28}).googleMapsUrl, isNull);
    final place = Place.fromMap('b', {'lat': 28.4, 'lng': 45.9});
    expect(
      Uri.parse(place.googleMapsUrl!).queryParameters['query'],
      '28.4,45.9',
    );
  });
}
