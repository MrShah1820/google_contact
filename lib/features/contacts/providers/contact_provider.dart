import 'package:flutter/material.dart';
import '../models/contact_model.dart';
import '../../../core/database/database_helper.dart';

class ContactProvider extends ChangeNotifier {
  List<Contact> _contacts = [];
  bool _isLoading = false;

  List<Contact> get contacts => _contacts;
  List<Contact> get favoriteContacts => _contacts.where((c) => c.isFavorite).toList();
  bool get isLoading => _isLoading;

  Future<void> loadContacts() async {
    _isLoading = true;
    notifyListeners();
    _contacts = await DatabaseHelper.instance.readAllContacts();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addContact(Contact contact) async {
    await DatabaseHelper.instance.insertContact(contact);
    await loadContacts();
  }

  Future<void> updateContact(Contact contact) async {
    await DatabaseHelper.instance.updateContact(contact);
    await loadContacts();
  }

  Future<void> deleteContact(int id) async {
    await DatabaseHelper.instance.deleteContact(id);
    await loadContacts();
  }

  Future<void> toggleFavorite(Contact contact) async {
    final updatedContact = contact.copyWith(isFavorite: !contact.isFavorite);
    await DatabaseHelper.instance.updateContact(updatedContact);
    await loadContacts();
  }
}

// Global Inherited Widget state helper mapped for the separated architecture
class ContactProviderScope extends InheritedNotifier<ContactProvider> {
  const ContactProviderScope({
    super.key,
    required super.notifier,
    required super.child,
  });

  static ContactProvider of(BuildContext context) {
    // return context.dependsOnInheritedWidgetOfExactType<ContactProviderScope>()!.notifier!;
    return context.dependOnInheritedWidgetOfExactType<ContactProviderScope>()!.notifier!;
  }
}