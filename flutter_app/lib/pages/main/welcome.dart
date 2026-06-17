import 'package:flutter/material.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/pages/courses/courses_page.dart';
import 'package:thinkeducation/pages/schedule/weekly_schedule_page.dart';
import 'package:thinkeducation/pages/students/students_page.dart';
import 'package:thinkeducation/pages/admin/admin_main_page.dart';
import 'package:thinkeducation/pages/SdA/sda_select_page.dart';
import 'package:thinkeducation/pages/main/account_singleton.dart';
import 'package:thinkeducation/pages/main/login_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Top menu bar
              Container(
                height: 80,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF16213E), const Color(0xFF0F3460)]
                        : [const Color(0xFFE3F2FD), const Color(0xFFBBDEFB)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: theme.shadowColor.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildMenuButton(
                        context,
                        Icons.people_rounded,
                        'Alumnos',
                        AppTheme.menuColors['home']!,
                      ),
                      _buildMenuButton(
                        context,
                        Icons.school_rounded,
                        'Cursos',
                        AppTheme.menuColors['courses']!,
                      ),
                      _buildMenuButton(
                        context,
                        Icons.quiz_rounded,
                        'SdAs',
                        AppTheme.menuColors['exams']!,
                      ),
                      _buildMenuButton(
                        context,
                        Icons.analytics_rounded,
                        'Progreso',
                        AppTheme.menuColors['progress']!,
                      ),
                      _buildMenuButton(
                        context,
                        Icons.calendar_today_rounded,
                        'Horario',
                        AppTheme.menuColors['schedule']!,
                      ),
                      _buildMenuButton(
                        context,
                        Icons.library_books_rounded,
                        'Biblioteca',
                        AppTheme.menuColors['library']!,
                      ),
                       _buildMenuButton(
                        context,
                        Icons.chat_rounded,
                        'Admin',
                        AppTheme.menuColors['messages']!,
                      ),
                      _buildMenuButton(
                        context,
                        Icons.settings_rounded,
                        'Ajustes',
                        AppTheme.menuColors['settings']!,
                      ),
                    ],
                  ),
                ),
              ),

              // Content area
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(top: 20),
                  decoration: BoxDecoration(
                    color: theme.cardTheme.color,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: theme.shadowColor.withValues(alpha: 0.15),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () => _showAccountInfo(context),
                          child: Icon(
                            Icons.waves_rounded,
                            size: 100,
                            color: theme.primaryColor,
                          ),
                        ),
                        SizedBox(height: 20),
                        Text(
                          '¡Bienvenido a ThinkEducation!',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Selecciona una opción del menú superior',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.textTheme.bodySmall?.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAccountInfo(BuildContext context) {
    final account = AccountSingleton();
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                Icons.account_circle,
                color: theme.primaryColor,
                size: 28,
              ),
              const SizedBox(width: 12),
              Text(
                'Información de la Cuenta',
                style: TextStyle(
                  color: theme.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildInfoRow('ID:', account.idDocente ?? 'No disponible'),
                _buildInfoRow('Nombre:', account.docenteNombre ?? 'No disponible'),
                _buildInfoRow('Apellidos:', account.docenteApellidos ?? 'No disponible'),
                _buildInfoRow('Email:', account.docenteEmail ?? 'No disponible'),
                _buildInfoRow('Teléfono:', account.docenteTelefono ?? 'No disponible'),
                _buildInfoRow('Rol:', account.docenteRol ?? 'No disponible'),
                _buildInfoRow('Fecha Creación:', account.docenteFechaCreacion ?? 'No disponible'),
                _buildInfoRow('Última Actualización:', account.docenteFechaActualizacion ?? 'No disponible'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cerrar',
                style: TextStyle(color: theme.primaryColor),
              ),
            ),
            TextButton(
              onPressed: () => _logout(context),
              child: Text(
                'Cerrar Sesión',
                style: TextStyle(color: Colors.red[600]),
              ),
            ),
          ],
        );
      },
    );
  }

  void _logout(BuildContext context) async {
    final account = AccountSingleton();

    // Cerrar el popup primero
    Navigator.pop(context);

    // Limpiar datos del usuario
    account.clearData();

    // Navegar a LoginPage
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false, // Remover todas las rutas anteriores
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuButton(
    BuildContext context,
    IconData icon,
    String label,
    Color accentColor,
  ) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            if (label == 'Cursos') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CoursesPage(),
                ),
              );
            } else if (label == 'Horario') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const WeeklySchedulePage(
                    availableCourses: [],
                  ),
                ),
              );
            } else if (label == 'Alumnos') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const StudentsPage(),
                ),
              );
            } else if (label == 'Admin') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminMainPage(),
                ),
              );
            } else if (label == 'SdAs') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SdASelectPage(),
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$label seleccionado'),
                  backgroundColor: accentColor,
                  duration: const Duration(seconds: 1),
                ),
              );
            }
          },
          child: Container(
            width: 120,
            height: 64,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  accentColor.withValues(alpha: 0.2),
                  accentColor.withValues(alpha: 0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: accentColor.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: accentColor,
                  size: 24,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: theme.textTheme.labelLarge?.color ?? Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}