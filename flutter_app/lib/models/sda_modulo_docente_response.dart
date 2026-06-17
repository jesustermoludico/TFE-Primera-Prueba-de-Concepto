/// Modelo que representa la respuesta del servidor al obtener SdAs por módulo y docente.
class SdAModuloDocenteResponse {
  final String status;
  final List<SdAData> data;
  final String message;

  SdAModuloDocenteResponse({
    required this.status,
    required this.data,
    required this.message,
  });

  factory SdAModuloDocenteResponse.fromJson(Map<String, dynamic> json) {
    return SdAModuloDocenteResponse(
      status: json['status']?.toString() ?? '',
      data: (json['data'] as List?)
          ?.map((item) => SdAData.fromJson(item))
          .toList() ?? [],
      message: json['message']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'data': data.map((sda) => sda.toJson()).toList(),
      'message': message,
    };
  }

  bool get isSuccess => status == 'success';
  bool get hasData => data.isNotEmpty;
}

/// Modelo que representa una SdA individual.
class SdAData {
  final String idSda;
  final String idModulo;
  final String idDocente;
  final String? sdaNumero;
  final String sdaTitulo;
  final String sdaDescripcion;
  final String? sdaContextoJustificacion;
  final String? sdaContextoVidaCotidiana;
  final String? sdaCentroInteres;
  final String? sdaRetoDesafio;
  final String? sdaProductoFinal;
  final String? sdaTemporalizacion;
  final String? sdaActivacionConocimientosPrevios;
  final String sdaFechaCreacion;
  final String sdaFechaActualizacion;
  final String moduloTitulo;
  final String cfNombre;
  final String idCiclo;

  SdAData({
    required this.idSda,
    required this.idModulo,
    required this.idDocente,
    this.sdaNumero,
    required this.sdaTitulo,
    required this.sdaDescripcion,
    this.sdaContextoJustificacion,
    this.sdaContextoVidaCotidiana,
    this.sdaCentroInteres,
    this.sdaRetoDesafio,
    this.sdaProductoFinal,
    this.sdaTemporalizacion,
    this.sdaActivacionConocimientosPrevios,
    required this.sdaFechaCreacion,
    required this.sdaFechaActualizacion,
    required this.moduloTitulo,
    required this.cfNombre,
    required this.idCiclo,
  });

  factory SdAData.fromJson(Map<String, dynamic> json) {
    return SdAData(
      idSda: json['id_sda']?.toString() ?? '',
      idModulo: json['id_modulo']?.toString() ?? '',
      idDocente: json['id_docente']?.toString() ?? '',
      sdaNumero: json['sda_numero']?.toString(),
      sdaTitulo: json['sda_titulo']?.toString() ?? '',
      sdaDescripcion: json['sda_descripcion']?.toString() ?? '',
      sdaContextoJustificacion: json['sda_contexto_justificacion']?.toString(),
      sdaContextoVidaCotidiana: json['sda_contexto_vida_cotidiana']?.toString(),
      sdaCentroInteres: json['sda_centro_interes']?.toString(),
      sdaRetoDesafio: json['sda_reto_desafio']?.toString(),
      sdaProductoFinal: json['sda_producto_final']?.toString(),
      sdaTemporalizacion: json['sda_temporalizacion']?.toString(),
      sdaActivacionConocimientosPrevios: json['sda_activacion_conocimientos_previos']?.toString(),
      sdaFechaCreacion: json['sda_fecha_creacion']?.toString() ?? '',
      sdaFechaActualizacion: json['sda_fecha_actualizacion']?.toString() ?? '',
      moduloTitulo: json['modulo_titulo']?.toString() ?? '',
      cfNombre: json['cf_nombre']?.toString() ?? '',
      idCiclo: json['id_ciclo']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_sda': idSda,
      'id_modulo': idModulo,
      'id_docente': idDocente,
      'sda_numero': sdaNumero,
      'sda_titulo': sdaTitulo,
      'sda_descripcion': sdaDescripcion,
      'sda_contexto_justificacion': sdaContextoJustificacion,
      'sda_contexto_vida_cotidiana': sdaContextoVidaCotidiana,
      'sda_centro_interes': sdaCentroInteres,
      'sda_reto_desafio': sdaRetoDesafio,
      'sda_producto_final': sdaProductoFinal,
      'sda_temporalizacion': sdaTemporalizacion,
      'sda_activacion_conocimientos_previos': sdaActivacionConocimientosPrevios,
      'sda_fecha_creacion': sdaFechaCreacion,
      'sda_fecha_actualizacion': sdaFechaActualizacion,
      'modulo_titulo': moduloTitulo,
      'cf_nombre': cfNombre,
      'id_ciclo': idCiclo,
    };
  }

  // Propiedades auxiliares para manejo de UI
  String get numeroDisplay => sdaNumero ?? 'S/N';
  String get tituloDisplay => sdaTitulo.isNotEmpty ? sdaTitulo : 'Sin título';
  String get descripcionResumen {
    if (sdaDescripcion.isEmpty) return 'Sin descripción';
    return sdaDescripcion.length > 150
        ? '${sdaDescripcion.substring(0, 150)}...'
        : sdaDescripcion;
  }

  bool get tieneContextoCompleto =>
      sdaContextoJustificacion != null &&
      sdaContextoVidaCotidiana != null &&
      sdaCentroInteres != null &&
      sdaRetoDesafio != null &&
      sdaProductoFinal != null;

  bool get estaCompleta =>
      sdaTitulo.isNotEmpty &&
      sdaDescripcion.isNotEmpty &&
      tieneContextoCompleto &&
      sdaTemporalizacion != null &&
      sdaActivacionConocimientosPrevios != null;
}