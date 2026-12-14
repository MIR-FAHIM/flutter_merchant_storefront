import 'package:ecom_delivery_flutter/app/api_providers/api_manager.dart';
import 'package:ecom_delivery_flutter/app/api_providers/api_url.dart';

class QrKitRepository {
  final APIManager _manager = APIManager();

  Future<Map<String, dynamic>> fetchInfo({required String storeId}) {
    return _manager.getWithHeaderStatus(ApiClient.qrKit(storeId), {});
  }

  /// Creates (or reuses) an unpaid kit order and starts its payment.
  Future<Map<String, dynamic>> order({
    required String storeId,
    required String contactPhone,
    required String deliveryAddress,
    String? contactName,
    String? note,
  }) {
    return _manager.postJsonWithHeaderStatus(
      ApiClient.qrKitOrders(storeId),
      {
        if ((contactName ?? '').trim().isNotEmpty) 'contact_name': contactName!.trim(),
        'contact_phone': contactPhone.trim(),
        'delivery_address': deliveryAddress.trim(),
        if ((note ?? '').trim().isNotEmpty) 'note': note!.trim(),
        'return_to': 'merchant_app',
      },
      {},
    );
  }
}
