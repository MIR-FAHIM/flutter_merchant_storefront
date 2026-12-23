import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecom_delivery_flutter/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

const Color kCatalogBg = Color(0xFF111213);
const Color kCatalogCard = Color(0xFF1B1C1E);
const Color kCatalogBorder = Color(0xFF2E3033);
const Color kCatalogGreen = Color(0xFF34D399);
const Color kCatalogMuted = Color(0xFFCBD5E1);

class CatalogImage extends StatelessWidget {
  const CatalogImage({super.key, this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    const fallback = ColoredBox(
      color: kCatalogBorder,
      child: Center(child: Icon(Icons.image_outlined, color: kCatalogMuted)),
    );
    if ((url ?? '').isEmpty) return fallback;

    return CachedNetworkImage(
      imageUrl: url!,
      fit: BoxFit.cover,
      memCacheWidth: 400,
      placeholder: (_, __) => const ColoredBox(color: kCatalogBorder),
      errorWidget: (_, __, ___) => fallback,
    );
  }
}

/// Asks how the shop wants to add products: from the ready catalog or by hand.
void showAddProductOptions() {
  void open(String route) {
    Get.back();
    Get.toNamed(route);
  }

  Get.bottomSheet<void>(
    isScrollControlled: true,
    backgroundColor: kCatalogBg,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
    SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'পণ্য যোগ করুন',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 14),
            _AddOption(
              icon: Icons.menu_book_rounded,
              title: 'রেডি ক্যাটালগ থেকে নিন',
              subtitle: 'ছবি ও বিবরণ তৈরি আছে, শুধু দাম দিন',
              highlighted: true,
              onTap: () => open(Routes.READY_CATALOG),
            ),
            const SizedBox(height: 10),
            _AddOption(
              icon: Icons.add_a_photo_outlined,
              title: 'নিজে যোগ করুন',
              subtitle: 'নিজের ছবি তুলে পণ্যের তথ্য লিখুন',
              onTap: () => open(Routes.PRODUCT_ADD),
            ),
          ],
        ),
      ),
    ),
  );
}

class _AddOption extends StatelessWidget {
  const _AddOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kCatalogCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: highlighted ? kCatalogGreen : kCatalogBorder),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Icon(icon,
            color: highlighted ? kCatalogGreen : kCatalogMuted, size: 30),
        title: Text(title,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w800)),
        subtitle: Text(subtitle,
            style: const TextStyle(color: kCatalogMuted, fontSize: 12.5)),
        trailing: const Icon(Icons.chevron_right_rounded, color: kCatalogMuted),
      ),
    );
  }
}
