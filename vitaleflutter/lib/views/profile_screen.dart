import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../app/app_routes.dart';
import '../app/vitale_theme.dart';
import '../controllers/auth_controller.dart';
import '../models/patient_profile.dart';
import '../models/triage_result.dart';
import '../repositories/assessment_repository.dart';
import '../repositories/user_profile_repository.dart';
import 'widgets/tutorial_footer_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({required this.profile, super.key});

  final PatientProfile profile;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authController = AuthController();
  final _profileRepository = UserProfileRepository();
  final _assessmentRepository = AssessmentRepository();
  final _formKey = GlobalKey<FormState>();
  late PatientProfile _profile;
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _cepController;
  late Future<List<TriageResult>> _historyFuture;
  bool _isEditing = false;
  bool _isSavingProfile = false;
  bool _isSavingContacts = false;
  bool _isNavigatingBack = false;

  String? get _uid => _authController.currentUser?.uid;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    _nameController = TextEditingController(text: _profile.name);
    _ageController = TextEditingController(
      text: _profile.age?.toString() ?? '',
    );
    _cepController = TextEditingController(text: _profile.cep ?? '');
    _historyFuture = _assessmentRepository.fetchRecent(_profile);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _cepController.dispose();
    super.dispose();
  }

  Future<void> _savePersonalDetails() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final uid = _uid;
    if (uid == null) {
      _showMessage('Sua sessão expirou. Entre novamente para salvar o perfil.');
      return;
    }

    final ageText = _ageController.text.trim();
    final age = ageText.isEmpty ? null : int.parse(ageText);
    setState(() => _isSavingProfile = true);
    try {
      await _profileRepository.updatePersonalDetails(
        uid,
        name: _nameController.text,
        age: age,
        cep: _cepController.text,
        email: _profile.email.isNotEmpty
            ? _profile.email
            : (_authController.currentUser?.email ?? ''),
        emergencyContacts: _profile.emergencyContacts,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _profile = _profile.copyWith(
          name: _nameController.text.trim(),
          age: age,
          clearAge: age == null,
          cep: _cepController.text.trim(),
        );
        _isEditing = false;
        _historyFuture = _assessmentRepository.fetchRecent(_profile);
      });
      _showMessage('Dados pessoais atualizados.');
    } on FirebaseException catch (error) {
      _showMessage('Não foi possível salvar o perfil (${error.code}).');
    } on StateError catch (error) {
      _showMessage(error.message);
    } on FormatException catch (error) {
      _showMessage(error.message);
    } finally {
      if (mounted) {
        setState(() => _isSavingProfile = false);
      }
    }
  }

  Future<void> _editContact([EmergencyContact? existing]) async {
    final contact = await showDialog<EmergencyContact>(
      context: context,
      builder: (_) => _EmergencyContactDialog(
        contact: existing,
        makePrimary: _profile.emergencyContacts.isEmpty,
      ),
    );
    if (contact == null || !mounted) {
      return;
    }

    final contacts = [..._profile.emergencyContacts];
    final existingIndex = contacts.indexWhere((item) => item.id == contact.id);
    if (contact.isPrimary) {
      for (var index = 0; index < contacts.length; index++) {
        contacts[index] = contacts[index].copyWith(isPrimary: false);
      }
    }
    if (existingIndex < 0) {
      contacts.add(contact);
    } else {
      contacts[existingIndex] = contact;
    }
    await _saveContacts(contacts);
  }

  Future<void> _setPrimary(EmergencyContact selected) async {
    final contacts = _profile.emergencyContacts
        .map(
          (contact) => contact.copyWith(isPrimary: contact.id == selected.id),
        )
        .toList();
    await _saveContacts(contacts);
  }

  Future<void> _deleteContact(EmergencyContact selected) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover contato?'),
        content: Text('Deseja remover ${selected.name} do seu perfil?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }

    final contacts = _profile.emergencyContacts
        .where((contact) => contact.id != selected.id)
        .toList();
    if (selected.isPrimary && contacts.isNotEmpty) {
      contacts[0] = contacts[0].copyWith(isPrimary: true);
    }
    await _saveContacts(contacts);
  }

  Future<void> _saveContacts(List<EmergencyContact> contacts) async {
    final uid = _uid;
    if (uid == null) {
      _showMessage('Sua sessão expirou. Entre novamente para salvar contatos.');
      return;
    }
    var primaryAssigned = false;
    final normalizedContacts = contacts.map((contact) {
      final isPrimary = !primaryAssigned && contact.isPrimary;
      if (isPrimary) {
        primaryAssigned = true;
      }
      return contact.copyWith(isPrimary: isPrimary);
    }).toList();
    if (normalizedContacts.isNotEmpty && !primaryAssigned) {
      normalizedContacts[0] = normalizedContacts[0].copyWith(isPrimary: true);
    }

    setState(() => _isSavingContacts = true);
    try {
      await _profileRepository.saveEmergencyContacts(
        uid,
        normalizedContacts,
        fallbackName: _profile.name,
        fallbackEmail: _profile.email.isNotEmpty
            ? _profile.email
            : (_authController.currentUser?.email ?? ''),
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _profile = _profile.copyWith(emergencyContacts: normalizedContacts);
      });
      _showMessage('Contatos de emergência atualizados.');
    } on FirebaseException catch (error) {
      _showMessage('Não foi possível salvar os contatos (${error.code}).');
    } on StateError catch (error) {
      _showMessage(error.message);
    } on FormatException catch (error) {
      _showMessage(error.message);
    } finally {
      if (mounted) {
        setState(() => _isSavingContacts = false);
      }
    }
  }

  Future<void> _signOut() async {
    try {
      await _authController.signOut();
      if (!mounted) {
        return;
      }
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (route) => false,
      );
    } on FirebaseAuthException catch (error) {
      _showMessage(authErrorMessage(error));
    }
  }

  Future<void> _goBack() async {
    if (_isNavigatingBack) {
      return;
    }
    setState(() => _isNavigatingBack = true);
    final didPop = await Navigator.maybePop(context, _profile);
    if (!didPop && mounted) {
      setState(() => _isNavigatingBack = false);
    }
  }

  void _openEvaluation(TriageResult result) {
    Navigator.pushNamed(
      context,
      AppRoutes.recommendations,
      arguments: result.copyWith(profile: _profile),
    );
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<PatientProfile>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          return;
        }
        Navigator.of(context).pop(_profile);
      },
      child: Scaffold(
      appBar: AppBar(
        title: const Text('Meu perfil'),
        automaticallyImplyLeading: false,
        leading: Navigator.canPop(context)
            ? IconButton(
                tooltip: 'Voltar',
                onPressed: _isNavigatingBack ? null : _goBack,
                icon: const Icon(Icons.arrow_back),
              )
            : null,
        actions: [
          IconButton(
            tooltip: 'Sair da conta',
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text(
            'Seus dados e contatos de confiança',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const Text(
            'Mantenha suas informações atualizadas para facilitar o acesso às orientações.',
            style: TextStyle(color: Color(0xFF625D59), height: 1.4),
          ),
          const SizedBox(height: 18),
          _buildPersonalDetailsCard(),
          const SizedBox(height: 16),
          _buildContactsCard(),
          const SizedBox(height: 16),
          _buildHistoryCard(),
          const TutorialFooterButton(),
        ],
      ),
      ),
    );
  }

  Widget _buildPersonalDetailsCard() => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Dados pessoais',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ),
                TextButton.icon(
                  onPressed: _isSavingProfile
                      ? null
                      : () => setState(() {
                          if (_isEditing) {
                            _nameController.text = _profile.name;
                            _ageController.text =
                                _profile.age?.toString() ?? '';
                            _cepController.text = _profile.cep ?? '';
                            _formKey.currentState?.reset();
                          }
                          _isEditing = !_isEditing;
                        }),
                  icon: Icon(_isEditing ? Icons.close : Icons.edit_outlined),
                  label: Text(_isEditing ? 'Cancelar' : 'Editar'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameController,
              enabled: _isEditing,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nome completo'),
              validator: (value) => (value?.trim().length ?? 0) < 3
                  ? 'Digite seu nome completo.'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: _profile.email,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'E-mail',
                helperText: 'O e-mail da conta não pode ser alterado aqui.',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ageController,
              enabled: _isEditing,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(3),
              ],
              decoration: const InputDecoration(labelText: 'Idade (opcional)'),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) {
                  return null;
                }
                final age = int.tryParse(text);
                return age == null || age < 1 || age > 125
                    ? 'Informe uma idade entre 1 e 125 anos.'
                    : null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _cepController,
              enabled: _isEditing,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(8),
              ],
              decoration: const InputDecoration(labelText: 'CEP (opcional)'),
              validator: (value) {
                final text = value?.trim() ?? '';
                return text.isNotEmpty && text.length != 8
                    ? 'O CEP deve conter 8 números.'
                    : null;
              },
            ),
            if (_isEditing) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _isSavingProfile ? null : _savePersonalDetails,
                child: Text(_isSavingProfile ? 'Salvando...' : 'Salvar dados'),
              ),
            ],
          ],
        ),
      ),
    ),
  );

  Widget _buildContactsCard() => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Contatos de emergência',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
              IconButton(
                tooltip: 'Adicionar contato',
                onPressed: _isSavingContacts ? null : () => _editContact(),
                icon: const Icon(Icons.person_add_alt_1),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Escolha um contato principal. Os contatos ficam associados somente à sua conta.',
            style: TextStyle(color: Color(0xFF625D59), height: 1.4),
          ),
          const SizedBox(height: 12),
          if (_profile.emergencyContacts.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Text('Nenhum contato cadastrado.'),
            )
          else
            ..._profile.emergencyContacts.map(
              (contact) => _EmergencyContactTile(
                contact: contact,
                isBusy: _isSavingContacts,
                onEdit: () => _editContact(contact),
                onDelete: () => _deleteContact(contact),
                onSetPrimary: () => _setPrimary(contact),
              ),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _isSavingContacts ? null : () => _editContact(),
            icon: const Icon(Icons.add),
            label: const Text('Adicionar contato'),
          ),
        ],
      ),
    ),
  );

  Widget _buildHistoryCard() => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Últimas triagens',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text(
            'Histórico compartilhado com a versão Web.',
            style: TextStyle(color: Color(0xFF625D59)),
          ),
          const SizedBox(height: 12),
          FutureBuilder<List<TriageResult>>(
            future: _historyFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              if (snapshot.hasError) {
                return Text(
                  'Não foi possível carregar o histórico. Verifique a conexão e tente novamente.',
                  style: const TextStyle(color: Color(0xFFB42318)),
                );
              }
              final history = snapshot.data ?? const <TriageResult>[];
              if (history.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Text('Você ainda não possui triagens salvas.'),
                );
              }
              return Column(
                children: history
                    .map(
                      (result) => _EvaluationTile(
                        result: result,
                        onTap: () => _openEvaluation(result),
                      ),
                    )
                    .toList(growable: false),
              );
            },
          ),
        ],
      ),
    ),
  );
}

