class EmergencyContact {
  const EmergencyContact({
    required this.id,
    required this.name,
    required this.phone,
    required this.relationship,
    this.isPrimary = false,
  });

  final String id;
  final String name;
  final String phone;
  final String relationship;
  final bool isPrimary;

  Map<String, dynamic> toFirestore() => {
    'id': id,
    'nome': name,
    'telefone': phone,
    'parentesco': relationship,
    'principal': isPrimary,
  };

  EmergencyContact copyWith({
    String? id,
    String? name,
    String? phone,
    String? relationship,
    bool? isPrimary,
  }) => EmergencyContact(
    id: id ?? this.id,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    relationship: relationship ?? this.relationship,
    isPrimary: isPrimary ?? this.isPrimary,
  );

  factory EmergencyContact.fromFirestore(
    Map<String, dynamic> data, {
    required String fallbackId,
  }) {
    final name = data['nome'] ?? data['name'];
    final phone = data['telefone'] ?? data['phone'];
    final relationship = data['parentesco'] ?? data['relationship'];
    if (name is! String || phone is! String || relationship is! String) {
      throw const FormatException('Contato de emergência inválido.');
    }

    final id = data['id'];
    return EmergencyContact(
      id: id is String && id.isNotEmpty ? id : fallbackId,
      name: name,
      phone: phone,
      relationship: relationship,
      isPrimary: data['principal'] == true,
    );
  }
}

class PatientProfile {
  const PatientProfile({
    required this.name,
    this.email = '',
    this.age,
    this.cpf,
    this.cep,
    this.emergencyContacts = const [],
  });

  final String name;
  final String email;
  final int? age;
  final String? cpf;
  final String? cep;
  final List<EmergencyContact> emergencyContacts;

  EmergencyContact? get primaryEmergencyContact {
    for (final contact in emergencyContacts) {
      if (contact.isPrimary) {
        return contact;
      }
    }
    return emergencyContacts.isEmpty ? null : emergencyContacts.first;
  }

  String get emergencyContactName => primaryEmergencyContact?.name ?? '';
  String get emergencyPhone => primaryEmergencyContact?.phone ?? '';
  String get relationship => primaryEmergencyContact?.relationship ?? '';

  Map<String, dynamic> toFirestore({String? email}) => {
    'nome': name,
    'email': email ?? this.email,
    'contatos_emergencia': emergencyContacts
        .map((contact) => contact.toFirestore())
        .toList(growable: false),
    if (age != null) 'idade': age,
    if (cpf != null && cpf!.isNotEmpty) 'cpf': cpf,
    if (cep != null && cep!.isNotEmpty) 'cep': cep,
  };

  PatientProfile copyWith({
    String? name,
    String? email,
    int? age,
    bool clearAge = false,
    String? cpf,
    String? cep,
    List<EmergencyContact>? emergencyContacts,
  }) => PatientProfile(
    name: name ?? this.name,
    email: email ?? this.email,
    age: clearAge ? null : age ?? this.age,
    cpf: cpf ?? this.cpf,
    cep: cep ?? this.cep,
    emergencyContacts: emergencyContacts ?? this.emergencyContacts,
  );

  factory PatientProfile.fromFirestore(
    Map<String, dynamic> data, {
    String fallbackEmail = '',
  }) {
    final name = data['nome'] ?? data['name'];
    if (name is! String) {
      throw const FormatException('Perfil do usuário inválido no Firestore.');
    }

    final contacts = <EmergencyContact>[];
    final contactsData = data['contatos_emergencia'];
    if (contactsData is List) {
      for (var index = 0; index < contactsData.length; index++) {
        final item = contactsData[index];
        if (item is! Map) {
          throw const FormatException('Contato de emergência inválido.');
        }
        contacts.add(
          EmergencyContact.fromFirestore(
            Map<String, dynamic>.from(item),
            fallbackId: 'contato_$index',
          ),
        );
      }
    } else if (contactsData != null) {
      throw const FormatException('Lista de contatos inválida.');
    }

    if (contacts.isEmpty) {
      final legacyContact = data['emergencyContact'];
      if (legacyContact is Map) {
        contacts.add(
          EmergencyContact.fromFirestore(
            Map<String, dynamic>.from(legacyContact),
            fallbackId: 'contato_legado',
          ).copyWith(isPrimary: true),
        );
      }
    }

    final ageValue = data['idade'];
    final age = ageValue is int
        ? ageValue
        : ageValue is String
        ? int.tryParse(ageValue)
        : null;
    final email = data['email'];
    final cpf = data['cpf'];
    final cep = data['cep'];

    return PatientProfile(
      name: name,
      email: email is String ? email : fallbackEmail,
      age: age,
      cpf: cpf is String ? cpf : null,
      cep: cep is String ? cep : null,
      emergencyContacts: List.unmodifiable(contacts),
    );
  }
}
