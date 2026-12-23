import 'package:ecom_delivery_flutter/app/modules/ready_catalog/controllers/ready_catalog_controller.dart';
import 'package:ecom_delivery_flutter/app/modules/ready_catalog/models/ready_catalog_models.dart';
import 'package:ecom_delivery_flutter/app/modules/ready_catalog/views/widgets/catalog_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// The shop confirms its own price and stock. Products go live after this step.
class ReadyCatalogReviewView extends GetView<ReadyCatalogController> {
  const ReadyCatalogReviewView({super.key});

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final added = await controller.submit();
    if (added == null) return;

    Get.back();
    Get.snackbar(
      added > 0 ? 'সফল হয়েছে' : 'নতুন কিছু যোগ হয়নি',
      added > 0
          ? '$added টি পণ্য আপনার দোকানে যোগ হয়েছে'
          : 'পণ্যগুলো আগে থেকেই আছে অথবা এখন পাওয়া যাচ্ছে না',
      backgroundColor: added > 0 ? kCatalogGreen : Colors.orangeAccent,
      colorText: Colors.black,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCatalogBg,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: kCatalogBg,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'দাম ও স্টক ঠিক করুন',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
        ),
      ),
      body: Obx(() {
        final selections = controller.selected.values.toList();
        if (selections.isEmpty) {
          return const Center(
            child: Text('কোনো পণ্য বাছাই করা নেই',
                style: TextStyle(color: kCatalogMuted)),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(12),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          itemCount: selections.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, index) => _ReviewTile(
            key: ValueKey(selections[index].item.id),
            selection: selections[index],
            onRemove: () =>
                controller.removeSelection(selections[index].item.id),
          ),
        );
      }),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Obx(
            () => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (controller.submitError.value.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      controller.submitError.value,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Colors.orangeAccent,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: controller.selected.isEmpty ||
                            controller.isSubmitting.value
                        ? null
                        : _submit,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: kCatalogGreen,
                        foregroundColor: Colors.black),
                    child: controller.isSubmitting.value
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5))
                        : Text(
                            '${controller.selected.length}টি পণ্য দোকানে যোগ করুন',
                            style: const TextStyle(
                                fontWeight: FontWeight.w900, fontSize: 15),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile(
      {super.key, required this.selection, required this.onRemove});

  final CatalogSelection selection;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final item = selection.item;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: kCatalogCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kCatalogBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                    width: 52,
                    height: 52,
                    child: CatalogImage(url: item.imageUrl)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  (item.unit ?? '').isEmpty
                      ? item.name
                      : '${item.name} (${item.unit})',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: 'বাদ দিন',
                onPressed: onRemove,
                icon: const Icon(Icons.close_rounded, color: kCatalogMuted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _NumberField(
                  label: 'বিক্রয় মূল্য (৳)',
                  value: selection.price,
                  decimal: true,
                  onChanged: (value) => selection.price = value,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _NumberField(
                  label: 'স্টক',
                  value: selection.stock,
                  onChanged: (value) => selection.stock = value,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField(
      {required this.label,
      required this.value,
      required this.onChanged,
      this.decimal = false});

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final bool decimal;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: value,
      onChanged: onChanged,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: kCatalogMuted, fontSize: 13),
        isDense: true,
        filled: true,
        fillColor: kCatalogBg,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: kCatalogBorder),
        ),
      ),
    );
  }
}
