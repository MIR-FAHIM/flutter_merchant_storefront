import 'dart:async';

import 'package:ecom_delivery_flutter/app/modules/product/controller/product_controller.dart';
import 'package:ecom_delivery_flutter/app/modules/ready_catalog/models/ready_catalog_models.dart';
import 'package:ecom_delivery_flutter/app/modules/ready_catalog/repositories/ready_catalog_repository.dart';
import 'package:ecom_delivery_flutter/app/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Ready catalog: pick products with images, set prices, add them to the shop.
class ReadyCatalogController extends GetxController {
  final ReadyCatalogRepository _repository = ReadyCatalogRepository();

  final TextEditingController searchController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  final RxList<CatalogItem> items = <CatalogItem>[].obs;
  final RxList<CatalogCategory> categories = <CatalogCategory>[].obs;
  final RxMap<int, CatalogSelection> selected = <int, CatalogSelection>{}.obs;
  final RxnInt categoryId = RxnInt();

  /// null means the package has no product limit.
  final RxnInt remainingLimit = RxnInt();

  final RxBool isLoading = false.obs;
  final RxBool isMoreLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxString errorText = ''.obs;
  final RxString submitError = ''.obs;

  Timer? _searchTimer;
  int _page = 1;
  int _lastPage = 1;

  /// Raised on every new search, so a slow older answer cannot replace a newer one.
  int _requestId = 0;

  bool get isOverLimit =>
      remainingLimit.value != null && selected.length > remainingLimit.value!;

  String get _storeId =>
      Get.find<AuthService>()
          .currentUser
          .value
          .data
          ?.user
          ?.shop
          ?.id
          ?.toString() ??
      '';

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);
    refreshAll();
  }

  @override
  void onClose() {
    _searchTimer?.cancel();
    searchController.dispose();
    scrollController.dispose();
    super.onClose();
  }

  Future<void> refreshAll() async {
    await Future.wait([_loadInfo(), load()]);
  }

  void onSearchChanged(String _) {
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 400), load);
  }

  void selectCategory(int? id) {
    if (categoryId.value == id) return;
    categoryId.value = id;
    load();
  }

  void toggle(CatalogItem item) {
    if (item.alreadyAdded) return;
    if (selected.remove(item.id) == null) {
      selected[item.id] = CatalogSelection(item);
    }
  }

  void removeSelection(int id) => selected.remove(id);

  Future<void> _loadInfo() async {
    if (_storeId.isEmpty) return;
    try {
      final data = _data(await _repository.fetchInfo(storeId: _storeId));
      categories
          .assignAll(_maps(data['categories']).map(CatalogCategory.fromJson));
      remainingLimit.value = _toInt(data['remaining_product_limit']);
    } catch (e) {
      // The list still works without category chips; the server checks the limit again.
      debugPrint('ready catalog info error: $e');
    }
  }

  Future<void> load() async {
    if (_storeId.isEmpty) {
      errorText.value = 'দোকান পাওয়া যায়নি। আবার লগইন করে চেষ্টা করুন।';
      return;
    }

    final request = ++_requestId;
    isLoading.value = true;
    isMoreLoading.value = false;
    errorText.value = '';
    try {
      final loaded = await _fetchPage(1);
      if (request != _requestId || isClosed) return;
      _page = 1;
      items.assignAll(loaded);
    } catch (e) {
      if (request != _requestId || isClosed) return;
      items.clear();
      errorText.value = e is _CatalogException
          ? e.message
          : 'ইন্টারনেট সংযোগ দেখে আবার চেষ্টা করুন।';
    } finally {
      if (request == _requestId) isLoading.value = false;
    }
  }

  Future<void> _loadMore() async {
    if (isLoading.value || isMoreLoading.value || _page >= _lastPage) return;

    final request = _requestId;
    isMoreLoading.value = true;
    try {
      final loaded = await _fetchPage(_page + 1);
      if (request != _requestId || isClosed) return;
      _page++;
      final known = items.map((item) => item.id).toSet();
      items.addAll(loaded.where((item) => !known.contains(item.id)));
    } catch (e) {
      debugPrint('ready catalog load more error: $e');
    } finally {
      if (request == _requestId) isMoreLoading.value = false;
    }
  }

  Future<List<CatalogItem>> _fetchPage(int page) async {
    final data = _data(await _repository.fetchItems(
      storeId: _storeId,
      page: page,
      search: searchController.text,
      categoryId: categoryId.value,
    ));
    _lastPage = _toInt(data['last_page']) ?? 1;
    return _maps(data['data']).map(CatalogItem.fromJson).toList();
  }

  /// Adds the selected items. Returns how many were added, or null when it failed.
  Future<int?> submit() async {
    if (isSubmitting.value || selected.isEmpty) return null;

    final invalid = selected.values
        .where((s) => s.priceValue == null || s.stockValue == null);
    if (invalid.isNotEmpty) {
      submitError.value =
          '"${invalid.first.item.name}" এর সঠিক দাম ও স্টক লিখুন।';
      return null;
    }
    if (isOverLimit) {
      submitError.value =
          'আপনার প্যাকেজে আর ${remainingLimit.value}টি পণ্য যোগ করা যাবে।';
      return null;
    }

    isSubmitting.value = true;
    submitError.value = '';
    try {
      final data = _data(await _repository.addToStore(
        storeId: _storeId,
        items: selected.values
            .map((s) => {
                  'catalog_product_id': s.item.id,
                  'price': s.priceValue,
                  'stock': s.stockValue,
                })
            .toList(),
      ));
      final added = _maps(data['added']).length;
      remainingLimit.value = _toInt(data['remaining_product_limit']);

      final done = selected.keys.toSet();
      items.assignAll(items
          .map((item) =>
              done.contains(item.id) ? item.copyWith(alreadyAdded: true) : item)
          .toList());
      selected.clear();

      if (Get.isRegistered<ProductController>()) {
        unawaited(Get.find<ProductController>().refreshProducts());
      }
      return added;
    } catch (e) {
      submitError.value = e is _CatalogException
          ? e.message
          : 'ইন্টারনেট সংযোগ দেখে আবার চেষ্টা করুন।';
      return null;
    } finally {
      isSubmitting.value = false;
    }
  }

  void _onScroll() {
    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 400) {
      _loadMore();
    }
  }

  Map<String, dynamic> _data(Map<String, dynamic> response) {
    final status = response['status_code'] as int? ?? 500;
    final body = response['body'] is Map
        ? Map<String, dynamic>.from(response['body'] as Map)
        : <String, dynamic>{};
    if (status < 200 || status >= 300) {
      // 5xx messages are technical, so show a plain one instead.
      final message = status < 500 ? body['message']?.toString() : null;
      throw _CatalogException(
          message ?? 'ক্যাটালগ আনা যায়নি, আবার চেষ্টা করুন।');
    }
    return body['data'] is Map
        ? Map<String, dynamic>.from(body['data'] as Map)
        : <String, dynamic>{};
  }

  Iterable<Map<String, dynamic>> _maps(dynamic value) => value is List
      ? value.whereType<Map>().map((e) => Map<String, dynamic>.from(e))
      : const [];

  int? _toInt(dynamic value) => value == null ? null : int.tryParse('$value');
}

class _CatalogException implements Exception {
  const _CatalogException(this.message);

  final String message;
}
