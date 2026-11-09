import 'package:ecom_delivery_flutter/app/models/chat_model.dart';
import 'package:ecom_delivery_flutter/app/models/order/order_list_model.dart';
import 'package:ecom_delivery_flutter/app/modules/shop_chat/controllers/shop_chat_controller.dart';
import 'package:ecom_delivery_flutter/app/routes/app_pages.dart';
import 'package:ecom_delivery_flutter/common/payment_method_display.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'order_status_badge.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    this.order,
    this.item,
    required this.onTap,
  }) : assert(order != null || item != null,
            'Either order or item must be provided');

  final OrderInfo? order;
  final ShopOrderItem? item;
  final VoidCallback onTap;

  static const Color _ink = Color(0xFF202832);
  static const Color _muted = Color(0xFF64707D);
  static const Color _line = Color(0xFFE5E9ED);
  static const Color _green = Color(0xFF167044);
  static const Color _red = Color(0xFFB32936);

  @override
  Widget build(BuildContext context) {
    final effectiveOrder = order ??
        item?.order ??
        OrderInfo(
            id: item?.orderId ?? item?.id,
            status: item?.status,
            createdAt: item?.createdAt,
            total: item?.lineTotal);
    final items = effectiveOrder.items?.isNotEmpty == true
        ? effectiveOrder.items!
        : (item != null ? [item!] : <ShopOrderItem>[]);
    final status =
        _firstText([effectiveOrder.status, item?.status], fallback: 'N/A');
    final statusStyle = OrderStatusBadge.styleFor(status, isLight: true);
    final customerName = _firstText(
        [effectiveOrder.customerName, effectiveOrder.user?.name],
        fallback: 'orderCard.customer'.tr);
    final phone =
        _firstText([effectiveOrder.customerPhone, effectiveOrder.user?.phone]);
    final address = (effectiveOrder.shippingAddress ?? '').trim();
    final number = _firstText([effectiveOrder.orderNumber],
        fallback:
            'ORD-${effectiveOrder.id ?? item?.orderId ?? item?.id ?? '-'}');
    final date = _formatDate(effectiveOrder.createdAt ?? item?.createdAt);
    final isPos = (effectiveOrder.orderType ?? '').toLowerCase() == 'pos' ||
        number.toUpperCase().startsWith('POS-');
    final total = effectiveOrder.total ?? item?.lineTotal ?? 0;
    final due = effectiveOrder.dueAmount ?? 0;
    final paid = effectiveOrder.paidAmount;
    final unitCount = effectiveOrder.totalItems ??
        effectiveOrder.totalItemCount ??
        items.fold<int>(0, (sum, value) => sum + (value.qty ?? 1));
    final productCount = effectiveOrder.itemsCount ?? items.length;
    final paymentStatus =
        (effectiveOrder.paymentStatus ?? '').trim().toLowerCase();
    final paymentKey = switch (paymentStatus) {
      'paid' => 'paid',
      'unpaid' => 'unpaid',
      'partial' || 'partially_paid' || 'partially paid' => 'partial',
      'refunded' => 'refunded',
      'failed' => 'failed',
      'pending' => 'pending',
      '' || 'n/a' => 'unknownPayment',
      _ => '',
    };
    final paymentLabel = paymentKey.isEmpty
        ? paymentStatus.replaceAll('_', ' ')
        : 'orderCard.$paymentKey'.tr;
    final paymentColor = paymentStatus == 'paid'
        ? _green
        : (due > 0 || paymentStatus == 'unpaid' || paymentStatus == 'failed')
            ? _red
            : _muted;
    final paymentIcon = switch (paymentStatus) {
      'paid' => Icons.check_circle_outline_rounded,
      'unpaid' || 'failed' => Icons.error_outline_rounded,
      'refunded' => Icons.replay_rounded,
      _ => Icons.schedule_rounded,
    };

    return Material(
      key: const ValueKey('seller-order-card'),
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: statusStyle.color.withValues(alpha: 0.08),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border:
                Border.all(color: statusStyle.color.withValues(alpha: 0.24)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 8, 10),
                decoration: BoxDecoration(
                  color: statusStyle.backgroundColor,
                  border: Border(
                      left: BorderSide(color: statusStyle.color, width: 4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                          child: Text(number,
                              style: const TextStyle(
                                  color: _ink,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800))),
                      _OrderIconAction(
                        tooltip: 'orderCard.copyNumber'.tr,
                        icon: Icons.copy_rounded,
                        color: _muted,
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: number));
                          Get.snackbar('orderCard.copied'.tr,
                              'orderCard.numberCopied'.tr,
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: Colors.white,
                              colorText: _ink,
                              duration: const Duration(seconds: 2));
                        },
                      ),
                    ]),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        OrderStatusBadge(
                            status: status, isCompact: true, isLight: true),
                        _OrderInlineLabel(
                          icon: isPos
                              ? Icons.point_of_sale_rounded
                              : Icons.language_rounded,
                          label: isPos ? 'POS' : 'orderCard.online'.tr,
                          color: isPos ? _green : const Color(0xFF2456AD),
                        ),
                      ],
                    ),
                    if (date.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(date,
                          style: const TextStyle(color: _muted, fontSize: 11)),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(Icons.person_outline_rounded,
                                size: 20, color: _muted),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                              child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(customerName,
                                  style: const TextStyle(
                                      color: _ink,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      height: 1.3)),
                              if (phone.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(phone,
                                    style: const TextStyle(
                                        color: _muted, fontSize: 12)),
                              ],
                            ],
                          )),
                        ]),
                    if (address.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(address,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: _muted, fontSize: 11, height: 1.4)),
                    ],
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: _line),
                    const SizedBox(height: 12),
                    if (items.isNotEmpty) ...[
                      Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _OrderThumbnail(imageUrl: items.first.fullImageUrl),
                            const SizedBox(width: 10),
                            Expanded(
                                child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (final product in items.take(2))
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text(
                                      '${_firstText([
                                            product.productName
                                          ], fallback: 'orderCard.product'.tr)}'
                                      '  ×${_count(product.qty ?? 1)}',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          color: _ink,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          height: 1.4),
                                    ),
                                  ),
                                if (items.length > 2)
                                  Text(
                                      'orderCard.moreProducts'.trParams({
                                        'count': _count(items.length - 2),
                                      }),
                                      style: const TextStyle(
                                          color: _muted, fontSize: 11)),
                                const SizedBox(height: 2),
                                Text(
                                    'orderCard.itemCount'.trParams({
                                      'products': _count(productCount),
                                      'units': _count(unitCount),
                                    }),
                                    style: const TextStyle(
                                        color: _muted, fontSize: 11)),
                              ],
                            )),
                          ]),
                      const SizedBox(height: 12),
                      const Divider(height: 1, color: _line),
                      const SizedBox(height: 12),
                    ] else if (productCount > 0 || unitCount > 0) ...[
                      Text(
                          'orderCard.itemCount'.trParams({
                            'products': _count(productCount),
                            'units': _count(unitCount),
                          }),
                          style: const TextStyle(color: _muted, fontSize: 11)),
                      const SizedBox(height: 12),
                    ],
                    LayoutBuilder(builder: (context, constraints) {
                      final totalBlock = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('orderCard.total'.tr,
                              style:
                                  const TextStyle(color: _muted, fontSize: 11)),
                          const SizedBox(height: 3),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(_money(total),
                                maxLines: 1,
                                style: const TextStyle(
                                    color: _ink,
                                    fontSize: 21,
                                    fontWeight: FontWeight.w800,
                                    fontFeatures: [
                                      FontFeature.tabularFigures()
                                    ])),
                          ),
                        ],
                      );
                      final paymentBlock = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _OrderInlineLabel(
                              icon: Icons.payments_outlined,
                              label: paymentMethodLabel(
                                  effectiveOrder.paymentMethod),
                              color: _muted),
                          const SizedBox(height: 6),
                          _OrderInlineLabel(
                              icon: paymentIcon,
                              label: paymentLabel,
                              color: paymentColor),
                        ],
                      );
                      if (constraints.maxWidth < 260 ||
                          MediaQuery.textScalerOf(context).scale(1) > 1.3) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            totalBlock,
                            const SizedBox(height: 10),
                            paymentBlock
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: totalBlock),
                          const SizedBox(width: 12),
                          Expanded(child: paymentBlock)
                        ],
                      );
                    }),
                    if (due > 0) ...[
                      const SizedBox(height: 12),
                      Container(
                        key: const ValueKey('seller-order-due'),
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFF0F1),
                          border:
                              Border(left: BorderSide(color: _red, width: 3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${'orderCard.due'.tr}: ${_money(due)}',
                                style: const TextStyle(
                                    color: _red,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700)),
                            if (paid != null) ...[
                              const SizedBox(height: 3),
                              Text(
                                  '${'orderCard.paidAmount'.tr}: ${_money(paid)}',
                                  style: const TextStyle(
                                      color: _muted, fontSize: 11)),
                            ],
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    const Divider(height: 1, color: _line),
                    const SizedBox(height: 8),
                    Row(children: [
                      _OrderIconAction(
                        tooltip: 'orderCard.call'.tr,
                        icon: Icons.phone_outlined,
                        color: _green,
                        backgroundColor: const Color(0xFFEBF7EE),
                        onPressed:
                            phone.replaceAll(RegExp(r'[^0-9+]'), '').isEmpty
                                ? null
                                : () => _makeCall(phone),
                      ),
                      const SizedBox(width: 8),
                      _OrderIconAction(
                        tooltip: 'orderCard.message'.tr,
                        icon: Icons.chat_bubble_outline_rounded,
                        color: const Color(0xFF2456AD),
                        backgroundColor: const Color(0xFFEDF3FF),
                        onPressed: () => _openCustomerChat(effectiveOrder),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: onTap,
                          style: TextButton.styleFrom(
                            foregroundColor: statusStyle.color,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                          ),
                          icon:
                              const Icon(Icons.arrow_forward_rounded, size: 18),
                          label: Text('orderCard.details'.tr,
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w700)),
                        ),
                      )),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _firstText(List<String?> values, {String fallback = ''}) {
    for (final value in values) {
      if (value != null && value.trim().isNotEmpty) return value.trim();
    }
    return fallback;
  }

  static String _count(int value) => NumberFormat.decimalPattern(
          Get.locale?.languageCode == 'bn' ? 'bn' : 'en')
      .format(value);

  static String _money(double value) {
    final format = NumberFormat.decimalPattern(
        Get.locale?.languageCode == 'bn' ? 'bn' : 'en')
      ..maximumFractionDigits = 2;
    return '৳${format.format(value)}';
  }

  static String _formatDate(DateTime? date) {
    if (date == null) return '';
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final String month = months[date.month - 1];
    final String day = date.day.toString().padLeft(2, '0');
    final String hour =
        (date.hour > 12 ? date.hour - 12 : (date.hour == 0 ? 12 : date.hour))
            .toString()
            .padLeft(2, '0');
    final String minute = date.minute.toString().padLeft(2, '0');
    final String period = date.hour >= 12 ? 'PM' : 'AM';

    return '$day $month ${date.year}, $hour:$minute $period';
  }

  static Future<void> _makeCall(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleanPhone.isEmpty) {
      Get.snackbar(
        'Phone Number',
        'No phone number available for this customer',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF1B1C1E),
        colorText: Colors.white,
      );
      return;
    }
    final Uri uri = Uri.parse('tel:$cleanPhone');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        Get.snackbar(
          'Call Failed',
          'Could not launch dialer for $cleanPhone',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF1B1C1E),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Call Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF1B1C1E),
        colorText: Colors.white,
      );
    }
  }

  static Future<void> _openCustomerChat(OrderInfo? order) async {
    final int? customerId = order?.userId ?? order?.user?.id;
    final String customerPhone =
        (order?.customerPhone ?? order?.user?.phone ?? '').trim();
    final String customerName =
        (order?.customerName ?? order?.user?.name ?? '').trim();

    if (!Get.isRegistered<ShopChatController>()) {
      Get.put(ShopChatController());
    }
    final chatController = Get.find<ShopChatController>();

    if (chatController.conversations.isEmpty &&
        !chatController.isConversationLoading.value) {
      try {
        await chatController.loadConversations();
      } catch (_) {}
    }

    Conversation? match;
    if (customerId != null && customerId > 0) {
      match = chatController.conversations.firstWhereOrNull(
        (c) => c.customerId == customerId || c.customer?.id == customerId,
      );
    }
    if (match == null && customerPhone.isNotEmpty) {
      final cleanPhone = customerPhone.replaceAll(RegExp(r'[^0-9]'), '');
      if (cleanPhone.isNotEmpty) {
        match = chatController.conversations.firstWhereOrNull(
          (c) =>
              (c.customer?.phone ?? '').replaceAll(RegExp(r'[^0-9]'), '') ==
              cleanPhone,
        );
      }
    }
    if (match == null && customerName.isNotEmpty) {
      match = chatController.conversations.firstWhereOrNull(
        (c) =>
            (c.customer?.name ?? '').trim().toLowerCase() ==
            customerName.toLowerCase(),
      );
    }

    if (match != null) {
      Get.toNamed(
        Routes.SHOP_CHAT_THREAD,
        arguments: {'conversation': match},
      );
      return;
    }

    // If no conversation exists, open a new conversation with user_id
    if (customerId != null && customerId > 0) {
      try {
        final newConversation = await chatController.openConversationWithUser(
          userId: customerId,
        );
        if (newConversation != null) {
          Get.toNamed(
            Routes.SHOP_CHAT_THREAD,
            arguments: {'conversation': newConversation},
          );
          return;
        }
      } catch (_) {}
    }

    Get.toNamed(
      Routes.SHOP_CHAT_CONVERSATIONS,
      arguments: {
        'customer_id': customerId,
        'user_id': customerId,
        'customer_name': customerName,
        'customer_phone': customerPhone,
      },
    );
  }
}

