import '../models/patient_profile.dart';

class RegistrationController {
  String? validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Digite um e-mail válido.';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.length < 8) {
      return 'Use uma senha com pelo menos 8 caracteres.';
    }
    return null;
  }

  String? validateName(String? value) {
    if (value == null || value.trim().length < 3) {
      return 'Digite seu nome completo (pelo menos 3 letras).';
    }
    return null;
  }

  String? validateContactName(String? value) {
    if (value == null || value.trim().length < 2) {
      return 'Informe o nome do contato de emergência.';
    }
    return null;
  }

  String? validatePhone(String? value) {
    final digits = value?.replaceAll(RegExp(r'\D'), '') ?? '';
    if (digits.length < 10 || digits.length > 11) {
      return 'Digite um telefone válido com DDD.';
    }
    return null;
  }

  String? validateAge(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    final age = int.tryParse(trimmed);
    if (age == null || age < 1 || age > 125) {
      return 'Informe uma idade válida entre 1 e 125 anos.';
    }
    return null;
  }

  String? validateCpf(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    if (!_isValidCpf(trimmed)) {
      return 'Informe um CPF válido com 11 números.';
    }
    return null;
  }

  String? validateCep(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    final digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 8) {
      return 'O CEP deve conter 8 números.';
    }
    return null;
  }

  PatientProfile createProfile({
    required String name,
    required String email,
    required String emergencyContactName,
    required String emergencyPhone,
    required String relationship,
    String? age,
    String? cpf,
    String? cep,
  }) {
    return PatientProfile(
      name: name.trim(),
      email: email.trim(),
      age: int.tryParse(age?.trim() ?? ''),
      cpf: cpf?.trim().isEmpty ?? true ? null : cpf!.trim(),
      cep: cep?.trim().isEmpty ?? true ? null : cep!.trim(),
      emergencyContacts: [
        EmergencyContact(
          id: 'contato_principal_flutter',
          name: emergencyContactName.trim(),
          phone: emergencyPhone.trim(),
          relationship: relationship,
          isPrimary: true,
        ),
      ],
    );
  }

  bool _isValidCpf(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 11 || RegExp(r'^(\d)\1{10}$').hasMatch(digits)) {
      return false;
    }

    var sum = 0;
    for (var index = 0; index < 9; index++) {
      sum += int.parse(digits[index]) * (10 - index);
    }
    var remainder = (sum * 10) % 11;
    if (remainder == 10) {
      remainder = 0;
    }
    if (remainder != int.parse(digits[9])) {
      return false;
    }

    sum = 0;
    for (var index = 0; index < 10; index++) {
      sum += int.parse(digits[index]) * (11 - index);
    }
    remainder = (sum * 10) % 11;
    if (remainder == 10) {
      remainder = 0;
    }
    return remainder == int.parse(digits[10]);
  }
}