class _EmergencyContactTile extends StatelessWidget {
  const _EmergencyContactTile({
    required this.contact,
    required this.isBusy,
    required this.onEdit,
    required this.onDelete,
    required this.onSetPrimary,
  });

  final EmergencyContact contact;
  final bool isBusy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onSetPrimary;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: contact.isPrimary
          ? const Color(0xFFE5F6F3)
          : const Color(0xFFF8F6F4),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: contact.isPrimary
            ? const Color(0xFF99D9D0)
            : const Color(0xFFE7E2DE),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                contact.name,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            if (contact.isPrimary)
              const Chip(
                label: Text('Principal'),
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
        Text(
          '${contact.relationship} · ${contact.phone}',
          style: const TextStyle(color: Color(0xFF625D59)),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 4,
          children: [
            if (!contact.isPrimary)
              TextButton(
                onPressed: isBusy ? null : onSetPrimary,
                child: const Text('Definir principal'),
              ),
            TextButton(
              onPressed: isBusy ? null : onEdit,
              child: const Text('Editar'),
            ),
            TextButton(
              onPressed: isBusy ? null : onDelete,
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Remover'),
            ),
          ],
        ),
      ],
    ),
  );
}

class _EvaluationTile extends StatelessWidget {
  const _EvaluationTile({required this.result, required this.onTap});

