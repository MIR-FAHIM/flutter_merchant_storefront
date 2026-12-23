import 'package:ecom_delivery_flutter/app/modules/seller_tips/views/seller_tips_list_view.dart';
import 'package:ecom_delivery_flutter/app/modules/ready_catalog/views/widgets/catalog_widgets.dart';
import 'package:ecom_delivery_flutter/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Folder for dashboard menu icons. Drop a PNG named after an item's
/// [DashboardMenuItem.iconName] here (e.g. `orders.png`) and it replaces the
/// placeholder automatically.
const String kDashboardIconDir = 'assets/new_icon';
const String kDashboardDemoIcon = 'assets/dashboard_icons/demo.png';

class DashboardMenuItem {
  const DashboardMenuItem({
    required this.title,
    required this.iconName,
    required this.color,
    required this.onTap,
  });

  final String title;

  /// File name (without `.png`) inside [kDashboardIconDir].
  final String iconName;
  final Color color;
  final VoidCallback onTap;

  String get iconAsset => '$kDashboardIconDir/$iconName.png';
}

class DashboardMenuSection {
  const DashboardMenuSection({
    required this.title,
    required this.items,
  });

  final String title;
  final List<DashboardMenuItem> items;
}

/// The merchant dashboard menu, grouped by task. Edit this list to add,
/// remove or reorder items.
List<DashboardMenuSection> buildDashboardMenuSections() {
  return [
    DashboardMenuSection(
      title: 'বিক্রি ও অর্ডার',
      items: [
        DashboardMenuItem(
          title: 'ক্যাশ ক্যালকুলেটর',
          iconName: 'calculator',
          color: const Color(0xFF22C55E),
          onTap: () => Get.toNamed(Routes.CASH_CALCULATOR),
        ),
        DashboardMenuItem(
          title: 'অর্ডার',
          iconName: 'orders',
          color: const Color(0xFF34D399),
          onTap: () => Get.toNamed(Routes.ORDER_SHOP_LIST),
        ),
        DashboardMenuItem(
          title: 'দোকানে বিক্রি (POS)',
          iconName: 'pos',
          color: const Color(0xFF2DD4BF),
          // POS cart is opened from the product list.
          onTap: () => Get.toNamed(Routes.PRODUCT_LIST),
        ),
        DashboardMenuItem(
          title: 'কাস্টমার চ্যাট',
          iconName: 'chat',
          color: const Color(0xFF38BDF8),
          onTap: () => Get.toNamed(Routes.SHOP_CHAT_CONVERSATIONS),
        ),
      ],
    ),
    DashboardMenuSection(
      title: 'পণ্য ও দোকান',
      items: [
        DashboardMenuItem(
          title: 'পণ্য তালিকা',
          iconName: 'products',
          color: const Color(0xFF60A5FA),
          onTap: () => Get.toNamed(Routes.PRODUCT_LIST),
        ),
        DashboardMenuItem(
          title: 'নতুন পণ্য যোগ',
          iconName: 'product-add',
          color: const Color(0xFF818CF8),
          onTap: showAddProductOptions,
        ),
        DashboardMenuItem(
          title: 'ক্যাটাগরি',
          iconName: 'category',
          color: const Color(0xFF8B5CF6),
          onTap: () => Get.toNamed(Routes.MARKETPLACE_CATEGORIES),
        ),
        DashboardMenuItem(
          title: 'স্টোর QR',
          iconName: 'qr',
          color: const Color(0xFF2DD4BF),
          onTap: () => Get.toNamed(Routes.SELLER_STORE_QR),
        ),
        DashboardMenuItem(
          title: 'ব্যানার ও QR',
          // Uses qr.png until a banner_qr.png icon is added.
          iconName: 'qr',
          color: const Color(0xFFF59E0B),
          onTap: () => Get.toNamed(Routes.QR_KIT),
        ),
      ],
    ),
    DashboardMenuSection(
      title: 'হিসাব-নিকাশ',
      items: [
        DashboardMenuItem(
          title: 'বাকি খাতা',
          iconName: 'due',
          color: const Color(0xFFEF4444),
          onTap: () => Get.toNamed(Routes.BAKI_KHATA),
        ),
        DashboardMenuItem(
          title: 'ক্যাশ ফ্লো',
          iconName: 'cashflow',
          color: const Color(0xFF10B981),
          onTap: () => Get.toNamed(Routes.SHOP_CASH_FLOW_REPORT),
        ),
      ],
    ),
    DashboardMenuSection(
      title: 'কাস্টমার ও ডেলিভারি',
      items: [
        DashboardMenuItem(
          title: 'কাস্টমার তালিকা',
          iconName: 'customers',
          color: const Color(0xFFF472B6),
          onTap: () => Get.toNamed(Routes.SELLER_CUSTOMER_LIST_VIEW),
        ),
        DashboardMenuItem(
          title: 'নতুন কাস্টমার',
          iconName: 'add_customers',
          color: const Color(0xFFFB7185),
          onTap: () => Get.toNamed(Routes.SELLER_CUSTOMER_ADD),
        ),
        DashboardMenuItem(
          title: 'ডেলিভারি ম্যান',
          iconName: 'delivery',
          color: const Color(0xFFFBBF24),
          onTap: () => Get.toNamed(Routes.DELIVERY_MAN_LIST),
        ),
      ],
    ),
    DashboardMenuSection(
      title: 'আরও',
      items: [
        DashboardMenuItem(
          title: 'প্যাকেজ',
          iconName: 'package',
          color: const Color(0xFFFBBF24),
          onTap: () => Get.toNamed(Routes.SELLER_PACKAGES),
        ),
        DashboardMenuItem(
          title: 'পুরস্কার চ্যালেঞ্জ',
          iconName: 'reward',
          color: const Color(0xFFF59E0B),
          onTap: () => Get.toNamed(Routes.CHALLENGES_LIST),
        ),
        DashboardMenuItem(
          title: 'টিপস',
          iconName: 'tips',
          color: const Color(0xFF34D399),
          onTap: () => Get.to(() => const SellerTipsListView()),
        ),
      ],
    ),
  ];
}

/// A menu icon image that falls back to the demo image if the file is missing.
/// Shared by the dashboard menu and the drawer.
class DashboardMenuIcon extends StatelessWidget {
  const DashboardMenuIcon({super.key, required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => Image.asset(
        kDashboardDemoIcon,
        fit: BoxFit.contain,
      ),
    );
  }
}

/// Renders every section as a titled card with a 4-column icon grid.
class DashboardMenuSectionsView extends StatelessWidget {
  const DashboardMenuSectionsView({super.key});

  @override
  Widget build(BuildContext context) {
    final sections = buildDashboardMenuSections();
    return Column(
      children: [
        for (int i = 0; i < sections.length; i++) ...[
          _DashboardMenuSectionCard(section: sections[i]),
          if (i != sections.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _DashboardMenuSectionCard extends StatelessWidget {
  const _DashboardMenuSectionCard({required this.section});

  final DashboardMenuSection section;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1C1E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF2E3033)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 12),
            child: Text(
              section.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 6,
            childAspectRatio: 0.78,
            children: [
              for (final item in section.items) _DashboardMenuTile(item: item),
            ],
          ),
        ],
      ),
    );
  }
}

class _DashboardMenuTile extends StatelessWidget {
  const _DashboardMenuTile({required this.item});

  final DashboardMenuItem item;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                height: 54,
                width: 54,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: item.color.withValues(alpha: 0.35)),
                ),
                child: DashboardMenuIcon(asset: item.iconAsset),
              ),
              const SizedBox(height: 8),
              Text(
                item.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
