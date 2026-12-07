import 'package:ecom_delivery_flutter/app/modules/qr_kit/controllers/qr_kit_controller.dart';
import 'package:ecom_delivery_flutter/app/modules/qr_kit/models/qr_kit_models.dart';
import 'package:ecom_delivery_flutter/app/modules/qr_kit/views/widgets/qr_kit_widgets.dart';
import 'package:ecom_delivery_flutter/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class QrKitView extends GetView<QrKitController> {
  const QrKitView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: QrKitColors.bg,
      appBar: AppBar(
        backgroundColor: QrKitColors.bg,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'ব্যানার ও QR',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.info.value == null) {
          return const Center(child: CircularProgressIndicator(color: QrKitColors.accent));
        }

        return RefreshIndicator(
          onRefresh: controller.load,
          color: QrKitColors.accent,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              QrKitProductCard(price: controller.price),
              const SizedBox(height: 10),
              _DigitalQrLink(),
              if (controller.errorText.value.isNotEmpty) ...[
                const SizedBox(height: 12),
                _Notice(text: controller.errorText.value, color: const Color(0xFFF87171)),
              ],
              if (controller.orders.isNotEmpty) ...[
                const SizedBox(height: 18),
                const Text(
                  'আপনার অর্ডার',
                  style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                for (final order in controller.orders) _OrderTile(order: order),
              ],
              const SizedBox(height: 18),
              if (controller.hasPaidOrder) ...[
                const _Notice(
                  text: 'আপনি আগে QR ও হ্যাঙ্গার কিনেছেন। আরেক সেট লাগলে নিচ থেকে অর্ডার করুন।',
                  color: QrKitColors.amber,
                ),
                const SizedBox(height: 12),
              ],
              QrKitContactFields(
                nameController: controller.nameController,
                phoneController: controller.phoneController,
                addressController: controller.addressController,
              ),
              if (controller.formError.value.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  controller.formError.value,
                  style: const TextStyle(color: Color(0xFFF87171), fontSize: 12.5),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: controller.isOrdering.value ? null : controller.orderKit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: QrKitColors.accent,
                    disabledBackgroundColor: const Color(0xFF34383B),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: controller.isOrdering.value
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                        )
                      : Text(
                          '${qrKitTaka(controller.price)} পেমেন্ট করে অর্ডার করুন',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                        ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'প্যাকেজ কেনার সময়ও একসাথে নিতে পারেন।',
                textAlign: TextAlign.center,
                style: TextStyle(color: QrKitColors.muted, fontSize: 12),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _DigitalQrLink extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Material(
      color: QrKitColors.card,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => Get.toNamed(Routes.SELLER_STORE_QR),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: QrKitColors.border),
          ),
          child: const Row(
            children: [
              Icon(Icons.qr_code_scanner_rounded, color: QrKitColors.accent),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'ডিজিটাল QR দেখুন ও শেয়ার করুন (ফ্রি)',
                  style: TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w700),
                ),
              ),
              Icon(Icons.chevron_right, color: QrKitColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});

  final QrKitOrder order;

  Color get _statusColor {
    switch (order.status) {
      case 'delivered':
        return QrKitColors.accent;
      case 'cancelled':
        return const Color(0xFFF87171);
      case 'pending_payment':
        return QrKitColors.amber;
      default:
        return const Color(0xFF60A5FA);
    }
  }

  @override
  Widget build(BuildContext context) {
    final date = order.createdAt;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: QrKitColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: QrKitColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.orderNumber,
                  style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    qrKitTaka(order.amount),
                    if (order.source == 'package') 'প্যাকেজের সাথে',
                    if (date != null) '${date.day}/${date.month}/${date.year}',
                  ].join(' • '),
                  style: const TextStyle(color: QrKitColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _statusColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              order.statusLabel,
              style: TextStyle(color: _statusColor, fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 13, height: 1.4)),
    );
  }
}
