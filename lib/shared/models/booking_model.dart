enum BookingStatus { requested, accepted, declined, completed, cancelled }

class BookingModel {
  final String id;
  final String customerId;
  final String customerName;
  final String providerId;
  final String providerName;
  final String category;
  final BookingStatus status;
  final DateTime scheduledTime;
  final DateTime createdAt;
  final String? notes;

  BookingModel({
    required this.id,
    required this.customerId,
    this.customerName = '',
    required this.providerId,
    this.providerName = '',
    required this.category,
    required this.status,
    required this.scheduledTime,
    required this.createdAt,
    this.notes,
  });

  bool get isActive => status == BookingStatus.requested || status == BookingStatus.accepted;

  Map<String, dynamic> toMap() => {
        'customerId': customerId,
        'customerName': customerName,
        'providerId': providerId,
        'providerName': providerName,
        'category': category,
        'status': status.name,
        'scheduledTime': scheduledTime.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'notes': notes,
      };

  factory BookingModel.fromMap(Map<String, dynamic> map, String docId) => BookingModel(
        id: docId,
        customerId: map['customerId'] ?? '',
        customerName: map['customerName'] ?? '',
        providerId: map['providerId'] ?? '',
        providerName: map['providerName'] ?? '',
        category: map['category'] ?? '',
        status: BookingStatus.values.firstWhere(
          (e) => e.name == map['status'],
          orElse: () => BookingStatus.requested,
        ),
        scheduledTime: DateTime.tryParse(map['scheduledTime'] ?? '') ?? DateTime.now(),
        createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
        notes: map['notes'],
      );
}
