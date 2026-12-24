import '../utils/geo.dart';

class Area {
  final String name;
  final double lat;
  final double lng;
  const Area(this.name, this.lat, this.lng);
}

/// Islamabad centre (used until GPS is available).
const islamabadCenter = Area('Islamabad', 33.6844, 73.0479);

/// APPROXIMATE sector/society centres. GPS is always preferred; these power the
/// manual location picker and the "Near X" label. Refine any of them freely.
const List<Area> islamabadAreas = [
  Area('Blue Area', 33.7100, 73.0600),
  Area('E-7', 33.7340, 73.0480),
  Area('E-11', 33.7040, 72.9830),
  Area('F-6', 33.7294, 73.0763),
  Area('F-7', 33.7200, 73.0560),
  Area('F-8', 33.7108, 73.0390),
  Area('F-9 (Fatima Jinnah Park)', 33.7000, 73.0200),
  Area('F-10', 33.6935, 73.0100),
  Area('F-11', 33.6850, 72.9950),
  Area('G-6', 33.7120, 73.0850),
  Area('G-7', 33.7050, 73.0650),
  Area('G-8', 33.6950, 73.0500),
  Area('G-9', 33.6900, 73.0300),
  Area('G-10', 33.6800, 73.0150),
  Area('G-11', 33.6700, 72.9950),
  Area('G-13', 33.6480, 72.9600),
  Area('G-14', 33.6350, 72.9450),
  Area('H-8', 33.6770, 73.0560),
  Area('H-9', 33.6680, 73.0300),
  Area('H-10', 33.6600, 73.0200),
  Area('H-11', 33.6500, 72.9950),
  Area('I-8', 33.6620, 73.0730),
  Area('I-9 (Industrial Area)', 33.6560, 73.0550),
  Area('I-10', 33.6460, 73.0400),
  Area('I-11', 33.6280, 73.0170),
  Area('I-14', 33.6000, 72.9900),
  Area('Rawal Lake View / Bhara Kahu', 33.7300, 73.1700),
  Area('Bani Gala', 33.7120, 73.1700),
  Area('Park Road', 33.6930, 73.1240),
  Area('Chak Shahzad', 33.6620, 73.1670),
  Area('Tarlai', 33.6400, 73.1500),
  Area('Satellite Town / Zero Point', 33.6900, 73.0650),
  Area('Gulberg Greens', 33.6070, 73.1950),
  Area('Bahria Town (Islamabad)', 33.5240, 73.1050),
  Area('DHA Islamabad', 33.5260, 73.1560),
  Area('Gulshan-e-Jinnah', 33.6160, 73.0900),
  Area('Margalla Hills / Saidpur', 33.7480, 73.0850),
  Area('Golra Mor', 33.6850, 72.9900),
  Area('Sihala', 33.5600, 73.1900),
  Area('Rawat / Islamabad Expressway', 33.5000, 73.1300),
];

Area nearestArea(double lat, double lng) {
  Area best = islamabadAreas.first;
  double bestKm = double.infinity;
  for (final a in islamabadAreas) {
    final d = distanceKm(lat, lng, a.lat, a.lng);
    if (d < bestKm) {
      bestKm = d;
      best = a;
    }
  }
  return best;
}
