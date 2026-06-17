import 'package:flutter/material.dart';
import 'package:thinkeducation/models/gpt_plan_designer_response.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/models/module_complete_detail.dart';
import 'package:thinkeducation/services/api_chat_gpt_library.dart';
import 'dart:convert';

class CoursePlanDesignerPage extends StatefulWidget {
  final String initialModel;
  final ModuleCompleteDetail moduleCompleteDetail;

  const CoursePlanDesignerPage({super.key, required this.initialModel, required this.moduleCompleteDetail});

  @override
  State<CoursePlanDesignerPage> createState() => _CoursePlanDesignerPageState();
}

class _CoursePlanDesignerPageState extends State<CoursePlanDesignerPage> with SingleTickerProviderStateMixin {
  late final ChatGPTService _chatGPTServiceBase;
  late final ChatGPTServiceDebugWrapper _chatGPTService;

  String _selectedModel = 'B';
  int _terms = 3;
  final List<int> _termWeeks = [12, 12, 12];

  int get _totalWeeks => _termWeeks.take(_terms).fold<int>(0, (a, b) => a + b);
  int get _totalHours => _totalWeeks * _hoursPerWeek;
  bool get _isTimeConfigured => _termWeeks.take(_terms).every((w) => w > 0);

  bool _headerCollapsed = false;

  final List<UnitDraft> _units = [];
  final List<SdADraft> _sdas = [];

  int _hoursPerWeek = 3;

  @override
  void initState() {
    super.initState();
    _selectedModel = widget.initialModel.toUpperCase();
    _chatGPTServiceBase = ChatGPTService();
    _chatGPTService = ChatGPTServiceDebugWrapper(_chatGPTServiceBase);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final m = widget.moduleCompleteDetail;
    final classification = CoursePlanClassifier.classify(units: _units, sdas: _sdas, initialModel: _selectedModel);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Diseño del curso'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        actions: [
          _chip(theme, 'Inicial: ${widget.initialModel.toUpperCase()}'),
          const SizedBox(width: AppTheme.spacingS),
          _chip(theme, 'Seleccionado: $_selectedModel', emphasized: true),
          const SizedBox(width: AppTheme.spacingS),
          _chip(theme, 'Detectado: ${classification.detectedLabel} · ${(classification.confidence * 100).round()}%'),
          const SizedBox(width: AppTheme.spacingS),
          IconButton(tooltip: 'Ayuda', onPressed: () => _showHelp(context), icon: const Icon(Icons.help_outline)),
          const SizedBox(width: AppTheme.spacingS),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingL),
          child: Column(
            children: [
              _buildCollapsibleHeader(theme, moduleTitle: m.moduloTitulo, code: m.moduloCodigoIdentificador, hours: m.moduloDuracionHoras, cycleName: m.ciclosFormativos.isNotEmpty ? m.ciclosFormativos.first.cfNombre : 'Ciclo Formativo'),
              const SizedBox(height: AppTheme.spacingL),
              Expanded(child: _buildMainContent(theme, m)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCollapsibleHeader(ThemeData theme, {required String moduleTitle, required String? code, required int hours, required String cycleName}) {
    final compactBg = theme.brightness == Brightness.dark ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7);

    final metaLeft = [if (code != null && code.isNotEmpty) 'Código $code', if (hours > 0) '${hours}h', cycleName].join(' · ');

    final metaRight = 'UD ${_units.length} · SdA ${_sdas.length}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM, vertical: AppTheme.spacingS),
          decoration: BoxDecoration(
            color: compactBg,
            borderRadius: BorderRadius.circular(AppTheme.radiusM),
            border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
          ),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(color: AppTheme.successColor, borderRadius: BorderRadius.circular(9)),
                alignment: Alignment.center,
                child: Text(
                  moduleTitle.isNotEmpty ? moduleTitle.substring(0, 1).toUpperCase() : 'M',
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(width: AppTheme.spacingS),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      moduleTitle,
                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w900),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text('$metaLeft · $metaRight', style: theme.textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              const SizedBox(width: AppTheme.spacingS),
              Tooltip(
                message: _headerCollapsed ? 'Mostrar panel de configuración' : 'Ocultar panel de configuración',
                child: IconButton(
                  onPressed: () => setState(() => _headerCollapsed = !_headerCollapsed),
                  icon: AnimatedRotation(turns: _headerCollapsed ? 0.5 : 0.0, duration: const Duration(milliseconds: 200), child: const Icon(Icons.expand_less)),
                ),
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: _headerCollapsed
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(top: AppTheme.spacingM),
                  child: _buildHeader(theme),
                ),
        ),
      ],
    );
  }

  Widget _buildHeader(ThemeData theme) {
    final bg = theme.brightness == Brightness.dark ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7);

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final isWide = c.maxWidth >= 980;

