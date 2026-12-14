import 'package:ecom_delivery_flutter/app/modules/home/views/widgets/dashboard_menu_sections.dart';
import 'package:flutter/material.dart';

class QrKitColors {
  static const Color bg = Color(0xFF111213);
  static const Color card = Color(0xFF1B1C1E);
  static const Color cardAlt = Color(0xFF242528);
  static const Color border = Color(0xFF2E3033);
  static const Color accent = Color(0xFF2DD4BF);
  static const Color amber = Color(0xFFFBBF24);
  static const Color muted = Color(0xFF9CA3AF);
}

String qrKitTaka(double v) =>
    '৳${v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2)}';

/// What the kit contains and its one-time price.
class QrKitProductCard extends StatelessWidget {
  const QrKitProductCard({super.key, required this.price, this.compact = false});

  final double price;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            QrKitColors.accent.withValues(alpha: 0.16),
            QrKitColors.card,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: QrKitColors.accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: compact ? 46 : 58,
                width: compact ? 46 : 58,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: QrKitColors.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const DashboardMenuIcon(asset: '$kDashboardIconDir/qr.png'),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'দোকানের QR ও হ্যাঙ্গার',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'প্রিন্ট করে দোকানে পৌঁছে দেওয়া হবে',
                      style: TextStyle(color: QrKitColors.muted, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    qrKitTaka(price),
                    style: const TextStyle(color: QrKitColors.accent, fontSize: 20, fontWeight: FontWeight.w900),
                  ),
                  const Text('এককালীন', style: TextStyle(color: QrKitColors.muted, fontSize: 11.5)),
                ],
              ),
            ],
          ),
          if (!compact) ...[
            const SizedBox(height: 12),
            const _Benefit(icon: Icons.qr_code_2_rounded, text: 'আপনার দোকানের প্রিন্ট করা QR কোড'),
            const _Benefit(icon: Icons.storefront_outlined, text: 'দোকানে ঝুলিয়ে রাখার হ্যাঙ্গার'),
            const _Benefit(icon: Icons.phone_android_outlined, text: 'কাস্টমার স্ক্যান করে সরাসরি আপনার দোকান থেকে অর্ডার করবে'),
          ],
        ],
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: QrKitColors.accent, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.35)),
          ),
        ],
      ),
    );
  }
}

/// Name, mobile and delivery address for the kit.
class QrKitContactFields extends StatelessWidget {
  const QrKitContactFields({
    super.key,
    required this.nameController,
    required this.phoneController,
    required this.addressController,
  });

  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController addressController;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'কোথায় পাঠাবো?',
          style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: nameController,
          textCapitalization: TextCapitalization.words,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: qrKitInputDecoration('নাম (ঐচ্ছিক)', Icons.person_outline),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: qrKitInputDecoration('মোবাইল নম্বর', Icons.phone_outlined),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: addressController,
          minLines: 2,
          maxLines: 3,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: qrKitInputDecoration('দোকানের ঠিকানা', Icons.location_on_outlined),
        ),
      ],
    );
  }
}

InputDecoration qrKitInputDecoration(String hint, IconData icon) {
  OutlineInputBorder border(Color c) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c),
      );
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFF6B7280), fontSize: 13),
    prefixIcon: Icon(icon, color: QrKitColors.muted, size: 20),
    filled: true,
    fillColor: QrKitColors.cardAlt,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: border(QrKitColors.border),
    enabledBorder: border(QrKitColors.border),
    focusedBorder: border(QrKitColors.accent),
  );
}

/// Returns an error message, or null when the contact details are usable.
String? validateQrKitContact({required String phone, required String address}) {
  final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.length < 10) return 'সঠিক মোবাইল নম্বর লিখুন';
  if (address.trim().length < 5) return 'দোকানের ঠিকানা লিখুন';
  return null;
}
