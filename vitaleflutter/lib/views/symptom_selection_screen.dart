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

class SymptomSelectionScreen extends StatefulWidget {
  const SymptomSelectionScreen({required this.profile, super.key});

  final PatientProfile profile;

  @override
  State<SymptomSelectionScreen> createState() => _SymptomSelectionScreenState();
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

  Future<void> _continue() async {
    if (_controller.selectedSymptoms.isEmpty) {
      _showMessage('Selecione pelo menos um sintoma.');
      return;
    }
    final severity = _controller.severity;
    if (severity == null) {
      _showMessage('Escolha a intensidade do que você sente.');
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
        'Não foi possível salvar esta avaliação (${error.code}). '
        'Você ainda pode ver as orientações, mas ela não aparecerá no histórico.',
      );
    } on StateError catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage('${error.message} A avaliação não foi salva.');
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

  Future<void> _goBack() async {
    if (_isNavigatingBack) {
      return;
    }
    setState(() => _isNavigatingBack = true);
    final didPop = await Navigator.maybePop(context);
    if (!didPop && mounted) {
      setState(() => _isNavigatingBack = false);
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Triagem de sintomas'),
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
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final selectedAreas = _controller.selectedAreas;
          final selectedSymptoms = _controller.selectedSymptoms;
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    const StepHeader(
                      step: 2,
                      title: 'Como você está se sentindo?',
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Olá, ${_profile.name}. Marque as regiões e os sintomas que percebe agora.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: const Color(0xFF625D59),
                        height: 1.4,
                      ),
                    ),
                    if (_catalogMessage != null) ...[
                      const SizedBox(height: 14),
                      _InfoBanner(
                        message: _catalogMessage!,
                        icon: Icons.cloud_off_outlined,
                        color: const Color(0xFFFFF1D6),
                      ),
                    ],
                    const SizedBox(height: 18),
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
                              'Toque no desenho ou nos nomes das regiões para selecionar.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF625D59),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Regiões do corpo',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: SymptomArea.all.map((area) {
                        final selected = _controller.isAreaSelected(area);
                        return FilterChip(
                          avatar: Icon(area.icon, size: 18),
                          label: Text(area.name),
                          selected: selected,
                          onSelected: (_) => _controller.toggleArea(area),
                          selectedColor: const Color(0xFFD8F4F0),
                          checkmarkColor: VitaleTheme.primary,
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            selectedSymptoms.isEmpty
                                ? 'Selecione seus sintomas'
                                : 'Sintomas selecionados (${selectedSymptoms.length})',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        if (selectedAreas.isNotEmpty ||
                            selectedSymptoms.isNotEmpty)
                          TextButton(
                            onPressed: () {
                              _observationsController.clear();
                              _controller.clear();
                            },
                            child: const Text('Limpar'),
                          ),
                      ],
                    ),
                    if (_isLoadingCatalog)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 22),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (selectedAreas.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'Marque uma região no desenho ou na lista para ver os sintomas disponíveis.',
                          style: TextStyle(color: Color(0xFF625D59)),
                        ),
                      )
                    else
                      ...selectedAreas.map((area) {
                        final symptoms = _catalog.symptoms
                            .where((symptom) => symptom.regionId == area.id)
                            .toList(growable: false);
                        return _RegionSymptomsCard(
                          area: area,
                          symptoms: symptoms,
                          isSelected: _controller.isSymptomSelected,
                          onSymptomTap: _controller.toggleSymptom,
                          onAreaRemove: () => _controller.toggleArea(area),
                        );
                      }),
                    if (_controller.hasVitalSymptom) ...[
                      const SizedBox(height: 12),
                      const _InfoBanner(
                        message: 'Você marcou um sintoma de atenção prioritária. Ao concluir, veja as orientações de urgência e, se necessário, ligue 192.',
                        icon: Icons.warning_amber_rounded,
                        color: Color(0xFFFFE8E5),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Qual é a intensidade do que você sente?',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Escolha a opção que melhor representa como você está agora.',
                              style: TextStyle(color: Color(0xFF625D59)),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: SymptomSeverity.values.map((severity) {
                                final selected =
                                    _controller.severity == severity;
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 3,
                                    ),
                                    child: SizedBox(
                                      height: 48,
                                      child: selected
                                          ? FilledButton(
                                              onPressed: () => _controller
                                                  .setSeverity(severity),
                                              style: FilledButton.styleFrom(
                                                padding: EdgeInsets.zero,
                                                backgroundColor:
                                                    severity ==
                                                        SymptomSeverity.severe
                                                    ? const Color(0xFFB42318)
                                                    : null,
                                              ),
                                              child: Text(severity.label),
                                            )
                                          : OutlinedButton(
                                              onPressed: () => _controller
                                                  .setSeverity(severity),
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
                    const SizedBox(height: 14),
                    TextField(
                      controller: _observationsController,
                      minLines: 3,
                      maxLines: 5,
                      maxLength: 500,
                      onChanged: _controller.setObservations,
                      decoration: const InputDecoration(
                        labelText: 'Observações (opcional)',
                        hintText: 'Conte há quanto tempo sente isso ou algo que considere importante.',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Estas orientações não substituem uma avaliação profissional nem realizam diagnóstico médico.',
                      style: TextStyle(color: Color(0xFF625D59), fontSize: 14),
                    ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                  child: FilledButton.icon(
                    onPressed: _isSavingAssessment ? null : _continue,
                    icon: _isSavingAssessment
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.arrow_forward),
                    label: Text(
                      _isSavingAssessment
                          ? 'Salvando avaliação...'
                          : 'Ver orientações',
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RegionSymptomsCard extends StatelessWidget {
  const _RegionSymptomsCard({
    required this.area,
    required this.symptoms,
    required this.isSelected,
    required this.onSymptomTap,
    required this.onAreaRemove,
  });

  final SymptomArea area;
  final List<ClinicalSymptom> symptoms;
  final bool Function(ClinicalSymptom) isSelected;
  final ValueChanged<ClinicalSymptom> onSymptomTap;
  final VoidCallback onAreaRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFD8F4F0),
                  foregroundColor: VitaleTheme.primary,
                  child: Icon(area.icon),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        area.name,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        area.description,
                        style: const TextStyle(color: Color(0xFF625D59)),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remover ${area.name}',
                  onPressed: onAreaRemove,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (symptoms.isEmpty)
              const Text(
                'Ainda não há sintomas cadastrados para esta região.',
                style: TextStyle(color: Color(0xFF625D59)),
              )
            else
              ...symptoms.map((symptom) {
                final selected = isSelected(symptom);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        value: selected,
                        onChanged: (_) => onSymptomTap(symptom),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onSymptomTap(symptom),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    symptom.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (symptom.isVital) const _PriorityLabel(),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                symptom.description,
                                style: const TextStyle(
                                  color: Color(0xFF625D59),
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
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
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: Text(
        'Atenção prioritária',
        style: TextStyle(
          color: Color(0xFFB42318),
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({
    required this.message,
    required this.icon,
    required this.color,
  });

  final String message;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: VitaleTheme.neutral),
        const SizedBox(width: 10),
        Expanded(child: Text(message, style: const TextStyle(height: 1.4))),
      ],
    ),
  );
}
