import 'package:flutter/material.dart';
import 'package:thinkeducation/models/course.dart';
import 'package:thinkeducation/pages/admin/widgets/cycle_selection_page.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/pages/courses/course_form_page.dart';
import 'package:thinkeducation/pages/courses/curricular_design_page.dart';
import 'package:thinkeducation/pages/cycles/professional_cycle_selection_page.dart';

class CoursesPage extends StatefulWidget {
  const CoursesPage({super.key});

  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  List<Course> courses = [];
  List<Course> filteredCourses = [];
  Course? selectedCourse;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSampleCourses();
  }

  void _loadSampleCourses() {
    final now = DateTime.now();
    courses = [
      Course(
        id: '1',
        title: 'Introducción a Flutter',
        description: 'Aprende los fundamentos del desarrollo móvil con Flutter desde cero.',
        instructor: 'María García',
        category: 'Desarrollo Móvil',
        duration: 40,
        difficulty: 'Principiante',
        imageUrl: 'https://via.placeholder.com/300x200',
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now,
        rating: 4.5,
        enrolledStudents: 125,
      ),
      Course(
        id: '2',
        title: 'React Avanzado',
        description: 'Domina React con hooks, context API y patrones avanzados.',
        instructor: 'Carlos Rodríguez',
        category: 'Desarrollo Web',
        duration: 60,
        difficulty: 'Avanzado',
        imageUrl: 'https://via.placeholder.com/300x200',
        createdAt: now.subtract(const Duration(days: 15)),
        updatedAt: now,
        rating: 4.8,
        enrolledStudents: 89,
      ),
      Course(
        id: '3',
        title: 'Python para Data Science',
        description: 'Análisis de datos y machine learning con Python y sus librerías.',
        instructor: 'Ana López',
        category: 'Ciencia de Datos',
        duration: 80,
        difficulty: 'Intermedio',
        imageUrl: 'https://via.placeholder.com/300x200',
        createdAt: now.subtract(const Duration(days: 45)),
        updatedAt: now,
        rating: 4.7,
        enrolledStudents: 156,
      ),
    ];
    if (courses.isNotEmpty) {
      selectedCourse = courses.first;
    }
    filteredCourses = courses;
  }

  void _addCourse() async {
    final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => const CourseFormPage()));

    if (result != null && result is Course) {
      setState(() {
        courses.add(result);
        selectedCourse = result;
        _filterCourses(_searchController.text);
      });
    }
  }

  void _editCourse(Course course) async {
    final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => CourseFormPage(course: course)));

    if (result != null && result is Course) {
      setState(() {
        final index = courses.indexWhere((c) => c.id == course.id);
        if (index != -1) {
          courses[index] = result;
          selectedCourse = result;
          _filterCourses(_searchController.text);
        }
      });
    }
  }

  void _deleteCourse(Course course) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Curso'),
        content: Text('¿Estás seguro de que quieres eliminar el curso "${course.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              setState(() {
                courses.removeWhere((c) => c.id == course.id);
                if (selectedCourse?.id == course.id) {
                  selectedCourse = courses.isNotEmpty ? courses.first : null;
                }
                _filterCourses(_searchController.text);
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

  void _configureCurricularDesign(Course course) async {
    final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => CurricularDesignPage(course: course)));

    if (result != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Diseño curricular guardado para: ${course.title}'), duration: const Duration(seconds: 2)));
    }
  }

  void _linkProfessionalCycle(Course course) async {
    //final result = await Navigator.push(
    //  context,
    //  MaterialPageRoute(
    //    builder: (context) => CycleSelectionPage(
    //      module: module,
    //      onCycleLinked: (cycleId) {
    //        final updatedModule = module.copyWith(cycleId: cycleId);
    //        _updateModule(updatedModule);
    //      },
    //    ),
    //  ),
    //);
    //
    //if (result != null && mounted) {
    //  ScaffoldMessenger.of(context).showSnackBar(
    //    SnackBar(
    //      content: Text('Ciclo profesional vinculado para: ${course.title}'),
    //      duration: const Duration(seconds: 2),
    //    ),
    //  );
    //}
  }

  void _toggleCourseStatus(Course course, bool isActive) {
    setState(() {
      final index = courses.indexWhere((c) => c.id == course.id);
      if (index != -1) {
        courses[index] = course.copyWith(isActive: isActive);
        if (selectedCourse?.id == course.id) {
          selectedCourse = courses[index];
        }
        _filterCourses(_searchController.text);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Curso ${isActive ? 'activado' : 'desactivado'}: ${course.title}'), duration: const Duration(seconds: 2)));
  }

  void _filterCourses(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredCourses = courses;
      } else {
        filteredCourses = courses.where((course) => course.title.toLowerCase().contains(query.toLowerCase()) || course.instructor.toLowerCase().contains(query.toLowerCase()) || course.category.toLowerCase().contains(query.toLowerCase())).toList();
      }
    });
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _filterCourses('');
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Cursos'),
        backgroundColor: theme.appBarTheme.backgroundColor,
        actions: [IconButton(onPressed: _addCourse, icon: const Icon(Icons.add), tooltip: 'Crear Nuevo Curso')],
      ),
      body: Row(
        children: [
          // Master View - Course List
          Expanded(flex: isLandscape ? 2 : 1, child: _buildCourseList(theme)),

          // Divider - Apple style
          Container(width: 1, color: theme.brightness == Brightness.dark ? const Color(0xFF38383A) : const Color(0xFFC6C6C8)),

          // Detail View - Course Details
          Expanded(flex: isLandscape ? 3 : 2, child: _buildCourseDetail(theme)),
        ],
      ),
    );
  }

  Widget _buildCourseList(ThemeData theme) {
    return Container(
      color: theme.scaffoldBackgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Apple-style header with proper spacing
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTheme.spacingM, AppTheme.spacingL, AppTheme.spacingM, AppTheme.spacingS),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Cursos',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w700, // Apple Large Title weight
                  ),
                ),
                IconButton(
                  onPressed: _addCourse,
                  icon: const Icon(Icons.add),
                  iconSize: 24,
                  style: IconButton.styleFrom(foregroundColor: AppTheme.primaryColor, padding: const EdgeInsets.all(AppTheme.spacingS)),
                ),
              ],
            ),
          ),
          // Subtitle with count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
            child: Text('${filteredCourses.length} ${filteredCourses.length == 1 ? 'curso' : 'cursos'}', style: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodySmall?.color)),
          ),
          const SizedBox(height: AppTheme.spacingM),

          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
            child: Container(
              decoration: BoxDecoration(color: theme.brightness == Brightness.dark ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7), borderRadius: BorderRadius.circular(10)),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Buscar cursos...',
                  hintStyle: TextStyle(color: theme.brightness == Brightness.dark ? const Color(0xFF8E8E93) : const Color(0xFF8E8E93), fontSize: 17, fontWeight: FontWeight.w400, letterSpacing: -0.41),
                  prefixIcon: Icon(Icons.search, color: theme.brightness == Brightness.dark ? const Color(0xFF8E8E93) : const Color(0xFF8E8E93)),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear, color: theme.brightness == Brightness.dark ? const Color(0xFF8E8E93) : const Color(0xFF8E8E93)),
                          onPressed: _clearSearch,
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                style: theme.textTheme.bodyMedium,
                onChanged: _filterCourses,
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacingM),
          Expanded(
            child: filteredCourses.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.school_outlined,
                          size: 80, // Larger, more Apple-like
                          color: theme.textTheme.bodySmall?.color,
                        ),
                        const SizedBox(height: AppTheme.spacingL),
                        Text(_searchController.text.isEmpty ? 'No hay cursos' : 'No se encontraron cursos', style: theme.textTheme.headlineMedium),
                        const SizedBox(height: AppTheme.spacingS),
                        Text(
                          _searchController.text.isEmpty ? 'Crea tu primer curso para comenzar' : 'Intenta con otros términos de búsqueda',
                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodySmall?.color),
                          textAlign: TextAlign.center,
                        ),
                        if (_searchController.text.isEmpty) ...[const SizedBox(height: AppTheme.spacingL), ElevatedButton.icon(onPressed: _addCourse, icon: const Icon(Icons.add), label: const Text('Crear curso'))],
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredCourses.length,
                    itemBuilder: (context, index) {
                      final course = filteredCourses[index];
                      final isSelected = selectedCourse?.id == course.id;

                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM, vertical: AppTheme.spacingXS),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppTheme.radiusM),
                          color: isSelected
                              ? AppTheme.primaryColor.withValues(alpha: 0.1)
                              : theme.brightness == Brightness.dark
                              ? const Color(0xFF2C2C2E)
                              : const Color(0xFFF2F2F7),
                          border: isSelected ? Border.all(color: AppTheme.primaryColor, width: 1.5) : null,
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM, vertical: AppTheme.spacingS),
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(color: AppTheme.primaryColor, borderRadius: BorderRadius.circular(AppTheme.radiusS)),
                            child: Center(
                              child: Text(
                                course.title.substring(0, 1).toUpperCase(),
                                style: theme.textTheme.titleMedium?.copyWith(color: Colors.black, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                          title: Text(
                            course.title,
                            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: AppTheme.spacingXS),
                              Text(course.instructor, style: theme.textTheme.bodyMedium),
                              const SizedBox(height: AppTheme.spacingXS),
                              Row(
                                children: [
                                  Icon(Icons.star_rounded, size: 16, color: AppTheme.warningColor),
                                  const SizedBox(width: AppTheme.spacingXS),
                                  Text(course.rating.toString(), style: theme.textTheme.bodySmall),
                                  const SizedBox(width: AppTheme.spacingM),
                                  Icon(Icons.people_rounded, size: 16, color: theme.textTheme.bodySmall?.color),
                                  const SizedBox(width: AppTheme.spacingXS),
                                  Text('${course.enrolledStudents}', style: theme.textTheme.bodySmall),
                                ],
                              ),
                            ],
                          ),
                          onTap: () {
                            setState(() {
                              selectedCourse = course;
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

  Widget _buildCourseDetail(ThemeData theme) {
    if (selectedCourse == null) {
      return Container(
        color: theme.scaffoldBackgroundColor,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.school_outlined, size: 120, color: theme.textTheme.bodySmall?.color),
              const SizedBox(height: AppTheme.spacingL),
              Text('Selecciona un curso', style: theme.textTheme.headlineMedium),
              const SizedBox(height: AppTheme.spacingS),
              Text(
                'Elige un curso de la lista para ver sus detalles',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodySmall?.color),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final course = selectedCourse!;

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
                        course.title,
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w700, // Apple Large Title weight
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingXS),
                      Text(course.instructor, style: theme.textTheme.bodyLarge?.copyWith(color: theme.textTheme.bodySmall?.color)),
                    ],
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => _editCourse(course),
                      icon: const Icon(Icons.edit_rounded),
                      style: IconButton.styleFrom(foregroundColor: AppTheme.primaryColor),
                      tooltip: 'Editar curso',
                    ),
                    IconButton(
                      onPressed: () => _deleteCourse(course),
                      icon: const Icon(Icons.delete_rounded),
                      style: IconButton.styleFrom(foregroundColor: AppTheme.errorColor),
                      tooltip: 'Eliminar curso',
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: AppTheme.spacingXL),

            // Course image placeholder
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: theme.primaryColor.withValues(alpha: 0.1),
                border: Border.all(color: theme.primaryColor.withValues(alpha: 0.3)),
              ),
              child: Icon(Icons.school, size: 80, color: theme.primaryColor),
            ),

            const SizedBox(height: 24),

            // Course info cards
            Row(
              children: [
                Expanded(child: _buildInfoCard(theme, Icons.person, 'Instructor', course.instructor)),
                const SizedBox(width: 16),
                Expanded(child: _buildInfoCard(theme, Icons.category, 'Categoría', course.category)),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(child: _buildInfoCard(theme, Icons.access_time, 'Duración', '${course.duration} horas')),
                const SizedBox(width: 16),
                Expanded(child: _buildInfoCard(theme, Icons.signal_cellular_alt, 'Dificultad', course.difficulty)),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(child: _buildInfoCard(theme, Icons.star, 'Calificación', '${course.rating}/5.0')),
                const SizedBox(width: 16),
                Expanded(child: _buildInfoCard(theme, Icons.people, 'Estudiantes', '${course.enrolledStudents}')),
              ],
            ),

            const SizedBox(height: 24),

            // Description
            Text('Descripción', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: theme.scaffoldBackgroundColor,
                border: Border.all(color: theme.dividerColor),
              ),
              child: Text(course.description, style: theme.textTheme.bodyLarge),
            ),

            const SizedBox(height: 24),

            // Status section - Apple style
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingM),
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                borderRadius: BorderRadius.circular(AppTheme.radiusM),
                border: Border.all(color: theme.brightness == Brightness.dark ? const Color(0xFF38383A) : const Color(0xFFC6C6C8), width: 0.5),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(color: course.isActive ? AppTheme.successColor.withValues(alpha: 0.1) : AppTheme.errorColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(AppTheme.radiusS)),
                    child: Icon(course.isActive ? Icons.check_circle_rounded : Icons.cancel_rounded, size: 20, color: course.isActive ? AppTheme.successColor : AppTheme.errorColor),
                  ),
                  const SizedBox(width: AppTheme.spacingM),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Estado del curso', style: theme.textTheme.headlineSmall),
                        Text(course.isActive ? 'Activo' : 'Inactivo', style: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodySmall?.color)),
                      ],
                    ),
                  ),
                  Switch.adaptive(value: course.isActive, onChanged: (value) => _toggleCourseStatus(course, value), activeTrackColor: AppTheme.primaryColor, activeThumbColor: Colors.white),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Text('Fechas', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Creado: ${_formatDate(course.createdAt)}', style: theme.textTheme.bodyMedium),
            Text('Última actualización: ${_formatDate(course.updatedAt)}', style: theme.textTheme.bodyMedium),

            const SizedBox(height: 32),

            // Action buttons
            Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(onPressed: () => _editCourse(course), icon: const Icon(Icons.edit), label: const Text('Editar Curso')),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(onPressed: () => _configureCurricularDesign(course), icon: const Icon(Icons.school), label: const Text('Configurar Diseño Curricular')),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(onPressed: () => _linkProfessionalCycle(course), icon: const Icon(Icons.work), label: const Text('Vincular Ciclo Profesional')),
                ),
              ],
            ),
          ],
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
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: theme.primaryColor),
              const SizedBox(width: 8),
              Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.textTheme.bodySmall?.color)),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
