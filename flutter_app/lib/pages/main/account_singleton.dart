import 'package:thinkeducation/models/docente_response.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

/// Singleton para gestionar los datos de la cuenta del usuario durante toda la aplicación.
class AccountSingleton {
  static final AccountSingleton _instance = AccountSingleton._internal();

  factory AccountSingleton() {
    return _instance;
  }

  AccountSingleton._internal();

  String? _idDocente;
  String? _docenteNombre;
  String? _docenteApellidos;
  String? _docenteEmail;
  String? _docenteTelefono;
  String? _docenteRol;
  String? _docenteFechaCreacion;
  String? _docenteFechaActualizacion;

  // Getters
  String? get idDocente => _idDocente;
  String? get docenteNombre => _docenteNombre;
  String? get docenteApellidos => _docenteApellidos;
  String? get docenteEmail => _docenteEmail;
  String? get docenteTelefono => _docenteTelefono;
  String? get docenteRol => _docenteRol;
  String? get docenteFechaCreacion => _docenteFechaCreacion;
  String? get docenteFechaActualizacion => _docenteFechaActualizacion;

  // Propiedades auxiliares
  String get nombreCompleto => '${_docenteNombre ?? ''} ${_docenteApellidos ?? ''}';
  bool get isLoggedIn => _idDocente != null && _idDocente!.isNotEmpty;
  bool get isAdmin => _docenteRol == 'admin_centro';

  /// Establece los datos del docente desde un objeto DocenteData
  void setDocenteData(DocenteData docente) {
    _idDocente = docente.idDocente;
    _docenteNombre = docente.docenteNombre;
    _docenteApellidos = docente.docenteApellidos;
    _docenteEmail = docente.docenteEmail;
    _docenteTelefono = docente.docenteTelefono;
    _docenteRol = docente.docenteRol;
    _docenteFechaCreacion = docente.docenteFechaCreacion;
    _docenteFechaActualizacion = docente.docenteFechaActualizacion;

    // Guardar automáticamente en SharedPreferences
    _saveToPreferences();
  }

  /// Limpia todos los datos del usuario (logout)
  void clearData() {
    _idDocente = null;
    _docenteNombre = null;
    _docenteApellidos = null;
    _docenteEmail = null;
    _docenteTelefono = null;
    _docenteRol = null;
    _docenteFechaCreacion = null;
    _docenteFechaActualizacion = null;

    // Limpiar también SharedPreferences
    _clearPreferences();
  }

  /// Actualiza un campo específico del docente
  void updateField({
    String? nombre,
    String? apellidos,
    String? email,
    String? telefono,
    String? rol,
  }) {
    if (nombre != null) _docenteNombre = nombre;
    if (apellidos != null) _docenteApellidos = apellidos;
    if (email != null) _docenteEmail = email;
    if (telefono != null) _docenteTelefono = telefono;
    if (rol != null) _docenteRol = rol;
  }

  /// Obtiene todos los datos como un Map
  Map<String, dynamic> toMap() {
    return {
      'id_docente': _idDocente,
      'docente_nombre': _docenteNombre,
      'docente_apellidos': _docenteApellidos,
      'docente_email': _docenteEmail,
      'docente_telefono': _docenteTelefono,
      'docente_rol': _docenteRol,
      'docente_fecha_creacion': _docenteFechaCreacion,
      'docente_fecha_actualizacion': _docenteFechaActualizacion,
    };
  }

  /// Guarda los datos en SharedPreferences
  Future<void> _saveToPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('id_docente', _idDocente ?? '');
      await prefs.setString('docente_nombre', _docenteNombre ?? '');
      await prefs.setString('docente_apellidos', _docenteApellidos ?? '');
      await prefs.setString('docente_email', _docenteEmail ?? '');
      await prefs.setString('docente_telefono', _docenteTelefono ?? '');
      await prefs.setString('docente_rol', _docenteRol ?? '');
      await prefs.setString('docente_fecha_creacion', _docenteFechaCreacion ?? '');
      await prefs.setString('docente_fecha_actualizacion', _docenteFechaActualizacion ?? '');
    } catch (e) {
      // Error al guardar en SharedPreferences, continúa sin interrumpir la aplicación
      debugPrint('Error saving to SharedPreferences: $e');
    }
  }

  /// Carga los datos desde SharedPreferences
  Future<void> loadFromPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final id = prefs.getString('id_docente');
      if (id != null && id.isNotEmpty) {
        _idDocente = id;
        _docenteNombre = prefs.getString('docente_nombre');
        _docenteApellidos = prefs.getString('docente_apellidos');
        _docenteEmail = prefs.getString('docente_email');
        _docenteTelefono = prefs.getString('docente_telefono');
        _docenteRol = prefs.getString('docente_rol');
        _docenteFechaCreacion = prefs.getString('docente_fecha_creacion');
        _docenteFechaActualizacion = prefs.getString('docente_fecha_actualizacion');
      }
    } catch (e) {
      // Error al cargar desde SharedPreferences, continúa con valores vacíos
      debugPrint('Error loading from SharedPreferences: $e');
    }
  }

  /// Limpia los datos de SharedPreferences
  Future<void> _clearPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('id_docente');
      await prefs.remove('docente_nombre');
      await prefs.remove('docente_apellidos');
      await prefs.remove('docente_email');
      await prefs.remove('docente_telefono');
      await prefs.remove('docente_rol');
      await prefs.remove('docente_fecha_creacion');
      await prefs.remove('docente_fecha_actualizacion');
    } catch (e) {
      // Error al limpiar SharedPreferences
      debugPrint('Error clearing SharedPreferences: $e');
    }
  }

  @override
  String toString() {
    return 'AccountSingleton(id: $_idDocente, nombre: $nombreCompleto, email: $_docenteEmail, rol: $_docenteRol)';
  }
}