import 'package:ecom_delivery_flutter/app/modules/cash_calculator/controllers/cash_calculator_controller.dart';
import 'package:ecom_delivery_flutter/app/modules/cash_calculator/models/cash_sale_model.dart';
import 'package:ecom_delivery_flutter/app/modules/cash_calculator/views/widgets/calc_keypad.dart';
import 'package:ecom_delivery_flutter/app/modules/cash_calculator/views/widgets/cash_sales_history_sheet.dart';
import 'package:ecom_delivery_flutter/app/modules/cash_calculator/views/widgets/collect_cash_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// "Soft light" palette: easy to read in a bright shop.
class CashCalcColors {
  static const Color bg = Color(0xFFF3F6F9);
  static const Color card = Color(0xFFFFFFFF);
  static const Color cardAlt = Color(0xFFF1F4F8);
  static const Color border = Color(0xFFE3E8EE);
  static const Color handle = Color(0xFFCBD2D9);
  static const Color text = Color(0xFF1F2937);
  static const Color muted = Color(0xFF6B7280);
  static const Color hint = Color(0xFF9CA3AF);

  /// Teal accent: adding, collecting money, main buttons.
  static const Color green = Color(0xFF14A38B);
  static const Color onAccent = Color(0xFFFFFFFF);
  static const Color tealSoft = Color(0xFFD9F2EC);

  /// Amber: subtracting and warnings (dark enough for text on white).
  static const Color amber = Color(0xFFB45309);
  static const Color amberSoft = Color(0xFFFDEBD3);
  static const Color amberText = Color(0xFF9A5B0B);
  static const Color red = Color(0xFFDC2626);

  /// The deep teal total display.
  static const Color display = Color(0xFF0F4C45);
  static const Color displayMuted = Color(0xFFA7E3D6);
  static const Color displayMinus = Color(0xFFFCD38D);
}

String taka(double v) => '৳${CashCalculatorController.formatTaka(v)}';

class CashCalculatorView extends GetView<CashCalculatorController> {
  const CashCalculatorView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CashCalcColors.bg,
      appBar: AppBar(
        backgroundColor: CashCalcColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        iconTheme: const IconThemeData(color: CashCalcColors.text),
        title: const Text(
          'ক্যাশ ক্যালকুলেটর',
          style: TextStyle(color: CashCalcColors.text, fontWeight: FontWeight.w900, fontSize: 18),
        ),
        actions: [
          Obx(() {
            final pending = controller.pendingSyncCount;
            return IconButton(
              tooltip: 'আজকের বিক্রি',
              onPressed: () => CashSalesHistorySheet.show(context, controller),
              icon: Badge(
                isLabelVisible: pending > 0,
                label: Text('$pending'),
                backgroundColor: CashCalcColors.amber,
                textColor: CashCalcColors.onAccent,
                child: const Icon(Icons.receipt_long_rounded),
              ),
            );
          }),
          IconButton(
            tooltip: 'সব মুছুন',
            onPressed: () => _confirmClearAll(context),
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _TodayStrip(controller: controller),
            Expanded(child: _Tape(controller: controller)),
            _Display(controller: controller),
            CalcKeypad(controller: controller),
            _CollectButton(controller: controller),
          ],
        ),
      ),
    );
  }

  void _confirmClearAll(BuildContext context) {
    if (controller.lines.isEmpty && !controller.hasPending) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: CashCalcColors.card,
        title: const Text('সব মুছে ফেলবেন?', style: TextStyle(color: CashCalcColors.text)),
        content: const Text(
          'ক্যালকুলেটরের সব হিসাব মুছে যাবে।',
          style: TextStyle(color: CashCalcColors.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('না', style: TextStyle(color: CashCalcColors.muted)),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              controller.clearAll();
            },
            child: const Text('মুছুন', style: TextStyle(color: CashCalcColors.red)),
          ),
        ],
      ),
    );
  }
}

/// Today's sale count and cash collected, plus unsynced warning.
class _TodayStrip extends StatelessWidget {
  const _TodayStrip({required this.controller});

