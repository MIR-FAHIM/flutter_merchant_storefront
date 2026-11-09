import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({
    super.key,
    required this.status,
    this.isCompact = false,
    this.isLight = false,
  });

  final String status;
  final bool isCompact;
  final bool isLight;

  @override
  Widget build(BuildContext context) {
    final statusStyle = styleFor(status, isLight: isLight);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 8 : 10,
        vertical: isCompact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: statusStyle.backgroundColor,
        borderRadius: BorderRadius.circular(isLight ? 6 : 20),
        border: Border.all(
          color: statusStyle.borderColor,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            statusStyle.icon,
            size: isCompact ? 11 : 13,
            color: statusStyle.color,
          ),
          const SizedBox(width: 5),
          Flexible(
              child: Text(
            _formatStatusText(status),
            style: TextStyle(
              color: statusStyle.color,
              fontSize: isCompact ? 10.5 : 11.5,
              fontWeight: FontWeight.w700,
            ),
          )),
        ],
      ),
    );
  }

  static String _formatStatusText(String raw) {
    if (raw.trim().isEmpty) return 'N/A';
    final cleaned =
        raw.replaceAll('_', ' ').replaceAll('-', ' ').trim().toLowerCase();
    final key = cleaned == 'canceled' ? 'cancelled' : cleaned;
    final translated = 'orderCard.status.$key'.tr;
    return translated != 'orderCard.status.$key'
        ? translated
        : cleaned.substring(0, 1).toUpperCase() + cleaned.substring(1);
  }

  static OrderStatusStyle styleFor(String status, {bool isLight = false}) {
    final style = _getStatusStyle(status);
    if (!isLight) return style;
    final text =
        status.trim().toLowerCase().replaceAll('_', ' ').replaceAll('-', ' ');
    final color = switch (text) {
      'pending' || 'unpaid' => const Color(0xFF995B00),
      'confirmed' ||
      'accepted' ||
      'processing' ||
      'packed' =>
        const Color(0xFF2456AD),
      'picked up' ||
      'on the way' ||
      'shipped' ||
      'out for delivery' =>
        const Color(0xFF067589),
      'completed' || 'delivered' || 'paid' => const Color(0xFF167044),
      'cancelled' || 'canceled' || 'failed' => const Color(0xFFB32936),
      'refunded' || 'returned' => const Color(0xFF9C356C),
      _ => const Color(0xFF5A626C),
    };
    return OrderStatusStyle(
        color: color,
        backgroundColor:
            Color.alphaBlend(color.withValues(alpha: 0.09), Colors.white),
        borderColor: color.withValues(alpha: 0.2),
        icon: style.icon);
  }

  static OrderStatusStyle _getStatusStyle(String status) {
    final text =
        status.trim().toLowerCase().replaceAll('_', ' ').replaceAll('-', ' ');

    if (text == 'pending' || text == 'unpaid') {
      return const OrderStatusStyle(
        color: Color(0xFFF59E0B),
        backgroundColor: Color(0x26F59E0B),
        borderColor: Color(0x40F59E0B),
        icon: Icons.schedule_rounded,
      );
    } else if (text == 'confirmed' ||
        text == 'accepted' ||
        text == 'processing' ||
        text == 'packed') {
      return const OrderStatusStyle(
        color: Color(0xFF3B82F6),
        backgroundColor: Color(0x263B82F6),
        borderColor: Color(0x403B82F6),
        icon: Icons.sync_rounded,
      );
    } else if (text == 'picked up' ||
        text == 'on the way' ||
        text == 'shipped' ||
        text == 'out for delivery') {
      return const OrderStatusStyle(
        color: Color(0xFF06B6D4),
        backgroundColor: Color(0x2606B6D4),
        borderColor: Color(0x4006B6D4),
        icon: Icons.local_shipping_rounded,
      );
    } else if (text == 'completed' || text == 'delivered' || text == 'paid') {
      return const OrderStatusStyle(
        color: Color(0xFF10B981),
        backgroundColor: Color(0x2610B981),
        borderColor: Color(0x4010B981),
        icon: Icons.check_circle_rounded,
      );
    } else if (text == 'cancelled' || text == 'canceled' || text == 'failed') {
      return const OrderStatusStyle(
        color: Color(0xFFEF4444),
        backgroundColor: Color(0x26EF4444),
        borderColor: Color(0x40EF4444),
        icon: Icons.cancel_rounded,
      );
    } else if (text == 'refunded' || text == 'returned') {
      return const OrderStatusStyle(
        color: Color(0xFF8B5CF6),
        backgroundColor: Color(0x268B5CF6),
        borderColor: Color(0x408B5CF6),
        icon: Icons.replay_rounded,
      );
    }

    return const OrderStatusStyle(
      color: Color(0xFF9CA3AF),
      backgroundColor: Color(0x269CA3AF),
      borderColor: Color(0x409CA3AF),
      icon: Icons.info_outline_rounded,
    );
  }
}

class OrderStatusStyle {
  const OrderStatusStyle({
    required this.color,
    required this.backgroundColor,
    required this.borderColor,
    required this.icon,
  });

  final Color color;
  final Color backgroundColor;
  final Color borderColor;
  final IconData icon;
}
