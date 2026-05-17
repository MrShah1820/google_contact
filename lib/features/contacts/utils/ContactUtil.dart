import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactUtil {
  // Static method to make a call
  static Future<void> makeCall(BuildContext context, String phoneNumber) async {
    debugPrint('phoneNumber $phoneNumber');
    //final cleanNumber = phoneNumber.replaceAll('%20', '').replaceAll(RegExp(r'[^\d+]'), '');
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber.trim());

    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not launch dialer')),
      );
    }
  }

  // Static method to send an SMS
  static Future<void> sendSms(BuildContext context, String phoneNumber) async {
    final cleanNumber = phoneNumber.replaceAll('%20', '').replaceAll(RegExp(r'[^\d+]'), '');
    final Uri launchUri = Uri(scheme: 'sms', path: cleanNumber);

    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not launch messaging app')),
      );
    }
  }
}