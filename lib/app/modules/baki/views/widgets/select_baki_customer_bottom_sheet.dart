import 'package:ecom_delivery_flutter/app/models/baki/baki_summary_model.dart';
import 'package:ecom_delivery_flutter/app/models/seller_customer_list_model.dart';
import 'package:ecom_delivery_flutter/app/modules/baki/controllers/baki_controller.dart';
import 'package:ecom_delivery_flutter/app/modules/baki/views/widgets/quick_add_baki_bottom_sheet.dart';
import 'package:ecom_delivery_flutter/app/modules/seller_customers/repositories/seller_customer_repository.dart';
import 'package:ecom_delivery_flutter/app/services/auth_service.dart';
import 'package:ecom_delivery_flutter/common/ui.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Lets the seller pick any of their customers, or register a new one, and
/// then opens [QuickAddBakiBottomSheet] for that customer. This is how a
/// customer with no existing Baki gets their first entry.
class SelectBakiCustomerBottomSheet extends StatefulWidget {
  const SelectBakiCustomerBottomSheet({super.key, required this.controller});

  final BakiController controller;

  static const Color _cardColor = Color(0xFF1B1C1E);

  /// Opens the picker. When a customer is chosen, the picker closes and the
  /// Quick Add Baki sheet opens for them.
  static Future<void> show(BuildContext context, BakiController controller) async {
    final selected = await showModalBottomSheet<BakiCustomerItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _cardColor,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SelectBakiCustomerBottomSheet(controller: controller),
    );

    if (selected != null && context.mounted) {
      await QuickAddBakiBottomSheet.show(
        context: context,
        customer: selected,
        controller: controller,
      );
    }
  }

  @override
  State<SelectBakiCustomerBottomSheet> createState() =>
      _SelectBakiCustomerBottomSheetState();
}

