import 'package:cloud_firestore/cloud_firestore.dart';

enum SosStatus { open, claimed, completed, cancelled }

class EmergencyRequest {
  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String issue;
  final double lat;
  final double lng;
  final String areaLabel;
  final SosStatus status;
  final String? providerId;
  final String? providerName;
  final String? providerPhone;
  final List<String> targetProviderIds;
  final DateTime? createdAt;

  EmergencyRequest({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.issue,
    required this.lat,
    required this.lng,
    required this.areaLabel,
    required this.status,
    this.providerId,
    this.providerName,
    this.providerPhone,
    this.targetProviderIds = const [],
    this.createdAt,
  });

  factory EmergencyRequest.fromMap(Map<String, dynamic> m, String id) {
    final ts = m['createdAt'];
    return EmergencyRequest(
      id: id,
      customerId: m['customerId'] ?? '',
      customerName: m['customerName'] ?? '',
      customerPhone: m['customerPhone'] ?? '',
      issue: m['issue'] ?? '',
      lat: (m['lat'] as num?)?.toDouble() ?? 0,
      lng: (m['lng'] as num?)?.toDouble() ?? 0,
      areaLabel: m['areaLabel'] ?? '',
      status: SosStatus.values.firstWhere(
        (e) => e.name == m['status'],
        orElse: () => SosStatus.open,
      ),
      providerId: m['providerId'],
      providerName: m['providerName'],
      providerPhone: m['providerPhone'],
      targetProviderIds: List<String>.from(m['targetProviderIds'] ?? const []),
      createdAt: ts is Timestamp ? ts.toDate() : null,
    );
  }
}
