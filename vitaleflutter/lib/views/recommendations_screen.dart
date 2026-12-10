import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_routes.dart';
import '../app/vitale_theme.dart';
import '../controllers/emergency_call_controller.dart';
import '../models/clinical_catalog.dart';
import '../models/patient_profile.dart';
import '../models/triage_result.dart';
import '../repositories/medical_catalog_repository.dart';
import '../services/clinical_guidance_service.dart';
import 'widgets/tutorial_footer_button.dart';

class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({required this.result, super.key});

  final TriageResult result;

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  final _callController = EmergencyCallController();
  final _catalogRepository = MedicalCatalogRepository();
  final _guidanceService = const ClinicalGuidanceService();
  late TriageResult _result;
  ClinicalCatalog _catalog = ClinicalCatalog.seed;
  String? _catalogMessage;
  bool _isLoadingCatalog = true;
  bool _isOpeningDialer = false;
  bool _isNavigatingBack = false;

  @override
  void initState() {
    super.initState();
    _result = widget.result;
    _loadCatalog();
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

  Future<void> _openDialer(String phone) async {
    setState(() => _isOpeningDialer = true);
    try {
      final opened = await _callController.openDialer(phone);
      if (!mounted) {
        return;
      }
      if (!opened) {
        _showDialerError();
      }
    } on PlatformException {
      if (mounted) {
        _showDialerError();
      }
    } finally {
      if (mounted) {
        setState(() => _isOpeningDialer = false);
      }
    }
  }

  Future<void> _copySamuNumber() async {
    await Clipboard.setData(const ClipboardData(text: '192'));
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Número 192 copiado.')));
    }
  }

  Future<void> _openProfile() async {
    final updatedProfile = await Navigator.pushNamed(
      context,
      AppRoutes.profile,
      arguments: _result.profile,
    );
    if (updatedProfile is PatientProfile && mounted) {
      setState(() => _result = _result.copyWith(profile: updatedProfile));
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

  void _showDialerError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Não foi possível abrir o discador neste aparelho.'),
      ),
    );
  }

  void _startAgain() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.symptoms,
      (route) => false,
      arguments: _result.profile,
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = _result.profile;
    final contact = profile.primaryEmergencyContact;
    final recommendations = _guidanceService.recommendationsFor(
      _result,
      _catalog,
    );
    final specialties = _guidanceService.specialtiesFor(_result, _catalog);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Orientações'),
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
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(
            'Suas orientações',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Veja o que você contou e os próximos passos. O Vitale não substitui atendimento profissional.',
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: const Color(0xFF625D59), height: 1.45),
          ),
          if (_result.isEmergency) ...[
            const SizedBox(height: 18),
            _EmergencyAlert(
              isOpeningDialer: _isOpeningDialer,
              onCallSamu: () => _openDialer('192'),
              onCopyNumber: _copySamuNumber,
            ),
          ],
          if (_catalogMessage != null) ...[
            const SizedBox(height: 14),
            _MessageCard(
              icon: Icons.cloud_off_outlined,
              message: _catalogMessage!,
              color: const Color(0xFFFFF1D6),
            ),
          ],
          const SizedBox(height: 18),
          _AssessmentSummary(result: _result),
          const SizedBox(height: 16),
          if (_isLoadingCatalog)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            )
          else ...[
            _SpecialtiesCard(specialties: specialties),
            const SizedBox(height: 16),
            _RecommendationsCard(recommendations: recommendations),
          ],
          if (!_result.isEmergency) ...[
            const SizedBox(height: 16),
            const BreathingExerciseCard(),
          ] else ...[
            const SizedBox(height: 14),
            const _MessageCard(
              icon: Icons.info_outline,
              color: Color(0xFFFFF1D6),
              message: 'A respiração guiada não substitui atendimento urgente. Priorize ligar para o SAMU (192) se houver risco imediato.',
            ),
          ],
          const SizedBox(height: 16),
          _EmergencyContactCard(
            contact: contact,
            isOpeningDialer: _isOpeningDialer,
            onCall: contact == null ? null : () => _openDialer(contact.phone),
            onManage: _openProfile,
          ),
          const SizedBox(height: 18),
          OutlinedButton(
            onPressed: _startAgain,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(54),
              foregroundColor: VitaleTheme.primary,
              side: const BorderSide(color: VitaleTheme.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Iniciar uma nova triagem',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          const TutorialFooterButton(),
        ],
      ),
    );
  }
}

