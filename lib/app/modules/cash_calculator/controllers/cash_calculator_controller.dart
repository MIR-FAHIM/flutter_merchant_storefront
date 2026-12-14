import 'dart:math' as math;

import 'package:ecom_delivery_flutter/app/modules/cash_calculator/models/cash_sale_model.dart';
import 'package:ecom_delivery_flutter/app/repositories/cash_sale_repository.dart';
import 'package:ecom_delivery_flutter/app/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

/// Bangladeshi notes and coins, largest first, used to suggest change.
const List<int> kTakaDenominations = [1000, 500, 200, 100, 50, 20, 10, 5, 2, 1];

/// Notes a customer typically hands over, shown as quick buttons.
const List<int> kReceivedNotes = [10, 20, 50, 100, 200, 500, 1000];

class CashCalculatorController extends GetxController {
  final CashSaleRepository _repository = CashSaleRepository();

  // ---------------------------------------------------------------------------
  // Calculator state
  // ---------------------------------------------------------------------------

  /// Committed lines on the tape.
  final RxList<CalcLine> lines = <CalcLine>[].obs;

  /// Price being typed.
  final RxString priceInput = ''.obs;

  /// Quantity being typed after pressing ×.
  final RxString qtyInput = ''.obs;
  final RxBool isQtyMode = false.obs;

  /// After pressing −, the next number is subtracted (like a normal
  /// calculator: 500 − 200 = 300).
  final RxBool minusNext = false.obs;

  static const int _maxPriceDigits = 7;
  static const int _maxQtyDigits = 4;

  // ---------------------------------------------------------------------------
  // Collect / cashbox state
  // ---------------------------------------------------------------------------

  final TextEditingController receivedController = TextEditingController();
  final TextEditingController customerNameController = TextEditingController();
  final RxString receivedText = ''.obs;

  final RxList<CashSale> sales = <CashSale>[].obs;
  final RxBool isSaving = false.obs;
  final RxBool isSyncing = false.obs;

  // ---------------------------------------------------------------------------
  // Customer search
  // ---------------------------------------------------------------------------

  /// Registered and Baki Khata customers, for search by name or mobile.
  final RxList<CashCustomer> customers = <CashCustomer>[].obs;
  final RxBool isLoadingCustomers = false.obs;

  /// What is typed in the customer field: a search, or a free-text note.
  final RxString customerQuery = ''.obs;

  /// The customer picked from the suggestions, if any.
  final Rxn<CashCustomer> selectedCustomer = Rxn<CashCustomer>();

  static const int _maxSuggestions = 5;

  @override
  void onInit() {
    super.onInit();
    sales.assignAll(_repository.loadSales());
    customers.assignAll(_repository.loadCachedCustomers());
    receivedController.addListener(() {
      receivedText.value = receivedController.text;
    });
    customerNameController.addListener(_onCustomerTextChanged);
    syncPending();
    loadCustomers();
  }

  @override
  void onClose() {
    receivedController.dispose();
    customerNameController.dispose();
    super.onClose();
  }

  // ---------------------------------------------------------------------------
  // Derived values
  // ---------------------------------------------------------------------------

  double? get _pendingPrice => double.tryParse(priceInput.value);

  int get _pendingQty {
    final q = int.tryParse(qtyInput.value) ?? 0;
    return q > 0 ? q : 1;
  }

  bool get hasPending => (_pendingPrice ?? 0) > 0;

  double get _committedTotal =>
      _round(lines.fold<double>(0, (sum, l) => sum + l.subtotal));

  /// Total of the tape, including what is being typed (as if + was pressed).
  double get total {
    final pending = !hasPending
        ? 0.0
        : minusNext.value
            ? -_pendingPrice!
            : _pendingPrice! * _pendingQty;
    return math.max(0, _round(_committedTotal + pending));
  }

  /// Number of products (quantities summed; discounts excluded).
  int get productCount {
    final committed = lines
        .where((l) => !l.isDiscount)
        .fold<int>(0, (sum, l) => sum + l.qty);
    return committed + (hasPending && !minusNext.value ? _pendingQty : 0);
  }

  double get discountTotal => _round(lines
      .where((l) => l.isDiscount)
      .fold<double>(0, (sum, l) => sum + l.price));

  /// What the big display shows while typing, e.g. "120 × 3".
  String get inputDisplay {
    final price = priceInput.value.isEmpty ? '0' : priceInput.value;
    if (minusNext.value) return '− $price';
    if (!isQtyMode.value) return price;
    return '$price × ${qtyInput.value.isEmpty ? '' : qtyInput.value}';
  }

