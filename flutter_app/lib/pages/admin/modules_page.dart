import 'package:flutter/material.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/models/module.dart';
import 'package:thinkeducation/services/api/api_service.dart';
import 'package:thinkeducation/services/api/api_models.dart';
import 'package:thinkeducation/services/api/endpoints.dart';
import 'package:thinkeducation/pages/admin/widgets/cycle_selection_page.dart';
import 'package:thinkeducation/pages/admin/module_detail_page.dart';

class ModulesPage extends StatefulWidget {
  const ModulesPage({super.key});

  @override
  State<ModulesPage> createState() => _ModulesPageState();
}

class _ModulesPageState extends State<ModulesPage> {
  final ApiService _apiService = ApiService();
  List<Module> _modules = [];
  List<Module> _filteredModules = [];
  Module? _selectedModule;
  bool _isLoading = true;
  String _searchQuery = '';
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

      final request = ApiRequest(endpoint: ApiEndpoints.modules);
      final response = await _apiService.get<Map<String, dynamic>>(request);

      if (response.isSuccess && response.data != null) {
        final modules = Module.fromServerResponse(response.data!);

        setState(() {
          _modules = modules;
          _filteredModules = modules;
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

  void _filterModules(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredModules = _modules;
      } else {
        _filteredModules = _modules.where((module) =>
            module.title.toLowerCase().contains(query.toLowerCase()) ||
            (module.identifierCode?.toLowerCase().contains(query.toLowerCase()) ?? false)
        ).toList();
      }
    });
  }

  void _showCreateModuleForm() async {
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

  void _showEditModuleForm(Module module) async {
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

  Future<void> _updateModule(Module module, [Map<String, dynamic>? moduleJson]) async {
    try {
      final request = ApiRequest(
        endpoint: ApiEndpoints.moduleDetail,
        pathParams: {'id': module.id},
        data: moduleJson ?? module.toJson(includeId: false),
      );

      final response = await _apiService.put<Map<String, dynamic>>(request);

      if (response.isSuccess) {
        await _loadModules();
        setState(() {
          _selectedModule = module;
        });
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

  Future<void> _deleteModule(Module module) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Estás seguro de que quieres eliminar "${module.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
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
            _selectedModule = null;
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

  void _linkToCycle(Module module) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CycleSelectionPage(
          module: module,
          onCycleLinked: (cycleId) {
            // Update the module with the new cycle ID
            final updatedModule = module.copyWith(cycleId: cycleId);
            _updateModule(updatedModule);
          },
        ),
      ),
    );
    // Reload modules after returning from cycle selection
    await _loadModules();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLargeScreen = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Formación Profesional - Módulos'),
        centerTitle: true,
      ),
      body: isLargeScreen ? _buildSplitView(theme) : _buildMobileView(theme),
    );
  }

  Widget _buildSplitView(ThemeData theme) {
    return Row(
      children: [
        // Left panel - Modules list
        Expanded(
          flex: 2,
          child: _buildModulesList(theme),
        ),

        // Divider
        Container(
          width: 1,
          color: theme.dividerColor,
        ),

        // Right panel - Module details
        Expanded(
          flex: 3,
          child: _selectedModule == null
            ? _buildEmptyDetails(theme)
            : ModuleDetailPage(
                module: _selectedModule!,
                onSave: (updatedModule, [moduleJson]) {
                  _updateModule(updatedModule, moduleJson);
                },
                onDelete: () {
                  _deleteModule(_selectedModule!);
                  setState(() {
                    _selectedModule = null;
                  });
                },
              ),
        ),
      ],
    );
  }

  Widget _buildMobileView(ThemeData theme) {
    return _selectedModule == null
        ? _buildModulesList(theme)
        : ModuleDetailPage(
            module: _selectedModule!,
            onSave: (updatedModule, [moduleJson]) {
              _updateModule(updatedModule, moduleJson);
              setState(() {
                _selectedModule = null;
              });
            },
            onDelete: () {
              _deleteModule(_selectedModule!);
              setState(() {
                _selectedModule = null;
              });
            },
          );
  }

  Widget _buildModulesList(ThemeData theme) {
    return Column(
      children: [
        // Search bar and add button
        Container(
          padding: const EdgeInsets.all(AppTheme.spacingM),
          decoration: BoxDecoration(
            color: theme.cardTheme.color,
            border: Border(
              bottom: BorderSide(color: theme.dividerColor),
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: 'Buscar módulos...',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: _filterModules,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingM),
                  ElevatedButton.icon(
                    onPressed: _showCreateModuleForm,
                    icon: const Icon(Icons.add),
                    label: const Text('Nuevo'),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Modules list
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _filteredModules.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.library_books_outlined,
                            size: 64,
                            color: theme.disabledColor,
                          ),
                          const SizedBox(height: AppTheme.spacingM),
                          Text(
                            _searchQuery.isEmpty
                                ? 'No hay módulos'
                                : 'No se encontraron módulos',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.disabledColor,
                            ),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadModules,
                      child: ListView.builder(
                        itemCount: _filteredModules.length,
                        itemBuilder: (context, index) {
                          final module = _filteredModules[index];
                          final isSelected = _selectedModule?.id == module.id;

                          return Container(
                            margin: const EdgeInsets.symmetric(
                              horizontal: AppTheme.spacingS,
                              vertical: AppTheme.spacingXS,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.primaryColor.withValues(alpha: 0.1)
                                  : theme.cardTheme.color,
                              borderRadius: BorderRadius.circular(AppTheme.radiusS),
                              border: isSelected
                                  ? Border.all(color: AppTheme.primaryColor, width: 2)
                                  : null,
                            ),
                            child: ListTile(
                              onTap: () {
                                setState(() {
                                  _selectedModule = module;
                                });
                              },
                              leading: CircleAvatar(
                                backgroundColor: AppTheme.primaryColor,
                                child: const Icon(
                                  Icons.library_books,
                                  color: Colors.white,
                                ),
                              ),
                              title: Text(
                                module.title,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (module.identifierCode != null)
                                    Text('Código: ${module.identifierCode}'),
                                  Text('${module.durationHours}h - ${module.ectsCredits ?? 0} ECTS'),
                                ],
                              ),
                              trailing: const Icon(Icons.chevron_right),
                            ),
                          );
                        },
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _buildEmptyDetails(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.library_books_outlined,
            size: 100,
            color: theme.disabledColor,
          ),
          const SizedBox(height: AppTheme.spacingM),
          Text(
            'Selecciona un módulo',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.disabledColor,
            ),
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            'Elige un módulo de la lista para ver sus detalles',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.disabledColor,
            ),
          ),
        ],
      ),
    );
  }

}