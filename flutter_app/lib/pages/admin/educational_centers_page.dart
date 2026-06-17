import 'package:flutter/material.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/models/educational_center.dart';
import 'package:thinkeducation/services/api/api_service.dart';
import 'package:thinkeducation/services/api/api_models.dart';
import 'package:thinkeducation/services/api/endpoints.dart';
import 'package:thinkeducation/pages/admin/widgets/educational_center_form.dart';

class EducationalCentersPage extends StatefulWidget {
  const EducationalCentersPage({super.key});

  @override
  State<EducationalCentersPage> createState() => _EducationalCentersPageState();
}

class _EducationalCentersPageState extends State<EducationalCentersPage> {
  final ApiService _apiService = ApiService();
  List<EducationalCenter> _centers = [];
  List<EducationalCenter> _filteredCenters = [];
  EducationalCenter? _selectedCenter;
  bool _isLoading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _apiService.initialize(environment: 'development');
    _loadCenters();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _apiService.dispose();
    super.dispose();
  }

  Future<void> _loadCenters() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final request = ApiRequest(endpoint: ApiEndpoints.centers);
      final response = await _apiService.get<Map<String, dynamic>>(request);

      if (response.isSuccess && response.data != null) {
        final centers = EducationalCenter.fromServerResponse(response.data!);

        setState(() {
          _centers = centers;
          _filteredCenters = centers;
          _isLoading = false;
        });
      } else {
        throw ApiException(response.message ?? 'Error loading centers');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error cargando centros: ${e.toString()}'), backgroundColor: AppTheme.errorColor));
      }
    }
  }

  void _filterCenters(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredCenters = _centers;
      } else {
        _filteredCenters = _centers
            .where((center) => center.name.toLowerCase().contains(query.toLowerCase()) || (center.city?.toLowerCase().contains(query.toLowerCase()) ?? false) || (center.centerCode?.toLowerCase().contains(query.toLowerCase()) ?? false))
            .toList();
      }
    });
  }

  void _showCreateCenterForm() {
    showDialog(
      context: context,
      builder: (context) => EducationalCenterForm(
        onSave: (center) {
          _createCenter(center);
        },
      ),
    );
  }

  void _showEditCenterForm(EducationalCenter center) {
    showDialog(
      context: context,
      builder: (context) => EducationalCenterForm(
        center: center,
        onSave: (updatedCenter) {
          _updateCenter(updatedCenter);
        },
      ),
    );
  }

  Future<void> _createCenter(EducationalCenter center) async {
    try {
      final request = ApiRequest(
        endpoint: ApiEndpoints.centers,
        data: center.toJson(includeId: false), // No incluir ID para creación
      );

      final response = await _apiService.post<Map<String, dynamic>>(request);

      if (response.isSuccess) {
        await _loadCenters();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Centro creado exitosamente'), backgroundColor: AppTheme.successColor));
        }
      } else {
        throw ApiException(response.message ?? 'Error creating center');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error creando centro: ${e.toString()}'), backgroundColor: AppTheme.errorColor));
      }
    }
  }

  Future<void> _updateCenter(EducationalCenter center) async {
    try {
      final request = ApiRequest(
        endpoint: ApiEndpoints.centerDetail,
        pathParams: {'id': center.id},
        data: center.toJson(includeId: false), // No incluir ID en body, solo en pathParams
      );

      debugPrint(request.endpoint);


      final response = await _apiService.put<Map<String, dynamic>>(request);

      debugPrint('Response: ${response.toString()}');

      if (response.isSuccess) {
        await _loadCenters();
        setState(() {
          _selectedCenter = center;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Centro actualizado exitosamente'), backgroundColor: AppTheme.successColor));
        }
      } else {
        throw ApiException(response.message ?? 'Error updating center');
      }
    } catch (e) {
      if (mounted) {
        //ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error actualizando centro: ${e.toString()}'), backgroundColor: AppTheme.errorColor));
        print(e.toString());
      }
    }
  }

  Future<void> _deleteCenter(EducationalCenter center) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Estás seguro de que quieres eliminar "${center.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final request = ApiRequest(endpoint: ApiEndpoints.centerDetail, pathParams: {'id': center.id});

        final response = await _apiService.delete<Map<String, dynamic>>(request);

        if (response.isSuccess) {
          await _loadCenters();
          setState(() {
            _selectedCenter = null;
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Centro eliminado exitosamente'), backgroundColor: AppTheme.successColor));
          }
        } else {
          throw ApiException(response.message ?? 'Error deleting center');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error eliminando centro: ${e.toString()}'), backgroundColor: AppTheme.errorColor));
        }
      }
    }
  }

  Future<void> _toggleCenterStatus(EducationalCenter center) async {
    final updatedCenter = center.copyWith(isActive: !center.isActive);
    await _updateCenter(updatedCenter);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLargeScreen = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      appBar: AppBar(title: const Text('Centros Educativos'), centerTitle: true),
      body: isLargeScreen ? _buildSplitView(theme) : _buildMobileView(theme),
    );
  }

  Widget _buildSplitView(ThemeData theme) {
    return Row(
      children: [
        // Left panel - Centers list
        Expanded(flex: 2, child: _buildCentersList(theme)),

        // Divider
        Container(width: 1, color: theme.dividerColor),

        // Right panel - Center details
        Expanded(flex: 3, child: _buildCenterDetails(theme)),
      ],
    );
  }

  Widget _buildMobileView(ThemeData theme) {
    return _selectedCenter == null ? _buildCentersList(theme) : _buildCenterDetails(theme);
  }

  Widget _buildCentersList(ThemeData theme) {
    return Column(
      children: [
        // Search bar and add button
        Container(
          padding: const EdgeInsets.all(AppTheme.spacingM),
          decoration: BoxDecoration(
            color: theme.cardTheme.color,
            border: Border(bottom: BorderSide(color: theme.dividerColor)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(hintText: 'Buscar centros...', prefixIcon: Icon(Icons.search), border: OutlineInputBorder()),
                      onChanged: _filterCenters,
                      cursorColor: theme.primaryColor,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingM),
                  ElevatedButton.icon(onPressed: _showCreateCenterForm, icon: const Icon(Icons.add), label: const Text('Nuevo')),
                ],
              ),
            ],
          ),
        ),

        // Centers list
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _filteredCenters.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.school_outlined, size: 64, color: theme.disabledColor),
                      const SizedBox(height: AppTheme.spacingM),
                      Text(_searchQuery.isEmpty ? 'No hay centros educativos' : 'No se encontraron centros', style: theme.textTheme.bodyLarge?.copyWith(color: theme.disabledColor)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadCenters,
                  child: ListView.builder(
                    itemCount: _filteredCenters.length,
                    itemBuilder: (context, index) {
                      final center = _filteredCenters[index];
                      final isSelected = _selectedCenter?.id == center.id;

                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: AppTheme.spacingS, vertical: AppTheme.spacingXS),
                        decoration: BoxDecoration(
                          color: isSelected ? AppTheme.primaryColor.withValues(alpha: 0.1) : theme.cardTheme.color,
                          borderRadius: BorderRadius.circular(AppTheme.radiusS),
                          border: isSelected ? Border.all(color: AppTheme.primaryColor, width: 2) : null,
                        ),
                        child: ListTile(
                          onTap: () {
                            setState(() {
                              _selectedCenter = center;
                            });
                          },
                          leading: CircleAvatar(
                            backgroundColor: center.isActive ? AppTheme.successColor : AppTheme.errorColor,
                            child: Icon(Icons.school, color: Colors.white),
                          ),
                          title: Text(center.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (center.city != null) Text('${center.city}'),
                              if (center.centerCode != null) Text('Código: ${center.centerCode}', style: theme.textTheme.bodySmall),
                            ],
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: center.isActive ? AppTheme.successColor : AppTheme.errorColor, borderRadius: BorderRadius.circular(12)),
                                child: Text(
                                  center.isActive ? 'Activo' : 'Inactivo',
                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildCenterDetails(ThemeData theme) {
    if (_selectedCenter == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.school_outlined, size: 100, color: theme.disabledColor),
            const SizedBox(height: AppTheme.spacingM),
            Text('Selecciona un centro educativo', style: theme.textTheme.headlineSmall?.copyWith(color: theme.disabledColor)),
            const SizedBox(height: AppTheme.spacingS),
            Text('Elige un centro de la lista para ver sus detalles', style: theme.textTheme.bodyMedium?.copyWith(color: theme.disabledColor)),
          ],
        ),
      );
    }

    final center = _selectedCenter!;
    final isLargeScreen = MediaQuery.of(context).size.width > 800;

    return Column(
      children: [
        // Header with actions
        Container(
          padding: const EdgeInsets.all(AppTheme.spacingM),
          decoration: BoxDecoration(
            color: theme.cardTheme.color,
            border: Border(bottom: BorderSide(color: theme.dividerColor)),
          ),
          child: Row(
            children: [
              if (!isLargeScreen)
                IconButton(
                  onPressed: () {
                    setState(() {
                      _selectedCenter = null;
                    });
                  },
                  icon: const Icon(Icons.arrow_back),
                ),
              Expanded(
                child: Text(center.name, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              ),
              IconButton(onPressed: () => _showEditCenterForm(center), icon: const Icon(Icons.edit), tooltip: 'Editar'),
              IconButton(onPressed: () => _deleteCenter(center), icon: const Icon(Icons.delete), tooltip: 'Eliminar', color: AppTheme.errorColor),
            ],
          ),
        ),

        // Center details
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status and activation toggle
                Row(
                  children: [
                    Text('Identificador: ${center.id}'),
                    const SizedBox(width: AppTheme.spacingM),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: center.isActive ? AppTheme.successColor : AppTheme.errorColor, borderRadius: BorderRadius.circular(16)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(center.isActive ? Icons.check_circle : Icons.cancel, color: Colors.white, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            center.isActive ? 'Activo' : 'Inactivo',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Switch(value: center.isActive, onChanged: (value) => _toggleCenterStatus(center), activeThumbColor: AppTheme.successColor),
                  ],
                ),

                const SizedBox(height: AppTheme.spacingL),

                // Details cards
                _buildDetailCard(theme, 'Información General', [_buildDetailRow('Nombre', center.name), if (center.centerCode != null) _buildDetailRow('Código', center.centerCode!)]),

                const SizedBox(height: AppTheme.spacingM),

                _buildDetailCard(theme, 'Ubicación', [
                  if (center.address != null) _buildDetailRow('Dirección', center.address!),
                  if (center.city != null) _buildDetailRow('Ciudad', center.city!),
                  if (center.province != null) _buildDetailRow('Provincia', center.province!),
                  if (center.postalCode != null) _buildDetailRow('Código Postal', center.postalCode!),
                ]),

                const SizedBox(height: AppTheme.spacingM),

                _buildDetailCard(theme, 'Contacto', [if (center.phoneNumber != null) _buildDetailRow('Teléfono', center.phoneNumber!), if (center.email != null) _buildDetailRow('Email', center.email!)]),

                const SizedBox(height: AppTheme.spacingM),

                _buildDetailCard(theme, 'Fechas', [
                  _buildDetailRow('Fecha de creación', '${center.createdAt.day}/${center.createdAt.month}/${center.createdAt.year}'),
                  _buildDetailRow('Última actualización', '${center.updatedAt.day}/${center.updatedAt.month}/${center.updatedAt.year}'),
                ]),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailCard(ThemeData theme, String title, List<Widget> children) {
    if (children.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppTheme.spacingM),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacingS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text('$label:', style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          const SizedBox(width: AppTheme.spacingS),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
