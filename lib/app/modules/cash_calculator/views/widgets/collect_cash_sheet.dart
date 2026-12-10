import 'package:ecom_delivery_flutter/app/modules/cash_calculator/controllers/cash_calculator_controller.dart';
import 'package:ecom_delivery_flutter/app/modules/cash_calculator/models/cash_sale_model.dart';
import 'package:ecom_delivery_flutter/app/modules/cash_calculator/views/cash_calculator_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Collect money from the customer: enter what they handed over (tap notes,
/// several times if needed), see the change and which notes to give back,
/// then put the sale in the cashbox.
class CollectCashSheet extends StatelessWidget {
  const CollectCashSheet({super.key, required this.controller});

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
      builder: (_) => CollectCashSheet(controller: controller),
    );
  }

  Future<void> _save(BuildContext context) async {
    final sale = await controller.saveSale();
    if (sale == null || !context.mounted) return;
    Navigator.of(context).pop();

    Get.closeCurrentSnackbar();
    Get.snackbar(
      'ক্যাশবক্সে জমা হয়েছে',
      sale.change > 0
          ? '${taka(sale.total)} বিক্রি • ফেরত দিন ${taka(sale.change)}'
          : '${taka(sale.total)} বিক্রি',
      snackPosition: SnackPosition.TOP,
      backgroundColor: const Color(0xFF064E3B),
      colorText: Colors.white,
      icon: const Icon(Icons.check_circle, color: CashCalcColors.displayMuted),
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(12),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.92;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
            child: Column(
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
                _TotalHeader(controller: controller),
                const SizedBox(height: 16),
                const Text(
                  'কাস্টমার কত টাকা দিলেন?',
                  style: TextStyle(color: CashCalcColors.text, fontSize: 14, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                _ReceivedField(controller: controller),
                const SizedBox(height: 10),
                _NoteButtons(controller: controller),
                const SizedBox(height: 14),
                _ChangeCard(controller: controller),
                const SizedBox(height: 14),
                _CustomerField(controller: controller),
                const SizedBox(height: 16),
                _SaveButton(controller: controller, onSave: () => _save(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

InputDecoration _inputDecoration({required String hint, IconData? icon, Widget? suffix}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: CashCalcColors.hint, fontSize: 13),
    prefixIcon: icon != null ? Icon(icon, color: CashCalcColors.muted, size: 20) : null,
    suffixIcon: suffix,
    filled: true,
    fillColor: CashCalcColors.cardAlt,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: CashCalcColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: CashCalcColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: CashCalcColors.green),
    ),
  );
}

class _TotalHeader extends StatelessWidget {
  const _TotalHeader({required this.controller});

  final CashCalculatorController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'টাকা নিন',
                style: TextStyle(color: CashCalcColors.text, fontSize: 19, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 2),
              Text(
                'মোট পণ্য: ${controller.productCount}টি',
                style: const TextStyle(color: CashCalcColors.muted, fontSize: 12.5),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text('মোট', style: TextStyle(color: CashCalcColors.muted, fontSize: 12)),
            Text(
              taka(controller.total),
              style: const TextStyle(
                color: CashCalcColors.green,
                fontSize: 30,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ReceivedField extends StatelessWidget {
  const _ReceivedField({required this.controller});

  final CashCalculatorController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final hasValue = controller.receivedText.value.isNotEmpty;
      return TextField(
        controller: controller.receivedController,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d{0,7}(\.\d{0,2})?'))],
        style: const TextStyle(color: CashCalcColors.text, fontSize: 22, fontWeight: FontWeight.w900),
        decoration: _inputDecoration(
          hint: 'ঠিক টাকা দিলে খালি রাখুন',
          icon: Icons.payments_outlined,
          suffix: hasValue
              ? IconButton(
                  icon: const Icon(Icons.close, color: CashCalcColors.muted),
                  onPressed: controller.clearReceived,
                )
              : null,
        ),
      );
    });
  }
}

/// Quick buttons for the notes a customer hands over. Each tap adds the note,
/// so 500 + 100 can be entered as two taps.
class _NoteButtons extends StatelessWidget {
  const _NoteButtons({required this.controller});

  final CashCalculatorController controller;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _Chip(
          label: 'ঠিক টাকা',
          color: CashCalcColors.green,
          onTap: controller.setExactReceived,
        ),
        for (final note in kReceivedNotes)
          _Chip(
            label: '+৳$note',
            onTap: () => controller.addReceivedNote(note),
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.onTap, this.color = CashCalcColors.text});

  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: CashCalcColors.cardAlt,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
          child: Text(
            label,
            style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}

/// Shows change to give back (with the notes to use) or how much is missing.
class _ChangeCard extends StatelessWidget {
  const _ChangeCard({required this.controller});

  final CashCalculatorController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final entered = controller.receivedText.value.trim().isNotEmpty;
      final change = controller.change;

      if (!entered) {
        return const _ResultBox(
          color: CashCalcColors.muted,
          title: 'ঠিক টাকা',
          subtitle: 'কাস্টমার ঠিক টাকা দিলে কিছু ফেরত দিতে হবে না',
        );
      }

      if (change < 0) {
        return _ResultBox(
          color: CashCalcColors.red,
          title: 'আরও নিন ${taka(-change)}',
          subtitle: 'কাস্টমার দিয়েছেন ${taka(controller.received)}',
        );
      }

      if (change == 0) {
        return const _ResultBox(
          color: CashCalcColors.green,
          title: 'ফেরত নেই',
          subtitle: 'কাস্টমার ঠিক টাকা দিয়েছেন',
        );
      }

      final notes = controller.changeBreakdown(change);
      return _ResultBox(
        color: CashCalcColors.green,
        title: 'ফেরত দিন ${taka(change)}',
        subtitle: 'ক্যাশবক্স থেকে দিন:',
        child: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final n in notes)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: CashCalcColors.green.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '৳${n.key} × ${n.value}',
                    style: const TextStyle(color: CashCalcColors.text, fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }
}

class _ResultBox extends StatelessWidget {
  const _ResultBox({
    required this.color,
    required this.title,
    required this.subtitle,
    this.child,
  });

  final Color color;
  final String title;
  final String subtitle;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(color: CashCalcColors.muted, fontSize: 12.5)),
          if (child != null) child!,
        ],
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.controller, required this.onSave});

  final CashCalculatorController controller;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final entered = controller.receivedText.value.trim().isNotEmpty;
      final short = entered && controller.change < 0;
      final saving = controller.isSaving.value;
      return SizedBox(
        height: 56,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: CashCalcColors.green,
            foregroundColor: CashCalcColors.onAccent,
            disabledBackgroundColor: CashCalcColors.cardAlt,
            disabledForegroundColor: CashCalcColors.muted,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: (short || saving) ? null : onSave,
          icon: saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: CashCalcColors.onAccent),
                )
              : const Icon(Icons.inventory_2_rounded),
          label: const Text(
            'ক্যাশবক্সে জমা করুন',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
        ),
      );
    });
  }
}

