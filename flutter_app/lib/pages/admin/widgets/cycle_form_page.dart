import 'package:flutter/material.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/models/cycle_detail.dart';

class CycleFormPage extends StatefulWidget {
  final CycleDetail? cycle;
  final Function(Map<String, dynamic>) onSave;

  const CycleFormPage({
    super.key,
    this.cycle,
    required this.onSave,
  });

  @override
  State<CycleFormPage> createState() => _CycleFormPageState();
}

class _CycleFormPageState extends State<CycleFormPage> {
  final _formKey = GlobalKey<FormState>();

  // Basic form controllers
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _levelController = TextEditingController();
  final _durationHoursController = TextEditingController();
  final _ectsCreditsController = TextEditingController();
  final _competenciesTextController = TextEditingController();
  final _prospectiveDescriptionController = TextEditingController();

  // Dynamic lists for related data
  List<CompetenciaCpps> _competencies = [];
  List<CualificacionDetail> _qualifications = [];
  List<ProspectivaDetail> _prospects = [];
  List<ObjetivoGeneralDetail> _objectives = [];

  // Dropdown values
  String _selectedLevel = 'Grado Superior';
  final List<String> _levels = ['Grado Básico', 'Grado Medio', 'Grado Superior'];

  int _selectedFamilyId = 1;
  final Map<int, String> _families = {
    1: 'Informática y Comunicaciones',
    2: 'Administración y Gestión',
    3: 'Comercio y Marketing',
    4: 'Sanidad',
    5: 'Servicios Socioculturales y a la Comunidad',
    6: 'Hostelería y Turismo',
    7: 'Transporte y Mantenimiento de Vehículos',
    8: 'Electricidad y Electrónica',
    9: 'Fabricación Mecánica',
    10: 'Instalación y Mantenimiento',
  };

  int _selectedBranchId = 1;
  final Map<int, String> _branches = {
    1: 'Ingeniería y Arquitectura',
    2: 'Ciencias Sociales y Jurídicas',
    3: 'Ciencias de la Salud',
    4: 'Artes y Humanidades',
    5: 'Ciencias',
  };

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    if (widget.cycle != null) {
      final cycle = widget.cycle!;
      _nameController.text = cycle.cfNombre;
      _codeController.text = cycle.cfCodigoCiclo;
      _levelController.text = cycle.cfNivel;
      _selectedLevel = cycle.cfNivel;
      _durationHoursController.text = cycle.cfDuracionHoras;
      _ectsCreditsController.text = cycle.cfCreditosEcts.toString();
      _selectedFamilyId = int.tryParse(cycle.cfIdFamilia) ?? 1;
      _selectedBranchId = int.tryParse(cycle.cfIdRama) ?? 1;
      _competenciesTextController.text = cycle.cfCompetenciasTextoInicial;
      _prospectiveDescriptionController.text = cycle.cfProspectivaDescripcion;

      _competencies = List.from(cycle.competenciasCpps);
      _qualifications = [
        ...cycle.cualificaciones.completas,
        ...cycle.cualificaciones.incompletas,
      ];
      _prospects = List.from(cycle.prospectiva);
      _objectives = List.from(cycle.objetivosGenerales);
    } else {
      // Default values for new cycle
      _durationHoursController.text = '2000';
      _ectsCreditsController.text = '120';
      _selectedFamilyId = 1;
      _selectedBranchId = 1;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _levelController.dispose();
    _durationHoursController.dispose();
    _ectsCreditsController.dispose();
    _competenciesTextController.dispose();
    _prospectiveDescriptionController.dispose();
    super.dispose();
  }

  // CPPS Management methods
  void _addCompetency() {
    setState(() {
      _competencies.add(
        CompetenciaCpps(
          idCompetencia: DateTime.now().millisecondsSinceEpoch.toString(),
          idCiclo: widget.cycle?.idCiclo ?? '0',
          ccpsLetra: String.fromCharCode(97 + _competencies.length), // a, b, c...
          ccpsDescripcion: '',
          ccpsOrden: (_competencies.length + 1).toString(),
        ),
      );
    });
  }

