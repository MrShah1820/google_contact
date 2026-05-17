class Contact {
  final int? id;
  final String name;
  final String phone;
  final String email;
  final String company;
  final bool isFavorite;

  Contact({
    this.id,
    required this.name,
    required this.phone,
    required this.email,
    this.company = '',
    this.isFavorite = false,
  });

  // Convert a Contact into a Map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'company': company,
      'isFavorite': isFavorite ? 1 : 0,
    };
  }

  // Convert a Map into a Contact.
  factory Contact.fromMap(Map<String, dynamic> map) {
    return Contact(
      id: map['id'] as int?,
      name: map['name'] as String,
      phone: map['phone'] as String,
      email: map['email'] as String,
      company: map['company'] as String? ?? '',
      isFavorite: (map['isFavorite'] as int) == 1,
    );
  }

  Contact copyWith({
    int? id,
    String? name,
    String? phone,
    String? email,
    String? company,
    bool? isFavorite,
  }) {
    return Contact(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      company: company ?? this.company,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}