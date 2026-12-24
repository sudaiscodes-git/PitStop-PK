import 'package:flutter_test/flutter_test.dart';
import 'package:test_app/app/utils/geo.dart';

void main() {
  test('haversine distance is sane', () {
    // F-10 to G-9 is a few km apart.
    final d = distanceKm(33.6935, 73.0100, 33.6900, 73.0300);
    expect(d, greaterThan(1));
    expect(d, lessThan(4));
  });

  test('formatKm switches to metres below 1 km', () {
    expect(formatKm(0.45), '450 m');
    expect(formatKm(2.34), '2.3 km');
  });
}