          final headerLeft = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(width: AppTheme.spacingM),
              Expanded(child: _buildModelDescriptionPanel(theme)),
            ],
          );

          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: headerLeft),
                const SizedBox(width: AppTheme.spacingM),
                ConstrainedBox(constraints: const BoxConstraints(maxWidth: 380), child: _buildCalendarConfiguratorMinimal(theme)),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              headerLeft,
              const SizedBox(height: AppTheme.spacingM),
              _buildCalendarConfiguratorMinimal(theme),
            ],
          );
        },
      ),
    );
  }

  Widget _buildModelDescriptionPanel(ThemeData theme) {
    final border = theme.dividerColor.withValues(alpha: 0.5);

    late final String title;
    late final String description;
    late final List<String> schema;

    switch (_selectedModel) {
      case 'A':
        title = 'Modelo A · Lineal';
        description =
            'Planificación clásica y secuencial. '
            'Cada Unidad Didáctica culmina en una Situación de Aprendizaje propia.';
        schema = ['UD1 → SdA1', 'UD2 → SdA2', 'UD3 → SdA3'];
        break;
      case 'B':
        title = 'Modelo B · Transversal';
        description =
            'Varias Unidades Didácticas aportan contenidos y RA/CE '
            'a una misma Situación de Aprendizaje de carácter profesional.';
        schema = ['UD1 ↘', 'UD2  →  SdA Proyecto', 'UD3 ↗'];
        break;
      case 'C':
        title = 'Modelo C · Híbrido';
        description =
            'Varias Unidades Didácticas aportan contenidos y RA/CE '
            'a una misma Situación de Aprendizaje de carácter profesional.';
        schema = ['UD1 ↘', 'UD2  →  SdA Proyecto', 'UD3 ↗', '      ↘', '   SdA Final (capstone)'];
        break;
      case 'D':
      default:
        title = 'Modelo D · Competencial Avanzado';
        description =
            'Todas las UDs tienen micro-SdAs individuales para práctica continua '
            'más una SdA final que integra todos los contenidos del módulo.';
        schema = ['UD1 → micro-SdA1', 'UD2 → micro-SdA2', 'UD3 → micro-SdA3', '        ↓', 'SdA Final integradora'];
        break;
    }

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: AppTheme.spacingXS),
          Text(description, style: theme.textTheme.bodySmall),
          const SizedBox(height: AppTheme.spacingM),
          Text('Estructura típica', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          ...schema.map((s) => Text(s, style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace'))),
        ],
      ),
    );
  }

  Widget _buildCalendarConfiguratorMinimal(ThemeData theme) {
    final border = theme.dividerColor.withValues(alpha: 0.5);

    final tw = _totalWeeks;
    final th = _totalHours;
    final isConfigured = _termWeeks.take(_terms).every((w) => w > 0);

    Widget tinyStepper({required int value, required VoidCallback onMinus, required VoidCallback onPlus, double valueWidth = 28}) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(visualDensity: VisualDensity.compact, padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 28, minHeight: 28), onPressed: onMinus, icon: const Icon(Icons.remove_circle_outline, size: 18)),
          SizedBox(
            width: valueWidth,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
          IconButton(visualDensity: VisualDensity.compact, padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 28, minHeight: 28), onPressed: onPlus, icon: const Icon(Icons.add_circle_outline, size: 18)),
        ],
      );
    }

    Widget tinyTerm(int t) {
      final selected = _terms == t;
      return InkWell(
        onTap: () => setState(() => _terms = t),
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? AppTheme.primaryColor.withValues(alpha: theme.brightness == Brightness.dark ? 0.22 : 0.12) : theme.dividerColor.withValues(alpha: theme.brightness == Brightness.dark ? 0.14 : 0.08),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: selected ? AppTheme.primaryColor.withValues(alpha: 0.55) : border),
          ),
          child: Text(
            '$t',
            style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w900, color: selected ? AppTheme.primaryColor : theme.textTheme.bodySmall?.color),
          ),
        ),
      );
    }

    Widget weeksField(int idx, String label) {
      final enabled = idx < _terms;
      return Expanded(
        child: TextFormField(
          enabled: enabled,
          initialValue: _termWeeks[idx].toString(),
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            isDense: true,
            labelText: label,
            floatingLabelBehavior: FloatingLabelBehavior.never,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.radiusM)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          ),
          onChanged: (v) {
            final n = int.tryParse(v.trim()) ?? 0;
            setState(() => _termWeeks[idx] = n.clamp(0, 60));
          },
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [Expanded(child: _buildModelPillsInline(theme))]),
          const SizedBox(height: AppTheme.spacingS),
          Row(
            children: [
              Text('Calendario', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900)),
              const Spacer(),
              Text(
                'Total: $tw sem · $th h',
                style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w800, color: theme.textTheme.bodySmall?.color),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingS),
          Row(
            children: [
              SizedBox(
                width: 56,
                child: Text('h/sem', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w900)),
              ),
              tinyStepper(value: _hoursPerWeek, onMinus: () => setState(() => _hoursPerWeek = (_hoursPerWeek - 1).clamp(1, 40)), onPlus: () => setState(() => _hoursPerWeek = (_hoursPerWeek + 1).clamp(1, 40))),
              const Spacer(),
              Text('Trims', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(width: 8),
              tinyTerm(1),
              const SizedBox(width: 6),
              tinyTerm(2),
              const SizedBox(width: 6),
              tinyTerm(3),
            ],
          ),
          const SizedBox(height: AppTheme.spacingS),
          Row(
            children: [
              weeksField(0, 'T1'),
              const SizedBox(width: AppTheme.spacingS),
              weeksField(1, 'T2'),
              const SizedBox(width: AppTheme.spacingS),
              weeksField(2, 'T3'),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isConfigured ? _onGeneratePlan : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: isConfigured ? AppTheme.successColor : null,
                foregroundColor: isConfigured ? Colors.white : null,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusM)),
              ),
              child: const Text('Generar', style: TextStyle(fontWeight: FontWeight.w900)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModelPillsInline(ThemeData theme) {
    final border = theme.dividerColor.withValues(alpha: 0.5);

    Widget pill(String code) {
      final selected = _selectedModel == code;

      return InkWell(
        onTap: () => setState(() => _selectedModel = code),
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? AppTheme.primaryColor.withValues(alpha: theme.brightness == Brightness.dark ? 0.22 : 0.12) : theme.dividerColor.withValues(alpha: theme.brightness == Brightness.dark ? 0.14 : 0.08),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: selected ? AppTheme.primaryColor.withValues(alpha: 0.55) : border),
          ),
          child: Text(
            code,
            style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w900, color: selected ? AppTheme.primaryColor : theme.textTheme.bodySmall?.color),
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Modelo', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(width: 8),
        pill('A'),
        const SizedBox(width: 6),
        pill('B'),
        const SizedBox(width: 6),
        pill('C'),
        const SizedBox(width: 6),
        pill('D'),
      ],
    );
  }

  Widget _buildMainContent(ThemeData theme, ModuleCompleteDetail m) {
    if (_units.isEmpty && _sdas.isEmpty) {
      return _empty(theme, title: 'Sin planificación generada', subtitle: 'Configura el calendario y pulsa "Generar" para crear la planificación.');
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _buildUnitsPanel(theme, m)),
              const SizedBox(width: AppTheme.spacingL),
              Expanded(child: _buildSdasPanel(theme, m)),
            ],
          );
        }
        return Column(
          children: [
            Expanded(child: _buildUnitsPanel(theme, m)),
            const SizedBox(height: AppTheme.spacingL),
            Expanded(child: _buildSdasPanel(theme, m)),
          ],
        );
      },
    );
  }

  Widget _buildUnitsPanel(ThemeData theme, ModuleCompleteDetail m) {
    final bg = theme.brightness == Brightness.dark ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7);

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Unidades Didácticas', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              ),
              Text(
                '${_units.length}',
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900, color: AppTheme.primaryColor),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          Expanded(
            child: _units.isEmpty
                ? _empty(theme, title: 'No hay UDs', subtitle: 'Genera la planificación para ver las unidades.')
                : ListView.separated(
                    itemCount: _units.length,
                    separatorBuilder: (_, __) => const SizedBox(height: AppTheme.spacingM),
                    itemBuilder: (context, i) => _unitCard(theme, _units[i], m, index: i),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSdasPanel(ThemeData theme, ModuleCompleteDetail m) {
    final bg = theme.brightness == Brightness.dark ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7);

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Situaciones de Aprendizaje', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              ),
              Text(
                '${_sdas.length}',
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900, color: AppTheme.primaryColor),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          Expanded(
            child: _sdas.isEmpty
                ? _empty(theme, title: 'No hay SdAs', subtitle: 'Genera la planificación para ver las situaciones.')
                : ListView.separated(
                    itemCount: _sdas.length,
                    separatorBuilder: (_, __) => const SizedBox(height: AppTheme.spacingM),
                    itemBuilder: (context, i) => _sdaCard(theme, _sdas[i], m, index: i),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _unitCard(ThemeData theme, UnitDraft ud, ModuleCompleteDetail m, {required int index}) {
    final border = theme.dividerColor.withValues(alpha: 0.5);

    String blockTitle(String blockId) {
      try {
        final b = m.bloquesContenidos.firstWhere((x) => x.id.toString() == blockId.toString());
        return b.title;
      } catch (e) {
        return 'Bloque $blockId';
      }
    }

    String elementText(String elementId) {
      for (final b in m.bloquesContenidos) {
        final e = b.elements.where((x) => x.id.toString() == elementId.toString()).toList();
        if (e.isNotEmpty) return e.first.description;
      }
      return 'Elemento $elementId';
    }

    String raText(String raId) {
      try {
        final ra = m.resultadosAprendizaje.firstWhere((x) => x.id.toString() == raId.toString());
        return ra.description;
      } catch (e) {
        return 'RA $raId';
      }
    }

    String ceText(String ceId) {
      for (final ra in m.resultadosAprendizaje) {
        final ce = ra.evaluationCriteria.where((x) => x.id.toString() == ceId.toString()).toList();
        if (ce.isNotEmpty) return ce.first.description;
      }
      return 'CE $ceId';
    }

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Expanded(
                child: Text(
                  ud.title,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                tooltip: 'Ver detalles',
                onPressed: () => _showUnitFullscreen(initialIndex: index, m: m),
                icon: const Icon(Icons.fullscreen),
              ),
            ],
          ),

          if (ud.description.trim().isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              ud.description,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.textTheme.bodySmall?.color),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],

          const SizedBox(height: AppTheme.spacingS),

          // Metrics
          Wrap(
            spacing: AppTheme.spacingS,
            runSpacing: AppTheme.spacingXS,
            children: [_chip(theme, 'Horas: ${ud.plannedHours}'), _chip(theme, 'Contenidos: ${ud.totalElements}'), _chip(theme, 'RA: ${ud.totalRAs}'), _chip(theme, 'CE: ${ud.totalCEs}')],
          ),

          const SizedBox(height: AppTheme.spacingS),

          // Collapsible sections
          _miniSection(
            theme,
            title: 'Contenidos asignados',
            subtitle: '${ud.contentsByBlock.length} bloque(s) · ${ud.totalElements} elemento(s)',
            child: ud.contentsByBlock.isEmpty
                ? Text('Sin contenidos asignados.', style: theme.textTheme.bodySmall)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: ud.contentsByBlock.entries.map((entry) {
                      final bTitle = blockTitle(entry.key);
                      final ids = entry.value.toList();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppTheme.spacingS),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(bTitle, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w800)),
                            const SizedBox(height: 4),
                            ...ids.map((id) => Text('• ${elementText(id)}', style: theme.textTheme.bodySmall)),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),

          const SizedBox(height: AppTheme.spacingS),

          _miniSection(
            theme,
            title: 'RA y CE asociados',
            subtitle: '${ud.totalRAs} RA · ${ud.totalCEs} CE',
            child: ud.raCe.isEmpty
                ? Text('Sin RA/CE asociados.', style: theme.textTheme.bodySmall)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: ud.raCe.entries.map((entry) {
                      final raId = entry.key;
                      final ceIds = entry.value.toList();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppTheme.spacingS),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(raText(raId), style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w800)),
                            const SizedBox(height: 4),
                            ...ceIds.map((ceId) => Text('• ${ceText(ceId)}', style: theme.textTheme.bodySmall)),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _sdaCard(ThemeData theme, SdADraft sda, ModuleCompleteDetail m, {required int index}) {
    final border = theme.dividerColor.withValues(alpha: 0.5);

    String raText(String raId) {
      final ra = m.resultadosAprendizaje.firstWhere((x) => x.id == raId, orElse: () => m.resultadosAprendizaje.isNotEmpty ? m.resultadosAprendizaje.first : throw StateError('No RAs'));
      return ra.description;
    }

    String ceText(String ceId) {
      for (final ra in m.resultadosAprendizaje) {
        final ce = ra.evaluationCriteria.where((x) => x.id == ceId).toList();
        if (ce.isNotEmpty) return ce.first.description;
      }
      return 'CE $ceId';
    }

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Expanded(
                child: Text(
                  sda.title,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (sda.isCapstone) _capstoneBadge(theme),
              IconButton(
                tooltip: 'Ver detalles',
                onPressed: () => _showSdAFullscreen(initialIndex: index, m: m),
                icon: const Icon(Icons.fullscreen),
              ),
            ],
          ),

          if (sda.description.trim().isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              sda.description,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.textTheme.bodySmall?.color),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],

          const SizedBox(height: AppTheme.spacingS),

          // Metrics
          Wrap(
            spacing: AppTheme.spacingS,
            runSpacing: AppTheme.spacingXS,
            children: [_chip(theme, 'Sesiones: ${sda.sessionCount}'), _chip(theme, 'Actividades: ${sda.activityCount}'), _chip(theme, 'RA: ${sda.totalRAs}'), _chip(theme, 'CE: ${sda.totalCEs}')],
          ),

          const SizedBox(height: AppTheme.spacingS),

          _miniSection(
            theme,
            title: 'RA y CE asociados',
            subtitle: '${sda.totalRAs} RA · ${sda.totalCEs} CE',
            child: sda.raCe.isEmpty
                ? Text('Sin RA/CE asociados.', style: theme.textTheme.bodySmall)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: sda.raCe.entries.map((entry) {
                      final raId = entry.key;
                      final ceIds = entry.value.toList();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppTheme.spacingS),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(raText(raId), style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w800)),
                            const SizedBox(height: 4),
                            ...ceIds.map((ceId) => Text('• ${ceText(ceId)}', style: theme.textTheme.bodySmall)),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _capstoneBadge(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(right: AppTheme.spacingS),
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingS, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.successColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppTheme.successColor.withValues(alpha: 0.35)),
      ),
      child: Text(
        'Final',
        style: theme.textTheme.bodySmall?.copyWith(color: AppTheme.successColor, fontWeight: FontWeight.w800),
      ),
    );
  }

  Widget _miniSection(ThemeData theme, {required String title, required String subtitle, required Widget child}) {
    final bg = theme.dividerColor.withValues(alpha: theme.brightness == Brightness.dark ? 0.16 : 0.08);

    return Container(
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTheme.radiusM)),
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM, vertical: 0),
          childrenPadding: const EdgeInsets.fromLTRB(AppTheme.spacingM, 0, AppTheme.spacingM, AppTheme.spacingM),
          title: Text(title, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800)),
          subtitle: Text(subtitle, style: theme.textTheme.bodySmall),
          children: [Align(alignment: Alignment.centerLeft, child: child)],
        ),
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
        style: theme.textTheme.bodySmall?.copyWith(color: fg, fontWeight: emphasized ? FontWeight.w700 : FontWeight.w600),
      ),
    );
  }

  Widget _empty(ThemeData theme, {required String title, required String subtitle}) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 520),
        padding: const EdgeInsets.all(AppTheme.spacingL),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(AppTheme.radiusM),
          border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_outlined, size: 42, color: theme.textTheme.bodySmall?.color),
            const SizedBox(height: AppTheme.spacingM),
            Text(title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: AppTheme.spacingS),
            Text(subtitle, style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  void _onGeneratePlan() async {
    setState(() {
      _headerCollapsed = true;
    });

    try {
      _showProgressDialog('Generando planificación...');

      final chatGptPayload = _prepareChatGptPayload();
      await _sendToChatGpt(chatGptPayload);

      if (mounted) Navigator.of(context).pop();

      _showInfo(
        'Generación Completada',
        'Se ha generado la planificación con modelo $_selectedModel.\n'
            'Configuración: $_terms trimestre(s), $_totalWeeks semanas en total, $_hoursPerWeek h/sem.',
      );
    } catch (e) {
      if (mounted) Navigator.of(context).pop();
      _showError('Error en Generación', 'No se pudo generar la planificación: ${e.toString()}');
    }
  }

  void _showHelp(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cómo funciona este diseñador'),
        content: const Text(
          '• Configura el calendario y modelo pedagógico.\n'
          '• Pulsa "Generar" para crear la planificación automática.\n'
          '• Revisa las UDs y SdAs generadas.\n'
          '• Usa "Ver detalles" para explorar el contenido completo.\n',
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Entendido'))],
      ),
    );
  }

  void _showInfo(String title, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar'))],
      ),
    );
  }

  void _showError(String title, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar'))],
      ),
    );
  }

  void _showProgressDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: AppTheme.spacingL),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }

  void _showUnitFullscreen({required int initialIndex, required ModuleCompleteDetail m}) {
    final controller = PageController(initialPage: initialIndex);
    final pageIndex = ValueNotifier<int>(initialIndex);

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog.fullscreen(
        child: Scaffold(
          appBar: AppBar(
            title: ValueListenableBuilder<int>(
              valueListenable: pageIndex,
              builder: (_, i, __) {
                final u = _units[i];
                return Text('Unidad Didáctica (${i + 1}/${_units.length}): ${u.title}');
              },
            ),
            backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
            leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(context).pop()),
            actions: [
              // Flechas útiles en desktop (opcional pero recomendable)
              ValueListenableBuilder<int>(
                valueListenable: pageIndex,
                builder: (_, i, __) {
                  return Row(
                    children: [
                      IconButton(
                        tooltip: 'Anterior',
                        onPressed: i > 0 ? () => controller.previousPage(duration: const Duration(milliseconds: 220), curve: Curves.easeOut) : null,
                        icon: const Icon(Icons.chevron_left),
                      ),
                      IconButton(
                        tooltip: 'Siguiente',
                        onPressed: i < _units.length - 1 ? () => controller.nextPage(duration: const Duration(milliseconds: 220), curve: Curves.easeOut) : null,
                        icon: const Icon(Icons.chevron_right),
                      ),
                      const SizedBox(width: 6),
                    ],
                  );
                },
              ),
            ],
          ),
          body: PageView.builder(
            controller: controller,
            itemCount: _units.length,
            onPageChanged: (i) => pageIndex.value = i,
            itemBuilder: (context, i) {
              final unit = _units[i];
              return Padding(padding: const EdgeInsets.all(AppTheme.spacingL), child: _buildUnitFullscreenContent(unit, m));
            },
          ),
        ),
      ),
    );
  }

  void _showSdAFullscreen({required int initialIndex, required ModuleCompleteDetail m}) {
    final controller = PageController(initialPage: initialIndex);
    final pageIndex = ValueNotifier<int>(initialIndex);

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog.fullscreen(
        child: Scaffold(
          appBar: AppBar(
            title: ValueListenableBuilder<int>(
              valueListenable: pageIndex,
              builder: (_, i, __) {
                final s = _sdas[i];
                final tag = s.isCapstone ? ' · Final' : '';
                return Text('Situación (${i + 1}/${_sdas.length})$tag: ${s.title}');
              },
            ),
            backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
            leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(context).pop()),
            actions: [
              ValueListenableBuilder<int>(
                valueListenable: pageIndex,
                builder: (_, i, __) {
                  return Row(
                    children: [
                      IconButton(
                        tooltip: 'Anterior',
                        onPressed: i > 0 ? () => controller.previousPage(duration: const Duration(milliseconds: 220), curve: Curves.easeOut) : null,
                        icon: const Icon(Icons.chevron_left),
                      ),
                      IconButton(
                        tooltip: 'Siguiente',
                        onPressed: i < _sdas.length - 1 ? () => controller.nextPage(duration: const Duration(milliseconds: 220), curve: Curves.easeOut) : null,
                        icon: const Icon(Icons.chevron_right),
                      ),
                      const SizedBox(width: 6),
                    ],
                  );
                },
              ),
            ],
          ),
          body: PageView.builder(
            controller: controller,
            itemCount: _sdas.length,
            onPageChanged: (i) => pageIndex.value = i,
            itemBuilder: (context, i) {
              final sda = _sdas[i];
              return Padding(padding: const EdgeInsets.all(AppTheme.spacingL), child: _buildSdAFullscreenContent(sda, m));
            },
          ),
        ),
      ),
    );
  }

  Widget _buildUnitFullscreenContent(UnitDraft unit, ModuleCompleteDetail m) {
    final theme = Theme.of(context);

    // Helper functions
    String blockTitle(String blockId) {
      final b = m.bloquesContenidos.firstWhere((x) => x.id == blockId, orElse: () => m.bloquesContenidos.isNotEmpty ? m.bloquesContenidos.first : throw StateError('No blocks'));
      return b.title;
    }

    String elementText(String elementId) {
      for (final b in m.bloquesContenidos) {
        final e = b.elements.where((x) => x.id == elementId).toList();
        if (e.isNotEmpty) return e.first.description;
      }
      return 'Elemento $elementId';
    }

    String raText(String raId) {
      final ra = m.resultadosAprendizaje.firstWhere((x) => x.id == raId, orElse: () => m.resultadosAprendizaje.isNotEmpty ? m.resultadosAprendizaje.first : throw StateError('No RAs'));
      return ra.description;
    }

    String ceText(String ceId) {
      for (final ra in m.resultadosAprendizaje) {
        final ce = ra.evaluationCriteria.where((x) => x.id == ceId).toList();
        if (ce.isNotEmpty) return ce.first.description;
      }
      return 'CE $ceId';
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con métricas
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(unit.title, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                  if (unit.description.trim().isNotEmpty) ...[const SizedBox(height: AppTheme.spacingS), Text(unit.description, style: theme.textTheme.bodyLarge)],
                  const SizedBox(height: AppTheme.spacingM),
                  Wrap(
                    spacing: AppTheme.spacingM,
                    runSpacing: AppTheme.spacingS,
                    children: [_chip(theme, 'Horas: ${unit.plannedHours}'), _chip(theme, 'Contenidos: ${unit.totalElements}'), _chip(theme, 'RA: ${unit.totalRAs}'), _chip(theme, 'CE: ${unit.totalCEs}')],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacingL),

          // Contenidos asignados
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Contenidos asignados', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: AppTheme.spacingM),
                  if (unit.contentsByBlock.isEmpty)
                    Text('Sin contenidos asignados.', style: theme.textTheme.bodyLarge)
                  else
                    ...unit.contentsByBlock.entries.map((entry) {
                      final bTitle = blockTitle(entry.key);
                      final ids = entry.value.toList();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppTheme.spacingM),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(bTitle, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                            const SizedBox(height: AppTheme.spacingS),
                            ...ids.map(
                              (id) => Padding(
                                padding: const EdgeInsets.only(left: AppTheme.spacingM, bottom: AppTheme.spacingS),
                                child: Text('• ${elementText(id)}', style: theme.textTheme.bodyLarge),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacingL),

          // RA y CE asociados
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('RA y CE asociados', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: AppTheme.spacingM),
                  if (unit.raCe.isEmpty)
                    Text('Sin RA/CE asociados.', style: theme.textTheme.bodyLarge)
                  else
                    ...unit.raCe.entries.map((entry) {
                      final raId = entry.key;
                      final ceIds = entry.value.toList();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppTheme.spacingM),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(raText(raId), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                            const SizedBox(height: AppTheme.spacingS),
                            ...ceIds.map(
                              (ceId) => Padding(
                                padding: const EdgeInsets.only(left: AppTheme.spacingM, bottom: AppTheme.spacingS),
                                child: Text('• ${ceText(ceId)}', style: theme.textTheme.bodyLarge),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSdAFullscreenContent(SdADraft sda, ModuleCompleteDetail m) {
    final theme = Theme.of(context);

    // Helper functions
    String raText(String raId) {
      final ra = m.resultadosAprendizaje.firstWhere((x) => x.id == raId, orElse: () => m.resultadosAprendizaje.isNotEmpty ? m.resultadosAprendizaje.first : throw StateError('No RAs'));
      return ra.description;
    }

    String ceText(String ceId) {
      for (final ra in m.resultadosAprendizaje) {
        final ce = ra.evaluationCriteria.where((x) => x.id == ceId).toList();
        if (ce.isNotEmpty) return ce.first.description;
      }
      return 'CE $ceId';
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con métricas
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(sda.title, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                      ),
                      if (sda.isCapstone) _capstoneBadge(theme),
                    ],
                  ),
                  if (sda.description.trim().isNotEmpty) ...[const SizedBox(height: AppTheme.spacingS), Text(sda.description, style: theme.textTheme.bodyLarge)],
                  const SizedBox(height: AppTheme.spacingM),
                  Wrap(
                    spacing: AppTheme.spacingM,
                    runSpacing: AppTheme.spacingS,
                    children: [_chip(theme, 'Sesiones: ${sda.sessionCount}'), _chip(theme, 'Actividades: ${sda.activityCount}'), _chip(theme, 'RA: ${sda.totalRAs}'), _chip(theme, 'CE: ${sda.totalCEs}')],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacingL),

          // RA y CE asociados
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('RA y CE asociados', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: AppTheme.spacingM),
                  if (sda.raCe.isEmpty)
                    Text('Sin RA/CE asociados.', style: theme.textTheme.bodyLarge)
                  else
                    ...sda.raCe.entries.map((entry) {
                      final raId = entry.key;
                      final ceIds = entry.value.toList();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppTheme.spacingM),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(raText(raId), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                            const SizedBox(height: AppTheme.spacingS),
                            ...ceIds.map(
                              (ceId) => Padding(
                                padding: const EdgeInsets.only(left: AppTheme.spacingM, bottom: AppTheme.spacingS),
                                child: Text('• ${ceText(ceId)}', style: theme.textTheme.bodyLarge),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _prepareChatGptPayload() {
    final m = widget.moduleCompleteDetail;

    // Preparar descripción del modelo
    String modelDescription;
    switch (_selectedModel) {
      case 'A':
        modelDescription = 'Modelo A - Lineal: Todas las unidades didácticas tienen asociada una SdA.';
        break;
      case 'B':
        modelDescription = 'Modelo B - Transversal: Varias unidades didácticas están asociadas a una SdA.';
        break;
      case 'C':
        modelDescription = 'Modelo C - Híbrido: Varias unidades didácticas están asociadas a una SdA y hay una SdA final que agrupa los contenidos del módulo.';
        break;
      case 'D':
        modelDescription = 'Modelo D - Competencial Avanzado: Todas las unidades didácticas tienen una micro-SdA y hay una SdA final que agrupa todos los contenidos del módulo.';
        break;
      default:
        modelDescription = 'Modelo $_selectedModel';
        break;
    }

    // Preparar datos temporales
    final temporalData = {'total_trimestres': _terms, 'horas_por_semana': _hoursPerWeek, 'semanas_por_trimestre': _termWeeks.take(_terms).toList(), 'total_semanas': _totalWeeks, 'total_horas': _totalHours};

    // Preparar bloques de contenido
    final contenidos = m.bloquesContenidos
        .map(
          (bloque) => {
            'bloque_id': bloque.id,
            'bloque_titulo': bloque.title,
            'bloque_orden': bloque.order,
            'elementos': bloque.elements.map((elemento) => {'elemento_id': elemento.id, 'elemento_descripcion': elemento.description, 'elemento_orden': elemento.order}).toList(),
          },
        )
        .toList();

    // Preparar RA y CE
    final resultadosAprendizaje = m.resultadosAprendizaje
        .map(
          (ra) => {
            'ra_id': ra.id,
            'ra_orden': ra.order,
            'ra_descripcion': ra.description,
            'criterios_evaluacion': ra.evaluationCriteria.map((ce) => {'ce_id': ce.id, 'ce_orden': ce.order, 'ce_descripcion': ce.description}).toList(),
          },
        )
        .toList();

    return {
      'modelo_seleccionado': _selectedModel,
      'modelo_descripcion': modelDescription,
      'informacion_modulo': {'titulo': m.moduloTitulo, 'codigo': m.moduloCodigoIdentificador, 'duracion_horas': m.moduloDuracionHoras, 'creditos_ects': m.moduloCreditosEcts, 'descripcion': m.moduloDescripcion},
      'configuracion_temporal': temporalData,
      'bloques_contenido': contenidos,
      'resultados_aprendizaje': resultadosAprendizaje,
      'instrucciones_especiales': {
        'requisitos_imprescindibles': [
          'TODOS los contenidos y elementos de cada bloque deben estar incluidos',
          'TODOS los RA y CE deben estar asociados a las Unidades didácticas y SdAs',
          'Debe devolver título y descripción para cada Unidad Didáctica y SdA',
          'La distribución debe seguir exactamente el modelo elegido ($_selectedModel)',
        ],
        'formato_respuesta': 'Usar el formato JSON especificado en json_gpt_plan_designer.json',
      },
    };
  }

  Future<void> _sendToChatGpt(Map<String, dynamic> payload) async {
    try {
      final configuracionTemporal = {
        'total_trimestres': _terms,
        'horas_por_semana': _hoursPerWeek,
        'semanas_por_trimestre': {'trimestre_1': _termWeeks[0], 'trimestre_2': _terms >= 2 ? _termWeeks[1] : 0, 'trimestre_3': _terms >= 3 ? _termWeeks[2] : 0},
      };

      debugPrint("\n════════════════════════════════════════════════════════");
      debugPrint("📤 ENVIANDO A CHATGPT:");
      debugPrint("   Modelo: $_selectedModel");
      debugPrint("   Bloques: ${(payload['bloques_contenido'] as List).length}");
      debugPrint("   RAs: ${(payload['resultados_aprendizaje'] as List).length}");
      debugPrint("════════════════════════════════════════════════════════\n");

      Map<String, dynamic> response;

      try {
        response = await _chatGPTService.generarPlanificacionCurso(moduleCompleteDetail: payload, modeloSeleccionado: _selectedModel, configuracionTemporal: configuracionTemporal);

        debugPrint("✅ Respuesta recibida de ChatGPT");
      } catch (serviceError) {
        debugPrint("\n❌ ERROR EN EL SERVICIO CHATGPT:");
        debugPrint("   Error: $serviceError");
        debugPrint("   Tipo: ${serviceError.runtimeType}");

        final errorString = serviceError.toString();
        debugPrint("\n📋 MENSAJE DE ERROR COMPLETO:");
        debugPrint(errorString);

        if (errorString.contains('FormatException')) {
          debugPrint("\n⚠️ FORMATO JSON INVÁLIDO DETECTADO");

          final match = RegExp(r'line (\d+), character (\d+)').firstMatch(errorString);
          if (match != null) {
            debugPrint("   Línea del error: ${match.group(1)}");
            debugPrint("   Posición: ${match.group(2)}");
          }
        }

        rethrow;
      }

      debugPrint("\n════════════════════════════════════════════════════════");
      debugPrint("🔍 RESPUESTA DE CHATGPT - ANÁLISIS:");
      debugPrint("════════════════════════════════════════════════════════");
      debugPrint("Claves principales: ${response.keys.toList()}");
      debugPrint("Status: ${response['status']}");
      debugPrint("Modelo aplicado: ${response['modelo_aplicado']}");

      if (response.containsKey('unidades_didacticas')) {
        final uds = response['unidades_didacticas'];
        debugPrint("UDs: ${uds is List ? uds.length : 'NO ES LISTA'}");

        if (uds is List && uds.isNotEmpty) {
          debugPrint("\n📚 PRIMERA UD:");
          debugPrint(JsonEncoder.withIndent('  ').convert(uds.first));
        }
      }

      if (response.containsKey('situaciones_aprendizaje')) {
        final sdas = response['situaciones_aprendizaje'];
        debugPrint("\nSdAs: ${sdas is List ? sdas.length : 'NO ES LISTA'}");

        if (sdas is List && sdas.isNotEmpty) {
          debugPrint("\n🛠 PRIMERA SdA:");
          debugPrint(JsonEncoder.withIndent('  ').convert(sdas.first));
        }
      }
      debugPrint("════════════════════════════════════════════════════════\n");

      _processChatGptResponse(response);
    } catch (e, stackTrace) {
      debugPrint("\n❌ ERROR CRÍTICO EN _sendToChatGpt:");
      debugPrint("   Error: $e");
      debugPrint("   Stack trace:");
      debugPrint(stackTrace.toString());

      throw Exception('Error al comunicarse con ChatGPT: ${e.toString()}');
    }
  }

  void _processChatGptResponse(Map<String, dynamic> response) {
    try {
      debugPrint("📥 RAW JSON KEYS: ${response.keys.toList()}");

      final udsRaw = response['unidades_didacticas'];
      if (udsRaw is List && udsRaw.isNotEmpty) {
        debugPrint("📚 Primera UD RAW:");
        debugPrint(JsonEncoder.withIndent('  ').convert(udsRaw.first));
      }

      final sdasRaw = response['situaciones_aprendizaje'];
      if (sdasRaw is List && sdasRaw.isNotEmpty) {
        debugPrint("🛠 Primera SdA RAW:");
        debugPrint(JsonEncoder.withIndent('  ').convert(sdasRaw.first));
      }

      final gptResponse = GptPlanDesignerResponse.fromJson(response);

      debugPrint("\n✅ Modelo parseado correctamente");
      debugPrint("   Status: ${gptResponse.status}");
      debugPrint("   Modelo aplicado: ${gptResponse.modeloAplicado}");
      debugPrint("   UDs recibidas: ${gptResponse.unidades.length}");
      debugPrint("   SdAs recibidas: ${gptResponse.sdas.length}");

      final List<UnitDraft> newUnits = [];
      final List<SdADraft> newSdas = [];

      // --- 1. MAPEAR UNIDADES DIDÁCTICAS ---
      for (var i = 0; i < gptResponse.unidades.length; i++) {
        final gptUnit = gptResponse.unidades[i];

        debugPrint("\n--- UD #${i + 1}: ${gptUnit.titulo} ---");
        debugPrint("   ID: '${gptUnit.id}'");
        debugPrint("   Horas: ${gptUnit.horas}");
        debugPrint("   Bloques de contenido: ${gptUnit.contenidos.length}");
        debugPrint("   RAs asociados: ${gptUnit.raCe.length}");

        final Map<String, Set<String>> contentsByBlock = gptUnit.contenidos.map((k, v) => MapEntry(k, v.toSet()));

        final Map<String, Set<String>> raCeMap = gptUnit.raCe.map((k, v) => MapEntry(k, v.toSet()));

        contentsByBlock.forEach((blockId, elements) {
          debugPrint("      📦 Bloque $blockId: ${elements.length} elementos");
        });

        raCeMap.forEach((raId, ceIds) {
          debugPrint("      🎯 RA $raId: ${ceIds.length} CEs");
        });

        newUnits.add(UnitDraft(id: gptUnit.id.isEmpty ? _id() : gptUnit.id, title: gptUnit.titulo, description: gptUnit.descripcion, plannedHours: gptUnit.horas, contentsByBlock: contentsByBlock, raCe: raCeMap));
      }

      // --- 2. MAPEAR SITUACIONES DE APRENDIZAJE ---
      for (var i = 0; i < gptResponse.sdas.length; i++) {
        final gptSda = gptResponse.sdas[i];

        debugPrint("\n--- SdA #${i + 1}: ${gptSda.titulo} ---");
        debugPrint("   ID: '${gptSda.id}'");
        debugPrint("   Sesiones: ${gptSda.sesiones}");
        debugPrint("   Actividades: ${gptSda.actividades}");
        debugPrint("   Es Final: ${gptSda.esFinal}");
        debugPrint("   RAs asociados: ${gptSda.raCe.length}");

        final Map<String, Set<String>> sdaRaCe = gptSda.raCe.map((k, v) => MapEntry(k, v.toSet()));

        sdaRaCe.forEach((raId, ceIds) {
          debugPrint("      🎯 RA $raId: ${ceIds.length} CEs");
        });

        newSdas.add(
          SdADraft(id: gptSda.id.isEmpty ? _id() : gptSda.id, title: gptSda.titulo, description: gptSda.descripcion, sessionCount: gptSda.sesiones, activityCount: gptSda.actividades, isCapstone: gptSda.esFinal, raCe: sdaRaCe, contentsByBlock: {}),
        );
      }

      // --- 3. ACTUALIZACIÓN DE ESTADO ---
      setState(() {
        _units.clear();
        _units.addAll(newUnits);
        _sdas.clear();
        _sdas.addAll(newSdas);
      });

      _debugShowInformation();
    } catch (e, stack) {
      debugPrint("❌ ERROR CRÍTICO EN MAPEO: $e");
      debugPrint("Stack trace: $stack");
      rethrow;
    }
  }

  void _debugShowInformation() {
    debugPrint("✅ Estado actualizado");
    debugPrint("=========================================================");
    debugPrint("🚀 DEBUG: RESUMEN DE MAPEO DE PLANIFICACIÓN");
    debugPrint("=========================================================");
    debugPrint("📊 UNIDADES DIDÁCTICAS (${_units.length}):");
    for (var ud in _units) {
      debugPrint("---------------------------------------------------------");
      debugPrint("📌 UD ID: ${ud.id}");
      debugPrint("   Título: ${ud.title}");
      debugPrint("   Horas: ${ud.plannedHours}");
      debugPrint("   📦 Contenidos (${ud.contentsByBlock.length} bloques):");
      ud.contentsByBlock.forEach((blockId, elements) {
        debugPrint("      • Bloque $blockId -> Elementos: ${elements.join(', ')}");
      });
      debugPrint("   🎯 RA/CE asociados (${ud.raCe.length} RAs):");
      ud.raCe.forEach((raId, ceIds) {
        debugPrint("      • RA $raId -> CEs: ${ceIds.join(', ')}");
      });
    }

    debugPrint("\n=========================================================");
    debugPrint("🛠 SITUACIONES DE APRENDIZAJE (${_sdas.length}):");
    for (var sda in _sdas) {
      debugPrint("---------------------------------------------------------");
      debugPrint("📌 SdA ID: ${sda.id}");
      debugPrint("   Título: ${sda.title}");
      debugPrint("   Sesiones: ${sda.sessionCount} | Actividades: ${sda.activityCount}");
      debugPrint("   Es Capstone: ${sda.isCapstone}");
      debugPrint("   🎯 RA/CE asociados:");
      sda.raCe.forEach((raId, ceIds) {
        debugPrint("      • RA $raId -> CEs: ${ceIds.join(', ')}");
      });
    }
    debugPrint("=========================================================");
    debugPrint('Mapeo completado con éxito: ${_units.length} UDs y ${_sdas.length} SdAs');
  }

  String _id() => DateTime.now().microsecondsSinceEpoch.toString();
}

// ============================================================================
// MODELOS
// ============================================================================

class UnitDraft {
  final String id;
  final String title;
  final String description;
  final int plannedHours;
  final Map<String, Set<String>> contentsByBlock;
  final Map<String, Set<String>> raCe;

  const UnitDraft({required this.id, required this.title, required this.description, required this.plannedHours, this.contentsByBlock = const {}, this.raCe = const {}});

  int get totalElements => contentsByBlock.values.fold<int>(0, (a, s) => a + s.length);
  int get totalRAs => raCe.keys.length;
  int get totalCEs => raCe.values.fold<int>(0, (a, s) => a + s.length);

  UnitDraft copyWith({String? title, String? description, int? plannedHours, Map<String, Set<String>>? contentsByBlock, Map<String, Set<String>>? raCe}) {
    return UnitDraft(id: id, title: title ?? this.title, description: description ?? this.description, plannedHours: plannedHours ?? this.plannedHours, contentsByBlock: contentsByBlock ?? this.contentsByBlock, raCe: raCe ?? this.raCe);
  }
}

class SdADraft {
  final String id;
  final String title;
  final String description;
  final int sessionCount;
  final int activityCount;
  final Map<String, Set<String>> raCe;
  final Map<String, Set<String>> contentsByBlock;
  final bool isCapstone;

  const SdADraft({required this.id, required this.title, required this.description, required this.sessionCount, required this.activityCount, this.raCe = const {}, this.contentsByBlock = const {}, this.isCapstone = false});

  int get totalRAs => raCe.keys.length;
  int get totalCEs => raCe.values.fold<int>(0, (a, s) => a + s.length);
  int get totalElements => contentsByBlock.values.fold<int>(0, (a, s) => a + s.length);

  SdADraft copyWith({String? title, String? description, int? sessionCount, int? activityCount, Map<String, Set<String>>? raCe, Map<String, Set<String>>? contentsByBlock, bool? isCapstone}) {
    return SdADraft(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      sessionCount: sessionCount ?? this.sessionCount,
      activityCount: activityCount ?? this.activityCount,
      raCe: raCe ?? this.raCe,
      contentsByBlock: contentsByBlock ?? this.contentsByBlock,
      isCapstone: isCapstone ?? this.isCapstone,
    );
  }
}

class PlanClassification {
  final String detectedLabel;
  final double confidence;
  final List<String> reasons;

  const PlanClassification({required this.detectedLabel, required this.confidence, required this.reasons});
}

class CoursePlanClassifier {
  static PlanClassification classify({required List<UnitDraft> units, required List<SdADraft> sdas, required String initialModel}) {
    if (units.isEmpty && sdas.isEmpty) {
      return const PlanClassification(detectedLabel: 'Sin estructura', confidence: 0.0, reasons: ['No hay UDs ni SdAs creadas.']);
    }

    final hasCapstone = sdas.any((s) => s.isCapstone);

    if (units.isEmpty || sdas.isEmpty) {
      return PlanClassification(detectedLabel: 'Incompleto', confidence: 0.3, reasons: [if (units.isEmpty) 'Sin UDs generadas', if (sdas.isEmpty) 'Sin SdAs generadas']);
    }

    // Análisis basado en número de SdAs vs UDs
    final ratio = sdas.length / units.length;

    if (hasCapstone) {
      return PlanClassification(detectedLabel: 'Modelo C (Híbrido)', confidence: 0.85, reasons: ['Existe SdA final (capstone).', 'Ratio SdA/UD: ${ratio.toStringAsFixed(2)}']);
    }

    if (ratio >= 0.8) {
      return PlanClassification(detectedLabel: 'Modelo A (Lineal)', confidence: 0.8, reasons: ['Predomina relación 1:1 entre UDs y SdAs.', 'Ratio SdA/UD: ${ratio.toStringAsFixed(2)}']);
    }

    if (ratio < 0.6) {
      return PlanClassification(detectedLabel: 'Modelo B (Transversal)', confidence: 0.8, reasons: ['Pocas SdAs integran múltiples UDs.', 'Ratio SdA/UD: ${ratio.toStringAsFixed(2)}']);
    }

    return PlanClassification(detectedLabel: 'Mixto', confidence: 0.55, reasons: ['La estructura no encaja claramente en A/B/C.', 'Ratio SdA/UD: ${ratio.toStringAsFixed(2)}']);
  }
}

// ============================================================================
// DEBUG WRAPPER
// ============================================================================

class ChatGPTServiceDebugWrapper {
  final ChatGPTService _service;

  ChatGPTServiceDebugWrapper(this._service);

  Future<Map<String, dynamic>> generarPlanificacionCurso({required Map<String, dynamic> moduleCompleteDetail, required String modeloSeleccionado, required Map<String, dynamic> configuracionTemporal, double temperature = 0.1}) async {
    debugPrint("\n🔧 WRAPPER: Iniciando llamada a ChatGPT");

    try {
      final result = await _service.generarPlanificacionCurso(moduleCompleteDetail: moduleCompleteDetail, modeloSeleccionado: modeloSeleccionado, configuracionTemporal: configuracionTemporal, temperature: temperature);

      debugPrint("\n✅ WRAPPER: Respuesta recibida");
      debugPrint("Claves: ${result.keys.toList()}");

      // Añadir campos faltantes si no existen
      final fixedResult = Map<String, dynamic>.from(result);

      if (!fixedResult.containsKey('status')) {
        debugPrint("⚠️ Campo 'status' faltante, añadiendo 'success'");
        fixedResult['status'] = 'success';
      }

      if (!fixedResult.containsKey('modelo_aplicado')) {
        debugPrint("⚠️ Campo 'modelo_aplicado' faltante, añadiendo '$modeloSeleccionado'");
        fixedResult['modelo_aplicado'] = modeloSeleccionado;
      }

      if (!fixedResult.containsKey('configuracion_temporal')) {
        debugPrint("⚠️ Campo 'configuracion_temporal' faltante, añadiendo configuración");
        fixedResult['configuracion_temporal'] = configuracionTemporal;
      }

      // Validar campos críticos
      if (!fixedResult.containsKey('unidades_didacticas')) {
        debugPrint("❌ ERROR: Falta 'unidades_didacticas'");
        throw Exception("El JSON no contiene 'unidades_didacticas'");
      }

      if (!fixedResult.containsKey('situaciones_aprendizaje')) {
        debugPrint("❌ ERROR: Falta 'situaciones_aprendizaje'");
        throw Exception("El JSON no contiene 'situaciones_aprendizaje'");
      }

      debugPrint("✅ JSON validado y corregido exitosamente\n");
      return fixedResult;
    } catch (e, stack) {
      debugPrint("\n❌ WRAPPER: Error - $e");
      debugPrint("Stack: $stack\n");
      rethrow;
    }
  }
}
