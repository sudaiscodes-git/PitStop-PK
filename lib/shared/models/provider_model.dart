class ProviderModel {
  final String userId;
  final String businessName;
  final List<String> categories;
  final List<String> services;
  final double latitude;
  final double longitude;
  final String address;
  final String area;
  final String priceRange;
  final String phone;
  final int openFrom; // hour 0-24
  final int openTo; // hour 0-24 (24 = midnight)
  final bool isVerified;
  final double ratingAvg;
  final int totalReviews;
  final bool isDemo;

  ProviderModel({
    required this.userId,
    required this.businessName,
    required this.categories,
    required this.latitude,
    required this.longitude,
    required this.address,
    this.services = const [],
    this.area = '',
    this.priceRange = '',
    this.phone = '',
    this.openFrom = 9,
    this.openTo = 21,
    this.isVerified = false,
    this.ratingAvg = 0.0,
    this.totalReviews = 0,
    this.isDemo = false,
  });

  bool get is24h => openFrom == 0 && openTo == 24;

  bool get isOpenNow {
    if (is24h) return true;
    final h = DateTime.now().hour;
    if (openFrom <= openTo) return h >= openFrom && h < openTo;
    return h >= openFrom || h < openTo; // overnight shift
  }

  String get hoursLabel {
    if (is24h) return 'Open 24/7';
    String f(int h) {
      final hh = h % 24;
      final suffix = hh >= 12 ? 'PM' : 'AM';
      final d = hh % 12 == 0 ? 12 : hh % 12;
      return '$d $suffix';
    }

    return '${f(openFrom)} - ${f(openTo)}';
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'businessName': businessName,
        'categories': categories,
        'services': services,
        'latitude': latitude,
        'longitude': longitude,
        'address': address,
        'area': area,
        'priceRange': priceRange,
        'phone': phone,
        'openFrom': openFrom,
        'openTo': openTo,
        'isVerified': isVerified,
        'ratingAvg': ratingAvg,
        'totalReviews': totalReviews,
        'isDemo': isDemo,
      };

  factory ProviderModel.fromMap(Map<String, dynamic> map, String docId) => ProviderModel(
        userId: docId,
        businessName: map['businessName'] ?? '',
        categories: List<String>.from(map['categories'] ?? const []),
        services: List<String>.from(map['services'] ?? const []),
        latitude: (map['latitude'] as num?)?.toDouble() ?? 0,
        longitude: (map['longitude'] as num?)?.toDouble() ?? 0,
        address: map['address'] ?? '',
        area: map['area'] ?? '',
        priceRange: map['priceRange'] ?? '',
        phone: map['phone'] ?? '',
        openFrom: (map['openFrom'] as num?)?.toInt() ?? 9,
        openTo: (map['openTo'] as num?)?.toInt() ?? 21,
        isVerified: map['isVerified'] ?? false,
        ratingAvg: (map['ratingAvg'] as num?)?.toDouble() ?? 0.0,
        totalReviews: (map['totalReviews'] as num?)?.toInt() ?? 0,
        isDemo: map['isDemo'] ?? false,
      );
}