  void _removeCompetency(int index) {
    setState(() {
      _competencies.removeAt(index);
      // Reorder letters
      for (int i = 0; i < _competencies.length; i++) {
        _competencies[i] = CompetenciaCpps(
          idCompetencia: _competencies[i].idCompetencia,
          idCiclo: _competencies[i].idCiclo,
          ccpsLetra: String.fromCharCode(97 + i),
          ccpsDescripcion: _competencies[i].ccpsDescripcion,
          ccpsOrden: (i + 1).toString(),
        );
      }
    });
  }

  void _updateCompetency(int index, String description) {
    setState(() {
      _competencies[index] = CompetenciaCpps(
        idCompetencia: _competencies[index].idCompetencia,
        idCiclo: _competencies[index].idCiclo,
        ccpsLetra: _competencies[index].ccpsLetra,
        ccpsDescripcion: description,
        ccpsOrden: _competencies[index].ccpsOrden,
      );
    });
  }

  // Qualifications Management methods
  void _addQualification() {
    setState(() {
      _qualifications.add(
        CualificacionDetail(
          idCualificacion: DateTime.now().millisecondsSinceEpoch.toString(),
          idCiclo: widget.cycle?.idCiclo ?? '0',
          cualificacionTipo: 'completa',
          cualificacionTituloCualificacion: '',
          cualificacionCodigo: '',
          cualificacionTituloAsociado: '',
        ),
      );
    });
  }

  void _removeQualification(int index) {
    setState(() {
      _qualifications.removeAt(index);
    });
  }

  void _updateQualification(int index, {
    String? tipo,
    String? titulo,
    String? codigo,
    String? tituloAsociado,
  }) {
    setState(() {
      _qualifications[index] = CualificacionDetail(
        idCualificacion: _qualifications[index].idCualificacion,
        idCiclo: _qualifications[index].idCiclo,
        cualificacionTipo: tipo ?? _qualifications[index].cualificacionTipo,
        cualificacionTituloCualificacion: titulo ?? _qualifications[index].cualificacionTituloCualificacion,
        cualificacionCodigo: codigo ?? _qualifications[index].cualificacionCodigo,
        cualificacionTituloAsociado: tituloAsociado ?? _qualifications[index].cualificacionTituloAsociado,
      );
    });
  }

  // Prospects Management methods
  void _addProspect() {
    setState(() {
      _prospects.add(
        ProspectivaDetail(
          idProspectiva: DateTime.now().millisecondsSinceEpoch.toString(),
          idCiclo: widget.cycle?.idCiclo ?? '0',
          prospectivaDescripcion: '',
          prospectivaOrden: (_prospects.length + 1).toString(),
        ),
      );
    });
  }

  void _removeProspect(int index) {
    setState(() {
      _prospects.removeAt(index);
      // Reorder
      for (int i = 0; i < _prospects.length; i++) {
        _prospects[i] = ProspectivaDetail(
          idProspectiva: _prospects[i].idProspectiva,
          idCiclo: _prospects[i].idCiclo,
          prospectivaDescripcion: _prospects[i].prospectivaDescripcion,
          prospectivaOrden: (i + 1).toString(),
        );
      }
    });
  }

  void _updateProspect(int index, String description) {
    setState(() {
      _prospects[index] = ProspectivaDetail(
        idProspectiva: _prospects[index].idProspectiva,
        idCiclo: _prospects[index].idCiclo,
        prospectivaDescripcion: description,
        prospectivaOrden: _prospects[index].prospectivaOrden,
      );
    });
  }

  // Objectives Management methods
  void _addObjective() {
    setState(() {
      _objectives.add(
        ObjetivoGeneralDetail(
          idObjetivoGeneral: DateTime.now().millisecondsSinceEpoch.toString(),
          idCiclo: widget.cycle?.idCiclo ?? '0',
          ogDescripcion: '',
          ogOrden: (_objectives.length + 1).toString(),
        ),
      );
    });
  }

  void _removeObjective(int index) {
    setState(() {
      _objectives.removeAt(index);
      // Reorder
      for (int i = 0; i < _objectives.length; i++) {
        _objectives[i] = ObjetivoGeneralDetail(
          idObjetivoGeneral: _objectives[i].idObjetivoGeneral,
          idCiclo: _objectives[i].idCiclo,
          ogDescripcion: _objectives[i].ogDescripcion,
          ogOrden: (i + 1).toString(),
        );
      }
    });
  }