class _SelectBakiCustomerBottomSheetState
    extends State<SelectBakiCustomerBottomSheet> {
  static const Color _inputBg = Color(0xFF242528);
  static const Color _borderColor = Color(0xFF2E3033);
  static const Color _redAccent = Color(0xFFE53935);
  static const Color _green = Color(0xFF34D399);

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  List<BakiCustomerItem> _customers = [];
  bool _isLoading = true;
  String? _loadError;
  bool _showAddForm = false;
  bool _isSavingCustomer = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() => setState(() {}));
    _loadCustomers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  /// Merges the seller's registered customers with the customers already in
  /// Baki Khata, keeping each customer's current balance.
  Future<void> _loadCustomers() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    final Map<int, BakiCustomerItem> byId = {};

    for (final c in widget.controller.bakiSummary.value?.customers ?? <BakiCustomerItem>[]) {
      if (c.customerId != null) byId[c.customerId!] = c;
    }

    try {
      final sellerId = Get.find<AuthService>().currentUser.value.data?.user?.id ?? 0;
      if (sellerId > 0) {
        final data = await SellerCustomerRepository().getPreferredCustomers(sellerId: sellerId);
        final pagination = SellerPreferredCustomerPagination.fromJson(data);
        for (final pref in pagination.data) {
          final id = pref.customer.id > 0 ? pref.customer.id : pref.customerUserId;
          if (id <= 0 || byId.containsKey(id)) continue;
          byId[id] = BakiCustomerItem(
            customerId: id,
            name: pref.customer.name,
            phone: pref.customer.phone,
            email: pref.customer.email,
            totalBaki: 0,
          );
        }
      }
    } catch (e) {
      debugPrint('Error loading customers for Baki: $e');
      if (byId.isEmpty) {
        _loadError = e.toString().replaceFirst('Exception: ', '');
      }
    }

    if (!mounted) return;
    setState(() {
      _customers = byId.values.toList()
        ..sort((a, b) => (a.name ?? '').toLowerCase().compareTo((b.name ?? '').toLowerCase()));
      _isLoading = false;
    });
  }

  List<BakiCustomerItem> get _filtered {
    final q = _searchController.text.trim().toLowerCase();
    if (q.isEmpty) return _customers;
    return _customers.where((c) {
      return (c.name ?? '').toLowerCase().contains(q) ||
          (c.phone ?? '').toLowerCase().contains(q);
    }).toList();
  }

  void _openAddForm() {
    // Pre-fill from the search text: digits go to phone, anything else to name.
    final q = _searchController.text.trim();
    if (q.isNotEmpty) {
      if (RegExp(r'^[0-9+\s-]+$').hasMatch(q)) {
        _phoneController.text = q;
      } else {
        _nameController.text = q;
      }
    }
    setState(() => _showAddForm = true);
  }

  Future<void> _saveNewCustomer() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    if (name.isEmpty || phone.isEmpty) {
      Get.showSnackbar(Ui.ErrorSnackBar(
        title: 'common.error'.tr,
        message: 'baki.nameAndPhoneRequired'.tr,
      ));
      return;
    }

    setState(() => _isSavingCustomer = true);
    try {
      final res = await SellerCustomerRepository().addCustomer(payload: {
        'name': name,
        'phone': phone,
        if (_addressController.text.trim().isNotEmpty)
          'address': _addressController.text.trim(),
      });

      final id = res.customer?.id;
      if (id == null) throw Exception('Customer ID not returned');

      final existing = _customers.firstWhereOrNull((c) => c.customerId == id);
      final selected = existing ??
          BakiCustomerItem(
            customerId: id,
            name: res.customer?.name ?? name,
            phone: res.customer?.phone ?? phone,
            email: res.customer?.email,
            totalBaki: 0,
          );

      if (mounted) Navigator.of(context).pop(selected);
    } catch (e) {
      if (mounted) setState(() => _isSavingCustomer = false);
      Get.showSnackbar(Ui.ErrorSnackBar(
        title: 'common.error'.tr,
        message: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  InputDecoration _decoration(String hint, {IconData? icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF6B7280), fontSize: 13),
      prefixIcon: icon != null ? Icon(icon, color: const Color(0xFF9CA3AF), size: 18) : null,
      filled: true,
      fillColor: _inputBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _borderColor)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _borderColor)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _redAccent)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.85;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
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
                Row(
                  children: [
                    if (_showAddForm)
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
                        onPressed: _isSavingCustomer ? null : () => setState(() => _showAddForm = false),
                      ),
                    if (_showAddForm) const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _showAddForm ? 'baki.addNewCustomer'.tr : 'baki.selectCustomer'.tr,
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _showAddForm ? 'baki.newCustomerHint'.tr : 'baki.selectCustomerHint'.tr,
                  style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12.5),
                ),
                const SizedBox(height: 14),
                if (_showAddForm) _buildAddForm() else ..._buildPicker(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildPicker() {
    final customers = _filtered;

    return [
      TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: _decoration('baki.searchCustomerHint'.tr, icon: Icons.search),
      ),
      const SizedBox(height: 10),
      InkWell(
        onTap: _openAddForm,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: _green.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _green.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              const Icon(Icons.person_add_alt_1_rounded, color: _green, size: 20),
              const SizedBox(width: 10),
              Text(
                '+ ${'baki.addNewCustomer'.tr}',
                style: const TextStyle(color: _green, fontWeight: FontWeight.w800, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 10),
      Flexible(
        child: _isLoading
            ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator(color: _green)),
              )
            : customers.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Center(
                      child: Text(
                        _loadError ?? 'baki.noCustomersFound'.tr,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white54, fontSize: 13),
                      ),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: customers.length,
                    separatorBuilder: (_, __) => const Divider(color: _borderColor, height: 1),
                    itemBuilder: (context, index) => _buildCustomerTile(customers[index]),
                  ),
      ),
    ];
  }

  Widget _buildCustomerTile(BakiCustomerItem c) {
    final name = c.name?.trim().isNotEmpty == true ? c.name! : 'baki.unknownCustomer'.tr;
    final hasDue = c.totalBaki > 0;

    return InkWell(
      onTap: () => Navigator.of(context).pop(c),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFF242528),
              child: Text(
                name[0].toUpperCase(),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  if ((c.phone ?? '').isNotEmpty)
                    Text(c.phone!, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),
            if (hasDue)
              Text(
                '${'baki.due'.tr} ৳${c.totalBaki.toStringAsFixed(c.totalBaki % 1 == 0 ? 0 : 2)}',
                style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 12, fontWeight: FontWeight.w800),
              ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded, color: Colors.white38, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildAddForm() {
    return Flexible(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: _decoration('baki.customerName'.tr, icon: Icons.person_outline),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: _decoration('baki.customerPhone'.tr, icon: Icons.phone_outlined),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _addressController,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: _decoration('baki.customerAddressOptional'.tr, icon: Icons.location_on_outlined),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isSavingCustomer ? null : _saveNewCustomer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _redAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: _isSavingCustomer
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                      )
                    : Text(
                        'baki.saveCustomerAndContinue'.tr,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