class _EmergencyAlert extends StatelessWidget {
  const _EmergencyAlert({
    required this.isOpeningDialer,
    required this.onCallSamu,
    required this.onCopyNumber,
  });

  final bool isOpeningDialer;
  final VoidCallback onCallSamu;
  final VoidCallback onCopyNumber;

  @override
  Widget build(BuildContext context) => Card(
    color: const Color(0xFFFFE8E5),
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFB42318),
                size: 28,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Atenção: procure ajuda imediatamente',
                  style: TextStyle(
                    color: Color(0xFF8F1D16),
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'A intensidade grave ou um sintoma prioritário foi informado. '
            'Se houver risco imediato, ligue para o SAMU pelo 192. '
            'O app não consegue avaliar uma emergência à distância.',
            style: TextStyle(color: Color(0xFF57221E), height: 1.4),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: isOpeningDialer ? null : onCallSamu,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB42318),
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.call),
            label: Text(isOpeningDialer ? 'Abrindo discador...' : 'Ligar 192'),
          ),
          TextButton.icon(
            onPressed: onCopyNumber,
            icon: const Icon(Icons.copy),
            label: const Text('Copiar número 192'),
          ),
          const Text(
            'O discador será aberto para você revisar e iniciar a ligação.',
            style: TextStyle(color: Color(0xFF625D59), fontSize: 16),
          ),
        ],
      ),
    ),
  );
}

class _AssessmentSummary extends StatelessWidget {
  const _AssessmentSummary({required this.result});

  final TriageResult result;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Resumo da triagem',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _SummaryTag(
                label: 'Intensidade: ${result.severity.label}',
                color: result.severity == SymptomSeverity.severe
                    ? const Color(0xFFFFE8E5)
                    : const Color(0xFFD8F4F0),
              ),
              if (result.recordedAt != null)
                _SummaryTag(
                  label: _formatDate(result.recordedAt!),
                  color: const Color(0xFFF3EFEC),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ...result.selectedSymptoms.map(
            (symptom) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: VitaleTheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      symptom.name +
                          (symptom.isVital ? ' · Atenção prioritária' : ''),
                      style: const TextStyle(height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (result.observations.trim().isNotEmpty) ...[
            const Divider(height: 20),
            const Text(
              'Observações',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(result.observations),
          ],
        ],
      ),
    ),
  );

  static String _formatDate(DateTime date) {
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/${local.year} · $hour:$minute';
  }
}

class _SummaryTag extends StatelessWidget {
  const _SummaryTag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
      ),
    ),
  );
}

class _SpecialtiesCard extends StatelessWidget {
  const _SpecialtiesCard({required this.specialties});

  final List<MedicalSpecialty> specialties;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Especialidades que podem avaliar',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          ...specialties.map(
            (specialty) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.medical_services_outlined,
                    color: VitaleTheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          specialty.name,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          specialty.description,
                          style: const TextStyle(
                            color: Color(0xFF625D59),
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _RecommendationsCard extends StatelessWidget {
  const _RecommendationsCard({required this.recommendations});

  final List<ClinicalRecommendation> recommendations;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Orientações iniciais',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          ...recommendations.map((recommendation) {
            final style = _recommendationStyle(recommendation.type);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F6F4),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE7E2DE)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: const Color(0xFFD8F4F0),
                        foregroundColor: VitaleTheme.primary,
                        child: Icon(style.icon, size: 21),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          recommendation.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    recommendation.description,
                    style: const TextStyle(
                      color: Color(0xFF625D59),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: _SummaryTag(
                      label: style.label,
                      color: const Color(0xFFEAE5E1),
                    ),
                  ),
                ],
              ),
            );
          }),
          const Text(
            'As orientações são informativas e não substituem diagnóstico ou tratamento profissional.',
            style: TextStyle(
              color: Color(0xFF625D59),
              fontSize: 16,
              height: 1.35,
            ),
          ),
        ],
      ),
    ),
  );

  static ({IconData icon, String label}) _recommendationStyle(String type) {
    switch (type) {
      case 'respiracao':
        return (icon: Icons.air, label: 'Respiração');
      case 'postura':
        return (icon: Icons.accessibility_new, label: 'Postura');
      case 'hidratacao':
        return (icon: Icons.water_drop_outlined, label: 'Hidratação');
      case 'repouso':
        return (icon: Icons.self_improvement, label: 'Repouso');
      case 'urgencia':
        return (icon: Icons.emergency_outlined, label: 'Urgência');
      case 'observacao':
        return (icon: Icons.visibility_outlined, label: 'Observação');
      default:
        return (icon: Icons.health_and_safety_outlined, label: 'Orientação');
    }
  }
}

