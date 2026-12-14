import 'package:ecom_delivery_flutter/app/api_providers/api_manager.dart';
import 'package:ecom_delivery_flutter/app/api_providers/api_url.dart';
import 'package:ecom_delivery_flutter/app/modules/qr_kit/models/qr_kit_models.dart';

class SellerPackagesRepository {
  final APIManager _manager = APIManager();

  Future<Map<String, dynamic>> fetchSellerStores({
    required String userId,
    int page = 1,
    int perPage = 200,
  }) async {
    final String url =
        '${ApiClient.sellerShopList}?user_id=$userId&page=$page&per_page=$perPage';

    var response = await _manager.getWithHeaderStatus(url, {});
    print("data return fetchSellerStores $response");
    return response;
  }

  Future<Map<String, dynamic>> fetchSellerProfile({
    required String userId,
  }) async {
    var response = await _manager.getWithHeaderStatus(
        ApiClient.sellerProfile + userId, {});
    print("data return fetchSellerProfile $response");
    return response;
  }

  Future<Map<String, dynamic>> fetchSubscriptionPackages() async {
    const String url = '${ApiClient.subscriptionPackages}?status=active&all=1';

    var response = await _manager.getWithHeaderStatus(url, {});
    print("data return fetchSubscriptionPackages $response");
    return response;
  }

  Future<Map<String, dynamic>> fetchStoreSubscription({
    required String storeId,
  }) async {
    final String url = '${ApiClient.stores}$storeId/subscription';

    var response = await _manager.getWithHeaderStatus(url, {});
    print("data return fetchStoreSubscription $response");
    return response;
  }

  Future<Map<String, dynamic>> subscribeToPackage({
    required String storeId,
    required int packageId,
    required String billingCycle,
    QrKitChoice? qrKit,
  }) async {
    final String url = '${ApiClient.stores}$storeId/subscription/subscribe';

    return _manager.postJsonWithHeaderStatus(
      url,
      {
        'subscription_package_id': packageId,
        'billing_cycle': billingCycle,
        'return_to': 'merchant_app',
        if (qrKit != null && qrKit.include) ...{
          'include_qr_kit': true,
          if ((qrKit.contactName ?? '').trim().isNotEmpty)
            'qr_kit_contact_name': qrKit.contactName!.trim(),
          'qr_kit_contact_phone': qrKit.contactPhone?.trim(),
          'qr_kit_delivery_address': qrKit.deliveryAddress?.trim(),
        },
      },
      {},
    );
  }
}
