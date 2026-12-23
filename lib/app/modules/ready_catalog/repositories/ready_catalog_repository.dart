import 'package:ecom_delivery_flutter/app/api_providers/api_manager.dart';
import 'package:ecom_delivery_flutter/app/api_providers/api_url.dart';

class ReadyCatalogRepository {
  final APIManager _manager = APIManager();

  Future<Map<String, dynamic>> fetchItems({
    required String storeId,
    required int page,
    String search = '',
    int? categoryId,
    int perPage = 24,
  }) {
    final uri = Uri.parse(ApiClient.readyCatalog(storeId)).replace(
      queryParameters: {
        'page': '$page',
        'per_page': '$perPage',
        if (search.trim().isNotEmpty) 'search': search.trim(),
        if (categoryId != null) 'category_id': '$categoryId',
      },
    );
    return _manager.getWithHeaderStatus(uri.toString(), {});
  }

  Future<Map<String, dynamic>> fetchInfo({required String storeId}) =>
      _manager.getWithHeaderStatus(ApiClient.readyCatalogInfo(storeId), {});

  Future<Map<String, dynamic>> addToStore({
    required String storeId,
    required List<Map<String, dynamic>> items,
  }) =>
      _manager.postJsonWithHeaderStatus(
        ApiClient.addFromReadyCatalog(storeId),
        {'items': items},
        {},
      );
}