class _EmergencyContactCard extends StatelessWidget {
  const _EmergencyContactCard({
    required this.contact,
    required this.isOpeningDialer,
    required this.onCall,
    required this.onManage,
  });

  final EmergencyContact? contact;
  final bool isOpeningDialer;
  final VoidCallback? onCall;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) => Card(
    color: const Color(0xFFE5F6F3),
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.favorite_outline, color: VitaleTheme.primary),
              SizedBox(width: 8),
              Text(
                'Contato de confiança',
                style: TextStyle(
                  color: Color(0xFF075E57),
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (contact == null) ...[
            const Text('Nenhum contato de emergência cadastrado.'),
            TextButton.icon(
              onPressed: onManage,
              icon: const Icon(Icons.manage_accounts_outlined),
              label: const Text('Cadastrar contato'),
            ),
          ] else ...[
            Text(
              contact!.name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text('${contact!.relationship} · ${contact!.phone}'),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: isOpeningDialer ? null : onCall,
              icon: const Icon(Icons.call),
              label: Text(
                isOpeningDialer
                    ? 'Abrindo o discador...'
                    : 'Ligar para ${contact!.name}',
              ),
            ),
            TextButton.icon(
              onPressed: onManage,
              icon: const Icon(Icons.manage_accounts_outlined),
              label: const Text('Gerenciar contatos e histórico'),
            ),
          ],
          const Text(
            'O discador será aberto para você revisar e iniciar a ligação.',
            style: TextStyle(color: Color(0xFF4D5C57), height: 1.4),
          ),
        ],
      ),
    ),
  );
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.icon,
    required this.message,
    required this.color,
  });

  final IconData icon;
  final String message;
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
        Icon(icon),
        const SizedBox(width: 10),
        Expanded(child: Text(message, style: const TextStyle(height: 1.4))),
      ],
    ),
  );
}

class BreathingExerciseCard extends StatefulWidget {
  const BreathingExerciseCard({super.key});

  @override
  State<BreathingExerciseCard> createState() => _BreathingExerciseCardState();
}

class _BreathingExerciseCardState extends State<BreathingExerciseCard> {
  Timer? _timer;
  bool _isActive = true;
  bool _isInhaling = true;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted && _isActive) {
        setState(() => _isInhaling = !_isInhaling);
      }
    });
  }

  void _toggle() {
    setState(() => _isActive = !_isActive);
    if (_isActive) {
      _startTimer();
    } else {
      _timer?.cancel();
    }
  }

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              CircleAvatar(
                backgroundColor: Color(0xFFD8F4F0),
                foregroundColor: VitaleTheme.primary,
                child: Icon(Icons.air),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Exercício de Respiração Guiada',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Regule sua respiração para diminuir a tensão corporal e manter a calma.',
            style: TextStyle(color: Color(0xFF625D59), height: 1.4),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF3EFEC),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                TweenAnimationBuilder<double>(
                  key: ValueKey('$_isActive-$_isInhaling'),
                  tween: Tween<double>(
                    begin: _isInhaling ? 0.25 : 1,
                    end: _isInhaling ? 1 : 0.25,
                  ),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(seconds: 4),
                  builder: (context, value, _) => LinearProgressIndicator(
                    value: _isActive ? value : 0,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                    color: VitaleTheme.primary,
                    backgroundColor: const Color(0xFFE1DBD6),
                  ),
                ),
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    !_isActive
                        ? 'Exercício pausado. Toque abaixo para retomar.'
                        : _isInhaling
                        ? 'Inspire suavemente pelo nariz (4s)...'
                        : 'Solte devagar pela boca relaxando (4s)...',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF087F73),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Sem pressa, no seu ritmo.',
                  style: TextStyle(color: Color(0xFF625D59)),
                ),
              ),
              OutlinedButton(
                onPressed: _toggle,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 52),
                ),
                child: Text(_isActive ? 'Pausar guia' : 'Continuar guia'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
