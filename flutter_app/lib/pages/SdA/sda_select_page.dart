import 'package:flutter/material.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/models/cycle_detail.dart';
import 'package:thinkeducation/models/module.dart';
import 'package:thinkeducation/models/module_learning_outcome.dart';
import 'package:thinkeducation/models/module_content_block.dart';
import 'package:thinkeducation/models/assigned_teacher.dart';
import 'package:thinkeducation/models/module_professional_cycle.dart';
import 'package:thinkeducation/services/api/api_service.dart';
import 'package:thinkeducation/services/api/api_models.dart';
import 'package:thinkeducation/services/api/endpoints.dart';
import 'package:thinkeducation/pages/SdA/sda_page.dart';
import 'package:thinkeducation/pages/SdA/sda_lists_page.dart';
import 'package:thinkeducation/pages/module_course/module_course_plan.dart';

class SdASelectPage extends StatefulWidget {
  const SdASelectPage({super.key});

  @override
  State<SdASelectPage> createState() => _SdASelectPageState();
}

class _SdASelectPageState extends State<SdASelectPage> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _moduleSearchController = TextEditingController();

  List<CycleDetail> _cycles = [];
  List<CycleDetail> _filteredCycles = [];
  List<Module> _modules = [];
  List<Module> _filteredModules = [];

  CycleDetail? _selectedCycle;
  bool _isLoadingCycles = true;
  bool _isLoadingModules = false;

  @override
  void initState() {
    super.initState();
    _apiService.initialize(environment: 'development');
    _loadCycles();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _moduleSearchController.dispose();
    _apiService.dispose();
    super.dispose();
  }

  Future<void> _loadCycles() async {
    try {
      setState(() {
        _isLoadingCycles = true;
      });

      final request = ApiRequest(endpoint: ApiEndpoints.cycles);
      final response = await _apiService.get<Map<String, dynamic>>(request);

      if (response.isSuccess && response.data != null) {
        final cycles = CycleDetail.fromServerResponse(response.data!);

        setState(() {
          _cycles = cycles;
          _filteredCycles = cycles;
          _isLoadingCycles = false;
        });
      } else {
        throw ApiException(response.message ?? 'Error loading cycles');
      }
    } catch (e) {
      setState(() {
        _isLoadingCycles = false;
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

  Future<void> _loadModulesForCycle(String cycleId) async {
    try {
      setState(() {
        _isLoadingModules = true;
        _modules = [];
        _filteredModules = [];
        _moduleSearchController.clear();
      });

      final request = ApiRequest(
        endpoint: ApiEndpoints.modulesByCycle,
        pathParams: {'id': cycleId},
      );
      final response = await _apiService.get<Map<String, dynamic>>(request);

      if (response.isSuccess && response.data != null) {
        final modules = Module.fromServerResponse(response.data!);

        setState(() {
          _modules = modules;
          _filteredModules = modules;
          _isLoadingModules = false;
        });
      } else {
        throw ApiException(response.message ?? 'Error loading modules');
      }
    } catch (e) {
      setState(() {
        _isLoadingModules = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error cargando módulos: ${e.toString()}'),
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

  void _filterModules(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredModules = _modules;
      } else {
        _filteredModules = _modules.where((module) =>
            module.title.toLowerCase().contains(query.toLowerCase()) ||
            (module.description?.toLowerCase().contains(query.toLowerCase()) == true) ||
            (module.identifierCode?.toLowerCase().contains(query.toLowerCase()) == true)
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

  void _clearModuleSearch() {
    setState(() {
      _moduleSearchController.clear();
      _filterModules('');
    });
  }

  void _selectCycle(CycleDetail cycle) {
    setState(() {
      _selectedCycle = cycle;
    });
    _loadModulesForCycle(cycle.idCiclo);
  }

  void _navigateToSdAPage(Module module) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SdAPage(
          moduleId: module.id,
          cycleId: _selectedCycle!.idCiclo, 
        ),
      ),
    );
  }

  void _navigateToSdAListsPage(Module module) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SdAListsPage(
          moduleId: module.id,
          cycleId: _selectedCycle!.idCiclo,
          moduleData: {
            'id': module.id,
            'title': module.title,
            'identifierCode': module.identifierCode,
            'durationHours': module.durationHours,
          },
          cycleData: {
            'idCiclo': _selectedCycle!.idCiclo,
            'cf_nombre': _selectedCycle!.cfNombre,
            'cf_codigo_ciclo': _selectedCycle!.cfCodigoCiclo,
            'cf_nivel': _selectedCycle!.cfNivel,
          },
        ),
      ),
    );
  }

  void _navigateToModuleCoursePlan(Module module) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ModuleCoursePlanPage(
          moduleData: {
            'id': module.id,
            'title': module.title,
            'identifierCode': module.identifierCode,
            'durationHours': module.durationHours,
          },
          cycleData: {
            'idCiclo': _selectedCycle!.idCiclo,
            'cf_nombre': _selectedCycle!.cfNombre,
            'cf_codigo_ciclo': _selectedCycle!.cfCodigoCiclo,
            'cf_nivel': _selectedCycle!.cfNivel,
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLargeScreen = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seleccionar Módulo para SdAs'),
        backgroundColor: theme.appBarTheme.backgroundColor,
      ),
      body: _isLoadingCycles
          ? const Center(child: CircularProgressIndicator())
          : Row(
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

                // Right panel - Modules list
                Expanded(
                  flex: isLargeScreen ? 2 : 1,
                  child: _buildModulesList(theme),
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
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.spacingM,
              AppTheme.spacingL,
              AppTheme.spacingM,
              AppTheme.spacingS,
            ),
            child: Text(
              'Ciclos Formativos',
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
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
                              ? 'No se encontraron ciclos formativos'
                              : 'Intenta con otros términos de búsqueda',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.textTheme.bodySmall?.color,
                          ),
                          textAlign: TextAlign.center,
                        ),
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
                        child: Stack(
                          children: [
                            ListTile(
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
                                    cycle.cfNivel,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: AppTheme.spacingXS),
                                  Text(
                                    cycle.fpNombre,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppTheme.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                              onTap: () => _selectCycle(cycle),
                            ),
                            // Botón de currículum del ciclo posicionado en la esquina superior derecha
                            Positioned(
                              top: 8,
                              right: 8,
                              child: IconButton(
                                onPressed: () => _showCycleCurriculumDialog(cycle),
                                icon: const Icon(Icons.school, size: 16),
                                style: IconButton.styleFrom(
                                  backgroundColor: theme.brightness == Brightness.dark
                                      ? const Color(0xFF3A3A3C)
                                      : const Color(0xFFE5E5EA),
                                  foregroundColor: AppTheme.primaryColor,
                                  padding: const EdgeInsets.all(6),
                                  minimumSize: const Size(28, 28),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(AppTheme.radiusS),
                                  ),
                                ),
                                tooltip: 'Ver currículum del ciclo',
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildModulesList(ThemeData theme) {
    if (_selectedCycle == null) {
      return Container(
        color: theme.scaffoldBackgroundColor,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.school_outlined,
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
                'Elige un ciclo de la lista para ver sus módulos',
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

    return Container(
      color: theme.scaffoldBackgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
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
                Text(
                  'Módulos del Ciclo',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppTheme.spacingXS),
                Text(
                  _selectedCycle!.cfNombre,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // Subtitle with count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
            child: Text(
              '${_filteredModules.length} ${_filteredModules.length == 1 ? 'módulo' : 'módulos'}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodySmall?.color,
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacingM),

          // Search bar for modules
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
                controller: _moduleSearchController,
                decoration: InputDecoration(
                  hintText: 'Buscar módulos...',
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
                  suffixIcon: _moduleSearchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.clear,
                            color: theme.brightness == Brightness.dark
                                ? const Color(0xFF8E8E93)
                                : const Color(0xFF8E8E93),
                          ),
                          onPressed: _clearModuleSearch,
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                style: theme.textTheme.bodyMedium,
                onChanged: _filterModules,
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacingM),

          // Modules list
          Expanded(
            child: _isLoadingModules
                ? const Center(child: CircularProgressIndicator())
                : _filteredModules.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _modules.isEmpty ? Icons.library_books_outlined : Icons.search_off,
                              size: 80,
                              color: theme.textTheme.bodySmall?.color,
                            ),
                            const SizedBox(height: AppTheme.spacingL),
                            Text(
                              _modules.isEmpty
                                  ? 'No hay módulos vinculados'
                                  : 'No se encontraron módulos',
                              style: theme.textTheme.headlineMedium,
                            ),
                            const SizedBox(height: AppTheme.spacingS),
                            Text(
                              _modules.isEmpty
                                  ? 'Este ciclo formativo no tiene módulos vinculados'
                                  : 'Intenta con otros términos de búsqueda',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.textTheme.bodySmall?.color,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
                        itemCount: _filteredModules.length,
                        itemBuilder: (context, index) {
                          final module = _filteredModules[index];

                          return Container(
                            margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(AppTheme.radiusM),
                              color: theme.brightness == Brightness.dark
                                  ? const Color(0xFF2C2C2E)
                                  : const Color(0xFFF2F2F7),
                              border: Border.all(
                                color: theme.dividerColor.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(AppTheme.spacingM),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 48,
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: AppTheme.successColor,
                                          borderRadius: BorderRadius.circular(AppTheme.radiusS),
                                        ),
                                        child: Center(
                                          child: Text(
                                            module.title.isNotEmpty ? module.title.substring(0, 1).toUpperCase() : 'M',
                                            style: theme.textTheme.titleLarge?.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppTheme.spacingM),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              module.title,
                                              style: theme.textTheme.titleMedium?.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            if (module.identifierCode?.isNotEmpty == true) ...[
                                              const SizedBox(height: AppTheme.spacingXS),
                                              Text(
                                                'Código: ${module.identifierCode}',
                                                style: theme.textTheme.bodySmall?.copyWith(
                                                  color: theme.textTheme.bodySmall?.color,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),

                                  if (module.description?.isNotEmpty == true) ...[
                                    const SizedBox(height: AppTheme.spacingM),
                                    Text(
                                      module.description!,
                                      style: theme.textTheme.bodyMedium,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],

                                  const SizedBox(height: AppTheme.spacingM),

                                  Row(
                                    children: [
                                      if (module.durationHours > 0) ...[
                                        Icon(
                                          Icons.access_time,
                                          size: 16,
                                          color: theme.textTheme.bodySmall?.color,
                                        ),
                                        const SizedBox(width: AppTheme.spacingXS),
                                        Text(
                                          '${module.durationHours}h',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                        const SizedBox(width: AppTheme.spacingM),
                                      ],
                                      if (module.ectsCredits != null && module.ectsCredits! > 0) ...[
                                        Icon(
                                          Icons.school,
                                          size: 16,
                                          color: theme.textTheme.bodySmall?.color,
                                        ),
                                        const SizedBox(width: AppTheme.spacingXS),
                                        Text(
                                          '${module.ectsCredits} ECTS',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ],
                                  ),

                                  const SizedBox(height: AppTheme.spacingM),

                                  Row(
                                    children: [
                                      // Botón de currículum del módulo
                                      IconButton(
                                        onPressed: () => _showModuleCurriculumDialog(module),
                                        icon: const Icon(Icons.description, size: 18),
                                        style: IconButton.styleFrom(
                                          backgroundColor: theme.brightness == Brightness.dark
                                              ? const Color(0xFF3A3A3C)
                                              : const Color(0xFFE5E5EA),
                                          foregroundColor: AppTheme.primaryColor,
                                          padding: const EdgeInsets.all(8),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(AppTheme.radiusS),
                                          ),
                                        ),
                                        tooltip: 'Ver currículum del módulo',
                                      ),
                                      const Spacer(),
                                      ElevatedButton.icon(
                                        onPressed: () => _navigateToModuleCoursePlan(module),
                                        icon: const Icon(Icons.school, size: 16),
                                        label: const Text('Planificar curso'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppTheme.secondaryColor,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(AppTheme.radiusS),
                                          ),
                                          textStyle: theme.textTheme.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      // Botón Ver SdAs
                                      ElevatedButton.icon(
                                        onPressed: () => _navigateToSdAListsPage(module),
                                        icon: const Icon(Icons.list, size: 16),
                                        label: const Text('Ver SdAs'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppTheme.secondaryColor,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(AppTheme.radiusS),
                                          ),
                                          textStyle: theme.textTheme.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      // Botón Crear SdAs más pequeño y ajustado a la derecha
                                      ElevatedButton.icon(
                                        onPressed: () => _navigateToSdAPage(module),
                                        icon: const Icon(Icons.add_task, size: 16),
                                        label: const Text('Crear SdAs'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppTheme.primaryColor,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(AppTheme.radiusS),
                                          ),
                                          textStyle: theme.textTheme.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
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
    );
  }

  // Métodos para mostrar popups de currículum
  void _showCycleCurriculumDialog(CycleDetail cycle) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          height: MediaQuery.of(context).size.height * 0.8,
          constraints: const BoxConstraints(maxWidth: 1000, maxHeight: 700),
          child: _buildCycleCurriculumContent(cycle),
        ),
      ),
    );
  }

  void _showModuleCurriculumDialog(Module module) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          height: MediaQuery.of(context).size.height * 0.8,
          constraints: const BoxConstraints(maxWidth: 1000, maxHeight: 700),
          child: _buildModuleCurriculumContent(module),
        ),
      ),
    );
  }

  Widget _buildCycleCurriculumContent(CycleDetail cycle) {
    final theme = Theme.of(context);

    return Column(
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
              Expanded(
                child: Text(
                  'Currículum del Ciclo Formativo',
                  style: theme.textTheme.headlineSmall?.copyWith(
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Información básica del ciclo
                _buildSectionHeader('Información General', theme),
                const SizedBox(height: AppTheme.spacingM),
                _buildInfoRow('Nombre del Ciclo', cycle.cfNombre, theme),
                const SizedBox(height: AppTheme.spacingS),
                _buildInfoRow('Código del Ciclo', cycle.cfCodigoCiclo, theme),
                const SizedBox(height: AppTheme.spacingS),
                _buildInfoRow('Nivel', cycle.cfNivel, theme),
                const SizedBox(height: AppTheme.spacingS),
                _buildInfoRow('Duración', '${cycle.cfDuracionHoras} horas', theme),
                const SizedBox(height: AppTheme.spacingS),
                _buildInfoRow('Créditos ECTS', '${cycle.cfCreditosEcts}', theme),
                const SizedBox(height: AppTheme.spacingS),
                _buildInfoRow('Familia Profesional', cycle.fpNombre, theme),
                const SizedBox(height: AppTheme.spacingS),
                _buildInfoRow('Rama de Conocimiento', cycle.rcNombre, theme),

                const SizedBox(height: AppTheme.spacingL),

                // Competencias generales del ciclo
                if (cycle.cfCompetenciasTextoInicial.isNotEmpty) ...[
                  _buildSectionHeader('Competencia General', theme),
                  const SizedBox(height: AppTheme.spacingM),
                  _buildTextContent(cycle.cfCompetenciasTextoInicial, theme),
                  const SizedBox(height: AppTheme.spacingL),
                ],

                // Competencias profesionales, personales y sociales
                if (cycle.competenciasCpps.isNotEmpty) ...[
                  _buildSectionHeader('Competencias Profesionales, Personales y Sociales', theme),
                  const SizedBox(height: AppTheme.spacingM),
                  ...cycle.competenciasCpps.map((competencia) =>
                    _buildCompetenceItem(competencia, theme)
                  ),
                  const SizedBox(height: AppTheme.spacingL),
                ],

                // Objetivos generales
                if (cycle.objetivosGenerales.isNotEmpty) ...[
                  _buildSectionHeader('Objetivos Generales', theme),
                  const SizedBox(height: AppTheme.spacingM),
                  ...cycle.objetivosGenerales.asMap().entries.map((entry) =>
                    _buildObjectiveItem(entry.key + 1, entry.value, theme)
                  ),
                  const SizedBox(height: AppTheme.spacingL),
                ],

                // Prospectiva profesional
                if (cycle.cfProspectivaDescripcion.isNotEmpty) ...[
                  _buildSectionHeader('Prospectiva Profesional', theme),
                  const SizedBox(height: AppTheme.spacingM),
                  _buildTextContent(cycle.cfProspectivaDescripcion, theme),
                  const SizedBox(height: AppTheme.spacingL),
                ],

                // Detalles de prospectiva
                if (cycle.prospectiva.isNotEmpty) ...[
                  _buildSectionHeader('Detalles de Prospectiva', theme),
                  const SizedBox(height: AppTheme.spacingM),
                  ...cycle.prospectiva.map((prospectiva) =>
                    _buildProspectiveItem(prospectiva, theme)
                  ),
                  const SizedBox(height: AppTheme.spacingL),
                ],

                // Cualificaciones profesionales
                if (cycle.cualificaciones.completas.isNotEmpty || cycle.cualificaciones.incompletas.isNotEmpty) ...[
                  _buildSectionHeader('Cualificaciones Profesionales', theme),
                  const SizedBox(height: AppTheme.spacingM),

                  if (cycle.cualificaciones.completas.isNotEmpty) ...[
                    Text(
                      'Cualificaciones Completas:',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.successColor,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingS),
                    ...cycle.cualificaciones.completas.map((cualificacion) =>
                      _buildQualificationItem(cualificacion, theme)
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                  ],

                  if (cycle.cualificaciones.incompletas.isNotEmpty) ...[
                    Text(
                      'Cualificaciones Incompletas:',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.orange,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingS),
                    ...cycle.cualificaciones.incompletas.map((cualificacion) =>
                      _buildQualificationItem(cualificacion, theme)
                    ),
                    const SizedBox(height: AppTheme.spacingL),
                  ],
                ],

                // Módulos del ciclo
                if (cycle.modulos.isNotEmpty) ...[
                  _buildSectionHeader('Módulos del Ciclo', theme),
                  const SizedBox(height: AppTheme.spacingM),
                  ...cycle.modulos.map((modulo) =>
                    _buildModuleItem(modulo, theme)
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildModuleCurriculumContent(Module module) {
    final theme = Theme.of(context);

    return Column(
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
              Expanded(
                child: Text(
                  'Currículum del Módulo',
                  style: theme.textTheme.headlineSmall?.copyWith(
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Información básica del módulo
                _buildSectionHeader('Información General', theme),
                const SizedBox(height: AppTheme.spacingM),
                _buildInfoRow('Título del Módulo', module.title, theme),
                const SizedBox(height: AppTheme.spacingS),
                if (module.identifierCode?.isNotEmpty == true) ...[
                  _buildInfoRow('Código Identificador', module.identifierCode!, theme),
                  const SizedBox(height: AppTheme.spacingS),
                ],
                _buildInfoRow('Duración', '${module.durationHours} horas', theme),
                const SizedBox(height: AppTheme.spacingS),
                if (module.ectsCredits != null && module.ectsCredits! > 0) ...[
                  _buildInfoRow('Créditos ECTS', '${module.ectsCredits}', theme),
                  const SizedBox(height: AppTheme.spacingS),
                ],
                if (module.cycleName?.isNotEmpty == true) ...[
                  _buildInfoRow('Ciclo Formativo', module.cycleName!, theme),
                  const SizedBox(height: AppTheme.spacingS),
                ],
                if (module.cycleLevel?.isNotEmpty == true) ...[
                  _buildInfoRow('Nivel del Ciclo', module.cycleLevel!, theme),
                  const SizedBox(height: AppTheme.spacingS),
                ],

                const SizedBox(height: AppTheme.spacingL),

                // Descripción del módulo
                if (module.description?.isNotEmpty == true) ...[
                  _buildSectionHeader('Descripción del Módulo', theme),
                  const SizedBox(height: AppTheme.spacingM),
                  _buildTextContent(module.description!, theme),
                  const SizedBox(height: AppTheme.spacingL),
                ],

                // Orientaciones pedagógicas
                if (module.pedagogicalOrientations?.isNotEmpty == true) ...[
                  _buildSectionHeader('Orientaciones Pedagógicas', theme),
                  const SizedBox(height: AppTheme.spacingM),
                  _buildTextContent(module.pedagogicalOrientations!, theme),
                  const SizedBox(height: AppTheme.spacingL),
                ],

                // Resultados de aprendizaje
                if (module.learningOutcomes.isNotEmpty) ...[
                  _buildSectionHeader('Resultados de Aprendizaje', theme),
                  const SizedBox(height: AppTheme.spacingM),
                  ...module.learningOutcomes.asMap().entries.map((entry) =>
                    _buildLearningOutcomeItem(entry.key + 1, entry.value, theme)
                  ),
                  const SizedBox(height: AppTheme.spacingL),
                ],

                // Bloques de contenidos
                if (module.contentBlocks.isNotEmpty) ...[
                  _buildSectionHeader('Bloques de Contenidos', theme),
                  const SizedBox(height: AppTheme.spacingM),
                  ...module.contentBlocks.asMap().entries.map((entry) =>
                    _buildContentBlockItem(entry.key + 1, entry.value, theme)
                  ),
                  const SizedBox(height: AppTheme.spacingL),
                ],

                // Docentes asignados
                if (module.assignedTeachers.isNotEmpty) ...[
                  _buildSectionHeader('Docentes Asignados', theme),
                  const SizedBox(height: AppTheme.spacingM),
                  ...module.assignedTeachers.map((teacher) =>
                    _buildTeacherItem(teacher, theme)
                  ),
                  const SizedBox(height: AppTheme.spacingL),
                ],

                // Ciclos formativos relacionados
                if (module.professionalCycles.isNotEmpty) ...[
                  _buildSectionHeader('Ciclos Formativos Relacionados', theme),
                  const SizedBox(height: AppTheme.spacingM),
                  ...module.professionalCycles.map((cycle) =>
                    _buildProfessionalCycleItem(cycle, theme)
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, ThemeData theme) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 140,
          child: Text(
            '$label:',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.primaryColor,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value.isEmpty ? 'No especificado' : value,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: value.isEmpty ? theme.textTheme.bodySmall?.color : null,
              fontStyle: value.isEmpty ? FontStyle.italic : null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingS, horizontal: AppTheme.spacingM),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
        border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.folder_open,
            color: AppTheme.primaryColor,
            size: 20,
          ),
          const SizedBox(width: AppTheme.spacingS),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextContent(String content, ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark
            ? Colors.grey[800]
            : Colors.grey[100],
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
      ),
      child: Text(
        content.isEmpty ? 'No hay información disponible' : content,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: content.isEmpty ? theme.textTheme.bodySmall?.color : null,
          fontStyle: content.isEmpty ? FontStyle.italic : null,
        ),
      ),
    );
  }

  Widget _buildCompetenceItem(CompetenciaCpps competencia, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingS),
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppTheme.secondaryColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                competencia.ccpsLetra,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppTheme.spacingM),
          Expanded(
            child: Text(
              competencia.ccpsDescripcion,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildObjectiveItem(int index, ObjetivoGeneralDetail objetivo, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingS),
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                '$index',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppTheme.spacingM),
          Expanded(
            child: Text(
              objetivo.ogDescripcion,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProspectiveItem(ProspectivaDetail prospectiva, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingS),
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
      ),
      child: Text(
        prospectiva.prospectivaDescripcion,
        style: theme.textTheme.bodyMedium,
      ),
    );
  }

  Widget _buildQualificationItem(CualificacionDetail cualificacion, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingS),
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.successColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.successColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  cualificacion.cualificacionCodigo,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.successColor,
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spacingS),
              Expanded(
                child: Text(
                  cualificacion.cualificacionTituloCualificacion,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (cualificacion.cualificacionTituloAsociado.isNotEmpty) ...[
            const SizedBox(height: AppTheme.spacingS),
            Text(
              'Título asociado: ${cualificacion.cualificacionTituloAsociado}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.textTheme.bodySmall?.color,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildModuleItem(ModuloDetail modulo, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.successColor,
                  borderRadius: BorderRadius.circular(AppTheme.radiusS),
                ),
                child: Center(
                  child: Text(
                    modulo.moduloTitulo.isNotEmpty ? modulo.moduloTitulo.substring(0, 1).toUpperCase() : 'M',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      modulo.moduloTitulo,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (modulo.moduloCodigoIdentificador.isNotEmpty) ...[
                      const SizedBox(height: AppTheme.spacingXS),
                      Text(
                        'Código: ${modulo.moduloCodigoIdentificador}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.textTheme.bodySmall?.color,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (modulo.moduloDescripcion.isNotEmpty) ...[
            const SizedBox(height: AppTheme.spacingM),
            Text(
              modulo.moduloDescripcion,
              style: theme.textTheme.bodyMedium,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: AppTheme.spacingM),
          Row(
            children: [
              Icon(
                Icons.access_time,
                size: 16,
                color: theme.textTheme.bodySmall?.color,
              ),
              const SizedBox(width: AppTheme.spacingXS),
              Text(
                '${modulo.moduloDuracionHoras}h',
                style: theme.textTheme.bodySmall,
              ),
              if (modulo.moduloCreditosEcts.isNotEmpty) ...[
                const SizedBox(width: AppTheme.spacingM),
                Icon(
                  Icons.school,
                  size: 16,
                  color: theme.textTheme.bodySmall?.color,
                ),
                const SizedBox(width: AppTheme.spacingXS),
                Text(
                  '${modulo.moduloCreditosEcts} ECTS',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLearningOutcomeItem(int index, LearningOutcome outcome, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    'RA$index',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spacingM),
              Expanded(
                child: Text(
                  outcome.description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          if (outcome.evaluationCriteria.isNotEmpty) ...[
            const SizedBox(height: AppTheme.spacingM),
            Text(
              'Criterios de Evaluación:',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: AppTheme.spacingS),
            ...outcome.evaluationCriteria.map((criteria) =>
              Padding(
                padding: const EdgeInsets.only(left: 16, bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('• ', style: theme.textTheme.bodySmall),
                    Expanded(
                      child: Text(
                        criteria.description,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildContentBlockItem(int index, ContentBlock block, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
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
                  color: AppTheme.secondaryColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    '$index',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spacingM),
              Expanded(
                child: Text(
                  block.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (block.elements.isNotEmpty) ...[
            const SizedBox(height: AppTheme.spacingM),
            Text(
              'Elementos:',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: AppTheme.spacingS),
            ...block.elements.map((element) =>
              Padding(
                padding: const EdgeInsets.only(left: 16, bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('• ', style: theme.textTheme.bodySmall),
                    Expanded(
                      child: Text(
                        element.description,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTeacherItem(AssignedTeacher teacher, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingS),
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Icon(
                Icons.person,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: AppTheme.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${teacher.name} ${teacher.lastName}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (teacher.email.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    teacher.email,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.textTheme.bodySmall?.color,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfessionalCycleItem(ModuleProfessionalCycle cycle, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingS),
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            cycle.cfNombre,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          if (cycle.cfNivel.isNotEmpty) ...[
            const SizedBox(height: AppTheme.spacingXS),
            Text(
              'Nivel: ${cycle.cfNivel}',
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