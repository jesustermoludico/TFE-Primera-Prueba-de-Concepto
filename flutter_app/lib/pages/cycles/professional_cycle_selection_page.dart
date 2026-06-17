import 'package:flutter/material.dart';
import 'package:thinkeducation/models/course.dart';
import 'package:thinkeducation/models/professional_cycle.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/pages/cycles/professional_cycle_form_page.dart';

class ProfessionalCycleSelectionPage extends StatefulWidget {
  final Course? course;
  final dynamic module;
  final Function(dynamic)? onCycleLinked;

  const ProfessionalCycleSelectionPage({
    super.key,
    this.course,
    required this.module,
    required this.onCycleLinked,
  });

  @override
  State<ProfessionalCycleSelectionPage> createState() => _ProfessionalCycleSelectionPageState();
}

class _ProfessionalCycleSelectionPageState extends State<ProfessionalCycleSelectionPage> {
  final TextEditingController _searchController = TextEditingController();
  List<ProfessionalCycle> _cycles = [];
  List<ProfessionalCycle> _filteredCycles = [];
  ProfessionalCycle? _selectedCycle;

  @override
  void initState() {
    super.initState();
    _loadSampleCycles();
    _filteredCycles = _cycles;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadSampleCycles() {
    final now = DateTime.now();
    _cycles = [
      ProfessionalCycle(
        id: '1',
        title: 'Desarrollo de Aplicaciones Multiplataforma',
        level: CycleLevel.gradoSuperior,
        duration: 2000,
        ectsCredits: 120.0,
        cfIdFamilia: 1,
        cfIdRama: 1,
        competenciasCpps: [
          CompetenciaCpps(
            idCiclo: 1,
            letra: 'a',
            descripcion: 'Configurar y explotar sistemas informáticos',
            orden: 1,
          ),
          CompetenciaCpps(
            idCiclo: 1,
            letra: 'b',
            descripcion: 'Desarrollar aplicaciones multiplataforma',
            orden: 2,
          ),
        ],
        cualificaciones: [
          Cualificacion(
            idCiclo: 1,
            tipo: 'completa',
            tituloCualificacion: 'Programación de sistemas informáticos',
            codigo: 'IFC155_3',
          ),
        ],
        prospectivas: [
          Prospectiva(
            idCiclo: 1,
            descripcion: 'El sector de desarrollo de aplicaciones multiplataforma presenta un crecimiento continuo',
            orden: 1,
          ),
        ],
        objetivosGenerales: [
          ObjetivoGeneral(
            idCiclo: 1,
            descripcion: 'Desarrollar aplicaciones multiplataforma utilizando tecnologías específicas',
            orden: 1,
          ),
        ],
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now,
      ),
      ProfessionalCycle(
        id: '2',
        title: 'Administración de Sistemas Informáticos en Red',
        level: CycleLevel.gradoSuperior,
        duration: 2000,
        ectsCredits: 120.0,
        cfIdFamilia: 1,
        cfIdRama: 1,
        competenciasCpps: [
          CompetenciaCpps(
            idCiclo: 2,
            letra: 'a',
            descripcion: 'Administrar sistemas operativos de servidor',
            orden: 1,
          ),
          CompetenciaCpps(
            idCiclo: 2,
            letra: 'b',
            descripcion: 'Administrar redes de área local',
            orden: 2,
          ),
        ],
        cualificaciones: [
          Cualificacion(
            idCiclo: 2,
            tipo: 'completa',
            tituloCualificacion: 'Administración de servicios de red',
            codigo: 'IFC079_3',
          ),
        ],
        prospectivas: [
          Prospectiva(
            idCiclo: 2,
            descripcion: 'La administración de sistemas informáticos es fundamental en cualquier organización',
            orden: 1,
          ),
        ],
        objetivosGenerales: [
          ObjetivoGeneral(
            idCiclo: 2,
            descripcion: 'Administrar sistemas operativos de servidor',
            orden: 1,
          ),
        ],
        createdAt: now.subtract(const Duration(days: 60)),
        updatedAt: now,
      ),
    ];

    if (_cycles.isNotEmpty) {
      _selectedCycle = _cycles.first;
    }
  }

  void _filterCycles(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredCycles = _cycles;
      } else {
        _filteredCycles = _cycles
            .where((cycle) =>
                cycle.title.toLowerCase().contains(query.toLowerCase()) ||
                cycle.professionalFamily.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _filterCycles('');
    });
  }

