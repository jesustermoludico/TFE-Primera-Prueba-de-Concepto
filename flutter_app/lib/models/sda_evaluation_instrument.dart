/// Modelo que representa un instrumento de evaluación específico.
class SdAEvaluationInstrument {
  /// Título del instrumento (ej: "Rúbrica de exposición oral").
  final String titulo;

  /// Tipo de evaluación: 'Lista de control' o 'Lista de Valoración'.
  final String tipoEvaluacion;

  /// Tipo de contenido a evaluar: 'RA/CE' o 'Skills'.
  final String tipoContenido;

  /// Quién realiza la evaluación: 'Profesor', 'Alumno' o 'Coevaluación'.
  final String tipoEvaluador;

  /// Descripción detallada del instrumento.
  final String descripcion;

  /// (Opcional) El ID del elemento curricular específico al que está vinculado.
  final String? elementoSeleccionado;

  SdAEvaluationInstrument({
    required this.titulo,
    required this.tipoEvaluacion,
    required this.tipoContenido,
    required this.tipoEvaluador,
    required this.descripcion,
    this.elementoSeleccionado,
  });

  /// Convierte la instancia de [EvaluationInstrument] a un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'titulo': titulo,
      'tipoEvaluacion': tipoEvaluacion,
      'tipoContenido': tipoContenido,
      'tipoEvaluador': tipoEvaluador,
      'descripcion': descripcion,
      'elementoSeleccionado': elementoSeleccionado,
    };
  }

  /// Crea una instancia de [EvaluationInstrument] a partir de un mapa JSON.
  factory SdAEvaluationInstrument.fromJson(Map<String, dynamic> json) {
    return SdAEvaluationInstrument(
      titulo: json['titulo'],
      tipoEvaluacion: json['tipoEvaluacion'],
      tipoContenido: json['tipoContenido'],
      tipoEvaluador: json['tipoEvaluador'],
      descripcion: json['descripcion'],
      elementoSeleccionado: json['elementoSeleccionado'],
    );
  }
}