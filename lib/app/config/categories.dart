import 'package:flutter/material.dart';

String unsplash(String photoId, {int w = 900}) =>
    'https://wsrv.nl/?url=https://images.unsplash.com/$photoId&w=$w&q=80';

class ServiceCategory {
  final String id;
  final String name;
  final String subtitle;
  final String tag;
  final String image;
  final IconData icon;
  const ServiceCategory({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.tag,
    required this.image,
    required this.icon,
  });
}

// Image ids are the ones already used in your app. For production, download them
// into assets/images/ and use AssetImage so the app never depends on a proxy.
final List<ServiceCategory> serviceCategories = [
  ServiceCategory(
    id: 'detailing',
    name: 'Exotic Detailing',
    subtitle: 'Ceramic, paint protection & polish',
    tag: 'PREMIUM',
    image: unsplash('photo-1607860108855-64acf2078ed9'),
    icon: Icons.auto_awesome_rounded,
  ),
  ServiceCategory(
    id: 'carwash',
    name: 'Car Wash & Shine',
    subtitle: 'Hand wash, foam & interior steam',
    tag: 'POPULAR',
    image: unsplash('photo-1520340356584-f9917d1eea6f'),
    icon: Icons.local_car_wash_rounded,
  ),
  ServiceCategory(
    id: 'oil',
    name: 'Oil & Filter Service',
    subtitle: 'Synthetic oil & multi-point check',
    tag: 'ESSENTIAL',
    image: unsplash('photo-1580273916550-e323be2ae537'),
    icon: Icons.oil_barrel_rounded,
  ),
  ServiceCategory(
    id: 'engine',
    name: 'Engine & Tuning',
    subtitle: 'Diagnostics, exhaust & performance',
    tag: 'EXPERT',
    image: unsplash('photo-1617814076367-b759c7d7e738'),
    icon: Icons.settings_suggest_rounded,
  ),
  ServiceCategory(
    id: 'brakes',
    name: 'Brakes & Suspension',
    subtitle: 'Discs, calipers & shocks',
    tag: 'SAFETY',
    image: unsplash('photo-1563720223185-11003d516935'),
    icon: Icons.disc_full_rounded,
  ),
  ServiceCategory(
    id: 'tires',
    name: 'Tires & Wheels',
    subtitle: 'Alignment, balancing & rims',
    tag: 'CUSTOM',
    image: unsplash('photo-1578844251758-2f71da64c96f'),
    icon: Icons.tire_repair_rounded,
  ),
  ServiceCategory(
    id: 'electrical',
    name: 'Auto Electrical',
    subtitle: 'Battery, alternator & wiring',
    tag: 'POWER',
    image: unsplash('photo-1617814076367-b759c7d7e738'), // placeholder: replace
    icon: Icons.electrical_services_rounded,
  ),
  ServiceCategory(
    id: 'roadside',
    name: 'Roadside & Towing',
    subtitle: 'Breakdown help & recovery',
    tag: '24/7',
    image: unsplash('photo-1578844251758-2f71da64c96f'), // placeholder: replace
    icon: Icons.emergency_rounded,
  ),
];

ServiceCategory? categoryById(String id) {
  for (final c in serviceCategories) {
    if (c.id == id) return c;
  }
  return null;
}
