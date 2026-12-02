import 'package:ecom_delivery_flutter/app/api_providers/company_data.dart';
import 'package:ecom_delivery_flutter/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PackagePolicyAgreementDialog extends StatefulWidget {
  const PackagePolicyAgreementDialog({super.key});

  @override
  State<PackagePolicyAgreementDialog> createState() =>
      _PackagePolicyAgreementDialogState();
}

class _PackagePolicyAgreementDialogState
    extends State<PackagePolicyAgreementDialog> {
  bool _accepted = false;

  void _openPolicy(String path, String title) {
    final base = Uri.parse(CompanyData.publicStoreBaseUrl);
    final policyUrl = base.replace(path: path, query: null, fragment: null);
    Get.toNamed(
      Routes.WEBVIEW,
      arguments: {'paymentURL': policyUrl.toString(), 'title': title},
    );
  }

  @override
  Widget build(BuildContext context) {
    final linkStyle = const TextStyle(
      color: Color(0xFF55D8CA),
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
    );

    return AlertDialog(
      backgroundColor: const Color(0xFF1B1C1E),
      surfaceTintColor: Colors.transparent,
      title: Text(
        'packageAgreement.title'.tr,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                label: 'packageAgreement.statement'.tr,
                child: CheckboxListTile(
                  value: _accepted,
                  onChanged: (value) =>
                      setState(() => _accepted = value ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  activeColor: const Color(0xFF078A83),
                  checkColor: Colors.white,
                  title: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('packageAgreement.prefix'.tr,
                          style: const TextStyle(color: Colors.white, height: 1.5)),
                      _PolicyLink(
                        label: 'packageAgreement.terms'.tr,
                        style: linkStyle,
                        onTap: () => _openPolicy(
                          '/terms',
                          'packageAgreement.terms'.tr,
                        ),
                      ),
                      Text('packageAgreement.separator'.tr,
                          style: const TextStyle(color: Colors.white, height: 1.5)),
                      _PolicyLink(
                        label: 'packageAgreement.privacy'.tr,
                        style: linkStyle,
                        onTap: () => _openPolicy(
                          '/privacy',
                          'packageAgreement.privacy'.tr,
                        ),
                      ),
                      Text('packageAgreement.and'.tr,
                          style: const TextStyle(color: Colors.white, height: 1.5)),
                      _PolicyLink(
                        label: 'packageAgreement.refunds'.tr,
                        style: linkStyle,
                        onTap: () => _openPolicy(
                          '/return-policy',
                          'packageAgreement.refunds'.tr,
                        ),
                      ),
                      Text('packageAgreement.suffix'.tr,
                          style: const TextStyle(color: Colors.white, height: 1.5)),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 42, top: 2),
                child: Text(
                  'packageAgreement.hint'.tr,
                  style: TextStyle(
                    color: _accepted
                        ? const Color(0xFF9CA3AF)
                        : const Color(0xFFFFC46B),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(result: false),
          child: Text('packageAgreement.cancel'.tr),
        ),
        FilledButton(
          onPressed: _accepted ? () => Get.back(result: true) : null,
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF078A83),
            disabledBackgroundColor: const Color(0xFF34383B),
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white54,
          ),
          child: Text('packageAgreement.confirm'.tr),
        ),
      ],
    );
  }
}

class _PolicyLink extends StatelessWidget {
  const _PolicyLink({
    required this.label,
    required this.style,
    required this.onTap,
  });

  final String label;
  final TextStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(label, style: style),
        ),
      );
}