  double get received {
    if (receivedText.value.trim().isEmpty) return 0;
    return double.tryParse(receivedText.value.trim()) ?? 0;
  }

  /// Money to give back. Negative means the customer still owes.
  double get change => _round(received - total);

  List<CashSale> get todaySales {
    final now = DateTime.now();
    return sales
        .where((s) =>
            s.createdAt.year == now.year &&
            s.createdAt.month == now.month &&
            s.createdAt.day == now.day)
        .toList();
  }

  double get todayCashTotal =>
      _round(todaySales.fold<double>(0, (sum, s) => sum + s.total));

  int get pendingSyncCount => sales.where((s) => !s.synced).length;

  // ---------------------------------------------------------------------------
  // Keypad
  // ---------------------------------------------------------------------------

  void pressDigit(String digits) {
    HapticFeedback.selectionClick();
    if (isQtyMode.value) {
      var next = qtyInput.value + digits;
      next = next.replaceFirst(RegExp(r'^0+'), '');
      if (next.length > _maxQtyDigits) return;
      qtyInput.value = next;
      return;
    }

    var current = priceInput.value;
    for (final d in digits.split('')) {
      if (current.contains('.')) {
        final decimals = current.split('.').last;
        if (decimals.length >= 2) break;
      } else {
        if (current.length >= _maxPriceDigits) break;
        if (current == '0') current = '';
        if (current.isEmpty && d == '0' && digits.length > 1) {
          // "00" on an empty display stays a single 0.
          current = '0';
          break;
        }
      }
      current += d;
    }
    priceInput.value = current;
  }

  void pressDot() {
    HapticFeedback.selectionClick();
    if (isQtyMode.value || priceInput.value.contains('.')) return;
    priceInput.value = '${priceInput.value.isEmpty ? '0' : priceInput.value}.';
  }

  /// Deletes the last typed character. On an empty display it brings the
  /// last tape line back for editing, which works as an undo.
  void backspace() {
    HapticFeedback.selectionClick();
    if (isQtyMode.value) {
      if (qtyInput.value.isNotEmpty) {
        qtyInput.value = qtyInput.value.substring(0, qtyInput.value.length - 1);
      } else {
        isQtyMode.value = false;
      }
      return;
    }
    if (priceInput.value.isNotEmpty) {
      priceInput.value =
          priceInput.value.substring(0, priceInput.value.length - 1);
      return;
    }
    if (minusNext.value) {
      minusNext.value = false;
      return;
    }
    if (lines.isNotEmpty) {
      final last = lines.removeLast();
      priceInput.value = _plain(last.price);
      minusNext.value = last.isDiscount;
      if (!last.isDiscount && last.qty > 1) {
        isQtyMode.value = true;
        qtyInput.value = last.qty.toString();
      }
    }
  }

  void clearInput() {
    priceInput.value = '';
    qtyInput.value = '';
    isQtyMode.value = false;
    minusNext.value = false;
  }

  void clearAll() {
    HapticFeedback.mediumImpact();
    lines.clear();
    clearInput();
  }

  /// Switch to typing a quantity for the current price.
  void pressMultiply() {
    HapticFeedback.selectionClick();
    if (!hasPending) {
      _hint('আগে দাম লিখুন, তারপর × চাপুন');
      return;
    }
    if (minusNext.value) {
      _hint('বাদ দেওয়ার সংখ্যায় × হয় না');
      return;
    }
    isQtyMode.value = true;
    qtyInput.value = '';
  }

  /// Add the typed price as a product line. With nothing typed, repeats the
  /// last product price once (handy for several of the same item).
  void pressPlus() {
    HapticFeedback.lightImpact();
    if (hasPending) {
      _commitPending();
      return;
    }
    if (minusNext.value) {
      // Changed mind after pressing −.
      minusNext.value = false;
      return;
    }
    for (final line in lines.reversed) {
      if (!line.isDiscount) {
        lines.add(CalcLine(price: line.price));
        return;
      }
    }
  }

  /// Like a normal calculator: adds what is typed, then the next number
  /// is subtracted. 500 − 200 = 300.
  void pressMinus() {
    HapticFeedback.lightImpact();
    if (hasPending && !_commitPending()) return;
    if (_committedTotal <= 0) {
      _hint('আগে দাম লিখুন, তারপর − চাপুন');
      return;
    }
    minusNext.value = true;
  }

  /// Commits the typed number with the current sign. Returns false if the
  /// amount to subtract is more than the total so far.
  bool _commitPending() {
    if (!hasPending) return true;
    if (minusNext.value) {
      if (_pendingPrice! > _committedTotal) {
        _hint('মোট ৳${formatTaka(_committedTotal)} এর বেশি বাদ দেওয়া যাবে না');
        return false;
      }
      _commit(isDiscount: true);
    } else {
      _commit(isDiscount: false);
    }
    return true;
  }