  void _addNewCycle() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfessionalCycleFormPage(),
      ),
    );

    if (result != null && result is ProfessionalCycle) {
      setState(() {
        _cycles.add(result);
        _filterCycles(_searchController.text);
        _selectedCycle = result;
      });
    }
  }

  void _editCycle(ProfessionalCycle cycle) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfessionalCycleFormPage(cycle: cycle),
      ),
    );

    if (result != null && result is ProfessionalCycle) {
      setState(() {
        final index = _cycles.indexWhere((c) => c.id == cycle.id);
        if (index != -1) {
          _cycles[index] = result;
          _filterCycles(_searchController.text);
          _selectedCycle = result;
        }
      });
    }
  }

  void _deleteCycle(ProfessionalCycle cycle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Ciclo Formativo'),
        content: Text('¿Estás seguro de que quieres eliminar el ciclo "${cycle.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _cycles.removeWhere((c) => c.id == cycle.id);
                _filterCycles(_searchController.text);
                if (_selectedCycle?.id == cycle.id) {
                  _selectedCycle = _cycles.isNotEmpty ? _cycles.first : null;
                }
              });
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _linkCycle() {
    if (_selectedCycle != null) {
      widget.onCycleLinked?.call(_selectedCycle);
      Navigator.pop(context, _selectedCycle);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      appBar: AppBar(
        title: Text('Vincular Ciclo Formativo - ${widget.course?.title ?? 'Módulo'}'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        actions: [
          if (_selectedCycle != null)
            TextButton(
              onPressed: _linkCycle,
              child: Text(
                'Vincular',
                style: TextStyle(color: theme.primaryColor),
              ),
            ),
        ],
      ),
      body: Row(
        children: [
          // Left panel - Cycle list
          Expanded(
            flex: isLandscape ? 2 : 1,
            child: _buildCycleList(theme),
          ),

          // Divider
          Container(
            width: 1,
            color: theme.dividerColor,
          ),

          // Right panel - Cycle detail
          Expanded(
            flex: isLandscape ? 3 : 2,
            child: _buildCycleDetail(theme),
          ),
        ],
      ),
    );
  }

  Widget _buildCycleList(ThemeData theme) {
    return Container(
      color: theme.scaffoldBackgroundColor,
      child: Column(
        children: [
          // Apple-style header and search
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.spacingM,
              AppTheme.spacingL,
              AppTheme.spacingM,
              AppTheme.spacingS,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Ciclos Formativos',
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      onPressed: _addNewCycle,
                      icon: const Icon(Icons.add),
                      iconSize: 24,
                      style: IconButton.styleFrom(
                        foregroundColor: AppTheme.primaryColor,
                        backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                        padding: const EdgeInsets.all(AppTheme.spacingS),
                      ),
                      tooltip: 'Añadir nuevo ciclo',
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingM),
                Container(
                  decoration: BoxDecoration(
                    color: theme.brightness == Brightness.dark
                        ? AppTheme.darkCardBackground
                        : AppTheme.lightCardBackground,
                    borderRadius: BorderRadius.circular(AppTheme.radiusM),
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Buscar ciclos formativos...',
                      hintStyle: TextStyle(
                        color: theme.brightness == Brightness.dark
                            ? AppTheme.darkTextSecondary
                            : AppTheme.lightTextSecondary,
                        fontSize: 17,
                        fontWeight: FontWeight.w400,
                        letterSpacing: -0.41,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: theme.brightness == Brightness.dark
                            ? AppTheme.darkTextSecondary
                            : AppTheme.lightTextSecondary,
                        size: 20,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                Icons.clear,
                                color: theme.brightness == Brightness.dark
                                    ? AppTheme.darkTextSecondary
                                    : AppTheme.lightTextSecondary,
                                size: 20,
                              ),
                              onPressed: _clearSearch,
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spacingM,
                        vertical: AppTheme.spacingM,
                      ),
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 17,
                      letterSpacing: -0.41,
                    ),
                    onChanged: _filterCycles,
                  ),
                ),
              ],
            ),
          ),

          // Cycle list
          Expanded(
            child: _filteredCycles.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.work_outline,
                          size: 64,
                          color: theme.disabledColor,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchController.text.isEmpty
                              ? 'No hay ciclos formativos disponibles'
                              : 'No se encontraron ciclos',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.disabledColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: _addNewCycle,
                          icon: const Icon(Icons.add),
                          label: const Text('Crear nuevo ciclo'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _filteredCycles.length,
                    itemBuilder: (context, index) {
                      final cycle = _filteredCycles[index];
                      final isSelected = _selectedCycle?.id == cycle.id;

                      return Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spacingM,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppTheme.radiusM),
                          color: isSelected
                              ? AppTheme.primaryColor.withValues(alpha: 0.1)
                              : theme.scaffoldBackgroundColor,
                          border: isSelected
                              ? Border.all(
                                  color: AppTheme.primaryColor,
                                  width: 2,
                                )
                              : null,
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.spacingM,
                            vertical: AppTheme.spacingS,
                          ),
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: const Icon(
                              Icons.work,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            cycle.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                              color: isSelected
                                  ? AppTheme.primaryColor
                                  : theme.textTheme.titleMedium?.color,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                cycle.level.displayName,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                cycle.professionalFamily,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                                ),
                              ),
                            ],
                          ),
                          isThreeLine: true,
                          onTap: () {
                            setState(() {
                              _selectedCycle = cycle;
                            });
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCycleDetail(ThemeData theme) {
    if (_selectedCycle == null) {
      return Container(
        color: theme.cardTheme.color,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.work_outline,
                size: 100,
                color: theme.disabledColor,
              ),
              const SizedBox(height: 20),
              Text(
                'Selecciona un ciclo formativo para ver los detalles',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.disabledColor,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final cycle = _selectedCycle!;

    return Container(
      color: theme.cardTheme.color,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    cycle.title,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => _editCycle(cycle),
                      icon: const Icon(Icons.edit),
                      tooltip: 'Editar ciclo',
                    ),
                    IconButton(
                      onPressed: () => _deleteCycle(cycle),
                      icon: const Icon(Icons.delete),
                      color: Colors.red,
                      tooltip: 'Eliminar ciclo',
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Basic info cards
            _buildBasicInfoSection(theme, cycle),

            const SizedBox(height: 24),

            // Competencies section
            _buildCompetenciesSection(theme, cycle),

            const SizedBox(height: 24),

            // Cualificaciones section
            _buildCualificacionesSection(theme, cycle),

            const SizedBox(height: 24),

            // Prospectivas section
            _buildProspectivasSection(theme, cycle),

            const SizedBox(height: 24),

            // Objetivos generales section
            _buildObjetivosGeneralesSection(theme, cycle),

            const SizedBox(height: 32),

            // Action button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _linkCycle,
                icon: const Icon(Icons.link),
                label: const Text('Vincular este Ciclo'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusM),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spacingL,
                    vertical: AppTheme.spacingM,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection(ThemeData theme, ProfessionalCycle cycle) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información Básica',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow(theme, 'Nivel:', cycle.level.displayName),
            _buildInfoRow(theme, 'Duración:', '${cycle.duration}h'),
            _buildInfoRow(theme, 'Créditos ECTS:', '${cycle.ectsCredits ?? 120}'),
            _buildInfoRow(theme, 'Familia Profesional:', cycle.professionalFamily),
            _buildInfoRow(theme, 'Rama de Conocimiento:', cycle.knowledgeBranch),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(ThemeData theme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompetenciesSection(ThemeData theme, ProfessionalCycle cycle) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Competencias Profesionales, Personales y Sociales',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...cycle.competenciasCpps.asMap().entries.map((entry) {
              final competency = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${competency.letra}) ',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        competency.descripcion,
                        style: theme.textTheme.bodyMedium,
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

  Widget _buildCualificacionesSection(ThemeData theme, ProfessionalCycle cycle) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cualificaciones Profesionales',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...cycle.cualificaciones.asMap().entries.map((entry) {
              final cualificacion = entry.value;
              return Container(
                margin: const EdgeInsets.only(bottom: 16.0),
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.0),
                  color: theme.scaffoldBackgroundColor,
                  border: Border.all(color: theme.dividerColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: cualificacion.tipo == 'completa'
                                ? AppTheme.successColor.withValues(alpha: 0.1)
                                : AppTheme.warningColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            cualificacion.tipo == 'completa' ? 'Completa' : 'Incompleta',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cualificacion.tipo == 'completa'
                                  ? AppTheme.successColor
                                  : AppTheme.warningColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (cualificacion.codigo != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            cualificacion.codigo!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      cualificacion.tituloCualificacion,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (cualificacion.tituloAsociado != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Título asociado: ${cualificacion.tituloAsociado}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildProspectivasSection(ThemeData theme, ProfessionalCycle cycle) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Prospectiva del Sector',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (cycle.prospectivaDescripcion != null) ...[
              Text(
                cycle.prospectivaDescripcion!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
            ],
            ...cycle.prospectivas.asMap().entries.map((entry) {
              final prospectiva = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• ',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        prospectiva.descripcion,
                        style: theme.textTheme.bodyMedium,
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

  Widget _buildObjetivosGeneralesSection(ThemeData theme, ProfessionalCycle cycle) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Objetivos Generales',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...cycle.objetivosGenerales.asMap().entries.map((entry) {
              final objetivo = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${entry.key + 1}. ',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        objetivo.descripcion,
                        style: theme.textTheme.bodyMedium,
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