  final TriageResult result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = result.recordedAt;
    final dateLabel = date == null
        ? 'Data indisponível'
        : '${date.toLocal().day.toString().padLeft(2, '0')}/'
              '${date.toLocal().month.toString().padLeft(2, '0')}/'
              '${date.toLocal().year}';
    final symptomLabel = result.selectedSymptoms
        .take(2)
        .map((symptom) => symptom.name)
        .join(', ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: result.isEmergency
            ? const Color(0xFFFFE8E5)
            : const Color(0xFFD8F4F0),
        child: Icon(
          result.isEmergency
              ? Icons.warning_amber_rounded
              : Icons.health_and_safety_outlined,
          color: result.isEmergency
              ? const Color(0xFFB42318)
              : VitaleTheme.primary,
        ),
      ),
      title: Text(
        '$dateLabel · ${result.severity.label}',
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        symptomLabel.isEmpty ? 'Sem sintomas registrados' : symptomLabel,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

class _EmergencyContactDialog extends StatefulWidget {
  const _EmergencyContactDialog({
    required this.contact,
    required this.makePrimary,
  });

  final EmergencyContact? contact;
  final bool makePrimary;

  @override
  State<_EmergencyContactDialog> createState() =>
      _EmergencyContactDialogState();
}

class _EmergencyContactDialogState extends State<_EmergencyContactDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late String _relationship;
  late bool _isPrimary;

  static const _relationships = [
    'Filho(a)',
    'Cônjuge / Companheiro(a)',
    'Cuidador(a)',
    'Irmão(ã)',
    'Pai / Mãe',
    'Outro',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.contact?.name ?? '');
    _phoneController = TextEditingController(text: widget.contact?.phone ?? '');
    _relationship = _normalizeRelationship(widget.contact?.relationship);
    _isPrimary = widget.contact?.isPrimary ?? widget.makePrimary;
  }