  void _commit({required bool isDiscount}) {
    final price = _round(_pendingPrice!);
    lines.add(CalcLine(
      price: price,
      qty: isDiscount ? 1 : _pendingQty,
      isDiscount: isDiscount,
    ));
    clearInput();
  }

  void removeLine(int index) {
    if (index < 0 || index >= lines.length) return;
    HapticFeedback.lightImpact();
    lines.removeAt(index);
  }

  void changeLineQty(int index, int delta) {
    if (index < 0 || index >= lines.length) return;
    final line = lines[index];
    if (line.isDiscount) return;
    final next = line.qty + delta;
    if (next <= 0) {
      removeLine(index);
      return;
    }
    HapticFeedback.selectionClick();
    lines[index] = line.copyWith(qty: next);
  }

  // ---------------------------------------------------------------------------
  // Customer search
  // ---------------------------------------------------------------------------

  Future<void> loadCustomers() async {
    if (isLoadingCustomers.value) return;
    isLoadingCustomers.value = true;
    try {
      final sellerId = Get.isRegistered<AuthService>()
          ? Get.find<AuthService>().currentUser.value.data?.user?.id ?? 0
          : 0;
      final list = await _repository.fetchCustomers(
        sellerId: sellerId,
        storeId: _currentStoreId(),
      );
      // On failure keep the cached list so search still works offline.
      if (list != null) customers.assignAll(list);
    } finally {
      isLoadingCustomers.value = false;
    }
  }

  void _onCustomerTextChanged() {
    final text = customerNameController.text;
    if (text == customerQuery.value) return;
    customerQuery.value = text;
    // Editing the text after picking someone turns it back into a note.
    final picked = selectedCustomer.value;
    if (picked != null && text.trim() != picked.label) {
      selectedCustomer.value = null;
    }
  }

  /// Customers whose name or mobile matches what is typed. Empty while a
  /// customer is selected or nothing is typed.
  List<CashCustomer> get customerSuggestions {
    if (selectedCustomer.value != null) return const [];
    final query = customerQuery.value.trim().toLowerCase();
    if (query.isEmpty) return const [];
    final digits = _digitsOnly(query);

    return customers
        .where((c) {
          if (c.name.toLowerCase().contains(query)) return true;
          // Match "01712", "1712" or "+8801712" against the phone digits.
          if (digits.length >= 3) {
            final phone = _digitsOnly(c.phone ?? '');
            if (phone.contains(digits) ||
                (digits.startsWith('880') && phone.contains(digits.substring(2)))) {
              return true;
            }
          }
          return false;
        })
        .take(_maxSuggestions)
        .toList();
  }

