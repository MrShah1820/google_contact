import 'package:flutter/material.dart';
import '../providers/contact_provider.dart';
import '../widgets/contact_list_tab.dart';
import 'contact_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late ContactProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = ContactProvider()..loadContacts();
  }

  @override
  Widget build(BuildContext context) {
    return ContactProviderScope(
      notifier: _provider,
      child: Scaffold(
        body: ListenableBuilder(
          listenable: _provider,
          builder: (context, _) {
            if (_provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return IndexedStack(
              index: _currentIndex,
              children: const [
                ContactListTab(showFavoritesOnly: false),
                ContactListTab(showFavoritesOnly: true),
              ],
            );
          },
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Contacts',
            ),
            NavigationDestination(
              icon: Icon(Icons.star_outline),
              selectedIcon: Icon(Icons.star),
              label: 'Favorites',
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _navigateToForm(context),
          icon: const Icon(Icons.add),
          label: const Text('Create contact'),
        ),
      ),
    );
  }

  void _navigateToForm(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ContactFormScreen(
          onSave: (contact) => _provider.addContact(contact),
        ),
      ),
    );
  }
}