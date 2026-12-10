import 'package:ecom_delivery_flutter/app/modules/cash_calculator/controllers/cash_calculator_controller.dart';
import 'package:ecom_delivery_flutter/app/modules/cash_calculator/models/cash_sale_model.dart';
import 'package:ecom_delivery_flutter/app/modules/cash_calculator/views/cash_calculator_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Today's calculator sales, plus any older sales not yet saved to the server.
class CashSalesHistorySheet extends StatelessWidget {
  const CashSalesHistorySheet({super.key, required this.controller});

  final CashCalculatorController controller;

  static Future<void> show(BuildContext context, CashCalculatorController controller) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: CashCalcColors.card,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => CashSalesHistorySheet(controller: controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.8;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
          child: Obx(() {
            final today = controller.todaySales;
            final olderPending = controller.sales
                .where((s) => !s.synced && !today.contains(s))
                .toList();
            final list = [...today, ...olderPending];
            final pending = controller.pendingSyncCount;

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    height: 4,
                    width: 44,
                    decoration: BoxDecoration(
                      color: CashCalcColors.handle,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'আজকের বিক্রি',
                        style: TextStyle(color: CashCalcColors.text, fontSize: 18, fontWeight: FontWeight.w900),
                      ),
                    ),
                    Text(
                      '${today.length}টি • ${taka(controller.todayCashTotal)}',
                      style: const TextStyle(
                        color: CashCalcColors.green,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                if (pending > 0) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: CashCalcColors.amber,
                      side: const BorderSide(color: CashCalcColors.amber),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: controller.isSyncing.value
                        ? null
                        : () => controller.syncPending(showResult: true),
                    icon: controller.isSyncing.value
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2, color: CashCalcColors.amber),
                          )
                        : const Icon(Icons.cloud_upload_outlined, size: 18),
                    label: Text('$pendingটি বিক্রি সার্ভারে জমা করুন'),
                  ),
                ],
                const SizedBox(height: 10),
                if (list.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 36),
                    child: Text(
                      'আজ এখনো কোনো বিক্রি নেই',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: CashCalcColors.muted, fontSize: 13),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const Divider(color: CashCalcColors.border, height: 1),
                      itemBuilder: (_, i) => _SaleRow(sale: list[i]),
                    ),
                  ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _SaleRow extends StatelessWidget {
  const _SaleRow({required this.sale});

  final CashSale sale;

  String _time(DateTime d) {
    final now = DateTime.now();
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    final period = d.hour >= 12 ? 'PM' : 'AM';
    final sameDay = d.year == now.year && d.month == now.month && d.day == now.day;
    return sameDay ? '$h:$m $period' : '${d.day}/${d.month} $h:$m $period';
  }

  @override
  Widget build(BuildContext context) {
    final name = (sale.customerName ?? '').trim();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(
            sale.synced ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
            color: sale.synced ? CashCalcColors.green : CashCalcColors.amber,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name.isNotEmpty ? name : 'ক্যাশ বিক্রি',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: CashCalcColors.text, fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (sale.customerId != null) ...[
                      const SizedBox(width: 4),
                      const Icon(Icons.verified_user_outlined, color: CashCalcColors.green, size: 14),
                    ],
                  ],
                ),
                if ((sale.customerPhone ?? '').isNotEmpty)
                  Text(
                    sale.customerPhone!,
                    style: const TextStyle(color: CashCalcColors.muted, fontSize: 12),
                  ),
                const SizedBox(height: 2),
                Text(
                  '${_time(sale.createdAt)} • ${sale.itemCount}টি পণ্য'
                  '${sale.change > 0 ? ' • ফেরত ${taka(sale.change)}' : ''}',
                  style: const TextStyle(color: CashCalcColors.muted, fontSize: 12),
                ),
                if (!sale.synced)
                  const Text(
                    'সার্ভারে জমা হয়নি',
                    style: TextStyle(color: CashCalcColors.amber, fontSize: 11.5),
                  ),
              ],
            ),
          ),
          Text(
            taka(sale.total),
            style: const TextStyle(color: CashCalcColors.green, fontSize: 16, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}
