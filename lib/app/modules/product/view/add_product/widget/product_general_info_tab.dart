import 'package:ecom_delivery_flutter/app/modules/product/controller/product_controller.dart';
import 'package:ecom_delivery_flutter/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'product_form_card.dart';
import 'product_form_fields.dart';

const _numberKeyboard = TextInputType.numberWithOptions(decimal: true);

class ProductGeneralInfoTab extends GetWidget<ProductController> {
  const ProductGeneralInfoTab({super.key});

  @override
  ProductController get controller => Get.isRegistered<ProductController>()
      ? Get.find<ProductController>()
      : Get.put(ProductController());

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: FormCard(
        title: 'ধাপ ১: সাধারণ তথ্য',
        children: [
          FormTextField(
            label: 'পণ্যের নাম *',
            hintText: 'যেমন: খাঁটি ঝোলা গুড়',
            controller: controller.addNameController,
          ),
          Obx(() {
            if (controller.isCategoriesLoading.value) {
              return const SizedBox(
                height: 48,
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (controller.categoryError.value.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      controller.categoryError.value,
                      style: const TextStyle(color: Colors.orangeAccent),
                    ),
                  ),
                ],
                if (controller.activeCategories.isEmpty)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade900.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.amber.shade600.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.amber.shade400,
                              size: 22,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'অনুগ্রহ করে প্রথমে পছন্দের ক্যাটাগরি যুক্ত করুন।',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                Get.toNamed(Routes.MARKETPLACE_CATEGORIES),
                            icon: const Icon(
                              Icons.category_outlined,
                              size: 18,
                              color: Colors.amber,
                            ),
                            label: const Text(
                              'পছন্দের ক্যাটাগরি যুক্ত করুন',
                              style: TextStyle(
                                color: Colors.amber,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: Colors.amber.shade600
                                    .withValues(alpha: 0.6),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  FormDropdownField<String>(
                    hint: 'ক্যাটাগরি নির্বাচন করুন',
                    searchHint: 'ক্যাটাগরি অনুসন্ধান করুন...',
                    isSearchable: true,
                    value: controller.addSelectedCategoryId.value.isEmpty
                        ? null
                        : controller.addSelectedCategoryId.value,
                    items: controller.activeCategories
                        .map((e) => DropdownMenuItem<String>(
                              value: e.id.toString(),
                              child: Text(e.name),
                            ))
                        .toList(),
                    onChanged: (value) =>
                        controller.addSelectedCategoryId.value = value ?? '',
                  ),
                if (controller.brands.isNotEmpty)
                  FormDropdownField<String>(
                    hint: 'ব্র্যান্ড নির্বাচন করুন',
                    searchHint: 'ব্র্যান্ড অনুসন্ধান করুন...',
                    isSearchable: true,
                    value: controller.addSelectedBrandId.value.isEmpty
                        ? null
                        : controller.addSelectedBrandId.value,
                    items: [
                      const DropdownMenuItem<String>(
                        value: '',
                        child: Text('কোনো ব্র্যান্ড নেই (None)'),
                      ),
                      ...controller.brands.map(
                        (brand) => DropdownMenuItem<String>(
                          value: brand.id.toString(),
                          child: Text(brand.name),
                        ),
                      ),
                    ],
                    onChanged: (value) =>
                        controller.addSelectedBrandId.value = value ?? '',
                  ),
              ],
            );
          }),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: FormTextField(
                  label: 'বিক্রয় মূল্য *',
                  hintText: '400',
                  prefixText: '৳ ',
                  controller: controller.addPriceController,
                  keyboardType: _numberKeyboard,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FormTextField(
                  label: 'ক্রয় মূল্য',
                  hintText: 'ঐচ্ছিক',
                  prefixText: '৳ ',
                  controller: controller.addPurchaseController,
                  keyboardType: _numberKeyboard,
                ),
              ),
            ],
          ),
          _ProfitHint(controller: controller),
          FormTextField(
            label: 'বর্তমান স্টক',
            hintText: 'কয়টি আছে, যেমন: 10',
            controller: controller.addStockController,
            keyboardType: TextInputType.number,
          ),
          _UnitPicker(controller: controller),
          FormTextField(
            label: 'ওজন (ঐচ্ছিক)',
            hintText: 'শুধু সংখ্যা, যেমন: 1.5',
            helperText: 'ডেলিভারি চার্জের জন্য। একক উপরে বেছে নিন।',
            controller: controller.addWeightController,
            keyboardType: _numberKeyboard,
          ),
        ],
      ),
    );
  }
}

/// Shows "লাভ ৳40" under the prices so sellers see their margin at once.
class _ProfitHint extends StatelessWidget {
  const _ProfitHint({required this.controller});

  final ProductController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        controller.addPriceController,
        controller.addPurchaseController,
      ]),
      builder: (context, _) {
        final price = double.tryParse(
          ProductController.cleanNumber(controller.addPriceController.text),
        );
        final cost = double.tryParse(
          ProductController.cleanNumber(controller.addPurchaseController.text),
        );
        if (price == null || cost == null || cost <= 0) {
          return const SizedBox.shrink();
        }
        final profit = price - cost;
        final positive = profit >= 0;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            positive
                ? 'প্রতি ইউনিটে লাভ ৳${_amount(profit)}'
                : 'সতর্কতা: বিক্রয় মূল্য ক্রয় মূল্যের চেয়ে ৳${_amount(-profit)} কম',
            style: TextStyle(
              color: positive ? const Color(0xFF34D399) : Colors.orangeAccent,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      },
    );
  }

  String _amount(double value) =>
      value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toStringAsFixed(2);
}

/// One-tap unit chips plus a field for anything else.
class _UnitPicker extends StatelessWidget {
  const _UnitPicker({required this.controller});

  final ProductController controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller.addUnitController,
      builder: (context, value, _) {
        final current = value.text.trim().toLowerCase();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'পরিমাপের একক',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ProductController.quickUnits.map((unit) {
                final selected = current == unit.key;
                return ChoiceChip(
                  label: Text('${unit.value} (${unit.key})'),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: const Color(0xFF34D399),
                  backgroundColor: const Color(0xFF111213),
                  side: BorderSide(
                    color: selected
                        ? const Color(0xFF34D399)
                        : const Color(0xFF2E3033),
                  ),
                  labelStyle: TextStyle(
                    color: selected ? Colors.black : Colors.white70,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 13,
                  ),
                  onSelected: (_) {
                    controller.addUnitController.text = unit.key;
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            FormTextField(
              label: 'অন্য একক (তালিকায় না থাকলে)',
              hintText: 'যেমন: হালি, গজ',
              controller: controller.addUnitController,
            ),
          ],
        );
      },
    );
  }
}
