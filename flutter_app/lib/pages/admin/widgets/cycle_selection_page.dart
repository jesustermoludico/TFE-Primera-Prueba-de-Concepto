import 'package:flutter/material.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/models/module.dart';
import 'package:thinkeducation/models/cycle_detail.dart';
import 'package:thinkeducation/services/api/api_service.dart';
import 'package:thinkeducation/services/api/api_models.dart';
import 'package:thinkeducation/services/api/endpoints.dart';
import 'package:thinkeducation/pages/admin/widgets/cycle_form_page.dart';

class CycleSelectionPage extends StatefulWidget {
  final Module module;
  final Function(String cycleId) onCycleLinked;

  const CycleSelectionPage({
    super.key,
    required this.module,
    required this.onCycleLinked,
  });

  @override
  State<CycleSelectionPage> createState() => _CycleSelectionPageState();
}

class _CycleSelectionPageState extends State<CycleSelectionPage> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();
  List<CycleDetail> _cycles = [];
  List<CycleDetail> _filteredCycles = [];
  CycleDetail? _selectedCycle;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _apiService.initialize(environment: 'development');
    _loadCycles();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _apiService.dispose();
    super.dispose();
  }

  Future<void> _loadCycles() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final request = ApiRequest(endpoint: ApiEndpoints.cycles);
      final response = await _apiService.get<Map<String, dynamic>>(request);

      if (response.isSuccess && response.data != null) {
        final cycles = CycleDetail.fromServerResponse(response.data!);

        setState(() {
          _cycles = cycles;
          _filteredCycles = cycles;
          _selectedCycle = cycles.isNotEmpty ? cycles.first : null;
          _isLoading = false;
        });
      } else {
        throw ApiException(response.message ?? 'Error loading cycles');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error cargando ciclos: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  void _filterCycles(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredCycles = _cycles;
      } else {
        _filteredCycles = _cycles.where((cycle) =>
            cycle.cfNombre.toLowerCase().contains(query.toLowerCase()) ||
            cycle.fpNombre.toLowerCase().contains(query.toLowerCase())
        ).toList();
      }
    });
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _filterCycles('');
    });
  }

  void _showCreateCycleForm() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CycleFormPage(
          onSave: (cycleData) {
            _createCycle(cycleData);
            Navigator.pop(context);
          },
        ),
      ),
    );
    // Reload cycles after returning from form
    await _loadCycles();
  }

  void _showEditCycleForm(CycleDetail cycle) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CycleFormPage(
          cycle: cycle,
          onSave: (cycleData) {
            _updateCycle(cycle.idCiclo, cycleData);
            Navigator.pop(context);
          },
        ),
      ),
    );
    // Reload cycles after returning from form
    await _loadCycles();
  }

  Future<void> _createCycle(Map<String, dynamic> cycleData) async {
    try {
      final request = ApiRequest(
        endpoint: ApiEndpoints.cycles,
        data: cycleData,
      );

      final response = await _apiService.post<Map<String, dynamic>>(request);

      if (response.isSuccess) {
        await _loadCycles();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ciclo creado exitosamente'),
              backgroundColor: AppTheme.successColor,
            ),
          );
        }
      } else {
        throw ApiException(response.message ?? 'Error creating cycle');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creando ciclo: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  Future<void> _updateCycle(String cycleId, Map<String, dynamic> cycleData) async {
    try {
      final request = ApiRequest(
        endpoint: ApiEndpoints.cycleDetail,
        pathParams: {'id': cycleId},
        data: cycleData,
      );

      final response = await _apiService.put<Map<String, dynamic>>(request);

      if (response.isSuccess) {
        await _loadCycles();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ciclo actualizado exitosamente'),
              backgroundColor: AppTheme.successColor,
            ),
          );
        }
      } else {
        throw ApiException(response.message ?? 'Error updating cycle');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error actualizando ciclo: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  Future<void> _linkModuleToCycle() async {
    debugPrint('_linkModuleToCycle called');
    if (_selectedCycle != null) {
      debugPrint('Selected cycle: ${_selectedCycle!.cfNombre} (ID: ${_selectedCycle!.idCiclo})');
      debugPrint('Module: ${widget.module.title} (ID: ${widget.module.id})');
      try {
        final requestData = {
          "id_modulo": int.tryParse(widget.module.id) ?? 0,
          "id_ciclo": int.tryParse(_selectedCycle!.idCiclo) ?? 0,
          "modulo_ciclo_principal": true
        };

        final request = ApiRequest(
          endpoint: ApiEndpoints.moduleCycle,
          data: requestData,
        );

        final response = await _apiService.post<Map<String, dynamic>>(request);

        debugPrint('Link module response: isSuccess=${response.isSuccess}, statusCode=${response.statusCode}, success=${response.success}');
        debugPrint('Response data: ${response.data}');
        debugPrint('Response message: ${response.message}');

        if (response.isSuccess) {
          if (mounted) {
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Módulo "${widget.module.title}" vinculado exitosamente con "${_selectedCycle!.cfNombre}"'),
                backgroundColor: AppTheme.successColor,
              ),
            );
          }

          // Execute callback separately to avoid mixing its errors with linking errors
          try {
            debugPrint('Executing onCycleLinked callback with cycleId: ${_selectedCycle!.idCiclo}');
            widget.onCycleLinked(_selectedCycle!.idCiclo);
            debugPrint('Callback executed successfully');
          } catch (e) {
            // Log callback error but don't show it to user since main operation succeeded
            debugPrint('Callback error after successful linking: $e');
            // Show callback error separately if needed for debugging
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Advertencia: Error en actualización posterior: ${e.toString()}'),
                  backgroundColor: AppTheme.warningColor,
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          }
        } else {
          throw ApiException(response.message ?? 'Error linking module to cycle');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error vinculando módulo: ${e.toString()}'),
              backgroundColor: AppTheme.errorColor,
            ),
          );
        }
      }
    }
  }

  String _getLevelDisplayName(String level) {
    return level;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLargeScreen = MediaQuery.of(context).size.width > 800;

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Vincular "${widget.module.title}" con Ciclo'),
          backgroundColor: theme.appBarTheme.backgroundColor,
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Vincular "${widget.module.title}" con Ciclo'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        actions: [
          IconButton(
            onPressed: _showCreateCycleForm,
            icon: const Icon(Icons.add),
            tooltip: 'Crear Nuevo Ciclo',
          ),
        ],
      ),
      body: Row(
        children: [
          // Left panel - Cycles list
          Expanded(
            flex: isLargeScreen ? 2 : 1,
            child: _buildCyclesList(theme),
          ),

          // Divider
          Container(
            width: 1,
            color: theme.brightness == Brightness.dark
                ? const Color(0xFF38383A)
                : const Color(0xFFC6C6C8),
          ),

          // Right panel - Cycle details
          Expanded(
            flex: isLargeScreen ? 3 : 2,
            child: _buildCycleDetails(theme),
          ),
        ],
      ),
    );
  }

  Widget _buildCyclesList(ThemeData theme) {
    return Container(
      color: theme.scaffoldBackgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Apple-style header
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.spacingM,
              AppTheme.spacingL,
              AppTheme.spacingM,
              AppTheme.spacingS,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Ciclos Formativos',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  onPressed: _showCreateCycleForm,
                  icon: const Icon(Icons.add),
                  iconSize: 24,
                  style: IconButton.styleFrom(
                    foregroundColor: AppTheme.primaryColor,
                    padding: const EdgeInsets.all(AppTheme.spacingS),
                  ),
                ),
              ],
            ),
          ),

          // Subtitle with count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
            child: Text(
              '${_filteredCycles.length} ${_filteredCycles.length == 1 ? 'ciclo' : 'ciclos'}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodySmall?.color,
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacingM),

          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
            child: Container(
              decoration: BoxDecoration(
                color: theme.brightness == Brightness.dark
                    ? const Color(0xFF2C2C2E)
                    : const Color(0xFFF2F2F7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Buscar ciclos...',
                  hintStyle: TextStyle(
                    color: theme.brightness == Brightness.dark
                        ? const Color(0xFF8E8E93)
                        : const Color(0xFF8E8E93),
                    fontSize: 17,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -0.41,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: theme.brightness == Brightness.dark
                        ? const Color(0xFF8E8E93)
                        : const Color(0xFF8E8E93),
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.clear,
                            color: theme.brightness == Brightness.dark
                                ? const Color(0xFF8E8E93)
                                : const Color(0xFF8E8E93),
                          ),
                          onPressed: _clearSearch,
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                style: theme.textTheme.bodyMedium,
                onChanged: _filterCycles,
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacingM),

          // Cycles list
          Expanded(
            child: _filteredCycles.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.work_outline,
                          size: 80,
                          color: theme.textTheme.bodySmall?.color,
                        ),
                        const SizedBox(height: AppTheme.spacingL),
                        Text(
                          _searchController.text.isEmpty ? 'No hay ciclos formativos' : 'No se encontraron ciclos',
                          style: theme.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: AppTheme.spacingS),
                        Text(
                          _searchController.text.isEmpty
                              ? 'Crea tu primer ciclo formativo para comenzar'
                              : 'Intenta con otros términos de búsqueda',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.textTheme.bodySmall?.color,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (_searchController.text.isEmpty) ...[
                          const SizedBox(height: AppTheme.spacingL),
                          ElevatedButton.icon(
                            onPressed: _showCreateCycleForm,
                            icon: const Icon(Icons.add),
                            label: const Text('Crear ciclo'),
                          ),
                        ],
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _filteredCycles.length,
                    itemBuilder: (context, index) {
                      final cycle = _filteredCycles[index];
                      final isSelected = _selectedCycle?.idCiclo == cycle.idCiclo;

                      return Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spacingM,
                          vertical: AppTheme.spacingXS,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppTheme.radiusM),
                          color: isSelected
                              ? AppTheme.primaryColor.withValues(alpha: 0.1)
                              : theme.brightness == Brightness.dark
                                  ? const Color(0xFF2C2C2E)
                                  : const Color(0xFFF2F2F7),
                          border: isSelected
                              ? Border.all(
                                  color: AppTheme.primaryColor,
                                  width: 1.5,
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
                              color: AppTheme.secondaryColor,
                              borderRadius: BorderRadius.circular(AppTheme.radiusS),
                            ),
                            child: Center(
                              child: Text(
                                cycle.cfNombre.isNotEmpty ? cycle.cfNombre.substring(0, 1).toUpperCase() : 'C',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            cycle.cfNombre.isNotEmpty ? cycle.cfNombre : 'Ciclo sin título',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: AppTheme.spacingXS),
                              Text(
                                _getLevelDisplayName(cycle.cfNivel),
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: AppTheme.spacingXS),
                              Row(
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    size: 16,
                                    color: theme.textTheme.bodySmall?.color,
                                  ),
                                  const SizedBox(width: AppTheme.spacingXS),
                                  Text(
                                    '${cycle.cfDuracionHoras}h',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  const SizedBox(width: AppTheme.spacingM),
                                  Icon(
                                    Icons.school,
                                    size: 16,
                                    color: theme.textTheme.bodySmall?.color,
                                  ),
                                  const SizedBox(width: AppTheme.spacingXS),
                                  Text(
                                    '${cycle.cfCreditosEcts} ECTS',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ],
                          ),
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

  Widget _buildCycleDetails(ThemeData theme) {
    if (_selectedCycle == null) {
      return Container(
        color: theme.scaffoldBackgroundColor,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.work_outline,
                size: 120,
                color: theme.textTheme.bodySmall?.color,
              ),
              const SizedBox(height: AppTheme.spacingL),
              Text(
                'Selecciona un ciclo formativo',
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: AppTheme.spacingS),
              Text(
                'Elige un ciclo de la lista para ver sus detalles',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.textTheme.bodySmall?.color,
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
      color: theme.scaffoldBackgroundColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Apple-style header with actions
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cycle.cfNombre.isNotEmpty ? cycle.cfNombre : 'Ciclo sin título',
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingXS),
                      Text(
                        '${_getLevelDisplayName(cycle.cfNivel)} - ${cycle.fpNombre}',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.textTheme.bodySmall?.color,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => _showEditCycleForm(cycle),
                      icon: const Icon(Icons.edit_rounded),
                      style: IconButton.styleFrom(
                        foregroundColor: AppTheme.primaryColor,
                      ),
                      tooltip: 'Editar ciclo',
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: AppTheme.spacingXL),

            // Cycle image placeholder
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: theme.primaryColor.withValues(alpha: 0.1),
                border: Border.all(
                  color: theme.primaryColor.withValues(alpha: 0.3),
                ),
              ),
              child: Icon(
                Icons.work,
                size: 80,
                color: theme.primaryColor,
              ),
            ),

            const SizedBox(height: 24),

            // Cycle info cards
            Row(
              children: [
                Expanded(
                  child: _buildInfoCard(
                    theme,
                    Icons.access_time,
                    'Duración',
                    '${cycle.cfDuracionHoras} horas',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildInfoCard(
                    theme,
                    Icons.school,
                    'ECTS',
                    cycle.cfCreditosEcts.toString(),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _buildInfoCard(
                    theme,
                    Icons.category,
                    'Nivel',
                    _getLevelDisplayName(cycle.cfNivel),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildInfoCard(
                    theme,
                    Icons.work,
                    'Familia',
                    cycle.fpNombre,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Competencias del ciclo
            if (cycle.cfCompetenciasTextoInicial.isNotEmpty) ...[
              Text(
                'Competencias del Título',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: theme.scaffoldBackgroundColor,
                  border: Border.all(
                    color: theme.dividerColor,
                  ),
                ),
                child: Text(
                  cycle.cfCompetenciasTextoInicial,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Clickable info cards section
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _showCompetenciesPopup(cycle),
                    child: _buildInfoCard(
                      theme,
                      Icons.psychology,
                      'CPPS',
                      '${cycle.competenciasCpps.length}',
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _showQualificationsPopup(cycle),
                    child: _buildInfoCard(
                      theme,
                      Icons.verified,
                      'Cualificaciones',
                      '${cycle.cualificaciones.completas.length + cycle.cualificaciones.incompletas.length}',
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _showProspectivePopup(cycle),
                    child: _buildInfoCard(
                      theme,
                      Icons.trending_up,
                      'Prospectiva',
                      '${cycle.prospectiva.length}',
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _showObjectivesPopup(cycle),
                    child: _buildInfoCard(
                      theme,
                      Icons.flag,
                      'Objetivos',
                      '${cycle.objetivosGenerales.length}',
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Prospective Description
            if (cycle.cfProspectivaDescripcion.isNotEmpty) ...[
              Text(
                'Prospectiva del Sector',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: theme.scaffoldBackgroundColor,
                  border: Border.all(
                    color: theme.dividerColor,
                  ),
                ),
                child: Text(
                  cycle.cfProspectivaDescripcion,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Knowledge Branch
            Text(
              'Rama del Conocimiento',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: theme.cardColor,
                border: Border.all(color: theme.dividerColor),
              ),
              child: Text(
                cycle.rcNombre,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Módulos asociados
            if (cycle.modulos.isNotEmpty) ...[
              Text(
                'Módulos Asociados',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ...cycle.modulos.map((modulo) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: theme.cardColor,
                  border: Border.all(color: theme.dividerColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      modulo.moduloTitulo,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (modulo.moduloDescripcion.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        modulo.moduloDescripcion,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 16,
                          color: theme.textTheme.bodySmall?.color,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${modulo.moduloDuracionHoras}h',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(width: 16),
                        Icon(
                          Icons.school,
                          size: 16,
                          color: theme.textTheme.bodySmall?.color,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${modulo.moduloCreditosEcts} ECTS',
                          style: theme.textTheme.bodySmall,
                        ),
                        if (modulo.moduloCodigoIdentificador.isNotEmpty) ...[
                          const SizedBox(width: 16),
                          Icon(
                            Icons.tag,
                            size: 16,
                            color: theme.textTheme.bodySmall?.color,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            modulo.moduloCodigoIdentificador,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              )),
              const SizedBox(height: 24),
            ],

            // Action buttons
            Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _showEditCycleForm(cycle),
                    icon: const Icon(Icons.edit),
                    label: const Text('Editar Ciclo'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _linkModuleToCycle,
                    icon: const Icon(Icons.link),
                    label: const Text('Vincular con Módulo'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successColor,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showCompetenciesPopup(CycleDetail cycle) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.8,
          constraints: const BoxConstraints(maxWidth: 800, maxHeight: 600),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingM),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppTheme.radiusM),
                    topRight: Radius.circular(AppTheme.radiusM),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.psychology,
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(width: AppTheme.spacingS),
                    Expanded(
                      child: Text(
                        'Competencias Profesionales, Personales y Sociales - ${cycle.cfNombre}',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              // Content
              Expanded(
                child: cycle.competenciasCpps.isEmpty
                    ? const Center(
                        child: Text('No hay competencias profesionales, personales y sociales definidas'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(AppTheme.spacingM),
                        itemCount: cycle.competenciasCpps.length,
                        itemBuilder: (context, index) {
                          final competencia = cycle.competenciasCpps[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
                            child: Padding(
                              padding: const EdgeInsets.all(AppTheme.spacingM),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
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
                                        competencia.ccpsLetra.toUpperCase(),
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      competencia.ccpsDescripcion,
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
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

  void _showQualificationsPopup(CycleDetail cycle) {
    final totalQualifications = cycle.cualificaciones.completas.length + cycle.cualificaciones.incompletas.length;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.8,
          constraints: const BoxConstraints(maxWidth: 800, maxHeight: 600),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingM),
                decoration: BoxDecoration(
                  color: AppTheme.secondaryColor.withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppTheme.radiusM),
                    topRight: Radius.circular(AppTheme.radiusM),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.verified,
                      color: AppTheme.secondaryColor,
                    ),
                    const SizedBox(width: AppTheme.spacingS),
                    Expanded(
                      child: Text(
                        'Cualificaciones Profesionales - ${cycle.cfNombre}',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.secondaryColor,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              // Content
              Expanded(
                child: totalQualifications == 0
                    ? const Center(
                        child: Text('No hay cualificaciones profesionales definidas'),
                      )
                    : ListView(
                        padding: const EdgeInsets.all(AppTheme.spacingM),
                        children: [
                          if (cycle.cualificaciones.completas.isNotEmpty) ...[
                            Text(
                              'Cualificaciones Completas (${cycle.cualificaciones.completas.length})',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.successColor,
                              ),
                            ),
                            const SizedBox(height: AppTheme.spacingM),
                            ...cycle.cualificaciones.completas.map((cualif) => _buildQualificationCard(Theme.of(context), cualif, true)),
                            const SizedBox(height: AppTheme.spacingL),
                          ],
                          if (cycle.cualificaciones.incompletas.isNotEmpty) ...[
                            Text(
                              'Cualificaciones Incompletas (${cycle.cualificaciones.incompletas.length})',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.warningColor,
                              ),
                            ),
                            const SizedBox(height: AppTheme.spacingM),
                            ...cycle.cualificaciones.incompletas.map((cualif) => _buildQualificationCard(Theme.of(context), cualif, false)),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showProspectivePopup(CycleDetail cycle) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.8,
          constraints: const BoxConstraints(maxWidth: 800, maxHeight: 600),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingM),
                decoration: BoxDecoration(
                  color: AppTheme.successColor.withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppTheme.radiusM),
                    topRight: Radius.circular(AppTheme.radiusM),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.trending_up,
                      color: AppTheme.successColor,
                    ),
                    const SizedBox(width: AppTheme.spacingS),
                    Expanded(
                      child: Text(
                        'Prospectiva Profesional - ${cycle.cfNombre}',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.successColor,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              // Content
              Expanded(
                child: cycle.prospectiva.isEmpty
                    ? const Center(
                        child: Text('No hay prospectiva profesional definida'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(AppTheme.spacingM),
                        itemCount: cycle.prospectiva.length,
                        itemBuilder: (context, index) {
                          final prosp = cycle.prospectiva[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
                            child: Padding(
                              padding: const EdgeInsets.all(AppTheme.spacingM),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: AppTheme.secondaryColor,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Center(
                                      child: Text(
                                        prosp.prospectivaOrden,
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      prosp.prospectivaDescripcion,
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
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

  void _showObjectivesPopup(CycleDetail cycle) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.8,
          constraints: const BoxConstraints(maxWidth: 800, maxHeight: 600),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingM),
                decoration: BoxDecoration(
                  color: AppTheme.warningColor.withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppTheme.radiusM),
                    topRight: Radius.circular(AppTheme.radiusM),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.flag,
                      color: AppTheme.warningColor,
                    ),
                    const SizedBox(width: AppTheme.spacingS),
                    Expanded(
                      child: Text(
                        'Objetivos Generales - ${cycle.cfNombre}',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.warningColor,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              // Content
              Expanded(
                child: cycle.objetivosGenerales.isEmpty
                    ? const Center(
                        child: Text('No hay objetivos generales definidos'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(AppTheme.spacingM),
                        itemCount: cycle.objetivosGenerales.length,
                        itemBuilder: (context, index) {
                          final objetivo = cycle.objetivosGenerales[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
                            child: Padding(
                              padding: const EdgeInsets.all(AppTheme.spacingM),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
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
                                        objetivo.ogOrden,
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      objetivo.ogDescripcion,
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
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

  Widget _buildInfoCard(ThemeData theme, IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: theme.scaffoldBackgroundColor,
        border: Border.all(
          color: theme.dividerColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: theme.primaryColor,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.textTheme.bodySmall?.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQualificationCard(ThemeData theme, CualificacionDetail cualif, bool isComplete) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: theme.cardColor,
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isComplete ? AppTheme.successColor : AppTheme.warningColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isComplete ? Icons.check : Icons.warning,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  cualif.cualificacionTituloCualificacion,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Código: ${cualif.cualificacionCodigo}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.textTheme.bodySmall?.color,
            ),
          ),
          if (cualif.cualificacionTituloAsociado.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Título asociado: ${cualif.cualificacionTituloAsociado}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.textTheme.bodySmall?.color,
              ),
            ),
          ],
        ],
      ),
    );
  }
}