  void selectCustomer(CashCustomer customer) {
    HapticFeedback.selectionClick();
    selectedCustomer.value = customer;
    final text = customer.label;
    customerQuery.value = text;
    customerNameController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void clearCustomer() {
    selectedCustomer.value = null;
    customerNameController.clear();
  }

  static String _digitsOnly(String v) => v.replaceAll(RegExp(r'[^0-9]'), '');

  // ---------------------------------------------------------------------------
  // Collect money
  // ---------------------------------------------------------------------------

  /// Commits anything typed and resets the collect form. Returns false when
  /// there is nothing to collect.
  bool prepareCollect() {
    if (!_commitPending()) return false;
    minusNext.value = false;
    if (total <= 0) {
      _hint('আগে পণ্যের দাম যোগ করুন');
      return false;
    }
    receivedController.clear();
    clearCustomer();
    if (customers.isEmpty) loadCustomers();
    return true;
  }

  /// Adds a note the customer handed over (they may give several).
  void addReceivedNote(int note) {
    HapticFeedback.selectionClick();
    _setReceived(received + note);
  }

  void setExactReceived() {
    HapticFeedback.selectionClick();
    _setReceived(total);
  }

  void clearReceived() => receivedController.clear();

  void _setReceived(double value) {
    final text = _plain(_round(value));
    receivedController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  /// Which notes/coins to give back, largest first, e.g. {100: 1, 50: 1}.
  List<MapEntry<int, int>> changeBreakdown(double amount) {
    var remaining = amount.floor();
    final result = <MapEntry<int, int>>[];
    for (final d in kTakaDenominations) {
      if (remaining <= 0) break;
      final count = remaining ~/ d;
      if (count > 0) {
        result.add(MapEntry(d, count));
        remaining -= count * d;
      }
    }
    return result;
  }

  /// Saves the sale to the cashbox. An empty "received" means the customer
  /// paid the exact amount. Returns the sale, or null if it can't be saved.
  Future<CashSale?> saveSale() async {
    if (isSaving.value) return null;
    final saleTotal = total;
    if (saleTotal <= 0) return null;

    final paid = receivedText.value.trim().isEmpty ? saleTotal : received;
    if (paid < saleTotal) {
      _hint('কাস্টমার আরও ৳${formatTaka(saleTotal - paid)} দেবেন');
      return null;
    }

    isSaving.value = true;
    try {
      final name = customerNameController.text.trim();
      final picked = selectedCustomer.value;
      final sale = CashSale(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        total: saleTotal,
        itemCount: productCount,
        received: _round(paid),
        change: _round(paid - saleTotal),
        createdAt: DateTime.now(),
        lines: List<CalcLine>.from(lines),
        customerName: picked != null
            ? (picked.name.trim().isNotEmpty ? picked.name.trim() : null)
            : (name.isEmpty ? null : name),
        customerId: picked?.id,
        customerPhone: picked?.phone,
      );

      sales.insert(0, sale);
      await _repository.saveSales(sales);
      HapticFeedback.mediumImpact();

      lines.clear();
      clearInput();
      receivedController.clear();
      clearCustomer();

      // Upload in the background; the sale is already safe on the device.
      _uploadSale(sale);
      return sale;
    } finally {
      isSaving.value = false;
    }
  }

  // ---------------------------------------------------------------------------
  // Sync with server cash log
  // ---------------------------------------------------------------------------

  Future<void> syncPending({bool showResult = false}) async {
    if (isSyncing.value) return;
    final pending = sales.where((s) => !s.synced).toList().reversed.toList();
    if (pending.isEmpty) {
      if (showResult) _hint('সব বিক্রি সার্ভারে জমা আছে');
      return;
    }

    isSyncing.value = true;
    var failed = 0;
    try {
      for (final sale in pending) {
        final ok = await _uploadSale(sale);
        if (!ok) failed++;
      }
    } finally {
      isSyncing.value = false;
    }
    if (showResult) {
      _hint(failed == 0
          ? 'সব বিক্রি সার্ভারে জমা হয়েছে'
          : '$failedটি বিক্রি জমা হয়নি, ইন্টারনেট দেখে আবার চেষ্টা করুন');
    }
  }

  /// Sale ids currently uploading, so the same sale is never sent twice
  /// (that would double-count it in the cash flow report).
  final Set<String> _uploading = <String>{};

  Future<bool> _uploadSale(CashSale sale) async {
    if (!_uploading.add(sale.id)) return false;
    try {
      return await _doUpload(sale);
    } finally {
      _uploading.remove(sale.id);
    }
  }

  Future<bool> _doUpload(CashSale sale) async {
    final storeId = _currentStoreId();
    if (storeId.isEmpty) {
      _replaceSale(sale.copyWith(syncError: 'Store not found'));
      return false;
    }

    final error = await _repository.upload(storeId: storeId, sale: sale);
    _replaceSale(error == null
        ? sale.copyWith(synced: true, clearError: true)
        : sale.copyWith(syncError: error));
    await _repository.saveSales(sales);
    return error == null;
  }

  void _replaceSale(CashSale updated) {
    final i = sales.indexWhere((s) => s.id == updated.id);
    if (i != -1) sales[i] = updated;
  }

  String _currentStoreId() {
    final authShop = Get.isRegistered<AuthService>()
        ? Get.find<AuthService>().currentUser.value.data?.user?.shop?.id?.toString()
        : null;
    if (authShop != null && authShop.isNotEmpty && authShop != '0') {
      return authShop;
    }
    final box = GetStorage();
    final saved = box.read('storeId') ?? box.read('shopId') ?? box.read('selected_store_id');
    return saved?.toString() ?? '';
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  void _hint(String message) {
    Get.closeCurrentSnackbar();
    Get.snackbar(
      'ক্যাশ ক্যালকুলেটর',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: const Color(0xFF1B1C1E),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(12),
    );
  }

  static double _round(double v) => (v * 100).roundToDouble() / 100;

  static String _plain(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

  static final NumberFormat _wholeFormat = NumberFormat('#,##,##0', 'en_IN');
  static final NumberFormat _decimalFormat = NumberFormat('#,##,##0.00', 'en_IN');

  /// "1,25,000" style grouping, no decimals for whole amounts.
  static String formatTaka(double v) =>
      v == v.roundToDouble() ? _wholeFormat.format(v) : _decimalFormat.format(v);
}
