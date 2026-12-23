import 'package:ecom_delivery_flutter/app/api_providers/api_url.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

const Color kClaudeColor = Color(0xFFD97757);

/// The Claude logo, or a plain spark if the image cannot be loaded.
class ClaudeIcon extends StatelessWidget {
  const ClaudeIcon({super.key, this.size = 24});

  static const String asset = 'assets/new_icon/claude-color.png';

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      height: size,
      width: size,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) =>
          Icon(Icons.auto_awesome, color: kClaudeColor, size: size),
    );
  }
}

/// Explains how a merchant connects the shop to Claude and opens Claude.
class ClaudeConnectView extends StatelessWidget {
  const ClaudeConnectView({super.key});

  static const Color _card = Color(0xFF1B1C1E);
  static const Color _border = Color(0xFF2E3033);
  static const Color _muted = Color(0xFFA9B0B8);

  static const List<String> _steps = [
    'নিচের বাটনে চাপুন। ঠিকানা কপি হবে এবং Claude-এর Connectors পেজ খুলবে।',
    'Add চাপুন, তারপর Add custom connector বেছে নিন।',
    'কপি করা ঠিকানা পেস্ট করে Continue, তারপর Add চাপুন।',
    'Connect চাপুন এবং MyZoo-এর মোবাইল নম্বর ও পাসওয়ার্ড দিয়ে সাইন ইন করুন।',
  ];

  static const List<String> _questions = [
    'আমার শেষ অর্ডারগুলো দেখাও',
    'আজ কত টাকার বিক্রি হয়েছে?',
    'কোন পণ্যের স্টক শেষের দিকে?',
    'কার কাছে কত বাকি আছে?',
  ];

  Future<void> _copy(String text, String message) async {
    await Clipboard.setData(ClipboardData(text: text));
    _notify(message);
  }

  void _notify(String message) {
    final context = Get.context;
    if (context == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _open(String url, LaunchMode mode) async {
    var opened = false;
    try {
      opened = await launchUrl(Uri.parse(url), mode: mode);
    } on PlatformException {
      opened = false;
    }
    if (!opened) _notify('খোলা যায়নি। ব্রাউজারে claude.ai খুলুন।');
  }

  Future<void> _connect() async {
    await _copy(ApiClient.claudeConnector, 'ঠিকানা কপি হয়েছে');
    // A browser tab, because the Claude app may not show the connectors page.
    await _open(ApiClient.claudeConnectorsPage, LaunchMode.inAppBrowserView);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111213),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF111213),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Claude',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClaudeIcon(size: 40),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Claude-কে জিজ্ঞেস করেই দোকানের হিসাব জানুন',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      height: 1.35,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Claude আপনার অর্ডার, কাস্টমার, বিক্রি, বাকি ও স্টক দেখতে পারবে। '
              'কিছু পরিবর্তন করতে পারবে না।',
              style: TextStyle(color: _muted, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 18),
            _section(
              'প্রথমবার যুক্ত করুন',
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 0; i < _steps.length; i++) _step(i + 1, _steps[i]),
                  const SizedBox(height: 4),
                  _addressBox(),
                  const SizedBox(height: 12),
                  _button(
                    icon: Icons.link_rounded,
                    label: 'ঠিকানা কপি করে Claude খুলুন',
                    onPressed: _connect,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'মোবাইলে Add বাটন না পেলে কম্পিউটারে claude.ai খুলে একই '
                    'ধাপগুলো করুন। একবার যুক্ত হলে মোবাইলেও কাজ করবে।',
                    style: TextStyle(color: _muted, fontSize: 12.5, height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _section(
              'যুক্ত হয়ে গেলে জিজ্ঞেস করুন',
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final question in _questions) _question(question),
                  const SizedBox(height: 8),
                  _button(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: 'Claude-এ যান',
                    onPressed: () => _open(
                      ApiClient.claudeChat,
                      LaunchMode.externalApplication,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, Widget child) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _step(int number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: kClaudeColor,
            child: Text(
              '$number',
              textScaler: TextScaler.noScaling,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _addressBox() {
    return Container(
      padding: const EdgeInsets.only(left: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF111213),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              ApiClient.claudeConnector,
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
          IconButton(
            tooltip: 'ঠিকানা কপি করুন',
            onPressed: () =>
                _copy(ApiClient.claudeConnector, 'ঠিকানা কপি হয়েছে'),
            icon: const Icon(Icons.copy_rounded, color: kClaudeColor, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _question(String question) {
    return InkWell(
      onTap: () => _copy(question, 'প্রশ্ন কপি হয়েছে'),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                question,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
            const SizedBox(width: 10),
            const Icon(Icons.copy_rounded, color: _muted, size: 17),
          ],
        ),
      ),
    );
  }

  Widget _button({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: kClaudeColor,
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}
