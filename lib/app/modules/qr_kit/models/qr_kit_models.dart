/// Printed store QR + hanger sign, a one-time purchase.
class QrKitOrder {
  const QrKitOrder({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.paymentStatus,
    required this.amount,
    this.source,
    this.deliveryAddress,
    this.contactPhone,
    this.createdAt,
  });

  final int id;
  final String orderNumber;
  final String status;
  final String paymentStatus;
  final double amount;
  final String? source;
  final String? deliveryAddress;
  final String? contactPhone;
  final DateTime? createdAt;

  bool get isPaid => paymentStatus == 'paid';

  /// Bangla label for the order's progress.
  String get statusLabel {
    switch (status) {
      case 'paid':
        return 'পেমেন্ট হয়েছে';
      case 'printing':
        return 'প্রিন্ট হচ্ছে';
      case 'shipped':
        return 'পাঠানো হয়েছে';
      case 'delivered':
        return 'পৌঁছে গেছে';
      case 'cancelled':
        return 'বাতিল';
      default:
        return 'পেমেন্ট বাকি';
    }
  }

  factory QrKitOrder.fromJson(Map<String, dynamic> json) => QrKitOrder(
        id: _toInt(json['id']),
        orderNumber: json['order_number']?.toString() ?? '',
        status: json['status']?.toString() ?? 'pending_payment',
        paymentStatus: json['payment_status']?.toString() ?? 'unpaid',
        amount: _toDouble(json['amount']),
        source: json['source']?.toString(),
        deliveryAddress: json['delivery_address']?.toString(),
        contactPhone: json['contact_phone']?.toString(),
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '')?.toLocal(),
      );
}

class QrKitInfo {
  const QrKitInfo({
    required this.price,
    required this.hasPaidOrder,
    required this.orders,
    this.defaultName,
    this.defaultPhone,
    this.defaultAddress,
  });

  final double price;
  final bool hasPaidOrder;
  final List<QrKitOrder> orders;
  final String? defaultName;
  final String? defaultPhone;
  final String? defaultAddress;

  factory QrKitInfo.fromJson(Map<String, dynamic> json) {
    final contact = json['default_contact'] is Map
        ? Map<String, dynamic>.from(json['default_contact'] as Map)
        : <String, dynamic>{};
    return QrKitInfo(
      price: _toDouble(json['price'], fallback: kQrKitDefaultPrice),
      hasPaidOrder: json['has_paid_order'] == true,
      orders: (json['orders'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => QrKitOrder.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      defaultName: contact['name']?.toString(),
      defaultPhone: contact['phone']?.toString(),
      defaultAddress: contact['address']?.toString(),
    );
  }
}

/// What the seller chose in the QR & hanger offer during package purchase.
class QrKitChoice {
  const QrKitChoice.skip()
      : include = false,
        contactName = null,
        contactPhone = null,
        deliveryAddress = null;

  const QrKitChoice.include({
    required this.contactPhone,
    required this.deliveryAddress,
    this.contactName,
  }) : include = true;

  final bool include;
  final String? contactName;
  final String? contactPhone;
  final String? deliveryAddress;
}

/// Shown until the server's price loads.
const double kQrKitDefaultPrice = 500;

int _toInt(dynamic v) => v is num ? v.toInt() : int.tryParse(v?.toString() ?? '') ?? 0;

double _toDouble(dynamic v, {double fallback = 0}) {
  if (v is num) return v.toDouble();
  return double.tryParse(v?.toString() ?? '') ?? fallback;
}
