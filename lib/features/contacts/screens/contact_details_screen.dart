import 'package:flutter/material.dart';
import 'package:google_contact/features/contacts/utils/ContactUtil.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/contact_model.dart';
import '../providers/contact_provider.dart';
import '../widgets/action_card.dart';
import 'contact_form_screen.dart';

class ContactDetailsScreen extends StatelessWidget {
  final Contact contact;
  final ContactProvider provider;

  const ContactDetailsScreen({
    super.key,
    required this.contact,
    required this.provider,
  });

  /*Future<void> _sendSms(BuildContext context, String phoneNumber) async {
    // Clean the number: remove spaces and URL encoded characters
    final cleanNumber = phoneNumber
        .replaceAll('%20', '')
        .replaceAll(RegExp(r'[^\d+]'), '');

    // Use the 'sms' scheme instead of 'tel'
    final Uri launchUri = Uri(scheme: 'sms', path: cleanNumber);

    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch messaging app')),
        );
      }
    }
  }

  Future<void> _makeCall(BuildContext context, String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not launch dialer')),
      );
    }
  }*/

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete contact?'),
        content: const Text('This contact will be permanently removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              provider.deleteContact(contact.id!);
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: Icon(
              contact.isFavorite ? Icons.star : Icons.star_border,
              color: contact.isFavorite ? Colors.amber : null,
            ),
            onPressed: () => provider.toggleFavorite(contact),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ContactFormScreen(
                    contact: contact,
                    onSave: (updatedContact) => provider.updateContact(updatedContact),
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 24),
            CircleAvatar(
              radius: 50,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Text(
                contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '?',
                style: TextStyle(
                  fontSize: 40,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(contact.name, style: Theme.of(context).textTheme.headlineMedium),
            if (contact.company.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                contact.company,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
            ],
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ActionCard(
                  icon: Icons.phone,
                  label: 'Call',
                  onTap: () => ContactUtil.makeCall(context, contact.phone),
                ),
                ActionCard(
                  icon: Icons.message_outlined,
                  label: 'Text',
                  onTap: () => ContactUtil.sendSms(context, contact.phone),//_sendSms(context, contact.phone), // Triggers the SMS app
                  //onTap: () {}, // Text logic could go here
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.phone_outlined),
              title: Text(contact.phone),
              subtitle: const Text('Mobile'),
            ),
            if (contact.email.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.email_outlined),
                title: Text(contact.email),
                subtitle: const Text('Email'),
              ),
          ],
        ),
      ),
    );
  }
}