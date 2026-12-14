import 'package:ecom_delivery_flutter/app/modules/cash_calculator/controllers/cash_calculator_controller.dart';
import 'package:ecom_delivery_flutter/app/modules/cash_calculator/views/cash_calculator_view.dart';
import 'package:flutter/material.dart';

/// Calculator keypad:
///   7  8  9  ⌫
///   4  5  6  ×
///   1  2  3  −
///   00 0  .  +
class CalcKeypad extends StatelessWidget {
  const CalcKeypad({super.key, required this.controller});

  final CashCalculatorController controller;

  @override
  Widget build(BuildContext context) {
    // Scale keys to the screen so small phones still show the tape.
    final screenHeight = MediaQuery.of(context).size.height;
    final keyHeight = (screenHeight * 0.068).clamp(46.0, 62.0);

    Widget digit(String d) => _Key(
          label: d,
          height: keyHeight,
          onTap: () => controller.pressDigit(d),
        );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        children: [
          _row([
            digit('7'),
            digit('8'),
            digit('9'),
            _Key(
              icon: Icons.backspace_outlined,
              height: keyHeight,
              color: CashCalcColors.amberText,
              background: CashCalcColors.amberSoft,
              onTap: controller.backspace,
              onLongPress: controller.clearInput,
            ),
          ]),
          _row([
            digit('4'),
            digit('5'),
            digit('6'),
            _Key(
              label: '×',
              height: keyHeight,
              color: CashCalcColors.display,
              background: CashCalcColors.tealSoft,
              onTap: controller.pressMultiply,
            ),
          ]),
          _row([
            digit('1'),
            digit('2'),
            digit('3'),
            _Key(
              label: '−',
              height: keyHeight,
              color: CashCalcColors.display,
              background: CashCalcColors.tealSoft,
              onTap: controller.pressMinus,
            ),
          ]),
          _row([
            digit('00'),
            digit('0'),
            _Key(label: '.', height: keyHeight, onTap: controller.pressDot),
            _Key(
              label: '+',
              height: keyHeight,
              color: CashCalcColors.onAccent,
              background: CashCalcColors.green,
              onTap: controller.pressPlus,
            ),
          ]),
        ],
      ),
    );
  }

  Widget _row(List<Widget> keys) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          for (int i = 0; i < keys.length; i++) ...[
            Expanded(child: keys[i]),
            if (i != keys.length - 1) const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    this.label,
    this.icon,
    required this.height,
    required this.onTap,
    this.onLongPress,
    this.color = CashCalcColors.text,
    this.background = CashCalcColors.card,
  });

  final String? label;
  final IconData? icon;
  final double height;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            // Only plain number keys get a hairline; coloured keys stand on their fill.
            border: background == CashCalcColors.card
                ? Border.all(color: CashCalcColors.border)
                : null,
          ),
          child: icon != null
              ? Icon(icon, color: color, size: 24)
              : Text(
                  label!,
                  style: TextStyle(
                    color: color,
                    fontSize: label!.length > 1 ? 22 : 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
        ),
      ),
    );
  }
}
