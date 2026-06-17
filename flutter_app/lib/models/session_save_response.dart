/// Modelo que representa la respuesta del servidor al guardar sesiones.
class SessionSaveResponse {
  final String status;
  final List<SavedSession> data;
  final String message;

  SessionSaveResponse({
    required this.status,
    required this.data,
    required this.message,
  });

  factory SessionSaveResponse.fromJson(Map<String, dynamic> json) {
    return SessionSaveResponse(
      status: json['status'] ?? '',
      data: (json['data'] as List?)
          ?.map((item) => SavedSession.fromJson(item))
          .toList() ?? [],
      message: json['message'] ?? '',
    );
  }

  bool get isSuccess => status == 'success';
}

/// Modelo que representa una sesión guardada individual en la respuesta.
class SavedSession {
  final int idSesion;
  final String sesionTitulo;

  SavedSession({
    required this.idSesion,
    required this.sesionTitulo,
  });

  factory SavedSession.fromJson(Map<String, dynamic> json) {
    return SavedSession(
      idSesion: int.parse(json['id_sesion'].toString()),
      sesionTitulo: json['sesion_titulo']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_sesion': idSesion,
      'sesion_titulo': sesionTitulo,
    };
  }
}