/// One field for the customer: type a name or mobile to search registered
/// customers, pick one, or just leave the typed text as a note.
class _CustomerField extends StatelessWidget {
  const _CustomerField({required this.controller});

  final CashCalculatorController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final picked = controller.selectedCustomer.value;
      final suggestions = controller.customerSuggestions;
      final query = controller.customerQuery.value.trim();

      final field = TextField(
        controller: controller.customerNameController,
        textCapitalization: TextCapitalization.words,
        // Keep the field and the save button above the keypad.
        scrollPadding: const EdgeInsets.only(bottom: 120),
        style: const TextStyle(color: CashCalcColors.text, fontSize: 14),
        decoration: _inputDecoration(
          hint: 'নাম/মোবাইল দিয়ে খুঁজুন বা নোট লিখুন',
          icon: picked != null ? Icons.verified_user_outlined : Icons.person_search_outlined,
          suffix: query.isEmpty
              ? (controller.isLoadingCustomers.value
                  ? const Padding(
                      padding: EdgeInsets.all(14),
                      child: SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: CashCalcColors.muted),
                      ),
                    )
                  : null)
              : IconButton(
                  icon: const Icon(Icons.close, color: CashCalcColors.muted, size: 20),
                  onPressed: controller.clearCustomer,
                ),
        ),
      );

      // Suggestions sit ABOVE the field, so the keypad never covers them.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'কাস্টমার (ঐচ্ছিক)',
            style: TextStyle(color: CashCalcColors.text, fontSize: 14, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          if (picked == null && suggestions.isNotEmpty) ...[
            Container(
              decoration: BoxDecoration(
                color: CashCalcColors.cardAlt,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: CashCalcColors.green.withValues(alpha: 0.4)),
              ),
              child: Column(
                children: [
                  // Closest match nearest the field.
                  for (int i = suggestions.length - 1; i >= 0; i--) ...[
                    _SuggestionTile(
                      customer: suggestions[i],
                      onTap: () {
                        controller.selectCustomer(suggestions[i]);
                        FocusScope.of(context).unfocus();
                      },
                    ),
                    if (i > 0) const Divider(height: 1, color: CashCalcColors.border),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 6),
          ] else if (picked == null && query.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(4, 0, 4, 6),
              child: Text(
                'কাস্টমার পাওয়া যায়নি, লেখাটি নোট হিসেবে জমা হবে',
                style: TextStyle(color: CashCalcColors.muted, fontSize: 12),
              ),
            ),
          ],
          field,
          if (picked != null) ...[
            const SizedBox(height: 8),
            _SelectedCustomerChip(customer: picked, onClear: controller.clearCustomer),
          ],
        ],
      );
    });
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({required this.customer, required this.onTap});

  final CashCustomer customer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = customer.name.trim().isEmpty ? 'নাম নেই' : customer.name.trim();
    final initial = customer.name.trim().isEmpty ? '?' : customer.name.trim().characters.first.toUpperCase();
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: CashCalcColors.green.withValues(alpha: 0.18),
              child: Text(
                initial,
                style: const TextStyle(color: CashCalcColors.green, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: CashCalcColors.text, fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              customer.hasPhone ? customer.phone!.trim() : 'মোবাইল নেই',
              style: TextStyle(
                color: customer.hasPhone ? CashCalcColors.green : CashCalcColors.muted,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.add_circle_outline, color: CashCalcColors.muted, size: 20),
          ],
        ),
      ),
    );
  }
}

class _SelectedCustomerChip extends StatelessWidget {
  const _SelectedCustomerChip({required this.customer, required this.onClear});

  final CashCustomer customer;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(
        color: CashCalcColors.green.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: CashCalcColors.green.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: CashCalcColors.green, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              customer.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: CashCalcColors.text, fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.close, color: CashCalcColors.muted, size: 18),
            onPressed: onClear,
          ),
        ],
      ),
    );
  }
}