  void _updateObjective(int index, String description) {
    setState(() {
      _objectives[index] = ObjetivoGeneralDetail(
        idObjetivoGeneral: _objectives[index].idObjetivoGeneral,
        idCiclo: _objectives[index].idCiclo,
        ogDescripcion: description,
        ogOrden: _objectives[index].ogOrden,
      );
    });
  }

  void _saveCycle() {
    if (_formKey.currentState!.validate()) {
      final cycleData = {
        'cf_nombre': _nameController.text,
        'cf_codigo_ciclo': _codeController.text,
        'cf_nivel': _selectedLevel,
        'cf_duracion_horas': int.tryParse(_durationHoursController.text) ?? 2000,
        'cf_creditos_ects': double.tryParse(_ectsCreditsController.text) ?? 120.0,
        'cf_id_familia': _selectedFamilyId,
        'cf_id_rama': _selectedBranchId,
        'cf_competencias_texto_inicial': _competenciesTextController.text,
        'cf_prospectiva_descripcion': _prospectiveDescriptionController.text,
        'competencias_cpps': _competencies.map((comp) {
          final competencyData = {
            'id_ciclo': comp.idCiclo,
            'ccps_letra': comp.ccpsLetra,
            'ccps_descripcion': comp.ccpsDescripcion,
            'ccps_orden': int.tryParse(comp.ccpsOrden) ?? 1,
          };
          // Solo incluir ID si no es un timestamp (datos existentes)
          if (!_isTemporaryId(comp.idCompetencia)) {
            competencyData['id_competencia'] = comp.idCompetencia;
          }
          return competencyData;
        }).toList(),
        'cualificaciones': {
          'completas': _qualifications
              .where((qual) => qual.cualificacionTipo == 'completa')
              .map((qual) {
            final qualificationData = {
              'id_ciclo': qual.idCiclo,
              'cualificacion_tipo': qual.cualificacionTipo,
              'cualificacion_titulo_cualificacion': qual.cualificacionTituloCualificacion,
              'cualificacion_codigo': qual.cualificacionCodigo,
              'cualificacion_titulo_asociado': qual.cualificacionTituloAsociado,
            };
            // Solo incluir ID si no es un timestamp (datos existentes)
            if (!_isTemporaryId(qual.idCualificacion)) {
              qualificationData['id_cualificacion'] = qual.idCualificacion;
            }
            return qualificationData;
          }).toList(),
          'incompletas': _qualifications
              .where((qual) => qual.cualificacionTipo == 'incompleta')
              .map((qual) {
            final qualificationData = {
              'id_ciclo': qual.idCiclo,
              'cualificacion_tipo': qual.cualificacionTipo,
              'cualificacion_titulo_cualificacion': qual.cualificacionTituloCualificacion,
              'cualificacion_codigo': qual.cualificacionCodigo,
              'cualificacion_titulo_asociado': qual.cualificacionTituloAsociado,
            };
            // Solo incluir ID si no es un timestamp (datos existentes)
            if (!_isTemporaryId(qual.idCualificacion)) {
              qualificationData['id_cualificacion'] = qual.idCualificacion;
            }
            return qualificationData;
          }).toList(),
        },
        'prospectiva': _prospects.map((prosp) {
          final prospectData = {
            'id_ciclo': prosp.idCiclo,
            'prospectiva_descripcion': prosp.prospectivaDescripcion,
            'prospectiva_orden': int.tryParse(prosp.prospectivaOrden) ?? 1,
          };
          // Solo incluir ID si no es un timestamp (datos existentes)
          if (!_isTemporaryId(prosp.idProspectiva)) {
            prospectData['id_prospectiva'] = prosp.idProspectiva;
          }
          return prospectData;
        }).toList(),
        'objetivos_generales': _objectives.map((obj) {
          final objectiveData = {
            'id_ciclo': obj.idCiclo,
            'og_descripcion': obj.ogDescripcion,
            'og_orden': int.tryParse(obj.ogOrden) ?? 1,
          };
          // Solo incluir ID si no es un timestamp (datos existentes)
          if (!_isTemporaryId(obj.idObjetivoGeneral)) {
            objectiveData['id_objetivo_general'] = obj.idObjetivoGeneral;
          }
          return objectiveData;
        }).toList(),
      };

      widget.onSave(cycleData);
    }
  }

