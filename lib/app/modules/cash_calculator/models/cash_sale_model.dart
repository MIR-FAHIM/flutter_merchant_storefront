/// One line on the calculator tape: a price with a quantity, or a discount.
class CalcLine {
  const CalcLine({
    required this.price,
    this.qty = 1,
    this.isDiscount = false,
  });

  final double price;
  final int qty;
  final bool isDiscount;

  double get subtotal => isDiscount ? -price : price * qty;

  CalcLine copyWith({int? qty}) =>
      CalcLine(price: price, qty: qty ?? this.qty, isDiscount: isDiscount);

  Map<String, dynamic> toJson() => {
        'price': price,
        'qty': qty,
        'is_discount': isDiscount,
      };

  factory CalcLine.fromJson(Map<String, dynamic> json) => CalcLine(
        price: _toDouble(json['price']),
        qty: (json['qty'] as num?)?.toInt() ?? 1,
        isDiscount: json['is_discount'] == true,
      );
}

/// A completed cash sale from the calculator. Saved on the device first and
/// then synced to the server's cash log, so nothing is lost offline.
class CashSale {
  const CashSale({
    required this.id,
    required this.total,
    required this.itemCount,
    required this.received,
    required this.change,
    required this.createdAt,
    required this.lines,
    this.customerName,
    this.customerId,
    this.customerPhone,
    this.synced = false,
    this.syncError,
  });

  final String id;
  final double total;
  final int itemCount;
  final double received;
  final double change;
  final DateTime createdAt;
  final List<CalcLine> lines;
  /// Free text: a customer's name or any note the seller typed.
  final String? customerName;

  /// Set when the seller picked a registered customer from search.
  final int? customerId;
  final String? customerPhone;
  final bool synced;
  final String? syncError;

  CashSale copyWith({bool? synced, String? syncError, bool clearError = false}) {
    return CashSale(
      id: id,
      total: total,
      itemCount: itemCount,
      received: received,
      change: change,
      createdAt: createdAt,
      lines: lines,
      customerName: customerName,
      customerId: customerId,
      customerPhone: customerPhone,
      synced: synced ?? this.synced,
      syncError: clearError ? null : (syncError ?? this.syncError),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'total': total,
        'item_count': itemCount,
        'received': received,
        'change': change,
        'created_at': createdAt.toIso8601String(),
        'lines': lines.map((l) => l.toJson()).toList(),
        'customer_name': customerName,
        'customer_id': customerId,
        'customer_phone': customerPhone,
        'synced': synced,
        'sync_error': syncError,
      };

  factory CashSale.fromJson(Map<String, dynamic> json) => CashSale(
        id: json['id']?.toString() ?? '',
        total: _toDouble(json['total']),
        itemCount: (json['item_count'] as num?)?.toInt() ?? 0,
        received: _toDouble(json['received']),
        change: _toDouble(json['change']),
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
            DateTime.now(),
        lines: (json['lines'] as List? ?? const [])
            .whereType<Map>()
            .map((e) => CalcLine.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        customerName: json['customer_name']?.toString(),
        customerId: (json['customer_id'] as num?)?.toInt(),
        customerPhone: json['customer_phone']?.toString(),
        synced: json['synced'] == true,
        syncError: json['sync_error']?.toString(),
      );
}

double _toDouble(dynamic v) {
  if (v is num) return v.toDouble();
  return double.tryParse(v?.toString() ?? '') ?? 0;
}

/// A registered customer the seller can search for in the calculator.
class CashCustomer {
  const CashCustomer({required this.id, required this.name, this.phone});

  final int id;
  final String name;
  final String? phone;

  bool get hasPhone => (phone ?? '').trim().isNotEmpty;

  /// "Rahim • 01712345678", so customers with the same name can be told apart.
  String get label {
    final n = name.trim();
    if (!hasPhone) return n;
    return n.isEmpty ? phone!.trim() : '$n • ${phone!.trim()}';
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'phone': phone};

  factory CashCustomer.fromJson(Map<String, dynamic> json) => CashCustomer(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: json['name']?.toString() ?? '',
        phone: json['phone']?.toString(),
      );
}