  String _normalizeRelationship(String? value) {
    switch (value) {
      case 'Filha(o)':
        return 'Filho(a)';
      case 'Cônjuge':
        return 'Cônjuge / Companheiro(a)';
      case 'Irmã(o)':
        return 'Irmão(ã)';
      case 'Amiga(o)':
        return 'Outro';
    }
    return value != null && _relationships.contains(value)
        ? value
        : _relationships.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final previous = widget.contact;
    final id =
        previous?.id ?? 'contato_${DateTime.now().microsecondsSinceEpoch}';
    Navigator.pop(
      context,
      EmergencyContact(
        id: id,
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        relationship: _relationship,
        isPrimary: _isPrimary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.contact == null ? 'Adicionar contato' : 'Editar contato',
    ),
    content: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nome'),
              validator: (value) => (value?.trim().length ?? 0) < 2
                  ? 'Informe o nome do contato.'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s()-]')),
                LengthLimitingTextInputFormatter(15),
              ],
              decoration: const InputDecoration(
                labelText: 'Telefone com DDD',
                hintText: '(11) 98765-4321',
              ),
              validator: (value) {
                final digits = value?.replaceAll(RegExp(r'\D'), '') ?? '';
                return digits.length < 10 || digits.length > 11
                    ? 'Informe um telefone válido com DDD.'
                    : null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _relationship,
              decoration: const InputDecoration(labelText: 'Vínculo'),
              items: _relationships
                  .map(
                    (relationship) => DropdownMenuItem(
                      value: relationship,
                      child: Text(relationship),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _relationship = value);
                }
              },
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _isPrimary,
              title: const Text('Contato principal'),
              onChanged: (value) => setState(() => _isPrimary = value ?? false),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Salvar')),
    ],
  );
}