  // Método auxiliar para detectar si un ID es temporal (timestamp) o real
  bool _isTemporaryId(String id) {
    // Los IDs temporales son timestamps, por lo que son números muy grandes
    final numericId = int.tryParse(id);
    if (numericId == null) return false;

    // Si el número es mayor a 1000000000000 (timestamp aproximado), es temporal
    // Los IDs reales de la base de datos suelen ser números más pequeños
    return numericId > 1000000000000;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.cycle == null ? 'Crear Ciclo Formativo' : 'Editar Ciclo Formativo'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        actions: [
          TextButton(
            onPressed: _saveCycle,
            child: Text(
              'Guardar',
              style: TextStyle(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spacingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBasicInfoSection(theme),
              const SizedBox(height: AppTheme.spacingL),
              _buildCompetenciesSection(theme),
              const SizedBox(height: AppTheme.spacingL),
              _buildQualificationsSection(theme),
              const SizedBox(height: AppTheme.spacingL),
              _buildProspectsSection(theme),
              const SizedBox(height: AppTheme.spacingL),
              _buildObjectivesSection(theme),
              const SizedBox(height: AppTheme.spacingXL),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información Básica',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppTheme.spacingM),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nombre del Ciclo Formativo *',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'El nombre es obligatorio';
                }
                return null;
              },
            ),
            const SizedBox(height: AppTheme.spacingM),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _codeController,
                    decoration: const InputDecoration(
                      labelText: 'Código del Ciclo',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedLevel,
                    decoration: const InputDecoration(
                      labelText: 'Nivel *',
                      border: OutlineInputBorder(),
                    ),
                    items: _levels.map((level) => DropdownMenuItem(
                      value: level,
                      child: Text(level),
                    )).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedLevel = value!;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'El nivel es obligatorio';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingM),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _durationHoursController,
                    decoration: const InputDecoration(
                      labelText: 'Duración (horas) *',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'La duración es obligatoria';
                      }
                      final hours = int.tryParse(value);
                      if (hours == null || hours <= 0) {
                        return 'Debe ser un número válido mayor a 0';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(
                  child: TextFormField(
                    controller: _ectsCreditsController,
                    decoration: const InputDecoration(
                      labelText: 'Créditos ECTS *',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Los créditos ECTS son obligatorios';
                      }
                      final ects = double.tryParse(value);
                      if (ects == null || ects <= 0) {
                        return 'Debe ser un número válido mayor a 0';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingM),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _selectedFamilyId,
                    decoration: const InputDecoration(
                      labelText: 'Familia Profesional *',
                      border: OutlineInputBorder(),
                    ),
                    items: _families.entries.map((entry) => DropdownMenuItem(
                      value: entry.key,
                      child: Text('${entry.key} - ${entry.value}'),
                    )).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedFamilyId = value!;
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'La familia profesional es obligatoria';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _selectedBranchId,
                    decoration: const InputDecoration(
                      labelText: 'Rama de Conocimiento *',
                      border: OutlineInputBorder(),
                    ),
                    items: _branches.entries.map((entry) => DropdownMenuItem(
                      value: entry.key,
                      child: Text('${entry.key} - ${entry.value}'),
                    )).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedBranchId = value!;
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'La rama de conocimiento es obligatoria';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingM),
            TextFormField(
              controller: _competenciesTextController,
              decoration: const InputDecoration(
                labelText: 'Texto Inicial de Competencias',
                border: OutlineInputBorder(),
                helperText: 'Texto introductorio para las competencias del título',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: AppTheme.spacingM),
            TextFormField(
              controller: _prospectiveDescriptionController,
              decoration: const InputDecoration(
                labelText: 'Descripción de Prospectiva del Sector',
                border: OutlineInputBorder(),
                helperText: 'Perspectivas del sector profesional',
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompetenciesSection(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Competencias Profesionales, Personales y Sociales',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _addCompetency,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Añadir'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingM),
            ..._competencies.asMap().entries.map((entry) {
              final index = entry.key;
              final competency = entry.value;
              return _buildCompetencyCard(theme, index, competency);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildCompetencyCard(ThemeData theme, int index, CompetenciaCpps competency) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      competency.ccpsLetra.toUpperCase(),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(
                  child: Text(
                    'Competencia ${competency.ccpsLetra.toUpperCase()}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => _removeCompetency(index),
                  icon: const Icon(Icons.delete),
                  color: Colors.red,
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingM),
            TextFormField(
              initialValue: competency.ccpsDescripcion,
              decoration: const InputDecoration(
                labelText: 'Descripción de la competencia',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              onChanged: (value) => _updateCompetency(index, value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQualificationsSection(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Cualificaciones Profesionales',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _addQualification,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Añadir'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.secondaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingM),
            ..._qualifications.asMap().entries.map((entry) {
              final index = entry.key;
              final qualification = entry.value;
              return _buildQualificationCard(theme, index, qualification);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildQualificationCard(ThemeData theme, int index, CualificacionDetail qualification) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: qualification.cualificacionTipo == 'completa'
                        ? AppTheme.successColor
                        : AppTheme.warningColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    qualification.cualificacionTipo == 'completa'
                        ? Icons.check
                        : Icons.warning,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(
                  child: Text(
                    'Cualificación ${index + 1}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => _removeQualification(index),
                  icon: const Icon(Icons.delete),
                  color: Colors.red,
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingM),
            DropdownButtonFormField<String>(
              initialValue: qualification.cualificacionTipo,
              decoration: const InputDecoration(
                labelText: 'Tipo de cualificación',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'completa', child: Text('Completa')),
                DropdownMenuItem(value: 'incompleta', child: Text('Incompleta')),
              ],
              onChanged: (value) => _updateQualification(index, tipo: value!),
            ),
            const SizedBox(height: AppTheme.spacingM),
            TextFormField(
              initialValue: qualification.cualificacionTituloCualificacion,
              decoration: const InputDecoration(
                labelText: 'Título de la cualificación',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => _updateQualification(index, titulo: value),
            ),
            const SizedBox(height: AppTheme.spacingM),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: qualification.cualificacionCodigo,
                    decoration: const InputDecoration(
                      labelText: 'Código',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) => _updateQualification(index, codigo: value),
                  ),
                ),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(
                  child: TextFormField(
                    initialValue: qualification.cualificacionTituloAsociado,
                    decoration: const InputDecoration(
                      labelText: 'Título asociado',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) => _updateQualification(index, tituloAsociado: value),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProspectsSection(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Prospectiva Profesional',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _addProspect,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Añadir'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.successColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingM),
            ..._prospects.asMap().entries.map((entry) {
              final index = entry.key;
              final prospect = entry.value;
              return _buildProspectCard(theme, index, prospect);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildProspectCard(ThemeData theme, int index, ProspectivaDetail prospect) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.successColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      prospect.prospectivaOrden,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(
                  child: Text(
                    'Prospectiva ${prospect.prospectivaOrden}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => _removeProspect(index),
                  icon: const Icon(Icons.delete),
                  color: Colors.red,
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingM),
            TextFormField(
              initialValue: prospect.prospectivaDescripcion,
              decoration: const InputDecoration(
                labelText: 'Descripción de la prospectiva',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              onChanged: (value) => _updateProspect(index, value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildObjectivesSection(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Objetivos Generales',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _addObjective,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Añadir'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.warningColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingM),
            ..._objectives.asMap().entries.map((entry) {
              final index = entry.key;
              final objective = entry.value;
              return _buildObjectiveCard(theme, index, objective);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildObjectiveCard(ThemeData theme, int index, ObjetivoGeneralDetail objective) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.warningColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      objective.ogOrden,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(
                  child: Text(
                    'Objetivo ${objective.ogOrden}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => _removeObjective(index),
                  icon: const Icon(Icons.delete),
                  color: Colors.red,
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingM),
            TextFormField(
              initialValue: objective.ogDescripcion,
              decoration: const InputDecoration(
                labelText: 'Descripción del objetivo',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              onChanged: (value) => _updateObjective(index, value),
            ),
          ],
        ),
      ),
    );
  }
}