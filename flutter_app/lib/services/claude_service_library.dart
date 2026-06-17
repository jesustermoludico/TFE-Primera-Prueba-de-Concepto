// claude_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'claude_promps.dart';

class ClaudeServiceLibrary {
  static const String _baseUrl = 'https://api.anthropic.com/v1/messages';

  // CONFIGURACIÓN - API Key de Anthropic/Claude
  static const String _apiKey = '';

  // CONFIGURACIÓN DE MODELO Y TOKENS
  static const String _model = 'claude-sonnet-4-20250514';
  //claude-sonnet-4-20250514
  // Máximo de tokens de salida para el capítulo (puedes subirlo si quieres capítulos más largos)
  static const int _maxTokens = 6000;
  static const int _tokenLimitEstimado = 4000; // solo para cálculos aproximados

  // HEADERS PARA CLAUDE
  Map<String, String> get _headers => {'Content-Type': 'application/json', 'x-api-key': _apiKey, 'anthropic-version': '2023-06-01'};

  // =========================================================================
  // MÉTODO PRINCIPAL: generar contenido de libro profesional
  // =========================================================================

  /// Genera un capítulo de libro profesional a partir de un contexto.
  ///
  /// [contexto] → texto base: esquema, notas, explicación del tema, etc.
  /// [instruccionesExtra] → matices de estilo, público objetivo, longitud deseada, etc.
  /// [temperature] → 0.3–0.7 normalmente (más alto = más creativo).
  /// [maxTokens] → límite de tokens de salida para esta llamada (si es null usa [_maxTokens]).
  Future<String> generarContenidoLibroProfesional({required String contexto, String? instruccionesExtra, double temperature = 0.5, int? maxTokens}) async {
    try {
      // Construir el prompt final sustituyendo el marcador [CONTEXTO_DEL_USUARIO]
      final String contextoFinal = _construirContextoConInstrucciones(contexto: contexto, instruccionesExtra: instruccionesExtra);

      final String promptCompleto = promptGenerarContenidoLibro.replaceFirst('[CONTEXTO_DEL_USUARIO]', contextoFinal);

      final String respuesta = await _realizarPeticionClaude(promptCompleto, temperature: temperature, maxTokensOverride: maxTokens);

      // Aquí no esperamos JSON, solo texto largo bien formateado
      return respuesta.trim();
    } catch (e) {
      throw Exception('Error al generar contenido de libro con Claude: $e');
    }
  }

  // =========================================================================
  // LLAMADA BÁSICA A CLAUDE
  // =========================================================================

  Future<String> _realizarPeticionClaude(String prompt, {double temperature = 0.7, int? maxTokensOverride}) async {
    final body = {
      'model': _model,
      'max_tokens': maxTokensOverride ?? _maxTokens,
      'temperature': temperature,
      'messages': [
        {
          'role': 'user',
          'content': [
            {'type': 'text', 'text': prompt},
          ],
        },
      ],
    };

    final response = await http.post(Uri.parse(_baseUrl), headers: _headers, body: jsonEncode(body));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      final contentBlocks = data['content'] as List<dynamic>;
      String content = '';

      if (contentBlocks.isNotEmpty && contentBlocks[0]['type'] == 'text') {
        content = contentBlocks[0]['text'] as String;
      } else {
        content = contentBlocks.where((b) => b['type'] == 'text').map<String>((b) => b['text'] as String).join('\n');
      }

      content = _limpiarRespuestaTexto(content);
      return content;
    } else if (response.statusCode == 401) {
      throw Exception('Error de autenticación en Claude: verifica tu API Key de Anthropic.');
    } else if (response.statusCode == 429) {
      throw Exception('Límite de uso excedido en la API de Claude.');
    } else {
      throw Exception('Error HTTP ${response.statusCode}: ${response.body}');
    }
  }

  // =========================================================================
  // MÉTODOS AUXILIARES
  // =========================================================================

  /// Une el contexto del usuario con instrucciones adicionales opcionales.
  String _construirContextoConInstrucciones({required String contexto, String? instruccionesExtra}) {
    if (instruccionesExtra == null || instruccionesExtra.trim().isEmpty) {
      return contexto;
    }

    return '''
$contexto

---

INSTRUCCIONES ADICIONALES PARA EL ESTILO DEL CAPÍTULO:
$instruccionesExtra
''';
  }

  /// Estimación rápida de tokens (para mostrar barra de uso, warnings, etc.).
  int calcularTokensAproximados(String texto) {
    // Estimación: 1 token ≈ 4 caracteres
    return (texto.length / 4).ceil();
  }

  /// Información de uso de tokens respecto a un límite estimado.
  Map<String, dynamic> obtenerInfoTokens(String texto) {
    final tokens = calcularTokensAproximados(texto);
    final porcentaje = (tokens / _tokenLimitEstimado * 100).round();

    String estado;
    if (tokens <= _tokenLimitEstimado * 0.7) {
      estado = 'seguro';
    } else if (tokens <= _tokenLimitEstimado * 0.9) {
      estado = 'advertencia';
    } else {
      estado = 'excede';
    }

    return {'tokens': tokens, 'limite_estimado': _tokenLimitEstimado, 'porcentaje': porcentaje, 'estado': estado};
  }

  /// Limpieza básica de la respuesta textual (sin JSON).
  String _limpiarRespuestaTexto(String content) {
    // Eliminar posibles fences de código si Claude se pone “listo”
    content = content.replaceFirst(RegExp(r'^```(?:text|markdown)?\s*'), '');
    content = content.replaceFirst(RegExp(r'\s*```$'), '');
    content = content.trim();
    return content;
  }

  /// Validación rápida de la API key.
  bool validarApiKey() {
    return _apiKey.isNotEmpty && _apiKey != '';
  }
}

class ClaudePricingHelper {
  static const double _inputPerMTok = 3.0; // 3 $ / 1M input
  static const double _outputPerMTok = 15.0; // 15 $ / 1M output

  /// Coste en dólares para una llamada
  static double costFromTokens({required int inputTokens, required int outputTokens}) {
    final inputCost = inputTokens / 1e6 * _inputPerMTok;
    final outputCost = outputTokens / 1e6 * _outputPerMTok;
    return inputCost + outputCost;
  }

  /// Aproximación desde nº de palabras
  static double costFromWords({required int wordsContexto, required int wordsCapitulo}) {
    // Aprox: 1 palabra ≈ 0.75 tokens
    final inputTokens = (wordsContexto * 0.75).round();
    final outputTokens = (wordsCapitulo * 0.75).round();
    return costFromTokens(inputTokens: inputTokens, outputTokens: outputTokens);
  }
}
