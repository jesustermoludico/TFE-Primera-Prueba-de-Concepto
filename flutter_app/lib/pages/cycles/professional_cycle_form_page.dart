import 'package:flutter/material.dart';
import 'package:thinkeducation/models/professional_cycle.dart';
import 'package:thinkeducation/theme/app_theme.dart';

class ProfessionalCycleFormPage extends StatefulWidget {
  final ProfessionalCycle? cycle;

  const ProfessionalCycleFormPage({
    super.key,
    this.cycle,
  });

  @override
  State<ProfessionalCycleFormPage> createState() => _ProfessionalCycleFormPageState();
}

class _ProfessionalCycleFormPageState extends State<ProfessionalCycleFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _durationController = TextEditingController();
  final _ectsController = TextEditingController();
  final _codigoController = TextEditingController();
  final _competenciasTextoInicialController = TextEditingController();
  final _prospectivaDescripcionController = TextEditingController();

  CycleLevel _selectedLevel = CycleLevel.gradoSuperior;
  int _selectedFamilyId = 1;
  int _selectedBranchId = 1;
  List<CompetenciaCpps> _competencies = [];
  List<Cualificacion> _cualificaciones = [];
  List<Prospectiva> _prospectivas = [];
  List<ObjetivoGeneral> _objetivosGenerales = [];

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    if (widget.cycle != null) {
      final cycle = widget.cycle!;
      _titleController.text = cycle.title;
      _selectedLevel = cycle.level;
      _durationController.text = cycle.duration.toString();
      _ectsController.text = cycle.ectsCredits?.toString() ?? '120';
      _codigoController.text = cycle.codigo ?? '';
      _selectedFamilyId = cycle.cfIdFamilia;
      _selectedBranchId = cycle.cfIdRama;
      _competenciasTextoInicialController.text = cycle.competenciasTextoInicial ?? '';
      _prospectivaDescripcionController.text = cycle.prospectivaDescripcion ?? '';
      _competencies = List.from(cycle.competenciasCpps);
      _cualificaciones = List.from(cycle.cualificaciones);
      _prospectivas = List.from(cycle.prospectivas);
      _objetivosGenerales = List.from(cycle.objetivosGenerales);
    } else {
      // Set default values
      _durationController.text = '2000';
      _ectsController.text = '120';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _durationController.dispose();
    _ectsController.dispose();
    _codigoController.dispose();
    _competenciasTextoInicialController.dispose();
    _prospectivaDescripcionController.dispose();
    super.dispose();
  }

  void _addCompetency() {
    setState(() {
      _competencies.add(
        CompetenciaCpps(
          idCiclo: int.tryParse(widget.cycle?.id ?? '0') ?? 0,
          letra: String.fromCharCode(97 + _competencies.length), // a, b, c...
          descripcion: '',
          orden: _competencies.length + 1,
        ),
      );
    });
  }

  void _removeCompetency(int index) {
    setState(() {
      _competencies.removeAt(index);
    });
  }

  void _updateCompetency(int index, String value) {
    setState(() {
      _competencies[index] = _competencies[index].copyWith(
        descripcion: value,
      );
    });
  }

  void _addCualificacion() {
    setState(() {
      _cualificaciones.add(
        Cualificacion(
          idCiclo: int.tryParse(widget.cycle?.id ?? '0') ?? 0,
          tipo: 'completa',
          tituloCualificacion: '',
        ),
      );
    });
  }

  void _removeCualificacion(int index) {
    setState(() {
      _cualificaciones.removeAt(index);
    });
  }

  void _updateCualificacion(int index, String field, String value) {
    setState(() {
      switch (field) {
        case 'tipo':
          _cualificaciones[index] = _cualificaciones[index].copyWith(tipo: value);
          break;
        case 'titulo':
          _cualificaciones[index] = _cualificaciones[index].copyWith(tituloCualificacion: value);
          break;
        case 'codigo':
          _cualificaciones[index] = _cualificaciones[index].copyWith(codigo: value);
          break;
        case 'tituloAsociado':
          _cualificaciones[index] = _cualificaciones[index].copyWith(tituloAsociado: value);
          break;
      }
    });
  }

  void _addProspectiva() {
    setState(() {
      _prospectivas.add(
        Prospectiva(
          idCiclo: int.tryParse(widget.cycle?.id ?? '0') ?? 0,
          descripcion: '',
          orden: _prospectivas.length + 1,
        ),
      );
    });
  }

  void _removeProspectiva(int index) {
    setState(() {
      _prospectivas.removeAt(index);
    });
  }

  void _updateProspectiva(int index, String value) {
    setState(() {
      _prospectivas[index] = _prospectivas[index].copyWith(
        descripcion: value,
      );
    });
  }

  void _addObjetivoGeneral() {
    setState(() {
      _objetivosGenerales.add(
        ObjetivoGeneral(
          idCiclo: int.tryParse(widget.cycle?.id ?? '0') ?? 0,
          descripcion: '',
          orden: _objetivosGenerales.length + 1,
        ),
      );
    });
  }

  void _removeObjetivoGeneral(int index) {
    setState(() {
      _objetivosGenerales.removeAt(index);
    });
  }

  void _updateObjetivoGeneral(int index, String value) {
    setState(() {
      _objetivosGenerales[index] = _objetivosGenerales[index].copyWith(
        descripcion: value,
      );
    });
  }

  void _saveCycle() {
    if (_formKey.currentState!.validate()) {
      final now = DateTime.now();

      final cycle = ProfessionalCycle(
        id: widget.cycle?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text,
        codigo: _codigoController.text.isNotEmpty ? _codigoController.text : null,
        level: _selectedLevel,
        duration: int.parse(_durationController.text),
        ectsCredits: double.tryParse(_ectsController.text),
        cfIdFamilia: _selectedFamilyId,
        cfIdRama: _selectedBranchId,
        competenciasTextoInicial: _competenciasTextoInicialController.text.isNotEmpty ? _competenciasTextoInicialController.text : null,
        prospectivaDescripcion: _prospectivaDescripcionController.text.isNotEmpty ? _prospectivaDescripcionController.text : null,
        competenciasCpps: _competencies.where((c) => c.descripcion.isNotEmpty).toList(),
        cualificaciones: _cualificaciones.where((c) => c.tituloCualificacion.isNotEmpty).toList(),
        prospectivas: _prospectivas.where((p) => p.descripcion.isNotEmpty).toList(),
        objetivosGenerales: _objetivosGenerales.where((o) => o.descripcion.isNotEmpty).toList(),
        createdAt: widget.cycle?.createdAt ?? now,
        updatedAt: now,
      );

      Navigator.pop(context, cycle);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.cycle != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Ciclo Formativo' : 'Nuevo Ciclo Formativo'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        actions: [
          TextButton(
            onPressed: _saveCycle,
            child: const Text(
              'Guardar',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spacingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBasicInfoSection(theme),
              const SizedBox(height: AppTheme.spacingL),
              _buildLevelAndFamilySection(theme),
              const SizedBox(height: AppTheme.spacingL),
              _buildCompetenciesSection(theme),
              const SizedBox(height: AppTheme.spacingL),
              _buildCualificacionesSection(theme),
              const SizedBox(height: AppTheme.spacingL),
              _buildProspectivasSection(theme),
              const SizedBox(height: AppTheme.spacingL),
              _buildObjetivosGeneralesSection(theme),
              const SizedBox(height: AppTheme.spacingXL),
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información Básica',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppTheme.spacingL),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Título del Ciclo Formativo',
                border: OutlineInputBorder(),
                helperText: 'Nombre completo del ciclo formativo',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Este campo es obligatorio';
                }
                return null;
              },
            ),
            const SizedBox(height: AppTheme.spacingL),
            TextFormField(
              controller: _codigoController,
              decoration: const InputDecoration(
                labelText: 'Código del Ciclo (Opcional)',
                border: OutlineInputBorder(),
                helperText: 'Código identificativo del ciclo',
              ),
            ),
            const SizedBox(height: AppTheme.spacingL),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _durationController,
                    decoration: const InputDecoration(
                      labelText: 'Duración (horas)',
                      border: OutlineInputBorder(),
                      helperText: 'Duración total en horas',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Este campo es obligatorio';
                      }
                      if (int.tryParse(value) == null) {
                        return 'Debe ser un número válido';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: AppTheme.spacingL),
                Expanded(
                  child: TextFormField(
                    controller: _ectsController,
                    decoration: const InputDecoration(
                      labelText: 'Créditos ECTS',
                      border: OutlineInputBorder(),
                      helperText: 'Equivalencia en créditos ECTS',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Este campo es obligatorio';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Debe ser un número válido';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelAndFamilySection(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Clasificación',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppTheme.spacingL),
            DropdownButtonFormField<CycleLevel>(
              initialValue: _selectedLevel,
              decoration: const InputDecoration(
                labelText: 'Nivel del Ciclo',
                border: OutlineInputBorder(),
              ),
              items: CycleLevel.values.map((level) {
                return DropdownMenuItem(
                  value: level,
                  child: Text(level.displayName),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedLevel = value;
                  });
                }
              },
            ),
            const SizedBox(height: AppTheme.spacingL),
            DropdownButtonFormField<int>(
              initialValue: _selectedFamilyId,
              decoration: const InputDecoration(
                labelText: 'Familia Profesional',
                border: OutlineInputBorder(),
              ),
              items: ProfessionalFamilies.values.map((family) {
                return DropdownMenuItem<int>(
                  value: family.idFamilia,
                  child: Text(family.nombre),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedFamilyId = value;
                  });
                }
              },
            ),
            const SizedBox(height: AppTheme.spacingL),
            DropdownButtonFormField<int>(
              initialValue: _selectedBranchId,
              decoration: const InputDecoration(
                labelText: 'Rama del Conocimiento',
                border: OutlineInputBorder(),
              ),
              items: KnowledgeBranches.values.map((branch) {
                return DropdownMenuItem<int>(
                  value: branch.idRama,
                  child: Text(branch.nombre),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedBranchId = value;
                  });
                }
              },
            ),
            const SizedBox(height: AppTheme.spacingL),
            TextFormField(
              controller: _competenciasTextoInicialController,
              decoration: const InputDecoration(
                labelText: 'Texto inicial de competencias (Opcional)',
                border: OutlineInputBorder(),
                helperText: 'Texto introductorio para las competencias',
                alignLabelWithHint: true,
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
        padding: const EdgeInsets.all(AppTheme.spacingL),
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
            const SizedBox(height: AppTheme.spacingL),
            ..._competencies.asMap().entries.map((entry) {
              final index = entry.key;
              final competency = entry.value;
              return Container(
                margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        initialValue: competency.descripcion,
                        decoration: InputDecoration(
                          labelText: 'Competencia ${competency.letra})',
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (value) => _updateCompetency(index, value),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _removeCompetency(index),
                      icon: const Icon(Icons.remove_circle),
                      color: Colors.red,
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

  Widget _buildCualificacionesSection(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingL),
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
                  onPressed: _addCualificacion,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Añadir'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingL),
            ..._cualificaciones.asMap().entries.map((entry) {
              final index = entry.key;
              final cualificacion = entry.value;
              return Card(
                margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.spacingM),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Cualificación ${index + 1}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: () => _removeCualificacion(index),
                            icon: const Icon(Icons.delete),
                            color: Colors.red,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spacingM),
                      DropdownButtonFormField<String>(
                        initialValue: cualificacion.tipo,
                        decoration: const InputDecoration(
                          labelText: 'Tipo',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'completa', child: Text('Cualificación Completa')),
                          DropdownMenuItem(value: 'incompleta', child: Text('Cualificación Incompleta')),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            _updateCualificacion(index, 'tipo', value);
                          }
                        },
                      ),
                      const SizedBox(height: AppTheme.spacingM),
                      TextFormField(
                        initialValue: cualificacion.tituloCualificacion,
                        decoration: const InputDecoration(
                          labelText: 'Título de la Cualificación',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) => _updateCualificacion(index, 'titulo', value),
                      ),
                      const SizedBox(height: AppTheme.spacingM),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              initialValue: cualificacion.codigo ?? '',
                              decoration: const InputDecoration(
                                labelText: 'Código (Opcional)',
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (value) => _updateCualificacion(index, 'codigo', value),
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacingM),
                          Expanded(
                            child: TextFormField(
                              initialValue: cualificacion.tituloAsociado ?? '',
                              decoration: const InputDecoration(
                                labelText: 'Título Asociado (Opcional)',
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (value) => _updateCualificacion(index, 'tituloAsociado', value),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildProspectivasSection(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Prospectiva del Sector',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _addProspectiva,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Añadir'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingL),
            TextFormField(
              controller: _prospectivaDescripcionController,
              decoration: const InputDecoration(
                labelText: 'Descripción general de la prospectiva (Opcional)',
                border: OutlineInputBorder(),
                helperText: 'Descripción general del sector',
                alignLabelWithHint: true,
              ),
              maxLines: 3,
            ),
            const SizedBox(height: AppTheme.spacingL),
            ..._prospectivas.asMap().entries.map((entry) {
              final index = entry.key;
              final prospectiva = entry.value;
              return Container(
                margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        initialValue: prospectiva.descripcion,
                        decoration: InputDecoration(
                          labelText: 'Prospectiva ${index + 1}',
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (value) => _updateProspectiva(index, value),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _removeProspectiva(index),
                      icon: const Icon(Icons.remove_circle),
                      color: Colors.red,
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

  Widget _buildObjetivosGeneralesSection(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingL),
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
                  onPressed: _addObjetivoGeneral,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Añadir'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingL),
            ..._objetivosGenerales.asMap().entries.map((entry) {
              final index = entry.key;
              final objetivo = entry.value;
              return Container(
                margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        initialValue: objetivo.descripcion,
                        decoration: InputDecoration(
                          labelText: 'Objetivo ${index + 1}',
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (value) => _updateObjetivoGeneral(index, value),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _removeObjetivoGeneral(index),
                      icon: const Icon(Icons.remove_circle),
                      color: Colors.red,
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

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ),
        const SizedBox(width: AppTheme.spacingL),
        Expanded(
          child: ElevatedButton(
            onPressed: _saveCycle,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: Text(widget.cycle != null ? 'Actualizar Ciclo' : 'Crear Ciclo'),
          ),
        ),
      ],
    );
  }
}