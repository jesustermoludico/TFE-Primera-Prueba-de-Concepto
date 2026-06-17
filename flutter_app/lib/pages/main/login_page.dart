import 'package:flutter/material.dart';
import 'package:thinkeducation/pages/main/welcome.dart';
import 'package:thinkeducation/pages/main/terminos_page.dart';
import 'package:thinkeducation/services/api/api_service.dart';
import 'package:thinkeducation/services/api/api_models.dart';
import 'package:thinkeducation/models/docente_response.dart';
import 'package:thinkeducation/pages/main/account_singleton.dart';
import 'package:thinkeducation/services/api/endpoints.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _passwordVisible = false;
  bool _acceptTerms = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Cargar datos guardados al iniciar la página
    _loadSavedData();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Carga los datos guardados en SharedPreferences y redirige automáticamente si existe sesión
  Future<void> _loadSavedData() async {
    final account = AccountSingleton();
    await account.loadFromPreferences();

    if (account.isLoggedIn && mounted) {
      // Usuario ya autenticado, redirigir a Welcome
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const WelcomePage()),
      );
    }
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Por favor, ingresa tu email';
    }
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Por favor, ingresa un email válido';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor, ingresa tu contraseña';
    }
    return null;
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!_acceptTerms) {
      _showErrorDialog('Debes aceptar los términos y condiciones');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final apiService = ApiService();
      final response = await apiService.post(
        ApiRequest(
          endpoint: ApiEndpoints.docentesLogin, // coincide con la ruta del backend
          data: {
            'email': _emailController.text.trim(),
            'password': _passwordController.text,
          },
        ),
      );

      if (response.isSuccess && response.data != null) {
        final docenteResponse =
            DocenteResponse.fromJson(response.data as Map<String, dynamic>);
        final account = AccountSingleton();
        account.setDocenteData(docenteResponse.data);

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const WelcomePage()),
          );
        }
      } else {
        final errorData = response.data as Map<String, dynamic>?;
        final errorMessage =
            errorData?['messages']?['error'] ?? 'Error de autenticación';
        _showErrorDialog(errorMessage);
      }
    } catch (e) {
      _showErrorDialog('Error de conexión. Inténtalo de nuevo.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _recoverPassword() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      _showErrorDialog(
          'Por favor, ingresa tu email para recuperar la contraseña');
      return;
    }

    // Usamos el mismo validador que en el formulario
    if (_validateEmail(email) != null) {
      _showErrorDialog('Por favor, ingresa un email válido');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final apiService = ApiService();
      final response = await apiService.post(
        ApiRequest(
          endpoint: ApiEndpoints.docenteRecupass, // coincide con la ruta del backend
          data: {
            'email': email,
          },
        ),
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        final tempPassword = data['temp_password'] as String? ?? '';
        if (tempPassword.isEmpty) {
          _showErrorDialog(
              'Se ha generado la contraseña, pero no se ha recibido correctamente desde el servidor.');
        } else {
          _showPasswordDialog(tempPassword);
        }
      } else {
        final errorData = response.data as Map<String, dynamic>?;
        final errorMessage =
            errorData?['messages']?['error'] ?? 'Error al generar contraseña temporal';
        _showErrorDialog(errorMessage);
      }
    } catch (e) {
      _showErrorDialog('Error de conexión. Inténtalo de nuevo.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }

  void _showPasswordDialog(String tempPassword) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contraseña temporal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Tu nueva contraseña temporal es:'),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                tempPassword,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Courier',
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Usa esta contraseña para iniciar sesión y cámbiala por una nueva.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Content area
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(top: 20),
                  decoration: BoxDecoration(
                    color: theme.cardTheme.color,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        // si tu versión de Flutter no soporta withValues,
                        // cambia a withOpacity(0.15)
                        color: theme.shadowColor.withValues(alpha: 0.15),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Iniciar Sesión',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 32),

                          // Campo Email
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            validator: _validateEmail,
                            decoration: InputDecoration(
                              labelText: 'Email',
                              prefixIcon: const Icon(Icons.email),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Campo Password
                          TextFormField(
                            controller: _passwordController,
                            obscureText: !_passwordVisible,
                            validator: _validatePassword,
                            decoration: InputDecoration(
                              labelText: 'Contraseña',
                              prefixIcon: const Icon(Icons.lock),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _passwordVisible
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _passwordVisible = !_passwordVisible;
                                  });
                                },
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Checkbox términos
                          Row(
                            children: [
                              Checkbox(
                                value: _acceptTerms,
                                onChanged: (value) {
                                  setState(() {
                                    _acceptTerms = value ?? false;
                                  });
                                },
                              ),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const TerminosPage(),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    'Acepto los términos y condiciones',
                                    style: TextStyle(
                                      color: theme.primaryColor,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Botón Entrar
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: theme.primaryColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: _isLoading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                  : const Text(
                                      'Entrar',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Botón Recuperar
                          TextButton(
                            onPressed: _isLoading ? null : _recoverPassword,
                            child: const Text('¿Olvidaste tu contraseña?'),
                          ),
                        ],
                      ),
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
}