class _OrderInlineLabel extends StatelessWidget {
  const _OrderInlineLabel(
      {required this.icon, required this.label, required this.color});
  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Flexible(
              child: Text(label,
                  style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w600))),
        ],
      );
}

class _OrderIconAction extends StatelessWidget {
  const _OrderIconAction({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onPressed,
    this.backgroundColor,
  });
  final String tooltip;
  final IconData icon;
  final Color color;
  final Color? backgroundColor;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 40,
        height: 40,
        child: IconButton(
          tooltip: tooltip,
          onPressed: onPressed,
          icon: Icon(icon, size: 19),
          style: IconButton.styleFrom(
            foregroundColor: color,
            disabledForegroundColor: const Color(0xFF9CA3AF),
            backgroundColor: backgroundColor,
            disabledBackgroundColor: const Color(0xFFF1F3F5),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          ),
        ),
      );
}

class _OrderThumbnail extends StatelessWidget {
  const _OrderThumbnail({required this.imageUrl});
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    const fallback = ColoredBox(
      color: Color(0xFFF0F3F6),
      child: Center(
          child: Icon(Icons.inventory_2_outlined,
              color: Color(0xFF64707D), size: 22)),
    );
    return SizedBox(
      width: 48,
      height: 48,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: imageUrl == null || imageUrl!.isEmpty
            ? fallback
            : Image.network(imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, error, stackTrace) => fallback,
                loadingBuilder: (_, child, progress) =>
                    progress == null ? child : fallback),
      ),
    );
  }
}
