import 'sda_evaluation_instrument.dart';

/// Modelo que representa una sesión individual dentro de una SdA.
class SdASession {
  /// El índice numérico de la sesión (ej: 0 para la Sesión 1).
  final int sessionIndex;

  /// El título de la sesión.
  final String tituloSesion;

  /// Los objetivos de la sesión.
  final String objetivosSesion;

  /// La descripción de las actividades y contenido de la sesión.
  final String descripcionSesion;

  /// Mapa de elementos curriculares específicos seleccionados para esta sesión.
  final Map<String, Map<String, bool>> sessionSelections;

  /// Lista de [EvaluationInstrument] que se aplicarán en esta sesión.
  final List<SdAEvaluationInstrument> instruments;

  SdASession({
    required this.sessionIndex,
    required this.tituloSesion,
    required this.objetivosSesion,
    required this.descripcionSesion,
    required this.sessionSelections,
    required this.instruments,
  });

  /// Convierte la instancia de [SdASession] a un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'sessionIndex': sessionIndex,
      'tituloSesion': tituloSesion,
      'objetivosSesion': objetivosSesion,
      'descripcionSesion': descripcionSesion,
      'sessionSelections': sessionSelections,
      'instruments': instruments.map((i) => i.toJson()).toList(),
    };
  }
  
  /// Crea una instancia de [SdASession] a partir de un mapa JSON.
  factory SdASession.fromJson(Map<String, dynamic> json) {
    return SdASession(
      sessionIndex: json['sessionIndex'],
      tituloSesion: json['tituloSesion'] ?? '',
      objetivosSesion: json['objetivosSesion'] ?? '',
      descripcionSesion: json['descripcionSesion'],
      sessionSelections: (json['sessionSelections'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(key, Map<String, bool>.from(value)),
      ),
      instruments: (json['instruments'] as List)
          .map((instrumentJson) => SdAEvaluationInstrument.fromJson(instrumentJson))
          .toList(),
    );
  }
}