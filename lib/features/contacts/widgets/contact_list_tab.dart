import 'package:flutter/material.dart';
import 'package:google_contact/features/contacts/utils/ContactUtil.dart';
import 'package:google_contact/features/contacts/utils/ContactUtil.dart';
import '../providers/contact_provider.dart';
import '../screens/contact_details_screen.dart';

class ContactListTab extends StatelessWidget {
  final bool showFavoritesOnly;

  const ContactListTab({super.key, required this.showFavoritesOnly});

  @override
  Widget build(BuildContext context) {
    final provider = ContactProviderScope.of(context);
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
          // delegate: SliverChildBuilderWithAnchor(
          delegate: SliverChildBuilderDelegate(
                (context, index) {
              final contact = list[index];
              return Dismissible(
                key: ValueKey(contact.id),
                // Swipe Right (startToEnd) -> SMS Background
                background: Container(
                  color: Colors.green.shade400,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: const Row(
                    children: [
                      Icon(Icons.message, color: Colors.white),
                      SizedBox(width: 8),
                      Text('Text', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                // Swipe Left (endToStart) -> Call Background
                secondaryBackground: Container(
                  color: Colors.blue.shade400,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('Call', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      SizedBox(width: 8),
                      Icon(Icons.phone, color: Colors.white),
                    ],
                  ),
                ),
                // Trigger action but do not dismiss the item
                  confirmDismiss: (direction) async {
                    if (direction == DismissDirection.startToEnd) {
                      // Use Utils class here
                      await ContactUtil.sendSms(context, contact.phone);
                    } else if (direction == DismissDirection.endToStart) {
                      // Use Utils class here
                      await ContactUtil.makeCall(context, contact.phone);
                    }
                    return false;
                  },
                child: ListTile(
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
                ),
              );
            },
            childCount: list.length,
          ),
        ),
      ],
    );

    /*return CustomScrollView(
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
    );*/
  }
}