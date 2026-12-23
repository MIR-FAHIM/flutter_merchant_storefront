import 'package:ecom_delivery_flutter/app/models/seller_customer_list_model.dart';
import 'package:ecom_delivery_flutter/app/modules/baki/controllers/baki_controller.dart';
import 'package:ecom_delivery_flutter/app/modules/cash_calculator/models/cash_sale_model.dart';
import 'package:ecom_delivery_flutter/app/modules/seller_customers/repositories/seller_customer_repository.dart';
import 'package:ecom_delivery_flutter/app/repositories/baki_repository.dart';
import 'package:ecom_delivery_flutter/app/repositories/shop_cash_flow_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';

/// Stores calculator sales on the device and uploads them to the store's
/// cash log as QUICK_CASH entries (they then appear in the Cash Flow report).
class CashSaleRepository {
  static const String _storageKey = 'cash_calculator_sales';
  static const String _customersKey = 'cash_calculator_customers';

  /// Synced sales older than this are dropped from the device; unsynced
  /// sales are always kept until they upload.
  static const Duration _keepSynced = Duration(days: 7);

  final GetStorage _box = GetStorage();
  final ShopCashFlowRepository _remote = ShopCashFlowRepository();

  List<CashSale> loadSales() {
    final raw = _box.read(_storageKey);
    if (raw is! List) return [];

    final cutoff = DateTime.now().subtract(_keepSynced);
    return raw
        .whereType<Map>()
        .map((e) => CashSale.fromJson(Map<String, dynamic>.from(e)))
        .where((s) => !s.synced || s.createdAt.isAfter(cutoff))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> saveSales(List<CashSale> sales) async {
    await _box.write(_storageKey, sales.map((s) => s.toJson()).toList());
  }

  /// Returns null on success, or an error message.
  Future<String?> upload({
    required String storeId,
    required CashSale sale,
  }) async {
    try {
      final response = await _remote.recordQuickCash(
        storeId: storeId,
        body: {
          'amount': sale.total,
          'entry_date': _dateOnly(sale.createdAt),
          'note': buildNote(sale),
        },
      );
      final statusCode = response['status_code'] is int
          ? response['status_code'] as int
          : 500;
      if (statusCode >= 200 && statusCode < 300) return null;

      final body = response['body'];
      if (body is Map && body['message'] != null) {
        return body['message'].toString();
      }
      return 'Server error ($statusCode)';
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
  }

  // ---------------------------------------------------------------------------
  // Customers for search
  // ---------------------------------------------------------------------------

  /// Customers saved from the last successful load, for offline search.
  List<CashCustomer> loadCachedCustomers() {
    final raw = _box.read(_customersKey);
    if (raw is! List) return [];
    return raw
        .whereType<Map>()
        .map((e) => CashCustomer.fromJson(Map<String, dynamic>.from(e)))
        .where((c) => c.id > 0)
        .toList();
  }

  /// Loads the seller's registered customers and Baki Khata customers,
  /// merged by id, and caches them. Returns null if both sources fail.
  Future<List<CashCustomer>?> fetchCustomers({
    required int sellerId,
    required String storeId,
  }) async {
    final byId = <int, CashCustomer>{};
    var anySucceeded = false;

    if (sellerId > 0) {
      try {
        final data = await SellerCustomerRepository().getPreferredCustomers(sellerId: sellerId);
        for (final pref in SellerPreferredCustomerPagination.fromJson(data).data) {
          final id = pref.customer.id > 0 ? pref.customer.id : pref.customerUserId;
          if (id <= 0) continue;
          byId[id] = CashCustomer(id: id, name: pref.customer.name, phone: pref.customer.phone);
        }
        anySucceeded = true;
      } catch (e) {
        debugPrint('Cash calculator: customer list failed: $e');
      }
    }

    if (storeId.isNotEmpty) {
      try {
        final response = await BakiRepository().fetchBakiSummary(storeId: storeId);
        final status = response['status_code'] is int ? response['status_code'] as int : 500;
        if (status >= 200 && status < 300) {
          final summary = BakiController.parseSummaryBody(response['body']);
          for (final c in summary?.customers ?? const []) {
            final id = c.customerId;
            if (id == null || id <= 0 || byId.containsKey(id)) continue;
            byId[id] = CashCustomer(id: id, name: c.name ?? '', phone: c.phone);
          }
          anySucceeded = true;
        }
      } catch (e) {
        debugPrint('Cash calculator: baki customers failed: $e');
      }
    }

    if (!anySucceeded) return null;
    final list = byId.values.where((c) => c.name.trim().isNotEmpty || (c.phone ?? '').isNotEmpty).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    await _box.write(_customersKey, list.map((c) => c.toJson()).toList());
    return list;
  }

  static String buildNote(CashSale sale) {
    final parts = <String>[
      'ক্যালকুলেটর বিক্রি',
      '${sale.itemCount}টি পণ্য',
      if ((sale.customerName ?? '').trim().isNotEmpty)
        'কাস্টমার: ${sale.customerName!.trim()}'
            '${(sale.customerPhone ?? '').trim().isNotEmpty ? ' (${sale.customerPhone!.trim()})' : ''}',
      'নেওয়া ৳${_plain(sale.received)}',
      'ফেরত ৳${_plain(sale.change)}',
    ];
    return parts.join(' • ');
  }

  static String _dateOnly(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static String _plain(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
}
