import 'package:ecom_delivery_flutter/app/modules/ready_catalog/controllers/ready_catalog_controller.dart';
import 'package:ecom_delivery_flutter/app/modules/ready_catalog/models/ready_catalog_models.dart';
import 'package:ecom_delivery_flutter/app/modules/ready_catalog/views/ready_catalog_review_view.dart';
import 'package:ecom_delivery_flutter/app/modules/ready_catalog/views/widgets/catalog_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReadyCatalogView extends GetView<ReadyCatalogController> {
  const ReadyCatalogView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCatalogBg,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: kCatalogBg,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'রেডি ক্যাটালগ',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
        ),
      ),
      bottomNavigationBar: Obx(() => controller.selected.isEmpty
          ? const SizedBox.shrink()
          : _SelectionBar(controller)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: TextField(
              controller: controller.searchController,
              onChanged: controller.onSearchChanged,
              textInputAction: TextInputAction.search,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'পণ্যের নাম লিখে খুঁজুন',
                hintStyle: const TextStyle(color: kCatalogMuted),
                prefixIcon:
                    const Icon(Icons.search_rounded, color: kCatalogMuted),
                filled: true,
                fillColor: kCatalogCard,
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none),
              ),
            ),
          ),
          Obx(() => controller.categories.isEmpty
              ? const SizedBox.shrink()
              : _CategoryChips(controller)),
          Expanded(child: Obx(_buildList)),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (controller.isLoading.value && controller.items.isEmpty) {
      return const Center(
          child: CircularProgressIndicator(color: kCatalogGreen));
    }

    if (controller.items.isEmpty) {
      final error = controller.errorText.value;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                error.isNotEmpty ? error : 'কোনো পণ্য পাওয়া যায়নি',
                textAlign: TextAlign.center,
                style: const TextStyle(color: kCatalogMuted),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                  onPressed: controller.refreshAll,
                  child: const Text('আবার চেষ্টা করুন')),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: controller.refreshAll,
      child: CustomScrollView(
        controller: controller.scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200,
                mainAxisExtent: 222,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
              ),
              delegate: SliverChildBuilderDelegate(
                (_, index) => _CatalogCard(
                    item: controller.items[index], controller: controller),
                childCount: controller.items.length,
              ),
            ),
          ),
          if (controller.isMoreLoading.value)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(bottom: 20),
                child: Center(
                    child: CircularProgressIndicator(color: kCatalogGreen)),
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips(this.controller);

  final ReadyCatalogController controller;

  @override
  Widget build(BuildContext context) {
    final current = controller.categoryId.value;

    Widget chip(String label, int? id) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Text(label),
            selected: current == id,
            showCheckmark: false,
            selectedColor: kCatalogGreen,
            backgroundColor: kCatalogCard,
            side: const BorderSide(color: kCatalogBorder),
            labelStyle: TextStyle(
                color: current == id ? Colors.black : kCatalogMuted,
                fontWeight: FontWeight.w700),
            onSelected: (_) => controller.selectCategory(id),
          ),
        );

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          chip('সব', null),
          for (final category in controller.categories)
            chip('${category.name} (${category.total})', category.id),
        ],
      ),
    );
  }
}

class _CatalogCard extends StatelessWidget {
  const _CatalogCard({required this.item, required this.controller});

  final CatalogItem item;
  final ReadyCatalogController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSelected = controller.selected.containsKey(item.id);

      return Semantics(
        button: true,
        selected: isSelected,
        child: Material(
          color: kCatalogCard,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
                color: isSelected ? kCatalogGreen : kCatalogBorder,
                width: isSelected ? 2 : 1),
          ),
          child: InkWell(
            onTap: item.alreadyAdded ? null : () => controller.toggle(item),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CatalogImage(url: item.imageUrl),
                      if (isSelected)
                        const Positioned(
                          right: 6,
                          top: 6,
                          child: CircleAvatar(
                            radius: 13,
                            backgroundColor: kCatalogGreen,
                            child: Icon(Icons.check_rounded,
                                size: 18, color: Colors.black),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.alreadyAdded
                            ? 'আপনার দোকানে আছে'
                            : '৳${formatCatalogPrice(item.suggestedPrice)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color:
                              item.alreadyAdded ? kCatalogMuted : kCatalogGreen,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _SelectionBar extends StatelessWidget {
  const _SelectionBar(this.controller);

  final ReadyCatalogController controller;

  @override
  Widget build(BuildContext context) {
    final remaining = controller.remainingLimit.value;

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
        decoration: const BoxDecoration(
          color: kCatalogCard,
          border: Border(top: BorderSide(color: kCatalogBorder)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${controller.selected.length}টি বাছাই হয়েছে',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w900),
                  ),
                  if (remaining != null)
                    Text(
                      'প্যাকেজে আর $remaining টি যোগ করা যাবে',
                      style: TextStyle(
                        color: controller.isOverLimit
                            ? Colors.orangeAccent
                            : kCatalogMuted,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () {
                controller.submitError.value = '';
                Get.to(() => const ReadyCatalogReviewView());
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: kCatalogGreen,
                  foregroundColor: Colors.black),
              child: const Text('দাম ঠিক করুন',
                  style: TextStyle(fontWeight: FontWeight.w900)),
            ),
          ],
        ),
      ),
    );
  }
}
