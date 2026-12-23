import 'package:ecom_delivery_flutter/app/api_providers/api_manager.dart';
import 'package:ecom_delivery_flutter/app/api_providers/api_url.dart';
import 'package:image_picker/image_picker.dart';

/// Uploads the shop's profile picture (logo) and cover photo (banner).
class ShopBrandingRepository {
  Future<Map<String, dynamic>> uploadPhoto({
    required String storeId,
    required XFile image,
    required bool cover,
  }) async {
    final field = cover ? 'banner' : 'logo';
    final bytes = await image.readAsBytes();
    final name = image.name.isNotEmpty ? image.name : '$field.jpg';
    final extension = name.split('.').last.toLowerCase();
    final contentType = switch (extension) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };

    return APIManager().multipartPostWithHeaderStatus(
      ApiClient.shopBranding(storeId),
      fields: const <String, String>{},
      files: [
        APIUploadFile(
          fieldName: field,
          bytes: bytes,
          fileName: name,
          contentType: contentType,
        ),
      ],
    );
  }
}
