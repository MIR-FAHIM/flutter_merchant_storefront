import 'package:ecom_delivery_flutter/app/modules/qr_kit/models/qr_kit_models.dart';
import 'package:ecom_delivery_flutter/app/modules/qr_kit/views/widgets/qr_kit_widgets.dart';
import 'package:flutter/material.dart';

/// Offered while buying a package: add the QR & hanger kit to the same
/// payment, or skip it (it can be bought later from the menu).
/// Returns null if the seller closes the sheet (the purchase is cancelled).
class QrKitOfferSheet extends StatefulWidget {
  const QrKitOfferSheet({super.key, required this.info});

  final QrKitInfo info;

  static Future<QrKitChoice?> show(BuildContext context, QrKitInfo info) {
    return showModalBottomSheet<QrKitChoice>(
      context: context,
      isScrollControlled: true,
      backgroundColor: QrKitColors.card,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => QrKitOfferSheet(info: info),
    );
  }

  @override
  State<QrKitOfferSheet> createState() => _QrKitOfferSheetState();
}

class _QrKitOfferSheetState extends State<QrKitOfferSheet> {
  late final TextEditingController _name =
      TextEditingController(text: widget.info.defaultName ?? '');
  late final TextEditingController _phone =
      TextEditingController(text: widget.info.defaultPhone ?? '');
  late final TextEditingController _address =
      TextEditingController(text: widget.info.defaultAddress ?? '');
  bool _include = true;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  void _continue() {
    if (!_include) {
      Navigator.of(context).pop(const QrKitChoice.skip());
      return;
    }
    final error = validateQrKitContact(phone: _phone.text, address: _address.text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(QrKitChoice.include(
      contactName: _name.text,
      contactPhone: _phone.text,
      deliveryAddress: _address.text,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final price = widget.info.price;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.92),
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
                      color: const Color(0xFF4B5563),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'প্যাকেজের সাথে QR ও হ্যাঙ্গার নেবেন?',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                const Text(
                  'একই পেমেন্টে যোগ হবে। এখন না নিলে পরে মেনুর "ব্যানার ও QR" থেকেও নিতে পারবেন।',
                  style: TextStyle(color: QrKitColors.muted, fontSize: 12.5, height: 1.4),
                ),
                const SizedBox(height: 14),
                QrKitProductCard(price: price),
                const SizedBox(height: 12),
                _ChoiceTile(
                  selected: _include,
                  title: 'হ্যাঁ, QR ও হ্যাঙ্গার যুক্ত করুন',
                  subtitle: '+ ${qrKitTaka(price)} এককালীন',
                  onTap: () => setState(() {
                    _include = true;
                    _error = null;
                  }),
                ),
                const SizedBox(height: 8),
                _ChoiceTile(
                  selected: !_include,
                  title: 'এখন না, শুধু প্যাকেজ',
                  subtitle: 'পরে কিনতে পারবেন',
                  onTap: () => setState(() {
                    _include = false;
                    _error = null;
                  }),
                ),
                if (_include) ...[
                  const SizedBox(height: 14),
                  QrKitContactFields(
                    nameController: _name,
                    phoneController: _phone,
                    addressController: _address,
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: const TextStyle(color: Color(0xFFF87171), fontSize: 12.5)),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _continue,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: QrKitColors.accent,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text(
                      _include ? 'QR ও হ্যাঙ্গার সহ পেমেন্ট করুন' : 'প্যাকেজ কিনুন',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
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

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool selected;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? QrKitColors.accent.withValues(alpha: 0.12) : QrKitColors.cardAlt,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? QrKitColors.accent : QrKitColors.border),
          ),
          child: Row(
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected ? QrKitColors.accent : QrKitColors.muted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800),
                ),
              ),
              Text(subtitle, style: const TextStyle(color: QrKitColors.muted, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
