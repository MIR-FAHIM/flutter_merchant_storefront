import 'package:ecom_delivery_flutter/app/models/baki/customer_ledger_model.dart';

class BakiSummaryResponse {
  final String? status;
  final String? message;
  final BakiSummaryData? data;

  BakiSummaryResponse({
    this.status,
    this.message,
    this.data,
  });

  factory BakiSummaryResponse.fromJson(Map<String, dynamic> json) {
    return BakiSummaryResponse(
      status: json['status']?.toString(),
      message: json['message']?.toString(),
      data: json['data'] is Map<String, dynamic>
          ? BakiSummaryData.fromJson(json['data'] as Map<String, dynamic>)
          : (json['data'] is Map
              ? BakiSummaryData.fromJson(Map<String, dynamic>.from(json['data']))
              : null),
    );
  }
}

class BakiSummaryData {
  final double totalStoreBaki;
  final int totalCustomersWithBaki;
  final List<BakiCustomerItem> customers;
  final List<LedgerItem> recentLedgerEntries;

  BakiSummaryData({
    required this.totalStoreBaki,
    required this.totalCustomersWithBaki,
    required this.customers,
    this.recentLedgerEntries = const [],
  });

  factory BakiSummaryData.fromJson(Map<String, dynamic> json) {
    // 1. Customers list. Accept the different keys and shapes (plain list or
    // paginated `{data: [...]}`) the backend has used for this list.
    final rawCustomers = json['customers_list'] ??
        json['customers'] ??
        json['customers_with_baki'] ??
        json['baki_customers'] ??
        json['customers_with_due'] ??
        json['customer_list'] ??
        json['due_customers'];
    List<BakiCustomerItem> customerList = parseCustomers(rawCustomers);

    // 2. Recent ledger entries (supports 'recent_ledger_entries', 'recent_ledgers', 'ledgers')
    var rawLedgers =
        json['recent_ledger_entries'] ?? json['recent_ledgers'] ?? json['ledgers'];
    List<LedgerItem> ledgerList = [];
    if (rawLedgers is List) {
      ledgerList = rawLedgers
          .whereType<Map>()
          .map((item) => LedgerItem.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } else if (rawLedgers is Map && rawLedgers['data'] is List) {
      ledgerList = (rawLedgers['data'] as List)
          .whereType<Map>()
          .map((item) => LedgerItem.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }

    // Fallback: no customer list in the payload, but recent ledger entries
    // carry the customer and a running balance, so rebuild the list from them.
    if (customerList.isEmpty && ledgerList.isNotEmpty) {
      customerList = _customersFromLedger(ledgerList);
    }

    // 3. Total store baki (supports 'total_outstanding_baki', 'total_store_baki', 'total_baki', 'total_due')
    final totalBaki = _toDouble(
      json['total_outstanding_baki'] ??
          json['total_store_baki'] ??
          json['total_baki'] ??
          json['total_due'],
    );

    // 4. Customers count (supports 'customers_with_baki_count', 'total_customers_with_baki', 'customers_count')
    int count = _toInt(
      json['customers_with_baki_count'] ??
          json['total_customers_with_baki'] ??
          json['customers_count'],
    );
    if (count == 0 && customerList.isNotEmpty) {
      count = customerList.length;
    }

    return BakiSummaryData(
      totalStoreBaki: totalBaki,
      totalCustomersWithBaki: count,
      customers: customerList,
      recentLedgerEntries: ledgerList,
    );
  }

  static List<BakiCustomerItem> parseCustomers(dynamic raw) {
    List? list;
    if (raw is List) {
      list = raw;
    } else if (raw is Map) {
      final inner = raw['data'] ?? raw['items'] ?? raw['customers'];
      if (inner is List) list = inner;
    }
    if (list == null) return [];
    return list
        .whereType<Map>()
        .map((item) => BakiCustomerItem.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  static List<BakiCustomerItem> _customersFromLedger(List<LedgerItem> entries) {
    final byCustomer = <int, BakiCustomerItem>{};
    // Entries come newest-first, so the first one per customer has the
    // current running balance.
    for (final e in entries) {
      final id = e.customerId ?? e.customer?.id;
      if (id == null || byCustomer.containsKey(id)) continue;
      byCustomer[id] = BakiCustomerItem(
        customerId: id,
        name: e.customer?.name,
        phone: e.customer?.phone,
        email: e.customer?.email,
        totalBaki: e.runningBalance,
        updatedAt: e.createdAt,
      );
    }
    return byCustomer.values.where((c) => c.totalBaki > 0).toList();
  }

  static double _toDouble(dynamic val) {
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString()) ?? 0.0;
  }

  static int _toInt(dynamic val) {
    if (val == null) return 0;
    if (val is num) return val.toInt();
    return int.tryParse(val.toString()) ?? 0;
  }
}

class BakiCustomerItem {
  final int? customerId;
  final String? name;
  final String? phone;
  final String? email;
  final double totalBaki;
  final String? updatedAt;

  BakiCustomerItem({
    this.customerId,
    this.name,
    this.phone,
    this.email,
    required this.totalBaki,
    this.updatedAt,
  });

  factory BakiCustomerItem.fromJson(Map<String, dynamic> json) {
    // Customer details may be flat or nested under `customer` / `user`
    // (a balance row with an eager-loaded customer relation).
    final Map<String, dynamic> nested = json['customer'] is Map
        ? Map<String, dynamic>.from(json['customer'])
        : (json['user'] is Map
            ? Map<String, dynamic>.from(json['user'])
            : const <String, dynamic>{});

    final rawCustId =
        json['customer_id'] ?? json['user_id'] ?? nested['id'] ?? json['id'];
    final id = rawCustId is num
        ? rawCustId.toInt()
        : int.tryParse(rawCustId?.toString() ?? '');

    String? pick(List<dynamic> values) {
      for (final v in values) {
        final s = v?.toString().trim();
        if (s != null && s.isNotEmpty && s != 'null') return s;
      }
      return null;
    }

    return BakiCustomerItem(
      customerId: id,
      name: pick([json['name'], json['customer_name'], nested['name']]),
      phone: pick([json['phone'], json['customer_phone'], nested['phone']]),
      email: pick([json['email'], nested['email']]),
      totalBaki: _toDouble(
        json['total_baki'] ??
            json['current_baki'] ??
            json['balance'] ??
            json['running_balance'] ??
            json['due_amount'] ??
            json['total_due'] ??
            json['amount'],
      ),
      updatedAt: json['updated_at']?.toString() ??
          json['last_transaction_at']?.toString(),
    );
  }

  BakiCustomerItem copyWith({
    int? customerId,
    String? name,
    String? phone,
    String? email,
    double? totalBaki,
    String? updatedAt,
  }) {
    return BakiCustomerItem(
      customerId: customerId ?? this.customerId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      totalBaki: totalBaki ?? this.totalBaki,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static double _toDouble(dynamic val) {
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString()) ?? 0.0;
  }
}
