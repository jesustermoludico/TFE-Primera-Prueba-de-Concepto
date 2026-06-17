import 'package:flutter/material.dart';
import 'package:thinkeducation/models/module.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/services/api/api_service.dart';
import 'package:thinkeducation/services/api/api_models.dart';
import 'package:thinkeducation/services/api/endpoints.dart';
import 'package:thinkeducation/pages/admin/module_detail_page.dart';
import 'package:thinkeducation/pages/admin/widgets/cycle_selection_page.dart';

class AdminCoursesPage extends StatefulWidget {
  const AdminCoursesPage({super.key});

  @override
  State<AdminCoursesPage> createState() => _AdminCoursesPageState();
}

class _AdminCoursesPageState extends State<AdminCoursesPage> {
  final ApiService _apiService = ApiService();
  List<Module> modules = [];
  List<Module> filteredModules = [];
  Module? selectedModule;
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _apiService.initialize(environment: 'development');
    _loadModules();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _apiService.dispose();
    super.dispose();
  }

  Future<void> _loadModules() async {
    try {
      setState(() {
        _isLoading = true;
      });

      // Use the specific endpoint for complete modules
      final request = ApiRequest(endpoint: ApiEndpoints.modulesComplete);
      final response = await _apiService.get<Map<String, dynamic>>(request);

      if (response.isSuccess && response.data != null) {
        final modulesList = Module.fromServerResponse(response.data!);
        setState(() {
          modules = modulesList;
          filteredModules = modulesList;
          selectedModule = modulesList.isNotEmpty ? modulesList.first : null;
          _isLoading = false;
        });
      } else {
        throw ApiException(response.message ?? 'Error loading modules');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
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

  void _addModule() async {
    final now = DateTime.now();
    final newModule = Module(
      id: '0',
      cycleId: '0',
      title: '',
      durationHours: 0,
      createdAt: now,
      updatedAt: now,
    );

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ModuleDetailPage(
          module: newModule,
          onSave: (module, [moduleJson]) {
            _createModule(module, moduleJson);
            Navigator.pop(context);
          },
        ),
      ),
    );
    // Reload modules after returning from module detail page
    await _loadModules();
  }

  Future<void> _createModule(Module module, [Map<String, dynamic>? moduleJson]) async {
    try {
      final request = ApiRequest(
        endpoint: ApiEndpoints.modules,
        data: moduleJson ?? module.toJson(includeId: false),
      );

      final response = await _apiService.post<Map<String, dynamic>>(request);

      if (response.isSuccess) {
        await _loadModules();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Módulo creado exitosamente'),
              backgroundColor: AppTheme.successColor,
            ),
          );
        }
      } else {
        throw ApiException(response.message ?? 'Error creating module');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creando módulo: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  void _editModule(Module module) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ModuleDetailPage(
          module: module,
          onSave: (updatedModule, [moduleJson]) {
            _updateModule(updatedModule, moduleJson);
            Navigator.pop(context);
          },
          onDelete: () {
            _deleteModule(module);
            Navigator.pop(context);
          },
        ),
      ),
    );
    // Reload modules after returning from module detail page
    await _loadModules();
  }

  Future<void> _updateModule(Module module, [Map<String, dynamic>? moduleJson]) async {
    try {
      final request = ApiRequest(
        endpoint: ApiEndpoints.moduleCompleteDetail,
        pathParams: {'id': module.id},
        data: moduleJson ?? module.toJson(),
      );

      final response = await _apiService.put<Map<String, dynamic>>(request);

      if (response.isSuccess) {
        await _loadModules();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Módulo actualizado exitosamente'),
              backgroundColor: AppTheme.successColor,
            ),
          );
        }
      } else {
        throw ApiException(response.message ?? 'Error updating module');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error actualizando módulo: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  void _deleteModule(Module module) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Módulo'),
        content: Text('¿Estás seguro de que quieres eliminar el módulo "${module.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final request = ApiRequest(
          endpoint: ApiEndpoints.moduleDetail,
          pathParams: {'id': module.id},
        );

        final response = await _apiService.delete<Map<String, dynamic>>(request);

        if (response.isSuccess) {
          await _loadModules();
          setState(() {
            selectedModule = null;
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Módulo eliminado exitosamente'),
                backgroundColor: AppTheme.successColor,
              ),
            );
          }
        } else {
          throw ApiException(response.message ?? 'Error deleting module');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error eliminando módulo: ${e.toString()}'),
              backgroundColor: AppTheme.errorColor,
            ),
          );
        }
      }
    }
  }

  void _configureCurricularDesign(Module module) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ModuleDetailPage(
          module: module,
          onSave: (updatedModule, [moduleJson]) {
            _updateModule(updatedModule, moduleJson);
            Navigator.pop(context);
          },
        ),
      ),
    );
    // Reload modules after returning from module detail page
    await _loadModules();
  }

  void _linkProfessionalCycle(Module module) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CycleSelectionPage(
          module: module,
          onCycleLinked: (cycleId) {
            final updatedModule = module.copyWith(cycleId: cycleId);
            _updateModule(updatedModule);
          },
        ),
      ),
    );
    // Reload modules after returning from cycle selection page
    await _loadModules();
  }

  void _showLearningOutcomesPopup(Module module) {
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
                      Icons.assignment,
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(width: AppTheme.spacingS),
                    Expanded(
                      child: Text(
                        'Resultados de Aprendizaje - ${module.title}',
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
                child: module.learningOutcomes.isEmpty
                    ? const Center(
                        child: Text('No hay resultados de aprendizaje definidos'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(AppTheme.spacingM),
                        itemCount: module.learningOutcomes.length,
                        itemBuilder: (context, index) {
                          final outcome = module.learningOutcomes[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
                            child: Padding(
                              padding: const EdgeInsets.all(AppTheme.spacingM),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'RA ${outcome.order}: ${outcome.description}',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (outcome.evaluationCriteria.isNotEmpty) ...[
                                    const SizedBox(height: AppTheme.spacingM),
                                    Text(
                                      'Criterios de Evaluación:',
                                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: AppTheme.spacingS),
                                    ...outcome.evaluationCriteria.map((criteria) => Padding(
                                          padding: const EdgeInsets.only(left: AppTheme.spacingM, bottom: AppTheme.spacingS),
                                          child: Text(
                                            '• CE ${criteria.order}: ${criteria.description}',
                                            style: Theme.of(context).textTheme.bodyMedium,
                                          ),
                                        )),
                                  ],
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

  void _showContentBlocksPopup(Module module) {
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
                      Icons.content_paste,
                      color: AppTheme.secondaryColor,
                    ),
                    const SizedBox(width: AppTheme.spacingS),
                    Expanded(
                      child: Text(
                        'Contenidos Básicos - ${module.title}',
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
                child: module.contentBlocks.isEmpty
                    ? const Center(
                        child: Text('No hay bloques de contenido definidos'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(AppTheme.spacingM),
                        itemCount: module.contentBlocks.length,
                        itemBuilder: (context, index) {
                          final block = module.contentBlocks[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
                            child: Padding(
                              padding: const EdgeInsets.all(AppTheme.spacingM),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Bloque ${block.order}: ${block.title}',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (block.elements.isNotEmpty) ...[
                                    const SizedBox(height: AppTheme.spacingM),
                                    Text(
                                      'Elementos:',
                                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: AppTheme.spacingS),
                                    ...block.elements.map((element) => Padding(
                                          padding: const EdgeInsets.only(left: AppTheme.spacingM, bottom: AppTheme.spacingS),
                                          child: Text(
                                            '• ${element.description}',
                                            style: Theme.of(context).textTheme.bodyMedium,
                                          ),
                                        )),
                                  ],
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

  void _showAssignedTeachersPopup(Module module) {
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
                      Icons.person,
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(width: AppTheme.spacingS),
                    Expanded(
                      child: Text(
                        'Profesores Asignados - ${module.title}',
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
                child: module.assignedTeachers.isEmpty
                    ? const Center(
                        child: Text('No hay profesores asignados a este módulo'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(AppTheme.spacingM),
                        itemCount: module.assignedTeachers.length,
                        itemBuilder: (context, index) {
                          final teacher = module.assignedTeachers[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: AppTheme.primaryColor,
                                child: Text(
                                  teacher.name.isNotEmpty ? teacher.name[0].toUpperCase() : 'P',
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                              title: Text(
                                teacher.fullName,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Rol: ${teacher.roleDisplayName}'),
                                  Text('Email: ${teacher.email}'),
                                  Text('Curso: ${teacher.academicYear}'),
                                ],
                              ),
                              trailing: Text(
                                'Asignado el\n${_formatDate(teacher.assignmentDate)}',
                                style: Theme.of(context).textTheme.bodySmall,
                                textAlign: TextAlign.center,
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

  void _showEnrolledStudentsPopup(Module module) {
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
                      Icons.school,
                      color: AppTheme.secondaryColor,
                    ),
                    const SizedBox(width: AppTheme.spacingS),
                    Expanded(
                      child: Text(
                        'Alumnos Matriculados - ${module.title}',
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
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 64,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Funcionalidad de alumnos en desarrollo',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Esta funcionalidad estará disponible próximamente',
                        style: TextStyle(color: Colors.grey),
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
  }

  void _filterModules(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredModules = modules;
      } else {
        filteredModules = modules
            .where((module) =>
                module.title.toLowerCase().contains(query.toLowerCase()) ||
                (module.description?.toLowerCase().contains(query.toLowerCase()) ?? false) ||
                (module.identifierCode?.toLowerCase().contains(query.toLowerCase()) ?? false))
            .toList();
      }
    });
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _filterModules('');
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Formación Profesional - Módulos'),
          backgroundColor: theme.appBarTheme.backgroundColor,
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Formación Profesional - Módulos'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        actions: [
          IconButton(
            onPressed: _addModule,
            icon: const Icon(Icons.add),
            tooltip: 'Crear Nuevo Módulo',
          ),
        ],
      ),
      body: Row(
        children: [
          // Master View - Module List
          Expanded(
            flex: isLandscape ? 2 : 1,
            child: _buildModuleList(theme),
          ),

          // Divider - Apple style
          Container(
            width: 1,
            color: theme.brightness == Brightness.dark
                ? const Color(0xFF38383A)
                : const Color(0xFFC6C6C8),
          ),

          // Detail View - Module Details
          Expanded(
            flex: isLandscape ? 3 : 2,
            child: _buildModuleDetail(theme),
          ),
        ],
      ),
    );
  }

  Widget _buildModuleList(ThemeData theme) {
    return Container(
      color: theme.scaffoldBackgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Apple-style header with proper spacing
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
                  'Módulos',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w700, // Apple Large Title weight
                  ),
                ),
                IconButton(
                  onPressed: _addModule,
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
              '${filteredModules.length} ${filteredModules.length == 1 ? 'módulo' : 'módulos'}',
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
                onChanged: _filterModules,
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacingM),
          Expanded(
            child: filteredModules.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.library_books_outlined,
                          size: 80, // Larger, more Apple-like
                          color: theme.textTheme.bodySmall?.color,
                        ),
                        const SizedBox(height: AppTheme.spacingL),
                        Text(
                          _searchController.text.isEmpty ? 'No hay módulos' : 'No se encontraron módulos',
                          style: theme.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: AppTheme.spacingS),
                        Text(
                          _searchController.text.isEmpty
                              ? 'Crea tu primer módulo para comenzar'
                              : 'Intenta con otros términos de búsqueda',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.textTheme.bodySmall?.color,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (_searchController.text.isEmpty) ...[
                          const SizedBox(height: AppTheme.spacingL),
                          ElevatedButton.icon(
                            onPressed: _addModule,
                            icon: const Icon(Icons.add),
                            label: const Text('Crear módulo'),
                          ),
                        ],
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredModules.length,
                    itemBuilder: (context, index) {
                      final module = filteredModules[index];
                      final isSelected = selectedModule?.id == module.id;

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
                              color: AppTheme.primaryColor,
                              borderRadius: BorderRadius.circular(AppTheme.radiusS),
                            ),
                            child: Center(
                              child: Text(
                                module.title.isNotEmpty ? module.title.substring(0, 1).toUpperCase() : 'M',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            module.title.isNotEmpty ? module.title : 'Módulo sin título',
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
                              if (module.identifierCode != null)
                                Text(
                                  'Código: ${module.identifierCode}',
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
                                    '${module.durationHours}h',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  if (module.ectsCredits != null) ...[
                                    const SizedBox(width: AppTheme.spacingM),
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
                            ],
                          ),
                          onTap: () {
                            setState(() {
                              selectedModule = module;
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

  Widget _buildModuleDetail(ThemeData theme) {
    if (selectedModule == null) {
      return Container(
        color: theme.scaffoldBackgroundColor,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.library_books_outlined,
                size: 120,
                color: theme.textTheme.bodySmall?.color,
              ),
              const SizedBox(height: AppTheme.spacingL),
              Text(
                'Selecciona un módulo',
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: AppTheme.spacingS),
              Text(
                'Elige un módulo de la lista para ver sus detalles',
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

    final module = selectedModule!;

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
                        module.title.isNotEmpty ? module.title : 'Módulo sin título',
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w700, // Apple Large Title weight
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingXS),
                      if (module.cycleName != null)
                        Text(
                          '${module.cycleName} - ${module.cycleLevel ?? 'Sin nivel'}',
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
                      onPressed: () => _editModule(module),
                      icon: const Icon(Icons.edit_rounded),
                      style: IconButton.styleFrom(
                        foregroundColor: AppTheme.primaryColor,
                      ),
                      tooltip: 'Editar módulo',
                    ),
                    IconButton(
                      onPressed: () => _deleteModule(module),
                      icon: const Icon(Icons.delete_rounded),
                      style: IconButton.styleFrom(
                        foregroundColor: AppTheme.errorColor,
                      ),
                      tooltip: 'Eliminar módulo',
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: AppTheme.spacingXL),

            // Module image placeholder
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
                Icons.library_books,
                size: 80,
                color: theme.primaryColor,
              ),
            ),

            const SizedBox(height: 24),

            // Module info cards
            Row(
              children: [
                Expanded(
                  child: _buildInfoCard(
                    theme,
                    Icons.access_time,
                    'Duración',
                    '${module.durationHours} horas',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildInfoCard(
                    theme,
                    Icons.school,
                    'ECTS',
                    module.ectsCredits?.toString() ?? 'No asignado',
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
                    Icons.tag,
                    'Código',
                    module.identifierCode ?? 'Sin código',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildInfoCard(
                    theme,
                    Icons.people,
                    'Profesores',
                    '${module.assignedTeachers.length}',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _showLearningOutcomesPopup(module),
                    child: _buildInfoCard(
                      theme,
                      Icons.assignment,
                      'RA',
                      '${module.learningOutcomes.length}',
                      isClickable: true,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _showContentBlocksPopup(module),
                    child: _buildInfoCard(
                      theme,
                      Icons.content_paste,
                      'Bloques',
                      '${module.contentBlocks.length}',
                      isClickable: true,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Description
            if (module.description != null) ...[
              Text(
                'Descripción',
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
                  module.description!,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Pedagogical Orientations
            if (module.pedagogicalOrientations != null) ...[
              Text(
                'Orientaciones Pedagógicas',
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
                  module.pedagogicalOrientations!,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              const SizedBox(height: 24),
            ],

            //Ciclos formativos asociados
            const SizedBox(height: 14),

            // Professional Cycles Associated
            if (module.professionalCycles.isNotEmpty) ...[
              Text(
                'Ciclos Formativos Asociados',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ...module.professionalCycles.map((cycle) => Container(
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
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: cycle.isPrincipalCycle
                                ? AppTheme.primaryColor.withValues(alpha: 0.1)
                                : AppTheme.secondaryColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            cycle.isPrincipalCycle ? 'Principal' : 'Secundario',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cycle.isPrincipalCycle
                                  ? AppTheme.primaryColor
                                  : AppTheme.secondaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (cycle.cfCodigoCiclo != null)
                          Text(
                            cycle.cfCodigoCiclo!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      cycle.cfNombre,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${cycle.cfNivel} - ${cycle.familiaProfesional}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.textTheme.bodySmall?.color,
                      ),
                    ),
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
                          '${cycle.cfDuracionHoras}h',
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
                          '${cycle.cfCreditosEcts} ECTS',
                          style: theme.textTheme.bodySmall,
                        ),
                        const Spacer(),
                        Text(
                          cycle.ramaConocimiento,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Asociado el: ${_formatDateString(cycle.moduloCicloFechaAsociacion)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              )),
              const SizedBox(height: 24),
            ],

            // Additional action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showAssignedTeachersPopup(module),
                    icon: const Icon(Icons.person),
                    label: const Text('Profesores'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryColor,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showEnrolledStudentsPopup(module),
                    icon: const Icon(Icons.school),
                    label: const Text('Alumnos'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.secondaryColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Assigned teachers
            if (module.assignedTeachers.isNotEmpty) ...[
              Text(
                'Profesores Asignados',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ...module.assignedTeachers.map((teacher) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: theme.cardColor,
                      border: Border.all(color: theme.dividerColor),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppTheme.primaryColor,
                          child: Text(
                            teacher.name.isNotEmpty ? teacher.name[0].toUpperCase() : 'P',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                teacher.fullName,
                                style: theme.textTheme.titleMedium,
                              ),
                              Text(
                                teacher.roleDisplayName,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.textTheme.bodySmall?.color,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )),
              const SizedBox(height: 24),
            ],

            Text(
              'Fechas',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Creado: ${_formatDate(module.createdAt)}',
              style: theme.textTheme.bodyMedium,
            ),
            Text(
              'Última actualización: ${_formatDate(module.updatedAt)}',
              style: theme.textTheme.bodyMedium,
            ),

            const SizedBox(height: 32),

            // Action buttons
            Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _editModule(module),
                    icon: const Icon(Icons.edit),
                    label: const Text('Editar Módulo'),
                  ),
                ),
                //const SizedBox(height: 12),
                //SizedBox(
                //  width: double.infinity,
                //  child: OutlinedButton.icon(
                //    onPressed: () => _configureCurricularDesign(module),
                //    icon: const Icon(Icons.school),
                //    label: const Text('Configurar Diseño Curricular'),
                //  ),
                //),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _linkProfessionalCycle(module),
                    icon: const Icon(Icons.work),
                    label: const Text('Vincular Ciclo Profesional'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(ThemeData theme, IconData icon, String label, String value, {bool isClickable = false}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: theme.scaffoldBackgroundColor,
        border: Border.all(
          color: isClickable ? AppTheme.primaryColor.withValues(alpha: 0.3) : theme.dividerColor,
          width: isClickable ? 1.5 : 1,
        ),
        boxShadow: isClickable ? [
          BoxShadow(
            color: AppTheme.primaryColor.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ] : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: isClickable ? AppTheme.primaryColor : theme.primaryColor,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.textTheme.bodySmall?.color,
                ),
              ),
              if (isClickable) ...[
                const Spacer(),
                Icon(
                  Icons.touch_app,
                  size: 16,
                  color: AppTheme.primaryColor.withValues(alpha: 0.7),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: isClickable ? AppTheme.primaryColor : null,
            ),
          ),
          if (isClickable) ...[
            const SizedBox(height: 4),
            Text(
              'Toca para ver detalles',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppTheme.primaryColor.withValues(alpha: 0.7),
                fontSize: 11,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatDateString(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return _formatDate(date);
    } catch (e) {
      return dateString.split(' ').first; // Return just the date part if parsing fails
    }
  }
}