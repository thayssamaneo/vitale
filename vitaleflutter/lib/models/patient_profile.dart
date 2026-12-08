class PatientProfile {
  const PatientProfile({
    required this.name,
    required this.emergencyContactName,
    required this.emergencyPhone,
    required this.relationship,
  });

  final String name;
  final String emergencyContactName;
  final String emergencyPhone;
  final String relationship;

  Map<String, dynamic> toFirestore({required String email}) => {
    'nome': name,
    'email': email,
    'contatos_emergencia': [
      {
        'id': 'contato_principal_flutter',
        'nome': emergencyContactName,
        'telefone': emergencyPhone,
        'parentesco': relationship,
        'principal': true,
      },
    ],
  };

  factory PatientProfile.fromFirestore(Map<String, dynamic> data) {
    final name = data['nome'] ?? data['name'];
    if (name is! String) {
      throw const FormatException('Perfil do usuário inválido no Firestore.');
    }

    Map<String, dynamic>? contactData;
    final contacts = data['contatos_emergencia'];
    if (contacts is List) {
      for (final contact in contacts) {
        if (contact is Map) {
          contactData ??= Map<String, dynamic>.from(contact);
          if (contact['principal'] == true) {
            contactData = Map<String, dynamic>.from(contact);
            break;
          }
        }
      }
    }

    final legacyContact = data['emergencyContact'];
    if (contactData == null && legacyContact is Map) {
      contactData = Map<String, dynamic>.from(legacyContact);
    }

    final contactName = contactData?['nome'] ?? contactData?['name'];
    final phone = contactData?['telefone'] ?? contactData?['phone'];
    final relationship =
        contactData?['parentesco'] ?? contactData?['relationship'];
    if (contactName is! String ||
        phone is! String ||
        relationship is! String) {
      throw const FormatException('Contato de emergência inválido.');
    }

    return PatientProfile(
      name: name,
      emergencyContactName: contactName,
      emergencyPhone: phone,
      relationship: relationship,
    );
  }
}
