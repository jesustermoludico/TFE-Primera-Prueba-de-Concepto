/// Modelo que representa la respuesta del servidor al hacer login o recuperar datos de docente.
class DocenteResponse {
  final String status;
  final DocenteData data;
  final String message;

  DocenteResponse({
    required this.status,
    required this.data,
    required this.message,
  });

  factory DocenteResponse.fromJson(Map<String, dynamic> json) {
    return DocenteResponse(
      status: json['status'] ?? '',
      data: DocenteData.fromJson(json['data'] ?? {}),
      message: json['message'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'data': data.toJson(),
      'message': message,
    };
  }
}

/// Modelo que representa los datos de un docente.
class DocenteData {
  final String idDocente;
  final String idCentro;
  final String docenteNombre;
  final String docenteApellidos;
  final String docenteEmail;
  final String docenteTelefono;
  final String docenteActivo;
  final String docenteRol;
  final String docenteFechaCreacion;
  final String docenteFechaActualizacion;

  DocenteData({
    required this.idDocente,
    required this.idCentro,
    required this.docenteNombre,
    required this.docenteApellidos,
    required this.docenteEmail,
    required this.docenteTelefono,
    required this.docenteActivo,
    required this.docenteRol,
    required this.docenteFechaCreacion,
    required this.docenteFechaActualizacion,
  });

  factory DocenteData.fromJson(Map<String, dynamic> json) {
    return DocenteData(
      idDocente: json['id_docente']?.toString() ?? '',
      idCentro: json['id_centro']?.toString() ?? '',
      docenteNombre: json['docente_nombre']?.toString() ?? '',
      docenteApellidos: json['docente_apellidos']?.toString() ?? '',
      docenteEmail: json['docente_email']?.toString() ?? '',
      docenteTelefono: json['docente_telefono']?.toString() ?? '',
      docenteActivo: json['docente_activo']?.toString() ?? '',
      docenteRol: json['docente_rol']?.toString() ?? '',
      docenteFechaCreacion: json['docente_fecha_creacion']?.toString() ?? '',
      docenteFechaActualizacion: json['docente_fecha_actualizacion']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_docente': idDocente,
      'id_centro': idCentro,
      'docente_nombre': docenteNombre,
      'docente_apellidos': docenteApellidos,
      'docente_email': docenteEmail,
      'docente_telefono': docenteTelefono,
      'docente_activo': docenteActivo,
      'docente_rol': docenteRol,
      'docente_fecha_creacion': docenteFechaCreacion,
      'docente_fecha_actualizacion': docenteFechaActualizacion,
    };
  }

  String get nombreCompleto => '$docenteNombre $docenteApellidos';
  bool get isActive => docenteActivo == '1';
  bool get isAdmin => docenteRol == 'admin_centro';
}