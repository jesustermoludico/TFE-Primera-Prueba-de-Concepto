import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/models/teacher.dart';
import 'package:thinkeducation/models/educational_center.dart';
import 'package:thinkeducation/services/api/api_service.dart';
import 'package:thinkeducation/services/api/api_models.dart';
import 'package:thinkeducation/services/api/endpoints.dart';
import 'package:thinkeducation/pages/admin/widgets/teacher_form.dart';

class TeachersPage extends StatefulWidget {
  const TeachersPage({super.key});

  @override
  State<TeachersPage> createState() => _TeachersPageState();
}

class _TeachersPageState extends State<TeachersPage> {
  final ApiService _apiService = ApiService();
  List<Teacher> _teachers = [];
  List<Teacher> _filteredTeachers = [];
  List<EducationalCenter> _centers = [];
  Teacher? _selectedTeacher;
  bool _isLoading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _apiService.initialize(environment: 'development');
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _apiService.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    await Future.wait([
      _loadTeachers(),
      _loadCenters(),
    ]);
  }

  Future<void> _loadTeachers() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final request = ApiRequest(endpoint: ApiEndpoints.teachers);
      debugPrint('🔗 Teachers Request URL: ${ApiEndpoints.teachers}');

      final response = await _apiService.get<Map<String, dynamic>>(request);
      debugPrint('📡 Teachers Response: ${response.data}');
      debugPrint('✅ Teachers Success: ${response.isSuccess}');

      if (response.isSuccess && response.data != null) {
        final teachers = Teacher.fromServerResponse(response.data!);
        debugPrint('👨‍🏫 Teachers loaded: ${teachers.length}');

        setState(() {
          _teachers = teachers;
          _filteredTeachers = teachers;
          _isLoading = false;
        });
      } else {
        throw ApiException(response.message ?? 'Error loading teachers');
      }
    } catch (e) {
      debugPrint('❌ Error loading teachers: $e');
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error cargando docentes: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  Future<void> _loadCenters() async {
    try {
      final request = ApiRequest(endpoint: ApiEndpoints.centers);
      final response = await _apiService.get<Map<String, dynamic>>(request);

      if (response.isSuccess && response.data != null) {
        final centers = EducationalCenter.fromServerResponse(response.data!);

        setState(() {
          _centers = centers;
        });
      }
    } catch (e) {
      // Handle error silently for centers loading
      debugPrint('Error loading centers: $e');
    }
  }

  void _filterTeachers(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredTeachers = _teachers;
      } else {
        _filteredTeachers = _teachers.where((teacher) =>
            teacher.fullName.toLowerCase().contains(query.toLowerCase()) ||
            teacher.email.toLowerCase().contains(query.toLowerCase()) ||
            teacher.role.toLowerCase().contains(query.toLowerCase())
        ).toList();
      }
    });
  }

  void _showCreateTeacherForm() {
    showDialog(
      context: context,
      builder: (context) => TeacherForm(
        centers: _centers,
        onSave: (teacher) {
          _createTeacher(teacher);
        },
      ),
    );
  }

  void _showEditTeacherForm(Teacher teacher) {
    showDialog(
      context: context,
      builder: (context) => TeacherForm(
        teacher: teacher,
        centers: _centers,
        onSave: (updatedTeacher) {
          _updateTeacher(updatedTeacher);
        },
      ),
    );
  }

  Future<void> _createTeacher(Teacher teacher) async {
    try {
      final request = ApiRequest(
        endpoint: ApiEndpoints.teachers,
        data: teacher.toJson(includeId: false),
      );

      final response = await _apiService.post<Map<String, dynamic>>(request);

      if (response.isSuccess) {
        await _loadTeachers();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Docente creado exitosamente'),
              backgroundColor: AppTheme.successColor,
            ),
          );
        }
      } else {
        throw ApiException(response.message ?? 'Error creating teacher');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creando docente: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  Future<void> _updateTeacher(Teacher teacher) async {
    try {
      final request = ApiRequest(
        endpoint: ApiEndpoints.teacherDetail,
        pathParams: {'id': teacher.id},
        data: teacher.toJson(includeId: false), // No incluir ID en body, solo en pathParams
      );

      final response = await _apiService.put<Map<String, dynamic>>(request);

      if (response.isSuccess) {
        await _loadTeachers();
        setState(() {
          _selectedTeacher = teacher;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Docente actualizado exitosamente'),
              backgroundColor: AppTheme.successColor,
            ),
          );
        }
      } else {
        throw ApiException(response.message ?? 'Error updating teacher');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error actualizando docente: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  Future<void> _deleteTeacher(Teacher teacher) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Estás seguro de que quieres eliminar a "${teacher.fullName}"?'),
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
          endpoint: ApiEndpoints.teacherDetail,
          pathParams: {'id': teacher.id},
        );

        final response = await _apiService.delete<Map<String, dynamic>>(request);

        if (response.isSuccess) {
          await _loadTeachers();
          setState(() {
            _selectedTeacher = null;
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Docente eliminado exitosamente'),
                backgroundColor: AppTheme.successColor,
              ),
            );
          }
        } else {
          throw ApiException(response.message ?? 'Error deleting teacher');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error eliminando docente: ${e.toString()}'),
              backgroundColor: AppTheme.errorColor,
            ),
          );
        }
      }
    }
  }

  Future<void> _toggleTeacherStatus(Teacher teacher) async {
    final updatedTeacher = teacher.copyWith(isActive: !teacher.isActive);
    await _updateTeacher(updatedTeacher);
  }

  String _getCenterName(String centerId) {
    final center = _centers.firstWhere(
      (c) => c.id == centerId,
      orElse: () => EducationalCenter(
        id: centerId,
        name: 'Centro desconocido',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );
    return center.name;
  }

  String _getRoleDisplayName(String role) {
    switch (role) {
      case 'docente':
        return 'Docente';
      case 'admin_centro':
        return 'Admin Centro';
      case 'coordinador':
        return 'Coordinador';
      default:
        return role;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLargeScreen = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Docentes'),
        centerTitle: true,
      ),
      body: isLargeScreen ? _buildSplitView(theme) : _buildMobileView(theme),
    );
  }

  Widget _buildSplitView(ThemeData theme) {
    return Row(
      children: [
        // Left panel - Teachers list
        Expanded(
          flex: 2,
          child: _buildTeachersList(theme),
        ),

        // Divider
        Container(
          width: 1,
          color: theme.dividerColor,
        ),

        // Right panel - Teacher details
        Expanded(
          flex: 3,
          child: _buildTeacherDetails(theme),
        ),
      ],
    );
  }

  Widget _buildMobileView(ThemeData theme) {
    return _selectedTeacher == null
        ? _buildTeachersList(theme)
        : _buildTeacherDetails(theme);
  }

  Widget _buildTeachersList(ThemeData theme) {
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
                        hintText: 'Buscar docentes...',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: _filterTeachers,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingM),
                  ElevatedButton.icon(
                    onPressed: _showCreateTeacherForm,
                    icon: const Icon(Icons.add),
                    label: const Text('Nuevo'),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Teachers list
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _filteredTeachers.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.person_outlined,
                            size: 64,
                            color: theme.disabledColor,
                          ),
                          const SizedBox(height: AppTheme.spacingM),
                          Text(
                            _searchQuery.isEmpty
                                ? 'No hay docentes'
                                : 'No se encontraron docentes',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.disabledColor,
                            ),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadTeachers,
                      child: ListView.builder(
                        itemCount: _filteredTeachers.length,
                        itemBuilder: (context, index) {
                          final teacher = _filteredTeachers[index];
                          final isSelected = _selectedTeacher?.id == teacher.id;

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
                                  _selectedTeacher = teacher;
                                });
                              },
                              leading: CircleAvatar(
                                backgroundColor: teacher.isActive
                                    ? AppTheme.successColor
                                    : AppTheme.errorColor,
                                child: Text(
                                  '${teacher.firstName[0]}${teacher.lastName[0]}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(
                                teacher.fullName,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(teacher.email),
                                  Text(
                                    '${_getRoleDisplayName(teacher.role)} - ${_getCenterName(teacher.centerId)}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: teacher.isActive
                                          ? AppTheme.successColor
                                          : AppTheme.errorColor,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      teacher.isActive ? 'Activo' : 'Inactivo',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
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

  Widget _buildTeacherDetails(ThemeData theme) {
    if (_selectedTeacher == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_outlined,
              size: 100,
              color: theme.disabledColor,
            ),
            const SizedBox(height: AppTheme.spacingM),
            Text(
              'Selecciona un docente',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.disabledColor,
              ),
            ),
            const SizedBox(height: AppTheme.spacingS),
            Text(
              'Elige un docente de la lista para ver sus detalles',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.disabledColor,
              ),
            ),
          ],
        ),
      );
    }

    final teacher = _selectedTeacher!;
    final isLargeScreen = MediaQuery.of(context).size.width > 800;

    return Column(
      children: [
        // Header with actions
        Container(
          padding: const EdgeInsets.all(AppTheme.spacingM),
          decoration: BoxDecoration(
            color: theme.cardTheme.color,
            border: Border(
              bottom: BorderSide(color: theme.dividerColor),
            ),
          ),
          child: Row(
            children: [
              if (!isLargeScreen)
                IconButton(
                  onPressed: () {
                    setState(() {
                      _selectedTeacher = null;
                    });
                  },
                  icon: const Icon(Icons.arrow_back),
                ),
              CircleAvatar(
                backgroundColor: AppTheme.primaryColor,
                child: Text(
                  '${teacher.firstName[0]}${teacher.lastName[0]}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      teacher.fullName,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _getRoleDisplayName(teacher.role),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.disabledColor,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _showEditTeacherForm(teacher),
                icon: const Icon(Icons.edit),
                tooltip: 'Editar',
              ),
              IconButton(
                onPressed: () => _deleteTeacher(teacher),
                icon: const Icon(Icons.delete),
                tooltip: 'Eliminar',
                color: AppTheme.errorColor,
              ),
            ],
          ),
        ),

        // Teacher details
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status and activation toggle
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: teacher.isActive
                            ? AppTheme.successColor
                            : AppTheme.errorColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            teacher.isActive ? Icons.check_circle : Icons.cancel,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            teacher.isActive ? 'Activo' : 'Inactivo',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Switch(
                      value: teacher.isActive,
                      onChanged: (value) => _toggleTeacherStatus(teacher),
                      activeThumbColor: AppTheme.successColor,
                    ),
                  ],
                ),

                const SizedBox(height: AppTheme.spacingL),

                // Details cards
                _buildDetailCard(
                  theme,
                  'Información Personal',
                  [
                    _buildDetailRow('Nombre', teacher.firstName),
                    _buildDetailRow('Apellidos', teacher.lastName),
                    _buildDetailRow('Email', teacher.email),
                    if (teacher.phoneNumber != null)
                      _buildDetailRow('Teléfono', teacher.phoneNumber!),
                  ],
                ),

                const SizedBox(height: AppTheme.spacingM),

                _buildDetailCard(
                  theme,
                  'Información Laboral',
                  [
                    _buildDetailRow('Rol', _getRoleDisplayName(teacher.role)),
                    _buildDetailRow('Centro', _getCenterName(teacher.centerId)),
                  ],
                ),

                const SizedBox(height: AppTheme.spacingM),

                _buildDetailCard(
                  theme,
                  'Fechas',
                  [
                    _buildDetailRow(
                      'Fecha de creación',
                      '${teacher.createdAt.day}/${teacher.createdAt.month}/${teacher.createdAt.year}',
                    ),
                    _buildDetailRow(
                      'Última actualización',
                      '${teacher.updatedAt.day}/${teacher.updatedAt.month}/${teacher.updatedAt.year}',
                    ),
                  ],
                ),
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
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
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
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: AppTheme.spacingS),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}