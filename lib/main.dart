import 'package:flutter/material.dart';
import 'package:google_contact/features/contacts/screens/home_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'features/contacts/models/contact_model.dart';
import 'features/contacts/providers/contact_provider.dart';

void main() {
  //runApp(const MyApp());
  runApp(const GoogleContactsApp());
}

class GoogleContactsApp extends StatelessWidget {
  const GoogleContactsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Contacts',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blueAccent,
          brightness: Brightness.light,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

// Global Inherited Widget state helper to avoid third-party state manager boilerplate for the HR evaluation
/*class _ProviderState extends InheritedNotifier<ContactProvider> {
  const _ProviderState({
    required super.notifier,
    required super.child,
  });

  static ContactProvider of(BuildContext context) {
    //return context.dependsOnInheritedWidgetOfExactType<_ProviderState>()!.notifier!;
    return context.dependOnInheritedWidgetOfExactType<_ProviderState>()!.notifier!;
  }
}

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
    return _ProviderState(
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

class ContactListTab extends StatelessWidget {
  final bool showFavoritesOnly;

  const ContactListTab({super.key, required this.showFavoritesOnly});

  @override
  Widget build(BuildContext context) {
    final provider = _ProviderState.of(context);
    final list = showFavoritesOnly ? provider.favoriteContacts : provider.contacts;

    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              showFavoritesOnly ? Icons.star_outline : Icons.person_outline,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              showFavoritesOnly ? 'No favorite contacts yet' : 'No contacts yet',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      );
    }

    return CustomScrollView(
      slivers: [
        SliverAppBar.medium(
          title: Text(showFavoritesOnly ? 'Favorites' : 'Contacts'),
          scrolledUnderElevation: 2,
        ),
        SliverList(
          //delegate: SliverChildBuilderWithAnchor(
          delegate: SliverChildBuilderDelegate(
                (context, index) {
              final contact = list[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Text(
                    contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '?',
                    style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer),
                  ),
                ),
                title: Text(contact.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                subtitle: Text(contact.phone),
                trailing: IconButton(
                  icon: Icon(
                    contact.isFavorite ? Icons.star : Icons.star_border,
                    color: contact.isFavorite ? Colors.amber : null,
                  ),
                  onPressed: () => provider.toggleFavorite(contact),
                ),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ContactDetailsScreen(
                        contact: contact,
                        provider: provider,
                      ),
                    ),
                  );
                },
              );
            },
            childCount: list.length,
          ),
        ),
      ],
    );
  }
}

class ContactDetailsScreen extends StatelessWidget {
  final Contact contact;
  final ContactProvider provider;

  const ContactDetailsScreen({super.key, required this.contact, required this.provider});

  Future<void> _makeCall(BuildContext context, String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not launch dialer')),
      );
    }
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete contact?'),
        content: const Text('This contact will be permanently removed from your device.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              provider.deleteContact(contact.id!);
              Navigator.pop(ctx); // close dialog
              Navigator.pop(context); // back to main screen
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
            icon: Icon(contact.isFavorite ? Icons.star : Icons.star_border, color: contact.isFavorite ? Colors.amber : null),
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
                style: TextStyle(fontSize: 40, color: Theme.of(context).colorScheme.onPrimaryContainer),
              ),
            ),
            const SizedBox(height: 16),
            Text(contact.name, style: Theme.of(context).textTheme.headlineMedium),
            if (contact.company.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(contact.company, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Theme.of(context).colorScheme.outline)),
            ],
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ActionCard(
                  icon: Icons.phone,
                  label: 'Call',
                  onTap: () => _makeCall(context, contact.phone),
                ),
                _ActionCard(
                  icon: Icons.message_outlined,
                  label: 'Text',
                  onTap: () {},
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

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionCard({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          child: Column(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 8),
              Text(label, style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}

class ContactFormScreen extends StatefulWidget {
  final Contact? contact;
  final Function(Contact) onSave;

  const ContactFormScreen({super.key, this.contact, required this.onSave});

  @override
  State<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _companyController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.contact?.name ?? '');
    _phoneController = TextEditingController(text: widget.contact?.phone ?? '');
    _emailController = TextEditingController(text: widget.contact?.email ?? '');
    _companyController = TextEditingController(text: widget.contact?.company ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _companyController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final contact = Contact(
        id: widget.contact?.id,
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        company: _companyController.text.trim(),
        isFavorite: widget.contact?.isFavorite ?? false,
      );
      widget.onSave(contact);
      Navigator.pop(context);
      if (widget.contact != null) {
        Navigator.pop(context); // pop detail page if we are editing to refresh values cleanly
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.contact != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit contact' : 'Create contact'),
        actions: [
          TextButton(
            onPressed: _submit,
            child: const Text('Save', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.person_outline),
                  labelText: 'First name',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Name cannot be empty' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _companyController,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.business_outlined),
                  labelText: 'Company',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.phone_outlined),
                  labelText: 'Phone',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Phone number required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.email_outlined),
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}*/

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // TRY THIS: Try changing the color here to a specific color (to
        // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
        // change color while the other colors stay the same.
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        // Here we take the value from the MyHomePage object that was created by
        // the App.build method, and use it to set our appbar title.
        title: Text(widget.title),
      ),
      body: Center(
        // Center is a layout widget. It takes a single child and positions it
        // in the middle of the parent.
        child: Column(
          mainAxisAlignment: .center,
          children: [
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
