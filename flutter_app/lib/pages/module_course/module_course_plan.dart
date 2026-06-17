import 'package:flutter/material.dart';
import 'package:thinkeducation/pages/module_course/course_plan_designer_page.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/models/module_complete_detail.dart';
import 'package:thinkeducation/services/api/api_service.dart';
import 'package:thinkeducation/services/api/api_models.dart';
import 'package:thinkeducation/services/api/endpoints.dart';

class ModuleCoursePlanPage extends StatefulWidget {
  final Map<String, dynamic> moduleData;
  final Map<String, dynamic> cycleData;

  const ModuleCoursePlanPage({super.key, required this.moduleData, required this.cycleData});

  @override
  State<ModuleCoursePlanPage> createState() => _ModuleCoursePlanPageState();
}

class _ModuleCoursePlanPageState extends State<ModuleCoursePlanPage> {
  final ApiService _apiService = ApiService();
  ModuleCompleteDetail? _moduleCompleteDetail;
  bool _isLoading = true;
  String? _errorMessage;

  final List<_PlanSummary> _recentPlans = const [
    _PlanSummary(title: 'Planificación 1ª evaluación', modelLabel: 'Modelo C', udsCount: 12, sdasCount: 7, statusLabel: 'En progreso'),
    _PlanSummary(title: 'Planificación curso completo', modelLabel: 'Modelo A', udsCount: 10, sdasCount: 10, statusLabel: 'Completada'),
    _PlanSummary(title: 'Planificación 2ª evaluación', modelLabel: 'Modelo B', udsCount: 6, sdasCount: 3, statusLabel: 'Borrador'),
  ];

  @override
  void initState() {
    super.initState();
    _apiService.initialize(environment: 'development');
    _loadModuleCompleteDetail();
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }

  Future<void> _loadModuleCompleteDetail() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final moduleId = widget.moduleData['id']?.toString();
      if (moduleId == null || moduleId.isEmpty) {
        throw Exception('ID del módulo no válido');
      }

      final request = ApiRequest(endpoint: ApiEndpoints.moduleCompleteDetail, pathParams: {'id': moduleId});

      final response = await _apiService.get<Map<String, dynamic>>(request);

