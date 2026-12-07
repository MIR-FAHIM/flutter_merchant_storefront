import 'package:ecom_delivery_flutter/app/modules/qr_kit/models/qr_kit_models.dart';
import 'package:ecom_delivery_flutter/app/modules/qr_kit/repositories/qr_kit_repository.dart';
import 'package:ecom_delivery_flutter/app/modules/qr_kit/views/widgets/qr_kit_widgets.dart';
import 'package:ecom_delivery_flutter/app/routes/app_pages.dart';
import 'package:ecom_delivery_flutter/app/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Banner & QR: buy the printed store QR + hanger kit (one-time) and
/// follow its delivery.
class QrKitController extends GetxController {
  final QrKitRepository _repository = QrKitRepository();

  final Rxn<QrKitInfo> info = Rxn<QrKitInfo>();
  final RxBool isLoading = false.obs;
  final RxBool isOrdering = false.obs;
  final RxString errorText = ''.obs;
  final RxString formError = ''.obs;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  double get price => info.value?.price ?? kQrKitDefaultPrice;
  bool get hasPaidOrder => info.value?.hasPaidOrder == true;
  List<QrKitOrder> get orders => info.value?.orders ?? const [];

  @override
  void onInit() {
    super.onInit();
    load();
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.onClose();
  }

  Future<void> load() async {
    final storeId = _currentStoreId();
    if (storeId.isEmpty) {
      errorText.value = 'দোকান পাওয়া যায়নি। আবার লগইন করে চেষ্টা করুন।';
      return;
    }

    isLoading.value = true;
    errorText.value = '';
    try {
      final response = await _repository.fetchInfo(storeId: storeId);
      final status = response['status_code'] as int? ?? 500;
      final body = response['body'] is Map ? Map<String, dynamic>.from(response['body'] as Map) : <String, dynamic>{};
      if (status < 200 || status >= 300) {
        errorText.value = body['message']?.toString() ?? 'তথ্য আনা যায়নি, আবার চেষ্টা করুন।';
        return;
      }
      final data = body['data'] is Map ? Map<String, dynamic>.from(body['data'] as Map) : <String, dynamic>{};
      final loaded = QrKitInfo.fromJson(data);
      info.value = loaded;
      _prefill(loaded);
    } catch (e) {
      errorText.value = 'ইন্টারনেট সংযোগ দেখে আবার চেষ্টা করুন।';
    } finally {
      isLoading.value = false;
    }
  }

  void _prefill(QrKitInfo loaded) {
    if (nameController.text.trim().isEmpty) nameController.text = loaded.defaultName ?? '';
    if (phoneController.text.trim().isEmpty) phoneController.text = loaded.defaultPhone ?? '';
    if (addressController.text.trim().isEmpty) addressController.text = loaded.defaultAddress ?? '';
  }

  Future<void> orderKit() async {
    if (isOrdering.value) return;
    final error = validateQrKitContact(
      phone: phoneController.text,
      address: addressController.text,
    );
    formError.value = error ?? '';
    if (error != null) return;

    final storeId = _currentStoreId();
    if (storeId.isEmpty) {
      formError.value = 'দোকান পাওয়া যায়নি।';
      return;
    }

    isOrdering.value = true;
    try {
      final response = await _repository.order(
        storeId: storeId,
        contactName: nameController.text,
        contactPhone: phoneController.text,
        deliveryAddress: addressController.text,
      );
      final status = response['status_code'] as int? ?? 500;
      final body = response['body'] is Map ? Map<String, dynamic>.from(response['body'] as Map) : <String, dynamic>{};
      final data = body['data'] is Map ? Map<String, dynamic>.from(body['data'] as Map) : <String, dynamic>{};

      if (status < 200 || status >= 300) {
        formError.value = _errorMessage(body) ?? 'অর্ডার করা যায়নি, আবার চেষ্টা করুন।';
        return;
      }

      final uri = Uri.tryParse(data['payment_url']?.toString() ?? '');
      if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
        formError.value = 'পেমেন্ট পেজ খোলা যায়নি, আবার চেষ্টা করুন।';
        return;
      }

      await Get.toNamed(
        Routes.WEBVIEW,
        arguments: {
          'paymentURL': uri.toString(),
          'title': 'QR ও হ্যাঙ্গার পেমেন্ট',
          if (data['merchant_app_return'] == true) 'merchantPaymentId': data['payment_id'],
          'successTitle': 'QR ও হ্যাঙ্গার অর্ডার হয়েছে',
          'successMessage': 'প্রিন্ট করে আপনার দোকানের ঠিকানায় পাঠানো হবে।',
        },
      );
      await load();
    } catch (e) {
      formError.value = 'ইন্টারনেট সংযোগ দেখে আবার চেষ্টা করুন।';
    } finally {
      isOrdering.value = false;
    }
  }

  String? _errorMessage(Map<String, dynamic> body) {
    final errors = body['errors'];
    if (errors is Map) {
      for (final value in errors.values) {
        if (value is List && value.isNotEmpty) return value.first.toString();
        if (value != null) return value.toString();
      }
    }
    return body['message']?.toString();
  }

  String _currentStoreId() {
    final authShop = Get.isRegistered<AuthService>()
        ? Get.find<AuthService>().currentUser.value.data?.user?.shop?.id?.toString()
        : null;
    if (authShop != null && authShop.isNotEmpty && authShop != '0') return authShop;
    final box = GetStorage();
    final saved = box.read('storeId') ?? box.read('shopId') ?? box.read('selected_store_id');
    return saved?.toString() ?? '';
  }
}
