import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_routes.dart';
import '../app/vitale_theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/symptom_selection_controller.dart';
import '../models/clinical_catalog.dart';
import '../models/patient_profile.dart';
import '../models/symptom_area.dart';
import '../models/triage_result.dart';
import '../repositories/assessment_repository.dart';
import '../repositories/medical_catalog_repository.dart';
import 'widgets/body_diagram.dart';
import 'widgets/step_header.dart';
import 'widgets/tutorial_footer_button.dart';

class SymptomSelectionScreen extends StatefulWidget {
  const SymptomSelectionScreen({required this.profile, super.key});

  final PatientProfile profile;

  @override
  State<SymptomSelectionScreen> createState() =>
      _SymptomSelectionScreenState();
}

class _SymptomSelectionScreenState extends State<SymptomSelectionScreen> {
  final _controller = SymptomSelectionController();
  final _assessmentRepository = AssessmentRepository();
  final _catalogRepository = MedicalCatalogRepository();
  final _authController = AuthController();
  final _observationsController = TextEditingController();
  late PatientProfile _profile;
  ClinicalCatalog _catalog = ClinicalCatalog.seed;
  String? _catalogMessage;
  int _currentStep = 0;
  bool _showBack = false;
  bool _isLoadingCatalog = true;
  bool _isSavingAssessment = false;
  bool _isNavigatingBack = false;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    _loadCatalog();
  }

  @override
  void dispose() {
    _controller.dispose();
    _observationsController.dispose();
    super.dispose();
  }

  Future<void> _loadCatalog() async {
    try {
      final result = await _catalogRepository.fetch();
      if (!mounted) {
        return;
      }
      setState(() {
        _catalog = result.catalog;
        _catalogMessage = result.fallbackMessage;
        _isLoadingCatalog = false;
      });
    } finally {
      if (mounted && _isLoadingCatalog) {
        setState(() => _isLoadingCatalog = false);
      }
    }
  }

  void _goToSymptoms() {
    if (_controller.selectedAreas.isEmpty) {
      _showMessage('Escolha pelo menos uma parte do corpo.');
      return;
    }
    setState(() => _currentStep = 1);
  }

  void _goToRegions() {
    setState(() => _currentStep = 0);
  }

  Future<void> _finishTriage() async {
    if (_controller.selectedSymptoms.isEmpty) {
      _showMessage('Marque pelo menos um sintoma.');
      return;
    }
    final severity = _controller.severity;
    if (severity == null) {
      _showMessage('Escolha se o incômodo está leve, médio ou forte.');
      return;
    }

    var result = TriageResult(
      profile: _profile,
      selectedSymptoms: _controller.selectedSymptoms,
      severity: severity,
      observations: _observationsController.text.trim(),
    );

    setState(() => _isSavingAssessment = true);
    try {
      final id = await _assessmentRepository.save(result);
      result = result.copyWith(id: id, recordedAt: DateTime.now());
    } on FirebaseException catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(
        'Não foi possível salvar a triagem (${error.code}). '
        'Você ainda pode ver as orientações.',
      );
    } on StateError catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage('${error.message} A triagem não foi salva.');
    } finally {
      if (mounted) {
        setState(() => _isSavingAssessment = false);
      }
    }

    if (!mounted) {
      return;
    }
    Navigator.pushNamed(context, AppRoutes.recommendations, arguments: result);
  }

  Future<void> _openProfile() async {
    final updatedProfile = await Navigator.pushNamed(
      context,
      AppRoutes.profile,
      arguments: _profile,
    );
    if (updatedProfile is PatientProfile && mounted) {
      setState(() => _profile = updatedProfile);
    }
  }

  Future<void> _goBackToPreviousScreen() async {
    if (_isNavigatingBack) {
      return;
    }
    setState(() => _isNavigatingBack = true);
    final didPop = await Navigator.maybePop(context);
    if (!didPop && mounted) {
      setState(() => _isNavigatingBack = false);
    }
  }

  void _handleSystemBack(bool didPop, Object? result) {
    if (!didPop && _currentStep == 1) {
      setState(() => _currentStep = 0);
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

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: _currentStep == 0,
    onPopInvokedWithResult: _handleSystemBack,
    child: AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: const Text('Triagem rápida'),
        automaticallyImplyLeading: false,
        leading: _currentStep == 1
            ? IconButton(
                tooltip: 'Voltar ao passo 1',
                onPressed: _goToRegions,
                icon: const Icon(Icons.arrow_back),
              )
            : Navigator.canPop(context)
            ? IconButton(
                tooltip: 'Voltar',
                onPressed: _isNavigatingBack
                    ? null
                    : _goBackToPreviousScreen,
                icon: const Icon(Icons.arrow_back),
              )
            : null,
        actions: [
          IconButton(
            tooltip: 'Meu perfil e histórico',
            onPressed: _openProfile,
            icon: const Icon(Icons.account_circle_outlined),
          ),
          IconButton(
            tooltip: 'Sair da conta',
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                StepHeader(
                  step: _currentStep + 1,
                  title: _currentStep == 0
                      ? 'Onde você sente incômodo?'
                      : 'O que você está sentindo?',
                ),
                const SizedBox(height: 12),
                Text(
                  _currentStep == 0
                      ? 'Olá, ${_profile.name}. Escolha uma ou mais partes do corpo.'
                      : 'Marque os sintomas e escolha a intensidade.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: const Color(0xFF494541),
                    height: 1.4,
                  ),
                ),
                if (_catalogMessage != null) ...[
                  const SizedBox(height: 14),
                  _InfoBanner(message: _catalogMessage!),
                ],
                const SizedBox(height: 16),
                if (_currentStep == 0) _buildRegionStep()
                else _buildSymptomStep(),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const TutorialFooterButton(),
                  if (_currentStep == 0)
                    FilledButton.icon(
                      onPressed: _controller.selectedAreas.isEmpty
                          ? null
                          : _goToSymptoms,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Próximo'),
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _goToRegions,
                            icon: const Icon(Icons.arrow_back),
                            label: const Text('Voltar'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _isSavingAssessment
                                ? null
                                : _finishTriage,
                            icon: _isSavingAssessment
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.check),
                            label: Text(
                              _isSavingAssessment
                                  ? 'Salvando...'
                                  : 'Ver orientações',
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    ),
  );

  Widget _buildRegionStep() {
    final selectedAreas = _controller.selectedAreas;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Column(
              children: [
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: false,
                      icon: Icon(Icons.accessibility_new),
                      label: Text('Frente'),
                    ),
                    ButtonSegment(
                      value: true,
                      icon: Icon(Icons.accessibility),
                      label: Text('Costas'),
                    ),
                  ],
                  selected: {_showBack},
                  onSelectionChanged: (selection) {
                    setState(() => _showBack = selection.first);
                  },
                ),
                const SizedBox(height: 8),
                BodyDiagram(
                  showBack: _showBack,
                  selectedAreas: selectedAreas.toSet(),
                  onAreaTap: _controller.toggleArea,
                ),
                const Text(
                  'Toque numa parte do desenho.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF494541),
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Ou escolha pelo nome',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: SymptomArea.all.map((area) {
            final selected = _controller.isAreaSelected(area);
            return FilterChip(
              avatar: Icon(area.icon, size: 20),
              label: Text(area.name),
              labelStyle: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
              selected: selected,
              onSelected: (_) => _controller.toggleArea(area),
              selectedColor: const Color(0xFFCDEBE6),
              checkmarkColor: VitaleTheme.primary,
              materialTapTargetSize: MaterialTapTargetSize.padded,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              side: const BorderSide(color: Color(0xFF887E77)),
            );
          }).toList(),
        ),
        if (selectedAreas.isEmpty) ...[
          const SizedBox(height: 14),
          const _InfoBanner(
            message: 'Escolha pelo menos uma parte do corpo para continuar.',
          ),
        ] else ...[
          const SizedBox(height: 12),
          Text(
            '${selectedAreas.length} ${selectedAreas.length == 1 ? 'parte escolhida' : 'partes escolhidas'}.',
            style: const TextStyle(
              color: Color(0xFF075E57),
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () {
                _observationsController.clear();
                _controller.clear();
              },
              child: const Text('Limpar escolhas'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSymptomStep() {
    final selectedAreas = _controller.selectedAreas;
    final selectedSymptoms = _controller.selectedSymptoms;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: selectedAreas
              .map(
                (area) => Chip(
                  avatar: Icon(area.icon, size: 18),
                  label: Text(area.name),
                  backgroundColor: const Color(0xFFE5F6F3),
                  side: const BorderSide(color: Color(0xFF7DAFA8)),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 14),
        if (_isLoadingCatalog)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          )
        else
          ...List.generate(selectedAreas.length, (index) {
            final area = selectedAreas[index];
            final symptoms = _catalog.symptoms
                .where((symptom) => symptom.regionId == area.id)
                .toList(growable: false);
            return _RegionSymptomsCard(
              area: area,
              symptoms: symptoms,
              isSelected: _controller.isSymptomSelected,
              onSymptomTap: _controller.toggleSymptom,
              initiallyExpanded: index == 0,
            );
          }),
        if (selectedSymptoms.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            '${selectedSymptoms.length} ${selectedSymptoms.length == 1 ? 'sintoma escolhido' : 'sintomas escolhidos'}.',
            style: const TextStyle(
              color: Color(0xFF075E57),
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
        if (_controller.hasVitalSymptom) ...[
          const SizedBox(height: 12),
          const _InfoBanner(
            message:
                'Este sintoma pode precisar de ajuda rápida. Se for uma emergência, ligue 192.',
            isWarning: true,
          ),
        ],
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Como está o incômodo?',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Escolha uma opção.',
                  style: TextStyle(color: Color(0xFF494541), fontSize: 17),
                ),
                const SizedBox(height: 12),
                Row(
                  children: SymptomSeverity.values.map((severity) {
                    final selected = _controller.severity == severity;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: SizedBox(
                          height: 54,
                          child: selected
                              ? FilledButton(
                                  onPressed: () =>
                                      _controller.setSeverity(severity),
                                  style: FilledButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    backgroundColor:
                                        severity == SymptomSeverity.severe
                                        ? const Color(0xFF8F1D16)
                                        : null,
                                  ),
                                  child: Text(severity.label),
                                )
                              : OutlinedButton(
                                  onPressed: () =>
                                      _controller.setSeverity(severity),
                                  style: OutlinedButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                  ),
                                  child: Text(severity.label),
                                ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ExpansionTile(
            leading: const Icon(Icons.edit_note),
            title: const Text('Quer acrescentar uma observação?'),
            subtitle: const Text('Opcional'),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              TextField(
                controller: _observationsController,
                minLines: 2,
                maxLines: 4,
                maxLength: 500,
                onChanged: _controller.setObservations,
                decoration: const InputDecoration(
                  hintText: 'Por exemplo: quando começou.',
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RegionSymptomsCard extends StatelessWidget {
  const _RegionSymptomsCard({
    required this.area,
    required this.symptoms,
    required this.isSelected,
    required this.onSymptomTap,
    required this.initiallyExpanded,
  });

  final SymptomArea area;
  final List<ClinicalSymptom> symptoms;
  final bool Function(ClinicalSymptom) isSelected;
  final ValueChanged<ClinicalSymptom> onSymptomTap;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final selectedCount = symptoms.where(isSelected).length;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE5F6F3),
          foregroundColor: VitaleTheme.primary,
          child: Icon(area.icon),
        ),
        title: Text(
          area.name,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          selectedCount == 0
              ? 'Toque para ver opções'
              : '$selectedCount ${selectedCount == 1 ? 'marcado' : 'marcados'}',
        ),
        children: [
          if (symptoms.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Não há opções nesta parte do corpo.'),
            )
          else
            ...symptoms.map((symptom) {
              final selected = isSelected(symptom);
              return CheckboxListTile(
                value: selected,
                onChanged: (_) => onSymptomTap(symptom),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        symptom.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (symptom.isVital) const _PriorityLabel(),
                  ],
                ),
                subtitle: Text(symptom.description),
              );
            }),
        ],
      ),
    );
  }
}

class _PriorityLabel extends StatelessWidget {
  const _PriorityLabel();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      color: Color(0xFFFFE8E5),
      borderRadius: BorderRadius.all(Radius.circular(20)),
    ),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Text(
        'Importante',
        style: TextStyle(
          color: Color(0xFF8F1D16),
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.message, this.isWarning = false});

  final String message;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    final background = isWarning
        ? const Color(0xFFFFE8E5)
        : const Color(0xFFE5F6F3);
    final foreground = isWarning
        ? const Color(0xFF8F1D16)
        : const Color(0xFF075E57);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: foreground.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isWarning ? Icons.warning_amber_rounded : Icons.info_outline,
            color: foreground,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: foreground,
                fontSize: 17,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
