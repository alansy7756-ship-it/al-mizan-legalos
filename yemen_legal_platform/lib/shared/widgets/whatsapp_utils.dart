import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class WhatsAppUtils {
  static Future<void> openChat({
    required String phone,
    String? message,
  }) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final text = message != null ? Uri.encodeComponent(message) : '';
    final url = 'https://wa.me/$cleanPhone${text.isNotEmpty ? '?text=$text' : ''}';

    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  static Widget whatsAppButton({
    required String phone,
    String? message,
    String? label,
  }) {
    return ElevatedButton.icon(
      onPressed: () => openChat(phone: phone, message: message),
      icon: const Icon(Icons.chat, size: 18),
      label: Text(label ?? 'واتساب'),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF25D366),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  static Widget whatsAppIconButton({
    required String phone,
    String? message,
  }) {
    return IconButton(
      onPressed: () => openChat(phone: phone, message: message),
      icon: const Icon(Icons.chat, color: Color(0xFF25D366)),
      tooltip: 'واتساب',
    );
  }
}