      if (response.isSuccess && response.data != null) {
        final moduleDetail = ModuleCompleteDetail.fromServerResponse(response.data!);

        setState(() {
          _moduleCompleteDetail = moduleDetail;
          _isLoading = false;
        });
      } else {
        throw ApiException(response.message ?? 'Error al cargar el detalle del módulo');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error cargando el detalle del módulo: ${e.toString()}'), backgroundColor: AppTheme.errorColor));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Planificación del Curso'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        actions: [IconButton(tooltip: 'Ayuda', onPressed: () => _showHelp(context), icon: const Icon(Icons.help_outline))],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: AppTheme.errorColor),
                  const SizedBox(height: AppTheme.spacingL),
                  Text('Error al cargar los datos', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: AppTheme.spacingS),
                  Text(
                    _errorMessage!,
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodySmall?.color),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppTheme.spacingL),
                  ElevatedButton(onPressed: _loadModuleCompleteDetail, child: const Text('Reintentar')),
                ],
              ),
            )
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacingM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildModuleHeaderCard(theme),
                    const SizedBox(height: AppTheme.spacingM),

                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth >= 900;

                          if (isWide) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(flex: 3, child: _buildNewPlanningBlock(theme)),
                                const SizedBox(width: AppTheme.spacingL),
                                Expanded(flex: 2, child: _buildPreviousPlanningsBlock(theme)),
                              ],
                            );
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(flex: 4, child: _buildNewPlanningBlock(theme)),
                              const SizedBox(height: AppTheme.spacingL),
                              Expanded(flex: 2, child: _buildPreviousPlanningsBlock(theme)),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  // ---------------------------
  // HEADER: info del módulo (compacto)
  // ---------------------------
  Widget _buildModuleHeaderCard(ThemeData theme) {
    final bgColor = theme.brightness == Brightness.dark ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7);

    // Usar datos del API si están disponibles, sino usar datos de widget
    final moduleTitle = _moduleCompleteDetail?.moduloTitulo ?? widget.moduleData['title'] ?? 'Módulo';
    final code = _moduleCompleteDetail?.moduloCodigoIdentificador ?? widget.moduleData['identifierCode'];
    final hours = _moduleCompleteDetail?.moduloDuracionHoras ?? widget.moduleData['durationHours'];
    final cycleName = _moduleCompleteDetail?.ciclosFormativos.isNotEmpty == true ? _moduleCompleteDetail!.ciclosFormativos.first.cfNombre : widget.cycleData['cf_nombre'] ?? 'Ciclo Formativo';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: AppTheme.successColor, borderRadius: BorderRadius.circular(AppTheme.radiusS)),
            child: Center(
              child: Text(
                (moduleTitle.toString().isNotEmpty) ? moduleTitle.toString().substring(0, 1).toUpperCase() : 'M',
                style: theme.textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(width: AppTheme.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  moduleTitle,
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppTheme.spacingXS),
                Wrap(
                  spacing: AppTheme.spacingS,
                  runSpacing: AppTheme.spacingXS,
                  children: [if (code?.toString().isNotEmpty == true) _chip(theme, 'Código: $code'), if (hours != null && hours > 0) _chip(theme, '${hours}h'), _chip(theme, 'Ciclo: $cycleName', emphasized: true)],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(ThemeData theme, String text, {bool emphasized = false}) {
    final bg = emphasized ? AppTheme.primaryColor.withValues(alpha: theme.brightness == Brightness.dark ? 0.22 : 0.12) : theme.dividerColor.withValues(alpha: theme.brightness == Brightness.dark ? 0.22 : 0.12);

    final fg = emphasized ? AppTheme.primaryColor : theme.textTheme.bodySmall?.color;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingS, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(color: fg, fontWeight: emphasized ? FontWeight.w600 : FontWeight.w500),
      ),
    );
  }

  // ---------------------------
  // BLOQUE: Nueva planificación (Modelos A/B/C)
  // ---------------------------
  Widget _buildNewPlanningBlock(ThemeData theme) {
    final bgColor = theme.brightness == Brightness.dark ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7);

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Opciones de planificación', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: AppTheme.spacingS),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Fila superior: Modelo A y B
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _buildModelCard(
                          theme: theme,
                          modelCode: 'A',
                          title: 'Lineal (oposiciones)',
                          subtitle: 'UD1 → SdA1 · UD2 → SdA2',
                          description: 'Una SdA por Unidad Didáctica. Estructura clara y defendible.',
                          icon: Icons.linear_scale,
                          recommended: false,
                          onTap: () => _startPlanning(model: 'A'),
                        ),
                      ),
                      const SizedBox(width: AppTheme.spacingS),
                      Expanded(
                        child: _buildModelCard(
                          theme: theme,
                          modelCode: 'B',
                          title: 'Transversal (FP real)',
                          subtitle: 'UD1 + UD2 + UD3 → SdA',
                          description: 'Agrupa varias UDs en una SdA. Ideal para proyectos profesionales.',
                          icon: Icons.hub,
                          recommended: false,
                          onTap: () => _startPlanning(model: 'B'),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppTheme.spacingS),

                // Fila inferior: Modelo C y D
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _buildModelCard(
                          theme: theme,
                          modelCode: 'C',
                          title: 'Híbrido (transversal + final)',
                          subtitle: 'UD1 + UD2 + UD3 → SdA + SdA final',
                          description: 'Varias UDs se integran en SdAs transversales y se cierra el módulo con una SdA final integradora.',
                          icon: Icons.auto_awesome_mosaic,
                          recommended: true,
                          onTap: () => _startPlanning(model: 'C'),
                        ),
                      ),
                      const SizedBox(width: AppTheme.spacingS),
                      Expanded(
                        child: _buildModelCard(
                          theme: theme,
                          modelCode: 'D',
                          title: 'Micro-SdA por UD + final',
                          subtitle: 'UD1 → micro-SdA1 · + SdA final',
                          description: 'Cada UD se trabaja con una micro-SdA (reto corto) y se culmina con una SdA final que integra todo el módulo.',
                          icon: Icons.grid_view,
                          recommended: false,
                          onTap: () => _startPlanning(model: 'D'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModelCard({required ThemeData theme, required String modelCode, required String title, required String subtitle, required String description, required IconData icon, required bool recommended, required VoidCallback onTap}) {
    final cardBg = theme.scaffoldBackgroundColor;
    final border = theme.dividerColor.withValues(alpha: 0.5);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        child: Container(
          padding: const EdgeInsets.all(AppTheme.spacingL),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(AppTheme.radiusM),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: AppTheme.primaryColor, borderRadius: BorderRadius.circular(12)),
                    child: Icon(icon, color: Colors.white),
                  ),
                  const Spacer(),
                  if (recommended)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingS, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.successColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppTheme.successColor.withValues(alpha: 0.35)),
                      ),
                      child: Text(
                        'Recomendado',
                        style: theme.textTheme.bodySmall?.copyWith(color: AppTheme.successColor, fontWeight: FontWeight.w700),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingM),
              Text(
                'Modelo $modelCode',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.textTheme.bodySmall?.color, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppTheme.spacingXS),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppTheme.spacingS),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(color: AppTheme.primaryColor, fontWeight: FontWeight.w700),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppTheme.spacingS),
              Text(
                description,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.textTheme.bodySmall?.color),
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------
  // BLOQUE: Planificaciones anteriores (sin scroll)
  // ---------------------------
  Widget _buildPreviousPlanningsBlock(ThemeData theme) {
    final bgColor = theme.brightness == Brightness.dark ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7);

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Planificaciones anteriores', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const Spacer(),
              ElevatedButton.icon(onPressed: _openAllPlannings, icon: const Icon(Icons.history), label: const Text('Ver todas')),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),

          // Mostrar máximo 3, sin scroll interno.
          Expanded(
            child: Column(
              children: List.generate(
                _recentPlans.length > 3 ? 3 : _recentPlans.length,
                (i) => Padding(
                  padding: EdgeInsets.only(bottom: i == 2 ? 0 : AppTheme.spacingM),
                  child: _buildPlanRow(theme, _recentPlans[i]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanRow(ThemeData theme, _PlanSummary plan) {
    final border = theme.dividerColor.withValues(alpha: 0.5);
    final bg = theme.scaffoldBackgroundColor;

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plan.title,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppTheme.spacingXS),
                Wrap(
                  spacing: AppTheme.spacingS,
                  runSpacing: AppTheme.spacingXS,
                  children: [_chip(theme, plan.modelLabel), _chip(theme, '${plan.udsCount} UDs'), _chip(theme, '${plan.sdasCount} SdA'), _chip(theme, plan.statusLabel, emphasized: true)],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTheme.spacingM),
          IconButton(tooltip: 'Abrir', onPressed: () => _openPlanning(plan), icon: const Icon(Icons.open_in_new)),
        ],
      ),
    );
  }

  // ---------------------------
  // Acciones
  // ---------------------------
  //void _startPlanning({required String model}) {
  //  // TODO: Navegar al asistente / diseñador de planificación
  //  _showFeatureComingSoon(context, 'Crear planificación (Modelo $model)');
  //}
  //
  void _openAllPlannings() {
    // TODO: Navegar a listado completo de planificaciones
    _showFeatureComingSoon(context, 'Ver todas las planificaciones');
  }

  void _openPlanning(_PlanSummary plan) {
    // TODO: Abrir detalle/edición de esa planificación
    _showFeatureComingSoon(context, 'Abrir: ${plan.title}');
  }

  void _startPlanning({required String model}) {
    final detail = _moduleCompleteDetail;

    if (detail == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Aún se está cargando el detalle del módulo. Inténtalo de nuevo en unos segundos.'), backgroundColor: AppTheme.warningColor));
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CoursePlanDesignerPage(initialModel: model, moduleCompleteDetail: detail),
      ),
    );
  }

  void _showHelp(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('UD vs SdA'),
        content: const Text(
          'Unidad Didáctica: planificación formal y estructurada (RA/CE, contenidos, temporalización).\n\n'
          'Situación de Aprendizaje: puesta en práctica (sesiones, actividades, evidencias).',
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Entendido'))],
      ),
    );
  }

  void _showFeatureComingSoon(BuildContext context, String featureName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Próximamente'),
          content: Text('La funcionalidad "$featureName" estará disponible próximamente.'),
          actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Entendido'))],
        );
      },
    );
  }
}

class _PlanSummary {
  final String title;
  final String modelLabel;
  final int udsCount;
  final int sdasCount;
  final String statusLabel;

  const _PlanSummary({required this.title, required this.modelLabel, required this.udsCount, required this.sdasCount, required this.statusLabel});
}