  final CashCalculatorController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final count = controller.todaySales.length;
      final cash = controller.todayCashTotal;
      final pending = controller.pendingSyncCount;
      return Container(
        margin: const EdgeInsets.fromLTRB(12, 4, 12, 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: CashCalcColors.green.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: CashCalcColors.green.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.point_of_sale_rounded, color: CashCalcColors.green, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'আজ $countটি বিক্রি • ক্যাশবক্সে ${taka(cash)}',
                style: const TextStyle(color: CashCalcColors.text, fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ),
            if (pending > 0)
              GestureDetector(
                onTap: () => controller.syncPending(showResult: true),
                child: Row(
                  children: [
                    controller.isSyncing.value
                        ? const SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(strokeWidth: 1.8, color: CashCalcColors.amber),
                          )
                        : const Icon(Icons.cloud_upload_outlined, color: CashCalcColors.amber, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '$pendingটি জমা বাকি',
                      style: const TextStyle(color: CashCalcColors.amber, fontSize: 11.5, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    });
  }
}

/// The list of added amounts, newest at the bottom like a paper roll.
class _Tape extends StatefulWidget {
  const _Tape({required this.controller});

  final CashCalculatorController controller;

  @override
  State<_Tape> createState() => _TapeState();
}

class _TapeState extends State<_Tape> {
  final ScrollController _scroll = ScrollController();
  int _lastLength = 0;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEndIfGrew(int length) {
    if (length > _lastLength) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(
            _scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
          );
        }
      });
    }
    _lastLength = length;
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return Obx(() {
      final lines = controller.lines.toList();
      _scrollToEndIfGrew(lines.length);

      if (lines.isEmpty) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              'দাম লিখে + চাপুন।\nএকই পণ্য কয়েকটি হলে: দাম × সংখ্যা +\nবাদ দিতে: − চেপে পরিমাণ লিখুন (৫০০ − ২০০)',
              textAlign: TextAlign.center,
              style: TextStyle(color: CashCalcColors.muted, fontSize: 13, height: 1.6),
            ),
          ),
        );
      }

      return ListView.builder(
        controller: _scroll,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        itemCount: lines.length,
        itemBuilder: (context, index) => _TapeRow(
          index: index,
          line: lines[index],
          controller: controller,
        ),
      );
    });
  }
}

class _TapeRow extends StatelessWidget {
  const _TapeRow({required this.index, required this.line, required this.controller});

  final int index;
  final CalcLine line;
  final CashCalculatorController controller;

  @override
  Widget build(BuildContext context) {
    final color = line.isDiscount ? CashCalcColors.amber : CashCalcColors.text;
    return Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: CashCalcColors.border, width: 0.6)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 26,
              child: Text(
                '${index + 1}.',
                style: const TextStyle(color: CashCalcColors.muted, fontSize: 12),
              ),
            ),
            Expanded(
              child: Text(
                line.isDiscount
                    ? 'বাদ'
                    : (line.qty > 1 ? '${taka(line.price)} × ${line.qty}' : taka(line.price)),
                style: TextStyle(color: line.isDiscount ? color : CashCalcColors.muted, fontSize: 14),
              ),
            ),
            if (line.isDiscount) ...[
              _MiniButton(icon: Icons.close, onTap: () => controller.removeLine(index)),
              const SizedBox(width: 10),
            ] else ...[
              _MiniButton(
                icon: line.qty == 1 ? Icons.delete_outline : Icons.remove,
                onTap: () => controller.changeLineQty(index, -1),
              ),
              const SizedBox(width: 4),
              _MiniButton(icon: Icons.add, onTap: () => controller.changeLineQty(index, 1)),
              const SizedBox(width: 10),
            ],
            SizedBox(
              width: 92,
              child: Text(
                line.isDiscount ? '− ${taka(line.price)}' : taka(line.subtotal),
                textAlign: TextAlign.right,
                style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
    );
  }
}

class _MiniButton extends StatelessWidget {
  const _MiniButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: CashCalcColors.cardAlt,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: CashCalcColors.border),
        ),
        child: Icon(icon, size: 15, color: CashCalcColors.muted),
      ),
    );
  }
}

/// Current input on the left, grand total and product count on the right.
class _Display extends StatelessWidget {
  const _Display({required this.controller});

  final CashCalculatorController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final typing = controller.inputDisplay;
      final isQty = controller.isQtyMode.value;
      final discount = controller.discountTotal;
      return Container(
        margin: const EdgeInsets.fromLTRB(12, 6, 12, 8),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: CashCalcColors.display,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  isQty ? 'সংখ্যা লিখুন' : 'দাম',
                  style: const TextStyle(color: CashCalcColors.displayMuted, fontSize: 12),
                ),
                const Spacer(),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      typing,
                      style: TextStyle(
                        color: isQty || controller.minusNext.value
                            ? CashCalcColors.displayMinus
                            : CashCalcColors.displayMuted,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Divider(color: Colors.white.withValues(alpha: 0.18), height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'মোট পণ্য: ${controller.productCount}টি',
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                    if (discount > 0)
                      Text(
                        'বাদ: ${taka(discount)}',
                        style: const TextStyle(color: CashCalcColors.displayMinus, fontSize: 12),
                      ),
                  ],
                ),
                const Spacer(),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      taka(controller.total),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

class _CollectButton extends StatelessWidget {
  const _CollectButton({required this.controller});

  final CashCalculatorController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
      child: Obx(() {
        final total = controller.total;
        return SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: CashCalcColors.green,
              foregroundColor: CashCalcColors.onAccent,
              disabledBackgroundColor: CashCalcColors.cardAlt,
              disabledForegroundColor: CashCalcColors.muted,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: total > 0
                ? () {
                    if (controller.prepareCollect()) {
                      CollectCashSheet.show(context, controller);
                    }
                  }
                : null,
            icon: const Icon(Icons.payments_rounded),
            label: Text(
              total > 0 ? 'টাকা নিন  ${taka(total)}' : 'টাকা নিন',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
            ),
          ),
        );
      }),
    );
  }
}
