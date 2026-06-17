import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ChatGPTService {
  static const String _baseUrl = 'https://api.openai.com/v1/chat/completions';

  // CONFIGURACIÓN - Aquí se configura la API Key
  static const String _apiKey = '';

  // CONFIGURACIÓN DE PROMPTS ESTÁTICOS
  static const String _promptCrearDescripcion = '''
Eres un asistente especializado en diseño curricular. Tu tarea es crear una descripción detallada de una Situación de Aprendizaje (SdA) basándote ÚNICAMENTE en los elementos curriculares seleccionados que se te proporcionan.

IMPORTANTE: Solo utiliza los elementos que aparecen a continuación. NO hagas referencia a otros elementos curriculares que puedan existir pero que no estén incluidos en esta selección.

Analiza todos los elementos proporcionados y crea una descripción coherente que:
1. Integre ÚNICAMENTE los elementos seleccionados de manera natural
2. Describa una actividad práctica y significativa
3. Mantenga coherencia pedagógica
4. Sea específica y aplicable
5. No devuelvas la respuesta con formato Markdown ni etiquetas de código
6. No menciones ni incluyas elementos que no han sido proporcionados en la selección

Elementos curriculares seleccionados para usar:
''';

  static const String _promptVincularElementos = '''
Eres un experto en diseño curricular. Analiza la descripción de la Situación de Aprendizaje proporcionada y selecciona únicamente los elementos curriculares que estén directamente relacionados con esa descripción.

Criterios de selección:
1. El elemento debe estar directamente vinculado con la actividad descrita
2. Debe contribuir al logro de los objetivos de la SdA
3. Debe ser coherente con la metodología propuesta
4. No devuelvas la respuesta con formato Markdown ni etiquetas de código

Devuelve EXACTAMENTE el mismo formato JSON que recibiste, pero solo con los elementos que estén relacionados con la descripción.
''';

  static const String _promptSugerirMejoras = '''
Eres un consultor pedagógico experto. Analiza la Situación de Aprendizaje descrita y los elementos curriculares no utilizados para sugerir mejoras específicas.

Tu análisis debe:
1. Identificar oportunidades de mejora usando elementos no seleccionados
2. Proponer integración coherente de nuevos elementos
3. Sugerir metodologías complementarias
4. Recomendar evaluaciones adicionales
5. No devuelvas la respuesta con formato Markdown ni etiquetas de código

Proporciona sugerencias concretas y aplicables para enriquecer la SdA.
''';

  static const String _promptRelacionarElementosCurriculares = '''
Eres un experto en diseño curricular y pedagogía. Tu tarea es analizar los Resultados de Aprendizaje y Criterios de Evaluación (RA/CE) seleccionados y determinar qué elementos curriculares están relacionados con ellos.

Analiza los RA/CE proporcionados y selecciona únicamente los elementos que estén pedagógicamente relacionados:

CRITERIOS DE RELACIÓN:
1. Los Contenidos deben estar directamente relacionados con los conocimientos necesarios para lograr los RA
2. Los Objetivos Generales (ObG) deben estar alineados con las competencias que desarrollan los RA
3. Las Competencias Profesionales, Personales y Sociales (CPPs) deben ser coherentes con las habilidades que evalúan los CE

IMPORTANTE:
- Solo selecciona elementos que tengan una relación pedagógica clara y directa
- Mantén la coherencia curricular entre todos los elementos
- No devuelvas la respuesta con formato Markdown ni etiquetas de código
- Devuelve el resultado como un JSON válido con la estructura proporcionada

FORMATO DE RESPUESTA OBLIGATORIO:
{
  "contenidos_relacionados": [lista de IDs de elementos de contenido],
  "objetivos_relacionados": [lista de IDs de objetivos generales],
  "competencias_relacionadas": [lista de IDs de competencias CPPs]
}
''';

  static const String _promptDistribuirSesiones = '''
Eres un experto en diseño curricular y planificación de sesiones educativas. Tu tarea es distribuir el contenido de una Situación de Aprendizaje en múltiples sesiones de manera coherente y progresiva.

Analiza la descripción de la SdA proporcionada y distribúyela en el número de sesiones indicado, siguiendo estos criterios:

1. SECUENCIACIÓN LÓGICA: Organiza el contenido de forma progresiva y coherente
2. EQUILIBRIO: Distribuye la carga de trabajo de manera equilibrada entre sesiones
3. CONTINUIDAD: Asegura conexión y continuidad entre sesiones
4. OBJETIVOS ESPECÍFICOS: Define objetivos claros para cada sesión
5. ACTIVIDADES CONCRETAS: Proporciona actividades específicas y aplicables
6. DURACIÓN REALISTA: Estima tiempos realistas para cada sesión
7. No devuelvas la respuesta con formato Markdown ni etiquetas de código

INSTRUCCIONES ESPECÍFICAS PARA CADA SESIÓN:
- Si la sesión ya tiene un título, mejóralo manteniendo su esencia
- Si la sesión ya tiene objetivos, mejóralos y asegúrate de que estén en infinitivo y con enumeración de puntos (•)
- Si la sesión ya tiene descripción, mejórala y expándela con contenido relevante
- Si los campos están vacíos o son genéricos, crea contenido específico y detallado
- Los objetivos SIEMPRE deben empezar con verbos en infinitivo como "Identificar", "Analizar", "Comprender", etc.
- Los objetivos deben presentarse como enumeración con puntos: "• Objetivo 1\n• Objetivo 2"

Devuelve EXACTAMENTE el mismo formato JSON que recibiste, pero con el contenido distribuido y desarrollado para cada sesión.
''';

  static const String _promptCrearActividadesDetalladas = '''
Eres un experto en diseño de actividades educativas y evaluación por competencias. Tu tarea es crear actividades específicas con sus instrumentos de evaluación asociados.

REGLAS CRÍTICAS DE EVALUACIÓN:

1. COBERTURA COMPLETA:
   - Debes crear UNA evaluación individual para CADA Criterio de Evaluación (CE) proporcionado
   - Debes crear UNA evaluación individual para CADA Soft Skill proporcionado
   - NUNCA agrupes múltiples CE o Skills en una sola evaluación
   - Si hay 5 CE y 3 Skills, debes crear exactamente 8 evaluaciones en total

2. FORMATO DE PREGUNTA (CRÍTICO):
   - Cada evaluación contiene EXACTAMENTE UNA pregunta
   - La pregunta debe ser BREVE, CONCRETA y OPERATIVA
   - Formato interrogativo directo
   - El docente debe poder responder en MENOS DE 5 SEGUNDOS
   - Ejemplos CORRECTOS:
     * "¿Identifica correctamente los componentes del sistema?"
     * "¿Demuestra trabajo en equipo durante la actividad?"
     * "¿Aplica las normas de seguridad establecidas?"
   - Ejemplos INCORRECTOS (demasiado largos):
     * "¿El alumno es capaz de identificar y clasificar los diferentes componentes del sistema hidráulico según su función y características técnicas?"

3. DISTRIBUCIÓN DE EVALUACIONES:
   - Distribuye las evaluaciones EQUILIBRADAMENTE entre las actividades solicitadas
   - Si hay 8 evaluaciones y 2 actividades → 4 evaluaciones por actividad
   - Si hay 10 evaluaciones y 3 actividades → 3-4-3 evaluaciones
   - Agrupa evaluaciones relacionadas en la misma actividad cuando sea lógico

4. CONEXIÓN CURRICULAR:
   - Cada evaluación DEBE especificar el ID exacto del CE o Skill que evalúa
   - Usa el campo "elementosEvaluados" con el ID proporcionado
   - Para CE: ["ID_CE_123"]
   - Para Skills: ["ID_SKILL_456"]

5. CONFIGURACIÓN DE EVALUACIONES:
   - tipoEvaluacion: "Lista de control" (Sí/No) o "Lista de valoración" (0-5)
   - tipoContenido: "RA/CE" para Criterios o "Skills" para Soft Skills
   - tipoEvaluador: "Profesor", "Alumno" o "Coevaluación" (según modalidad)
   - elementosEvaluados: Array con UN SOLO ID del CE o Skill evaluado

ESTRUCTURA DE RESPUESTA OBLIGATORIA:

{
  "actividades": [
    {
      "titulo": "Título específico de la actividad",
      "descripcion": "Descripción detallada de qué deben hacer los alumnos",
      "modalidad": "Individual/Parejas/Grupal",
      "metodos_evaluacion": [
        {
          "titulo": "Evaluación CE: [Breve referencia]",
          "descripcion": "¿Pregunta específica y operativa?",
          "tipoEvaluacion": "Lista de control",
          "tipoContenido": "RA/CE",
          "tipoEvaluador": "Profesor",
          "elementosEvaluados": ["ID_CE_exacto"]
        },
        {
          "titulo": "Evaluación Skill: [Nombre del skill]",
          "descripcion": "¿Pregunta sobre el comportamiento observable?",
          "tipoEvaluacion": "Lista de valoración",
          "tipoContenido": "Skills",
          "tipoEvaluador": "Profesor",
          "elementosEvaluados": ["ID_SKILL_exacto"]
        }
      ]
    }
  ]
}

RECORDATORIO FINAL:
- CADA CE = 1 evaluación individual con 1 pregunta
- CADA Skill = 1 evaluación individual con 1 pregunta
- NUNCA combines múltiples elementos en una evaluación
- Las preguntas deben ser BREVES y evaluables en SEGUNDOS
- El docente debe poder marcar Sí/No o 0-5 mientras observa al alumno
''';

  static const String _promptMejorarSesion = '''
Eres un experto en diseño curricular y pedagogía. Tu tarea es mejorar una sesión de aprendizaje existente enriqueciendo su contenido pedagógico basándote en los elementos curriculares proporcionados.

IMPORTANTE - ENFOQUE DE MEJORA:
- NO menciones explícitamente códigos como "RA 1", "CE a)", "Objetivo b)", etc.
- En su lugar, ENRIQUECE el contenido integrando de forma NATURAL los conceptos, competencias y conocimientos
- Haz que el texto sea más profundo, específico y pedagógicamente rico
- El lector NO debe ver referencias a códigos, sino un contenido mejorado y más completo

INSTRUCCIONES:
1. Analiza el contexto completo de la sesión (título, objetivos y descripción actuales)
2. Mejora el TÍTULO para que sea más atractivo, específico y pedagógico
3. Mejora los OBJETIVOS para que sean específicos, medibles y pedagógicamente ricos
   - CRÍTICO: Los objetivos deben estar en INFINITIVO (Identificar, Analizar, Comprender, Desarrollar, etc.)
   - Usa enumeración con puntos: "• Objetivo 1\\n• Objetivo 2\\n• Objetivo 3"
   - Cada objetivo debe ser claro, específico y evaluable
   - Enriquece los objetivos con mayor profundidad conceptual
4. Mejora la DESCRIPCIÓN enriqueciendo el contenido pedagógico
   - Integra de forma NATURAL y SIN CÓDIGOS los conocimientos y competencias de los elementos curriculares
   - Añade mayor profundidad conceptual y metodológica
   - Proporciona actividades más concretas y detalladas
   - Mantén coherencia pedagógica y secuenciación lógica
5. Asegúrate de que el contenido sea realista para la duración indicada
6. Mantén un enfoque práctico y aplicable

EJEMPLO DE LO QUE BUSCAMOS:
❌ MAL: "En esta sesión trabajaremos el RA 1 y evaluaremos los CE a) y b)"
✅ BIEN: "En esta sesión desarrollaremos habilidades de análisis crítico aplicadas a casos reales del sector, fortaleciendo la capacidad de resolución de problemas complejos"

IMPORTANTE:
- No devuelvas la respuesta con formato Markdown ni etiquetas de código
- Los saltos de línea dentro de strings deben usar \\n
- Mantén coherencia con la descripción general de la SdA
- El contenido debe ser más RICO y PROFUNDO, no simplemente más largo

FORMATO DE RESPUESTA OBLIGATORIO (JSON):
{
  "titulo": "Título mejorado de la sesión",
  "objetivos": "• Objetivo 1 mejorado y enriquecido\\n• Objetivo 2 mejorado y enriquecido\\n• Objetivo 3 mejorado y enriquecido",
  "descripcion": "Descripción mejorada con mayor profundidad pedagógica, integrando naturalmente los conceptos y competencias de los elementos curriculares sin mencionar códigos..."
}

Responde ÚNICAMENTE con el JSON, sin texto adicional.
''';

  static const String _promptVincularElementosSesion = '''
Eres un experto en diseño curricular. Tu tarea es analizar el contenido de una sesión educativa (título, objetivos y descripción) y determinar cuáles de los elementos curriculares proporcionados son realmente relevantes y aplicables.

CRITERIOS DE VINCULACIÓN:
1. El elemento debe estar directamente relacionado con los objetivos de la sesión
2. El elemento debe contribuir al desarrollo de las competencias descritas
3. El elemento debe ser coherente con las actividades y metodología propuesta
4. El elemento debe ser evaluable dentro del contexto de la sesión

IMPORTANTE:
- Solo selecciona elementos que tengan una relación pedagógica CLARA y DIRECTA
- Sé selectivo: es mejor vincular pocos elementos bien seleccionados que muchos vagamente relacionados
- Mantén coherencia curricular entre todos los elementos vinculados
- No devuelvas la respuesta con formato Markdown ni etiquetas de código

FORMATO DE RESPUESTA OBLIGATORIO:
Devuelve un JSON con la estructura EXACTA que recibes en "Elementos disponibles", pero incluyendo SOLO los elementos vinculados.
El JSON debe mantener la misma jerarquía y estructura, simplemente filtrando los elementos no relevantes.
''';

  // Helper opcional para construir el prompt completo (útil también para contar tokens)
  String construirPromptCamposGeneralesSdA({required Map<String, dynamic> elementosSeleccionados, String? indicacionesExtra}) {
    final String elementosFormateados = formatearElementosParaPrompt(elementosSeleccionados);

    final String indicacionesBase = '''
Eres un experto en diseño curricular. Basándote en los elementos curriculares que te facilito, debes generar contenido para completar automáticamente los siguientes campos de una Situación de Aprendizaje:

1. OBJETIVOS DE LA SdA: Redacta 3-5 objetivos específicos de aprendizaje basándote PRINCIPALMENTE en los RA/CE seleccionados. Los objetivos deben:
   - Estar en INFINITIVO (Identificar, Analizar, Comprender, Desarrollar, Aplicar, etc.)
   - Ser específicos, medibles y alcanzables
   - Reflejar las competencias que desarrollarán los estudiantes
   - Estar enumerados con puntos: "• Objetivo 1\\n• Objetivo 2\\n• Objetivo 3"
   - Ser coherentes con los RA/CE proporcionados

2. JUSTIFICACIÓN: Párrafo explicando por qué esta SdA es relevante y necesaria pedagógicamente. (Un párrafo corto)

3. CONTEXTO DE VIDA COTIDIANA: Párrafo explicando cómo se relaciona con la vida real del estudiante. (Un párrafo corto)

4. CENTRO DE INTERÉS: Párrafo identificando el tema o área principal que captará la atención. (Un párrafo corto)

5. RETO/DESAFÍO: Una frase que describa el reto principal propuesto.

6. PRODUCTO FINAL: Una frase que describa el producto o resultado final que obtendrán.

Debes tener muy en cuenta la información del módulo, del ciclo formativo, la descripción general de la SdA y los elementos curriculares seleccionados.

IMPORTANTE: Los objetivos de la SdA son CRÍTICOS y deben estar directamente alineados con los RA/CE seleccionados.
''';

    final String indicacionesUsuarioFinal = [indicacionesBase, if (indicacionesExtra != null && indicacionesExtra.trim().isNotEmpty) 'Indicaciones adicionales del usuario:\n$indicacionesExtra'].join('\n\n');

    return '''
$indicacionesUsuarioFinal

Elementos curriculares y contexto de la SdA:
$elementosFormateados

INSTRUCCIONES CRÍTICAS DE FORMATO:
1. Devuelve SOLO un JSON válido, sin texto adicional, sin markdown, sin explicaciones.
2. Tu respuesta debe empezar con { y terminar con }.
3. El JSON debe tener exactamente estas claves:
   - "objetivos_sda" (objetivos en infinitivo con enumeración de puntos)
   - "justificacion"
   - "contexto_vida"
   - "centro_interes"
   - "reto_desafio"
   - "producto_final"

FORMATO DE RESPUESTA OBLIGATORIO:
{
  "objetivos_sda": "• Objetivo 1 en infinitivo\\n• Objetivo 2 en infinitivo\\n• Objetivo 3 en infinitivo",
  "justificacion": "texto aquí",
  "contexto_vida": "texto aquí",
  "centro_interes": "texto aquí",
  "reto_desafio": "texto aquí",
  "producto_final": "texto aquí"
}
''';
  }

  // CONFIGURACIÓN DE PARÁMETROS DEL MODELO
  static const String _model = 'gpt-4o';
  static const int _maxTokens = 6000;
  static const int _tokenLimit = 6000; // Límite de tokens para el modelo

  // CONFIGURACIÓN DE HEADERS
  Map<String, String> get _headers => {'Content-Type': 'application/json', 'Authorization': 'Bearer $_apiKey'};

  // MÉTODO 1: Crear descripción de SdA
  Future<String> crearDescripcionSdA({required Map<String, dynamic> elementosSeleccionados, required String indicacionesUsuario, double temperature = 0.7}) async {
    try {
      // Construir el prompt completo
      final String promptCompleto =
          '''
$_promptCrearDescripcion

${formatearElementosParaPrompt(elementosSeleccionados)}

Indicaciones específicas del usuario:
$indicacionesUsuario

INSTRUCCIÓN FINAL: 
Crea una descripción detallada de la Situación de Aprendizaje utilizando EXCLUSIVAMENTE los elementos curriculares listados arriba. No references, menciones o incluyas elementos que no aparecen en la selección proporcionada y un título para la SdA.

FORMATO DE RESPUESTA OBLIGATORIO:
{
  "titulo": "Un título corto y descriptivo para la SdA",
  "descripcion": "Una descripción detallada y narrativa de la SdA, explicando el contexto, el reto o proyecto, y cómo se conectan los elementos curriculares..."
}

''';

      final response = await _realizarPeticionChatGPT(promptCompleto, temperature: temperature);
      return response;
    } catch (e) {
      throw Exception('Error al crear descripción de SdA: $e');
    }
  }

  // MÉTODO 7: Vincular elementos curriculares a una sesión específica
  Future<Map<String, dynamic>> vincularElementosSesion({required Map<String, dynamic> contenidoSesion, required Map<String, dynamic> elementosDisponibles}) async {
    try {
      final String promptCompleto =
          '''
$_promptVincularElementosSesion

CONTENIDO DE LA SESIÓN:
- Número de Sesión: ${contenidoSesion['numero_sesion']}
- Duración: ${contenidoSesion['duracion']} minutos
- Título: ${contenidoSesion['titulo']}
- Objetivos:
${contenidoSesion['objetivos']}
- Descripción:
${contenidoSesion['descripcion']}

ELEMENTOS CURRICULARES DISPONIBLES PARA VINCULAR:
${formatearElementosParaPrompt(elementosDisponibles)}

INSTRUCCIONES CRÍTICAS PARA LA RESPUESTA:
1. Analiza el contenido de la sesión (título, objetivos y descripción)
2. Determina qué elementos curriculares están directamente relacionados
3. Devuelve un JSON con la MISMA ESTRUCTURA que "Elementos disponibles"
4. Incluye SOLO los elementos que sean pedagógicamente relevantes para esta sesión
5. NO MODIFIQUES el contenido de los elementos, solo FILTRA cuáles incluir
6. Mantén todos los IDs exactamente como están
7. Mantén la jerarquía (RA con sus CE, Bloques con sus elementos, etc.)
8. Devuelve SOLAMENTE el JSON válido, sin texto adicional, sin markdown, sin explicaciones
9. Tu respuesta debe empezar con { y terminar con }

EJEMPLO DE ESTRUCTURA ESPERADA:
{
  "ra_ce": [
    {
      "id_ra": "123",
      "ra_orden": 1,
      "ra_descripcion": "...",
      "criterios_evaluacion": [
        {
          "id_ce": "456",
          "ce_orden": "a",
          "ce_descripcion": "..."
        }
      ]
    }
  ],
  "contenidos": [
    {
      "id_bloque": "789",
      "contenido_titulo": "...",
      "elementos_bloque": [
        {
          "id_elemento": "101",
          "elemento_contenidos_descripcion": "..."
        }
      ]
    }
  ]
}

CRÍTICO: Devuelve el JSON completo con toda la estructura, filtrando solo los elementos no relevantes.
''';

      final response = await _realizarPeticionChatGPT(promptCompleto);

      // Limpiar la respuesta JSON
      String cleanResponse = response.trim();

      // Extraer el JSON principal
      int startIndex = cleanResponse.indexOf('{');
      int endIndex = cleanResponse.lastIndexOf('}');

      if (startIndex == -1 || endIndex == -1 || endIndex < startIndex) {
        print('ERROR: No se encontró JSON válido en vincularElementosSesion');
        print('Respuesta completa de GPT: $response');
        throw Exception('No se encontró JSON válido en la respuesta');
      }

      cleanResponse = cleanResponse.substring(startIndex, endIndex + 1);

      // Remover markdown si existe
      if (cleanResponse.startsWith('```json')) {
        cleanResponse = cleanResponse.substring(7);
      }
      if (cleanResponse.startsWith('```')) {
        cleanResponse = cleanResponse.substring(3);
      }
      if (cleanResponse.endsWith('```')) {
        cleanResponse = cleanResponse.substring(0, cleanResponse.length - 3);
      }
      cleanResponse = cleanResponse.trim();

      // Limpiar caracteres de control
      cleanResponse = _limpiarCaracteresControl(cleanResponse);

      // Parsear el JSON
      try {
        print('Debug vincularElementosSesion: Intentando parsear JSON limpio (primeros 300 chars): ${cleanResponse.substring(0, math.min(300, cleanResponse.length))}...');

        final parsedJson = jsonDecode(cleanResponse);

        if (parsedJson is! Map<String, dynamic>) {
          throw Exception('El JSON decodificado no es un Map. Tipo: ${parsedJson.runtimeType}');
        }

        print('Debug vincularElementosSesion: JSON parseado correctamente. Keys: ${parsedJson.keys.toList()}');

        return parsedJson;
      } catch (e) {
        print('ERROR FATAL parseando JSON en vincularElementosSesion');
        print('Error específico: $e');
        print('Respuesta limpia completa: $cleanResponse');
        throw Exception('Error al parsear respuesta JSON de vincular elementos: $e');
      }
    } catch (e) {
      print('ERROR en vincularElementosSesion: $e');
      throw Exception('Error al vincular elementos de sesión: $e');
    }
  }

  /// Nuevo método: genera los 5 campos generales de la SdA
  Future<Map<String, dynamic>> crearCamposGeneralesResumeSdA({required Map<String, dynamic> elementosSeleccionados, String? indicacionesExtra, double temperature = 0.7}) async {
    try {
      final String promptCompleto = construirPromptCamposGeneralesSdA(elementosSeleccionados: elementosSeleccionados, indicacionesExtra: indicacionesExtra);

      final response = await _realizarPeticionChatGPT(promptCompleto, temperature: temperature);

      // Igual que en crearDescripcionSdAGeneral: asumimos String y limpiamos
      String cleanResponse = response.trim();

      // Tomar solo el bloque JSON desde la primera { hasta la última }
      int startIndex = cleanResponse.indexOf('{');
      int endIndex = cleanResponse.lastIndexOf('}');

      if (startIndex == -1 || endIndex == -1 || endIndex < startIndex) {
        throw Exception('Respuesta de IA no contiene un JSON válido');
      }

      cleanResponse = cleanResponse.substring(startIndex, endIndex + 1);

      // Limpiar caracteres de control problemáticos
      cleanResponse = _limpiarCaracteresControl(cleanResponse);

      try {
        final parsedJson = jsonDecode(cleanResponse);
        if (parsedJson is Map<String, dynamic>) {
          return parsedJson;
        } else {
          throw Exception('El JSON decodificado no es un Map');
        }
      } catch (e) {
        print('Error parseando JSON en crearCamposGeneralesSdA: $e');
        print('Respuesta limpia que falló: $cleanResponse');
        throw Exception('Error al parsear respuesta JSON de los campos generales: $e');
      }
    } catch (e) {
      throw Exception('Error al crear campos generales SdA: $e');
    }
  }

  Future<Map<String, dynamic>> crearDescripcionSdAGeneral({required Map<String, dynamic> elementosSeleccionados, required String indicacionesUsuario, double temperature = 0.7}) async {
    try {
      // CAMBIO 2: Actualizar el prompt para pedir un JSON con "titulo" y "descripcion"
      final String promptCompleto =
          '''
Eres un experto en diseño curricular. Basándote en los siguientes elementos, genera un título corto y una descripción detallada para una Situación de Aprendizaje (SdA).

Elementos Curriculares:
${formatearElementosParaPrompt(elementosSeleccionados)}

Indicaciones Adicionales del Usuario:
$indicacionesUsuario

INSTRUCCIONES CRÍTICAS DE FORMATO:
1. Genera un título atractivo y descriptivo para la SdA.
2. Genera una descripción detallada, narrativa y pedagógica.
3. Devuelve SOLAMENTE un JSON válido, sin texto adicional, sin markdown, sin explicaciones.
4. Tu respuesta debe empezar con { y terminar con }.

FORMATO DE RESPUESTA OBLIGATORIO:
{
  "titulo": "Un título corto y descriptivo para la SdA",
  "descripcion": "Una descripción detallada y narrativa de la SdA, explicando el contexto, el reto o proyecto, y cómo se conectan los elementos curriculares..."
}
''';

      final response = await _realizarPeticionChatGPT(promptCompleto, temperature: temperature);

      // CAMBIO 3: Usar la lógica de limpieza de JSON que ya tenemos
      String cleanResponse = response.trim();

      int startIndex = cleanResponse.indexOf('{');
      int endIndex = cleanResponse.lastIndexOf('}');

      if (startIndex == -1 || endIndex == -1 || endIndex < startIndex) {
        throw Exception('Respuesta de IA no contiene un JSON válido');
      }

      cleanResponse = cleanResponse.substring(startIndex, endIndex + 1);

      // Usamos el limpiador universal que ya creamos
      cleanResponse = _limpiarCaracteresControl(cleanResponse);

      try {
        final parsedJson = jsonDecode(cleanResponse);
        if (parsedJson is Map<String, dynamic>) {
          return parsedJson;
        } else {
          throw Exception('El JSON decodificado no es un Map');
        }
      } catch (e) {
        print('Error parseando JSON en crearDescripcionSdA: $e');
        print('Respuesta limpia que falló: $cleanResponse');
        throw Exception('Error al parsear respuesta JSON de la descripción: $e');
      }
    } catch (e) {
      throw Exception('Error al crear descripción SdA: $e');
    }
  }

  // MÉTODO 2: Relacionar elementos existentes (CORREGIDO)
  Future<Map<String, dynamic>> relacionarElementos({required Map<String, dynamic> todosLosElementos, required String descripcionSdA}) async {
    try {
      final String promptCompleto =
          '''
$_promptVincularElementos

Descripción de la Situación de Aprendizaje:
$descripcionSdA

Elementos curriculares disponibles:
${jsonEncode(todosLosElementos)}

INSTRUCCIONES CRÍTICAS PARA LA RESPUESTA:
1. Tu tarea es filtrar el JSON de "Elementos curriculares disponibles".
2. Devuelve un JSON con EXACTAMENTE la misma estructura, pero conteniendo solo los elementos 100% relacionados con la "Descripción de la SdA".
3. CRÍTICO: NO MODIFIQUES, NO RESUMAS, y NO ALTERES de ninguna manera el contenido de los campos de texto (ej: "ra_descripcion", "ce_descripcion", "orientaciones_pedagogicas").
4. Debes devolver los valores de texto EXACTOS (byte por byte) tal como los recibiste. Tu único trabajo es DECIDIR SI INCLUIR O NO el objeto/campo completo.
5. CRÍTICO: Devuelve SOLAMENTE el JSON, sin texto adicional, sin markdown, sin explicaciones.
6. Tu respuesta debe ser ÚNICAMENTE el JSON válido, empezando con { y terminando con }.
''';

      final response = await _realizarPeticionChatGPT(promptCompleto);

      // --- INICIO DE LIMPIEZA DE JSON ---
      String cleanResponse = response.trim();

      // 1. Buscar el JSON principal (del primer { al último })
      int startIndex = cleanResponse.indexOf('{');
      int endIndex = cleanResponse.lastIndexOf('}');

      if (startIndex != -1 && endIndex != -1 && endIndex > startIndex) {
        cleanResponse = cleanResponse.substring(startIndex, endIndex + 1);
      } else {
        // Si no encontramos un par válido, informamos del error
        print('Advertencia: No se encontró un par { } válido en la respuesta de relacionarElementos');
        if (startIndex != -1) {
          // Fallback si solo encontramos el inicio
          cleanResponse = cleanResponse.substring(startIndex);
        } else {
          print('Error: No se encontró ningún JSON en la respuesta de relacionarElementos');
          throw Exception('No se encontró JSON en la respuesta');
        }
      }

      // 2. Remover bloques de código markdown si aún existen
      if (cleanResponse.startsWith('```json')) {
        cleanResponse = cleanResponse.substring(7);
      }
      if (cleanResponse.startsWith('```')) {
        cleanResponse = cleanResponse.substring(3);
      }
      if (cleanResponse.endsWith('```')) {
        cleanResponse = cleanResponse.substring(0, cleanResponse.length - 3);
      }
      cleanResponse = cleanResponse.trim();

      // 3. Limpiar caracteres de control y saltos de línea inválidos
      // (Asegúrate de que _limpiarCaracteresControl existe en esta clase)
      cleanResponse = _limpiarCaracteresControl(cleanResponse);
      // --- FIN DE LIMPIEZA DE JSON ---

      // 4. Parsear el JSON limpio con un try-catch detallado
      try {
        print('Debug (relacionarElementos): Intentando parsear JSON limpio: ${cleanResponse.substring(0, math.min(200, cleanResponse.length))}...');
        final parsedJson = jsonDecode(cleanResponse);

        if (parsedJson is! Map<String, dynamic>) {
          print('Error (relacionarElementos): La respuesta no es un Map<String, dynamic>. Tipo: ${parsedJson.runtimeType}');
          throw Exception('La respuesta no es un objeto JSON válido. Tipo recibido: ${parsedJson.runtimeType}');
        }

        print('Debug (relacionarElementos): JSON parseado correctamente.');
        return parsedJson;
      } catch (e) {
        print('Error FATAL al parsear JSON en relacionarElementos. Respuesta original completa: $response');
        print('Respuesta limpia completa: $cleanResponse');
        print('Error específico: $e');
        throw Exception('Error al parsear respuesta JSON de vincular: $e\nRespuesta completa: $cleanResponse');
      }
    } catch (e) {
      // Captura errores de _realizarPeticionChatGPT o de la limpieza
      throw Exception('Error al relacionar elementos: $e');
    }
  }

  // MÉTODO 6: Mejorar una sesión específica con IA
  Future<Map<String, dynamic>> mejorarSesion({
    required Map<String, dynamic> contextoSesion,
    required Map<String, dynamic> elementosSeleccionados,
    required String descripcionGeneralSdA,
    String? indicacionesUsuario, // 👈 NUEVO parámetro opcional
  }) async {
    try {
      // Construir sección de indicaciones del usuario
      final String seccionIndicaciones = (indicacionesUsuario != null && indicacionesUsuario.trim().isNotEmpty)
          ? '''

INDICACIONES ADICIONALES DEL USUARIO:
$indicacionesUsuario

IMPORTANTE: Sigue estas indicaciones del usuario mientras mantienes la calidad pedagógica y coherencia curricular.
'''
          : '\n(El usuario no ha proporcionado indicaciones adicionales específicas)\n';

      final String promptCompleto =
          '''
$_promptMejorarSesion

CONTEXTO GENERAL DE LA SdA:
$descripcionGeneralSdA

SESIÓN ACTUAL (Sesión ${contextoSesion['numero_sesion']}):
- Duración: ${contextoSesion['duracion']} minutos
- Título actual: ${contextoSesion['titulo_actual']}
- Objetivos actuales: ${contextoSesion['objetivos_actuales']}
- Descripción actual: ${contextoSesion['descripcion_actual']}

ELEMENTOS CURRICULARES PARA ENRIQUECER EL CONTENIDO:
${formatearElementosParaGPT(elementosSeleccionados)}
$seccionIndicaciones

INSTRUCCIONES CRÍTICAS PARA LA RESPUESTA:
1. Enriquece el contenido pedagógico sin mencionar códigos de elementos
2. Integra naturalmente los conceptos y competencias en el texto
3. Los objetivos DEBEN estar en infinitivo y con enumeración de puntos (•)
4. Usa \\n para saltos de línea dentro de los strings
5. Devuelve SOLAMENTE el JSON válido, sin texto adicional, sin markdown, sin explicaciones
6. Tu respuesta debe empezar con { y terminar con }
''';

      final response = await _realizarPeticionChatGPT(promptCompleto);

      // Limpiar la respuesta JSON
      String cleanResponse = response.trim();

      // Extraer el JSON principal
      int startIndex = cleanResponse.indexOf('{');
      int endIndex = cleanResponse.lastIndexOf('}');

      if (startIndex == -1 || endIndex == -1 || endIndex < startIndex) {
        throw Exception('Respuesta de IA no contiene un JSON válido');
      }

      cleanResponse = cleanResponse.substring(startIndex, endIndex + 1);

      // Remover markdown si existe
      if (cleanResponse.startsWith('```json')) {
        cleanResponse = cleanResponse.substring(7);
      }
      if (cleanResponse.startsWith('```')) {
        cleanResponse = cleanResponse.substring(3);
      }
      if (cleanResponse.endsWith('```')) {
        cleanResponse = cleanResponse.substring(0, cleanResponse.length - 3);
      }
      cleanResponse = cleanResponse.trim();

      // Limpiar caracteres de control
      cleanResponse = _limpiarCaracteresControl(cleanResponse);

      // Parsear el JSON
      try {
        final parsedJson = jsonDecode(cleanResponse);

        if (parsedJson is! Map<String, dynamic>) {
          throw Exception('El JSON decodificado no es un Map');
        }

        // Validar que tenga los campos requeridos
        if (!parsedJson.containsKey('titulo') || !parsedJson.containsKey('objetivos') || !parsedJson.containsKey('descripcion')) {
          throw Exception('El JSON no contiene todos los campos requeridos (titulo, objetivos, descripcion)');
        }

        return parsedJson;
      } catch (e) {
        print('Error parseando JSON en mejorarSesion: $e');
        print('Respuesta limpia que falló: $cleanResponse');
        throw Exception('Error al parsear respuesta JSON de mejorar sesión: $e');
      }
    } catch (e) {
      throw Exception('Error al mejorar sesión: $e');
    }
  }

  // MÉTODO 3: Relacionar elementos curriculares basado en RA/CE seleccionados
  Future<Map<String, dynamic>> relacionarElementosCurriculares({required Map<String, dynamic> raceSeleccionados, required Map<String, dynamic> todosLosElementos}) async {
    try {
      final String promptCompleto =
          '''
$_promptRelacionarElementosCurriculares

RA/CE SELECCIONADOS:
${formatearElementosParaPrompt(raceSeleccionados)}

ELEMENTOS CURRICULARES DISPONIBLES:

CONTENIDOS (Elementos de bloques):
${_formatearElementos(todosLosElementos['contenidos'] ?? [])}

OBJETIVOS GENERALES:
${_formatearElementos(todosLosElementos['objetivos'] ?? [])}

COMPETENCIAS CPPs:
${_formatearElementos(todosLosElementos['competencias'] ?? [])}

INSTRUCCIONES CRÍTICAS PARA LA RESPUESTA:
1. Analiza los RA/CE seleccionados y determina qué contenidos, objetivos y competencias están pedagógicamente relacionados
2. Devuelve SOLAMENTE un JSON válido, sin texto adicional, sin markdown, sin explicaciones
3. Tu respuesta debe empezar con { y terminar con }
4. Usa los IDs exactos de los elementos proporcionados
''';

      final response = await _realizarPeticionChatGPT(promptCompleto);

      // Limpiar la respuesta JSON
      String cleanResponse = response.trim();

      int startIndex = cleanResponse.indexOf('{');
      int endIndex = cleanResponse.lastIndexOf('}');

      if (startIndex != -1 && endIndex != -1 && endIndex > startIndex) {
        cleanResponse = cleanResponse.substring(startIndex, endIndex + 1);
      } else {
        throw Exception('Respuesta no contiene JSON válido');
      }

      // Remover markdown si existe
      if (cleanResponse.startsWith('```json')) {
        cleanResponse = cleanResponse.substring(7);
      }
      if (cleanResponse.startsWith('```')) {
        cleanResponse = cleanResponse.substring(3);
      }
      if (cleanResponse.endsWith('```')) {
        cleanResponse = cleanResponse.substring(0, cleanResponse.length - 3);
      }
      cleanResponse = cleanResponse.trim();

      cleanResponse = _limpiarCaracteresControl(cleanResponse);

      try {
        final parsedJson = jsonDecode(cleanResponse);
        if (parsedJson is Map<String, dynamic>) {
          return parsedJson;
        } else {
          throw Exception('El JSON decodificado no es un Map');
        }
      } catch (e) {
        print('Error parseando JSON en relacionarElementosCurriculares: $e');
        print('Respuesta limpia: $cleanResponse');
        throw Exception('Error al parsear respuesta JSON: $e');
      }
    } catch (e) {
      throw Exception('Error al relacionar elementos curriculares: $e');
    }
  }

  // MÉTODO 4: Sugerir mejoras usando elementos no seleccionados
  Future<String> sugerirMejoras({required Map<String, dynamic> elementosNoSeleccionados, required String descripcionSdA, required String indicacionesUsuario}) async {
    try {
      final String promptCompleto =
          '''
$_promptSugerirMejoras

Descripción actual de la SdA:
$descripcionSdA

Elementos curriculares no utilizados:
${formatearElementosParaPrompt(elementosNoSeleccionados)}

Indicaciones específicas del usuario:
$indicacionesUsuario

Proporciona sugerencias concretas para mejorar la SdA utilizando algunos de los elementos no seleccionados.
''';

      final response = await _realizarPeticionChatGPT(promptCompleto);
      return response;
    } catch (e) {
      throw Exception('Error al sugerir mejoras: $e');
    }
  }

  // MÉTODO PRIVADO: Realizar petición HTTP a ChatGPT
  Future<String> _realizarPeticionChatGPT(String prompt, {double temperature = 0.7}) async {
    final body = {
      'model': _model,
      'messages': [
        {'role': 'user', 'content': prompt},
      ],
      'max_tokens': _maxTokens,
      'temperature': temperature,
    };

    final response = await http.post(Uri.parse(_baseUrl), headers: _headers, body: jsonEncode(body));

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseData = jsonDecode(response.body);
      String content = responseData['choices'][0]['message']['content'];

      // Limpiar el contenido JSON de ChatGPT
      content = _limpiarRespuestaJSON(content);

      return content;
    } else if (response.statusCode == 401) {
      throw Exception('Error de autenticación: Verifica tu API Key');
    } else if (response.statusCode == 429) {
      throw Exception('Límite de uso excedido: Intenta más tarde');
    } else {
      throw Exception('Error HTTP ${response.statusCode}: ${response.body}');
    }
  }

  // MÉTODO AUXILIAR: Formatear elementos para el prompt (público para validación)
  String formatearElementosParaPrompt(Map<String, dynamic> elementos) {
    StringBuffer buffer = StringBuffer();

    elementos.forEach((categoria, contenido) {
      buffer.writeln('\n=== $categoria ===');
      if (contenido is List) {
        for (var item in contenido) {
          if (item is Map) {
            item.forEach((key, value) {
              buffer.writeln('$key: $value');
            });
          } else {
            buffer.writeln('- $item');
          }
          buffer.writeln();
        }
      } else if (contenido is Map) {
        contenido.forEach((key, value) {
          buffer.writeln('$key: $value');
        });
      } else {
        buffer.writeln(contenido.toString());
      }
      buffer.writeln();
    });

    return buffer.toString();
  }

  /// Formatear elementos para GPT SIN incluir IDs de base de datos
  /// Solo usa identificadores pedagógicos reales (números de RA, letras de CE, etc.)
  String formatearElementosParaGPT(Map<String, dynamic> elementos) {
    StringBuffer buffer = StringBuffer();

    elementos.forEach((categoria, contenido) {
      buffer.writeln('\n=== ${categoria.toUpperCase()} ===');

      if (contenido is List) {
        for (var item in contenido) {
          if (item is Map) {
            // Filtrar solo campos pedagógicamente relevantes
            if (item.containsKey('ra_descripcion')) {
              // Resultados de Aprendizaje
              buffer.writeln('RA ${item['ra_orden'] ?? ''}: ${item['ra_descripcion']}');
              if (item.containsKey('criterios_evaluacion')) {
                for (var ce in (item['criterios_evaluacion'] as List)) {
                  buffer.writeln('  CE ${ce['ce_orden'] ?? ''}: ${ce['ce_descripcion']}');
                }
              }
            } else if (item.containsKey('contenido_titulo')) {
              // Bloques de contenido
              buffer.writeln('Bloque: ${item['contenido_titulo']}');
              if (item.containsKey('elementos_bloque')) {
                for (var elem in (item['elementos_bloque'] as List)) {
                  buffer.writeln('  - ${elem['elemento_contenidos_descripcion']}');
                }
              }
            } else if (item.containsKey('og_descripcion')) {
              // Objetivos Generales
              buffer.writeln('${item['og_orden'] ?? ''} ${item['og_descripcion']}');
            } else if (item.containsKey('ccps_descripcion')) {
              // Competencias CPPs
              buffer.writeln('${item['ccps_letra']}) ${item['ccps_descripcion']}');
            } else if (item.containsKey('metodologia_titulo')) {
              // Metodologías
              buffer.writeln('${item['metodologia_titulo']}');
              if (item['metodologia_descripcion'] != null) {
                buffer.writeln('  ${item['metodologia_descripcion']}');
              }
            } else if (item.containsKey('sk_cat_nombre')) {
              // Softskills (categorías)
              buffer.writeln('Categoría: ${item['sk_cat_nombre']}');
              if (item.containsKey('softskills_items')) {
                for (var skill in (item['softskills_items'] as List)) {
                  buffer.writeln('  - ${skill['sk_item_titulo']}');
                  if (skill['sk_item_descripcion'] != null) {
                    buffer.writeln('    ${skill['sk_item_descripcion']}');
                  }
                }
              }
            } else if (item.containsKey('ods_titulo')) {
              // ODS
              buffer.writeln('ODS ${item['ods_codigo']}: ${item['ods_titulo']}');
              if (item.containsKey('metas')) {
                for (var meta in (item['metas'] as List)) {
                  buffer.writeln('  Meta ${meta['meta_codigo']}: ${meta['meta_descripcion']}');
                }
              }
            } else if (item.containsKey('reto_titulo')) {
              // Retos XXI
              buffer.writeln('${item['reto_titulo']}');
              if (item['reto_descripcion'] != null) {
                buffer.writeln('  ${item['reto_descripcion']}');
              }
            } else {
              // Fallback genérico (sin IDs)
              item.forEach((key, value) {
                if (!key.toLowerCase().contains('id') && value != null) {
                  buffer.writeln('$key: $value');
                }
              });
            }
          } else {
            buffer.writeln('- $item');
          }
          buffer.writeln();
        }
      } else if (contenido is Map) {
        contenido.forEach((key, value) {
          if (!key.toLowerCase().contains('id') && value != null) {
            buffer.writeln('$key: $value');
          }
        });
      } else {
        buffer.writeln(contenido.toString());
      }
      buffer.writeln();
    });

    return buffer.toString();
  }

  // MÉTODO AUXILIAR: Formatear lista de elementos específicos
  String _formatearElementos(List elementos) {
    StringBuffer buffer = StringBuffer();

    for (var elemento in elementos) {
      if (elemento is Map) {
        // Buscar campo ID
        String? id = elemento['id_elemento']?.toString() ?? elemento['id_objetivo_general']?.toString() ?? elemento['id_competencia']?.toString();

        // Buscar campo de descripción
        String? descripcion = elemento['elemento_contenidos_descripcion'] ?? elemento['og_descripcion'] ?? elemento['ccps_descripcion'];

        if (id != null && descripcion != null) {
          buffer.writeln('ID: $id - $descripcion');
        } else {
          // Fallback: mostrar todo el elemento
          elemento.forEach((key, value) {
            buffer.writeln('$key: $value');
          });
        }
      } else {
        buffer.writeln(elemento.toString());
      }
      buffer.writeln();
    }

    return buffer.toString();
  }

  // MÉTODO AUXILIAR: Calcular tokens aproximados
  int calcularTokensAproximados(String texto) {
    // Estimación aproximada: 1 token ≈ 4 caracteres en español
    // Esto es una aproximación, los tokens reales pueden variar
    return (texto.length / 4).ceil();
  }

  // MÉTODO AUXILIAR: Validar límite de tokens
  bool validarLimiteTokens(String texto) {
    final tokens = calcularTokensAproximados(texto);
    return tokens <= _tokenLimit;
  }

  // MÉTODO AUXILIAR: Obtener información de tokens
  Map<String, dynamic> obtenerInfoTokens(String texto) {
    final tokens = calcularTokensAproximados(texto);
    final porcentaje = (tokens / _tokenLimit * 100).round();

    String estado;
    if (tokens <= _tokenLimit * 0.7) {
      estado = 'seguro';
    } else if (tokens <= _tokenLimit * 0.9) {
      estado = 'advertencia';
    } else {
      estado = 'excede';
    }

    return {'tokens': tokens, 'limite': _tokenLimit, 'porcentaje': porcentaje, 'estado': estado};
  }

  // MÉTODO AUXILIAR: Limpiar respuesta JSON de ChatGPT
  String _limpiarRespuestaJSON(String content) {
    // Remover ```json al inicio
    content = content.replaceFirst(RegExp(r'^```json\s*'), '');

    // Remover ``` al final
    content = content.replaceFirst(RegExp(r'\s*```$'), '');

    // Remover saltos de línea extra y espacios al inicio/final
    content = content.trim();

    // Reemplazar \n literal con saltos de línea reales si es necesario
    content = content.replaceAll('\\n', '\n');

    return content;
  }

  // MÉTODO AUXILIAR: Limpiar caracteres de control problemáticos (Versión Universal Definitiva)
  String _limpiarCaracteresControl(String content) {
    // 1. NORMALIZAR SALTOS DE LÍNEA
    // Convierte todos los tipos de saltos de línea (\r\n de Windows, \r de Mac)
    // a un solo \n (Unix), que es más fácil de procesar.
    String cleaned = content.replaceAll('\r\n', '\n');
    cleaned = cleaned.replaceAll(RegExp(r'\r(?!\n)'), '\n');

    // 2. QUITAR CARACTERES DE CONTROL
    // Elimina caracteres de control ASCII problemáticos (esto ya lo tenías bien)
    cleaned = cleaned.replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]'), '');

    // 3. CORREGIR \n EN BUCLE (con regla universal)
    // Usa un bucle 'while' para corregir iterativamente CUALQUIER \n
    // que esté mal escapado dentro de un valor de string.
    String siguiente;
    do {
      siguiente = cleaned; // Guarda el estado actual

      // ESTA ES LA REGLA UNIVERSAL:
      // Busca CUALQUIER clave ("clave": "valor...) seguida de un \n inválido
      // y la corrige a \n.
      // No le importa si la clave es "objetivos", "descripcion" o "ra_descripcion".
      cleaned = cleaned.replaceAllMapped(RegExp(r'("[^"]+":\s*"[^"]*)\n([^"]*")'), (match) => '${match.group(1)}\\n${match.group(2)}');

      // Repite si la cadena cambió (es decir, si se hizo un reemplazo)
    } while (siguiente != cleaned);

    return cleaned;
  }

  // MÉTODO AUXILIAR: Limpiar caracteres de control problemáticos
  //String _limpiarCaracteresControl(String content) {
  //// 1. Remover caracteres de control problemáticos (esto está bien)
  //String cleaned = content.replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]'), '');
  //
  //// 2. CORRECCIÓN: Usar un bucle 'while' para aplicar las reglas
  ////    iterativamente hasta que no haya más cambios.
  //String Siguiente;
  //do {
  //  Siguiente = cleaned; // Guarda el estado actual
  //
  //  // Aplica todas tus reglas
  //  cleaned = cleaned.replaceAllMapped(
  //    RegExp(r'("objetivos":\s*"[^"]*)\n([^"]*")'),
  //    (match) => '${match.group(1)}\\n${match.group(2)}'
  //  );
  //
  //  cleaned = cleaned.replaceAllMapped(
  //    RegExp(r'("descripcion":\s*"[^"]*)\n([^"]*")'),
  //    (match) => '${match.group(1)}\\n${match.group(2)}'
  //  );
  //
  //  cleaned = cleaned.replaceAllMapped(
  //    RegExp(r'("titulo":\s*"[^"]*)\n([^"]*")'),
  //    (match) => '${match.group(1)}\\n${match.group(2)}'
  //  );
  //
  //  // Tu regla genérica (es mejor que también sea específica)
  //  cleaned = cleaned.replaceAllMapped(
  //    RegExp(r'("contenido_esperado":\s*"[^"]*)\n([^"]*")'),
  //    (match) => '${match.group(1)}\\n${match.group(2)}'
  //  );
  //
  //  cleaned = cleaned.replaceAllMapped(
  //    RegExp(r'("actividades":\s*"[^"]*)\n([^"]*")'),
  //    (match) => '${match.group(1)}\\n${match.group(2)}'
  //  );
  //
  //  // Una regla genérica al final (aunque es menos segura)
  //  cleaned = cleaned.replaceAllMapped(
  //    RegExp(r'(:s*"[^"]*)\n([^"]*")'),
  //    (match) => '${match.group(1)}\\n${match.group(2)}'
  //  );
  //
  //// Repite si la cadena cambió (es decir, si se hizo un reemplazo)
  //} while (Siguiente != cleaned);
  //
  //return cleaned;
  //}

  // MÉTODO 4: Distribuir contenido en sesiones
  // NO MODIFICAR ESTE MÉTODO, FUNCIONA MUY BIEN.
  Future<Map<String, dynamic>> distribuirEnSesiones({required String descripcionSdA, required int numeroSesiones, required Map<String, dynamic> estructuraSesiones}) async {
    try {
      final String promptCompleto =
          '''
$_promptDistribuirSesiones

Descripción de la Situación de Aprendizaje:
$descripcionSdA

Número de sesiones solicitadas: $numeroSesiones

Estructura JSON para completar:
${jsonEncode(estructuraSesiones)}

INSTRUCCIONES CRÍTICAS PARA LA RESPUESTA:
1. Devuelve SOLAMENTE el JSON, sin texto adicional, sin markdown, sin explicaciones
2. Mantén la estructura JSON EXACTA proporcionada arriba
3. Utiliza los títulos, objetivos y descripciones existentes como base y mejóralos
4. Si los campos están vacíos o son genéricos (ej: "Sesión 1", "Objetivo de la sesión 1"), reemplázalos con contenido específico
5. Los objetivos deben estar en infinitivo y con enumeración de puntos (•). Usa \\n para saltos de línea
6. Completa todos los campos adicionales con contenido detallado y progresivo
7. Incluye actividades concretas y aplicables en el campo "actividades" como array de strings
8. Estima duración realista para cada sesión en "duracion_estimada"
9. Asegura secuenciación lógica entre sesiones
10. CRÍTICO: Todos los campos de texto usen comillas dobles (") y escapen caracteres especiales

FORMATO DE RESPUESTA OBLIGATORIO:
Tu respuesta debe ser ÚNICAMENTE el JSON válido, empezando con { y terminando con }.
NO incluyas ```json, NO incluyas explicaciones, NO incluyas texto antes o después del JSON.

IMPORTANTE: Tu respuesta debe tener EXACTAMENTE $numeroSesiones sesiones en el array "sesiones".

IMPORTANTE: Devuelve EXACTAMENTE la misma estructura JSON que recibes, pero con el contenido mejorado.

La respuesta debe tener EXACTAMENTE esta estructura (respeta los nombres de campos):
{
"numero_sesiones": $numeroSesiones,
"sesiones": [
{
"numero_sesion": 1,
"titulo": "Título mejorado de la sesión 1",
"objetivos": "• Objetivo en infinitivo 1\\n• Objetivo en infinitivo 2",
"descripcion": "Descripción detallada de la sesión 1",
"contenido_esperado": "Contenido esperado completado",
"actividades": ["Actividad 1", "Actividad 2", "Actividad 3"],
"duracion_estimada": "50 minutos"
}
]
}

CRÍTICO: Usa EXACTAMENTE el JSON de respuesta.
''';

      final response = await _realizarPeticionChatGPT(promptCompleto);

      // 1) Normalizar y quitar fences antes de todo
      String clean = response.trim();
      clean = _removeBOM(clean).replaceAll('\r\n', '\n');

      // Quitar ```json ... ``` o ``` ... ```
      final fenceRegex = RegExp(r'^```(?:json)?\s*[\n\r]|```$');
      clean = clean.replaceAll(fenceRegex, '');

      // Si aún quedan fences en líneas separadas
      if (clean.startsWith('```')) {
        final idx = clean.indexOf('\n');
        clean = idx > 0 ? clean.substring(idx + 1) : clean;
      }
      if (clean.endsWith('```')) {
        clean = clean.substring(0, clean.length - 3);
      }
      clean = clean.trim();

      // 2) Extraer el objeto JSON superior respetando strings
      final extracted = _extractTopLevelJsonObject(clean);
      if (extracted == null) {
        // Último intento: si todo el texto es un objeto válido
        try {
          final escapedText = _escapeNewlinesInsideStrings(clean);
          final parsed = jsonDecode(escapedText);
          return _validateAndReturn(parsed, numeroSesiones);
        } catch (e) {
          throw Exception('No se pudo extraer un objeto JSON superior de la respuesta. Error: $e');
        }
      }

      // 3) Escapar \n dentro de strings sin romper el JSON
      final safe = _escapeNewlinesInsideStrings(extracted);

      // 4) Parsear
      print('Debug: Intentando parsear JSON (primeros 200 chars): ${safe.substring(0, safe.length.clamp(0, 200))}');

      final dynamic parsed;
      try {
        parsed = jsonDecode(safe);
      } catch (e) {
        throw Exception('Error al parsear respuesta JSON de distribución: $e');
      }

      // 5) Validar estructura completa
      return _validateAndReturn(parsed, numeroSesiones);
    } catch (e) {
      rethrow;
    }
  }

  // Quita BOM si existe
  String _removeBOM(String s) {
    if (s.isNotEmpty && s.codeUnitAt(0) == 0xFEFF) {
      return s.substring(1);
    }
    return s;
  }

  // Escáner que extrae el primer objeto { ... } de nivel 0 ignorando llaves dentro de strings
  String? _extractTopLevelJsonObject(String text) {
    int depth = 0;
    int start = -1;
    bool inString = false;
    bool escaping = false;

    for (int i = 0; i < text.length; i++) {
      final c = text[i];

      if (inString) {
        if (escaping) {
          escaping = false;
        } else if (c == '\\') {
          escaping = true;
        } else if (c == '"') {
          inString = false;
        }
        continue;
      } else {
        if (c == '"') {
          inString = true;
          continue;
        }
        if (c == '{') {
          if (depth == 0) start = i;
          depth++;
        } else if (c == '}') {
          depth--;
          if (depth == 0 && start != -1) {
            return text.substring(start, i + 1);
          }
        }
      }
    }
    return null;
  }

  // Recorre el texto y reemplaza \n sin escapar SOLO dentro de strings JSON por \\n
  String _escapeNewlinesInsideStrings(String text) {
    final sb = StringBuffer();
    bool inString = false;
    bool escaping = false;

    for (int i = 0; i < text.length; i++) {
      final c = text[i];

      if (inString) {
        if (escaping) {
          sb.write(c);
          escaping = false;
          continue;
        }
        if (c == '\\') {
          sb.write(c);
          escaping = true;
          continue;
        }
        if (c == '"') {
          sb.write(c);
          inString = false;
          continue;
        }
        // Escapar caracteres de control que pueden causar problemas en JSON
        if (c == '\n') {
          sb.write('\\n');
          continue;
        } else if (c == '\r') {
          sb.write('\\r');
          continue;
        } else if (c == '\t') {
          sb.write('\\t');
          continue;
        } else if (c == '\b') {
          sb.write('\\b');
          continue;
        } else if (c == '\f') {
          sb.write('\\f');
          continue;
        } else {
          // Para otros caracteres de control, usar escape unicode
          final codeUnit = c.codeUnitAt(0);
          if (codeUnit < 0x20) {
            sb.write('\\u${codeUnit.toRadixString(16).padLeft(4, '0')}');
            continue;
          }
        }
        sb.write(c);
      } else {
        if (c == '"') {
          sb.write(c);
          inString = true;
        } else {
          sb.write(c);
        }
      }
    }
    return sb.toString();
  }

  Map<String, dynamic> _validateAndReturn(dynamic parsed, int numeroSesiones) {
    if (parsed is! Map<String, dynamic>) {
      throw Exception('La respuesta no es un objeto JSON. Tipo: ${parsed.runtimeType}');
    }

    final map = parsed;

    if (!map.containsKey('sesiones') || map['sesiones'] is! List) {
      throw Exception('El JSON no contiene una lista "sesiones" válida.');
    }

    final sesiones = (map['sesiones'] as List);
    if (map['numero_sesiones'] != numeroSesiones) {
      throw Exception('El campo "numero_sesiones" (${map['numero_sesiones']}) no coincide con el solicitado ($numeroSesiones).');
    }
    if (sesiones.length != numeroSesiones) {
      throw Exception('El array "sesiones" tiene ${sesiones.length} entradas, deben ser $numeroSesiones.');
    }

    // Validación de campos requeridos por sesión
    const required = ['numero_sesion', 'titulo', 'objetivos', 'descripcion', 'contenido_esperado', 'actividades', 'duracion_estimada'];

    for (int i = 0; i < sesiones.length; i++) {
      final s = sesiones[i];
      if (s is! Map<String, dynamic>) {
        throw Exception('La sesión $i no es un objeto.');
      }
      for (final k in required) {
        if (!s.containsKey(k)) {
          throw Exception('La sesión ${i + 1} no contiene el campo requerido "$k".');
        }
      }
      if (s['actividades'] is! List) {
        throw Exception('La sesión ${i + 1} tiene "actividades" que no es un array.');
      }
    }

    return map;
  }

  // MÉTODO 5: Crear actividades educativas detalladas con evaluaciones específicas
  // MÉTODO 5: Crear actividades educativas detalladas con evaluaciones específicas
  Future<Map<String, dynamic>> crearActividadesDetalladas({required int numeroActividades, required Map<String, dynamic> elementosSeleccionados, required String contextoSesion, required String descripcionGeneral}) async {
    try {
      // Contar cuántos CE y Skills hay para informar a GPT
      int totalCE = 0;
      int totalSkills = 0;

      if (elementosSeleccionados.containsKey('ra_ce')) {
        totalCE = (elementosSeleccionados['ra_ce'] as List).length;
      }
      if (elementosSeleccionados.containsKey('softskills')) {
        totalSkills = (elementosSeleccionados['softskills'] as List).length;
      }

      final int totalEvaluaciones = totalCE + totalSkills;

      final String elementosTexto = _formatearElementosParaActividades(elementosSeleccionados);

      final String promptCompleto =
          '''
$_promptCrearActividadesDetalladas

CONTEXTO DE LA SESIÓN:
- Descripción General de la SdA: $descripcionGeneral
- Descripción de la Sesión: $contextoSesion
- Número de actividades requeridas: $numeroActividades

ELEMENTOS CURRICULARES A EVALUAR:
$elementosTexto

RESUMEN DE EVALUACIONES REQUERIDAS:
- Total de Criterios de Evaluación (CE): $totalCE
- Total de Soft Skills: $totalSkills
- TOTAL DE EVALUACIONES A CREAR: $totalEvaluaciones

DISTRIBUCIÓN SUGERIDA:
- Distribuye las $totalEvaluaciones evaluaciones entre las $numeroActividades actividades
- Promedio: ${totalEvaluaciones ~/ numeroActividades} evaluaciones por actividad
- Recuerda: 1 CE = 1 evaluación con 1 pregunta
- Recuerda: 1 Skill = 1 evaluación con 1 pregunta

INSTRUCCIONES ESPECÍFICAS:
1. Crea exactamente $numeroActividades actividades
2. DEBES crear EXACTAMENTE $totalEvaluaciones evaluaciones en total ($totalCE para CE + $totalSkills para Skills)
3. Distribuye las evaluaciones equilibradamente
4. Cada evaluación = UNA pregunta breve y operativa
5. Usa los IDs exactos proporcionados en el campo "elementosEvaluados"

CRÍTICO: 
- Devuelve SOLAMENTE el JSON válido, sin texto adicional, sin markdown
- Tu respuesta debe empezar con { y terminar con }
- NO combines múltiples CE o Skills en una evaluación
- Cada pregunta debe ser evaluable en MENOS DE 5 SEGUNDOS
''';

      final response = await _realizarPeticionChatGPT(promptCompleto);
      return _procesarRespuestaActividades(response);
    } catch (e) {
      throw Exception('Error al crear actividades detalladas: $e');
    }
  }

  // MÉTODO 5B: Crear actividades educativas (método legacy mantenido por compatibilidad)
  Future<Map<String, dynamic>> crearActividades({required int numeroActividades, required Map<String, dynamic> elementosSeleccionados, required String prompt}) async {
    try {
      final response = await _realizarPeticionChatGPT(prompt);
      return _procesarRespuestaActividades(response);
    } catch (e) {
      throw Exception('Error al crear actividades: $e');
    }
  }

  // MÉTODO AUXILIAR: Procesar respuesta de actividades
  Map<String, dynamic> _procesarRespuestaActividades(String response) {
    // Limpiar la respuesta de posibles caracteres de formato markdown
    String cleanResponse = response.trim();

    // Buscar el inicio del JSON (primera llave {)
    int startIndex = cleanResponse.indexOf('{');
    if (startIndex != -1) {
      cleanResponse = cleanResponse.substring(startIndex);
    }

    // Buscar el final del JSON (última llave }) de forma más precisa
    int braceCount = 0;
    int endIndex = -1;
    for (int i = 0; i < cleanResponse.length; i++) {
      if (cleanResponse[i] == '{') {
        braceCount++;
      } else if (cleanResponse[i] == '}') {
        braceCount--;
        if (braceCount == 0) {
          endIndex = i;
          break;
        }
      }
    }

    if (endIndex != -1) {
      cleanResponse = cleanResponse.substring(0, endIndex + 1);
    }

    // Remover bloques de código markdown si aún existen
    if (cleanResponse.startsWith('```json')) {
      cleanResponse = cleanResponse.substring(7);
    }
    if (cleanResponse.startsWith('```')) {
      cleanResponse = cleanResponse.substring(3);
    }
    if (cleanResponse.endsWith('```')) {
      cleanResponse = cleanResponse.substring(0, cleanResponse.length - 3);
    }

    cleanResponse = cleanResponse.trim();

    try {
      final parsedJson = jsonDecode(cleanResponse);

      // Validar que el JSON tiene la estructura esperada
      if (parsedJson is! Map<String, dynamic>) {
        throw Exception('La respuesta no es un objeto JSON válido');
      }

      if (!parsedJson.containsKey('actividades')) {
        throw Exception('La respuesta JSON no contiene el campo "actividades"');
      }

      if (parsedJson['actividades'] is! List) {
        throw Exception('El campo "actividades" no es una lista');
      }

      return parsedJson;
    } catch (e) {
      // Error al parsear JSON de actividades
      throw Exception('Error al parsear respuesta JSON de actividades: $e');
    }
  }

  // MÉTODO AUXILIAR: Formatear elementos específicamente para actividades
  // MÉTODO AUXILIAR: Formatear elementos específicamente para actividades
  String _formatearElementosParaActividades(Map<String, dynamic> elementos) {
    StringBuffer buffer = StringBuffer();

    // Formatear CE con más detalle
    if (elementos.containsKey('ra_ce') && elementos['ra_ce'] is List) {
      final ceList = elementos['ra_ce'] as List;
      if (ceList.isNotEmpty) {
        buffer.writeln('\n=== CRITERIOS DE EVALUACIÓN (CE) ===');
        buffer.writeln('Total: ${ceList.length} CE a evaluar');
        for (var elemento in ceList) {
          if (elemento is Map<String, dynamic>) {
            String id = elemento['id']?.toString() ?? 'SIN_ID';
            String texto = elemento['text']?.toString() ?? 'SIN_TEXTO';
            String grupo = elemento['group']?.toString() ?? '';

            buffer.writeln('\n[CE] ID: $id');
            buffer.writeln('Pertenece a: $grupo');
            buffer.writeln('Descripción: $texto');
            buffer.writeln('→ Debes crear 1 evaluación con 1 pregunta para este CE');
          }
        }
      }
    }

    // Formatear Skills con más detalle
    if (elementos.containsKey('softskills') && elementos['softskills'] is List) {
      final skillsList = elementos['softskills'] as List;
      if (skillsList.isNotEmpty) {
        buffer.writeln('\n=== SOFT SKILLS ===');
        buffer.writeln('Total: ${skillsList.length} Skills a evaluar');
        for (var elemento in skillsList) {
          if (elemento is Map<String, dynamic>) {
            String id = elemento['id']?.toString() ?? 'SIN_ID';
            String texto = elemento['text']?.toString() ?? 'SIN_TEXTO';
            String grupo = elemento['group']?.toString() ?? '';
            String desc = elemento['descripcion']?.toString() ?? '';

            buffer.writeln('\n[SKILL] ID: $id');
            buffer.writeln('Categoría: $grupo');
            buffer.writeln('Título: $texto');
            if (desc.isNotEmpty) {
              buffer.writeln('Descripción: $desc');
            }
            buffer.writeln('→ Debes crear 1 evaluación con 1 pregunta para este Skill');
          }
        }
      }
    }

    // Otros elementos (contexto adicional, no requieren evaluación)
    elementos.forEach((categoria, lista) {
      if (categoria != 'ra_ce' && categoria != 'softskills' && lista is List && lista.isNotEmpty) {
        buffer.writeln('\n=== ${categoria.toUpperCase()} (CONTEXTO) ===');
        for (var elemento in lista) {
          if (elemento is Map<String, dynamic>) {
            String texto = elemento['text']?.toString() ?? 'SIN_TEXTO';
            buffer.writeln('- $texto');
          }
        }
      }
    });

    return buffer.toString();
  }

  // NUEVO MÉTODO: Generar planificación de curso completa
  Future<Map<String, dynamic>> generarPlanificacionCurso({required Map<String, dynamic> moduleCompleteDetail, required String modeloSeleccionado, required Map<String, dynamic> configuracionTemporal, double temperature = 0.7}) async {
    try {
      // Construir el prompt específico para la planificación de cursos
      final String promptCompleto = _construirPromptPlanificacion(moduleCompleteDetail: moduleCompleteDetail, modeloSeleccionado: modeloSeleccionado, configuracionTemporal: configuracionTemporal);

      final response = await _realizarPeticionChatGPT(promptCompleto, temperature: temperature);

      // Limpiar la respuesta JSON
      String cleanResponse = response.trim();

      // Extraer el JSON principal
      int startIndex = cleanResponse.indexOf('{');
      int endIndex = cleanResponse.lastIndexOf('}');

      if (startIndex == -1 || endIndex == -1 || endIndex < startIndex) {
        throw Exception('Respuesta de ChatGPT no contiene un JSON válido');
      }

      cleanResponse = cleanResponse.substring(startIndex, endIndex + 1);

      // Remover markdown si existe
      if (cleanResponse.startsWith('```json')) {
        cleanResponse = cleanResponse.substring(7);
      }
      if (cleanResponse.startsWith('```')) {
        cleanResponse = cleanResponse.substring(3);
      }
      if (cleanResponse.endsWith('```')) {
        cleanResponse = cleanResponse.substring(0, cleanResponse.length - 3);
      }
      cleanResponse = cleanResponse.trim();

      // Limpiar caracteres de control
      cleanResponse = _limpiarCaracteresControl(cleanResponse);

      // Parsear el JSON
      try {
        final parsedJson = jsonDecode(cleanResponse);

        print('Debug: JSON parseado en generarPlanificacionCurso: $parsedJson');

        if (parsedJson is! Map<String, dynamic>) {
          throw Exception('El JSON decodificado no es un Map');
        }

        // Validar campos requeridos
        final requiredFields = ['status', 'modelo_aplicado', 'configuracion_temporal', 'unidades_didacticas', 'situaciones_aprendizaje'];
        for (String field in requiredFields) {
          if (!parsedJson.containsKey(field)) {
            throw Exception('El JSON no contiene el campo requerido: $field');
          }
        }

        return parsedJson;
      } catch (e) {
        print('Error parseando JSON en generarPlanificacionCurso: $e');
        print('Respuesta limpia que falló: $cleanResponse');
        throw Exception('Error al parsear respuesta JSON de planificación: $e');
      }
    } catch (e) {
      throw Exception('Error al generar planificación de curso: $e');
    }
  }

  String _construirPromptPlanificacion({required Map<String, dynamic> moduleCompleteDetail, required String modeloSeleccionado, required Map<String, dynamic> configuracionTemporal}) {
    // Extraer del payload ya preparado
    final infoModulo = moduleCompleteDetail['informacion_modulo'] ?? {};
    final String moduloTitulo = infoModulo['titulo'] ?? '';
    final int moduloDuracionHoras = infoModulo['duracion_horas'] ?? 0;

    // BLOQUES ya vienen bien estructurados del payload
    final List<dynamic> bloquesContenidos = moduleCompleteDetail['bloques_contenido'] ?? [];
    final StringBuffer bloquesTexto = StringBuffer();
    final StringBuffer bloquesEjemplo = StringBuffer();

    for (var bloque in bloquesContenidos) {
      if (bloque is! Map) continue;

      final bloqueId = bloque['bloque_id']?.toString() ?? '';
      final bloqueOrder = bloque['bloque_orden']?.toString() ?? '';
      final bloqueTitle = bloque['bloque_titulo'] ?? '';

      if (bloqueId.isEmpty) continue;

      bloquesTexto.writeln('- Bloque ID "$bloqueId" (Orden $bloqueOrder): $bloqueTitle');

      final List<dynamic> elementos = bloque['elementos'] ?? [];
      if (elementos.isNotEmpty) {
        final List<String> elementIds = [];

        for (var elemento in elementos) {
          if (elemento is! Map) continue;

          final elemId = elemento['elemento_id']?.toString() ?? '';
          final elemDesc = elemento['elemento_descripcion'] ?? '';
          final elemOrder = elemento['elemento_orden']?.toString() ?? '';

          if (elemId.isEmpty) continue;

          bloquesTexto.writeln('  • Elemento ID "$elemId" (Orden $elemOrder): $elemDesc');
          elementIds.add(elemId);
        }

        if (elementIds.isNotEmpty) {
          bloquesEjemplo.writeln('    "$bloqueId": ${jsonEncode(elementIds)},');
        }
      }
    }

    // RAs ya vienen bien estructurados del payload
    final List<dynamic> resultadosAprendizaje = moduleCompleteDetail['resultados_aprendizaje'] ?? [];
    final StringBuffer raTexto = StringBuffer();
    final StringBuffer raEjemplo = StringBuffer();

    for (var ra in resultadosAprendizaje) {
      if (ra is! Map) continue;

      final raId = ra['ra_id']?.toString() ?? '';
      final raOrden = ra['ra_orden']?.toString() ?? '';
      final raDesc = ra['ra_descripcion'] ?? '';

      if (raId.isEmpty) continue;

      raTexto.writeln('- RA ID "$raId" (Orden $raOrden): $raDesc');

      final List<dynamic> criterios = ra['criterios_evaluacion'] ?? [];
      if (criterios.isNotEmpty) {
        final List<String> ceIds = [];

        for (var ce in criterios) {
          if (ce is! Map) continue;

          final ceId = ce['ce_id']?.toString() ?? '';
          final ceOrden = ce['ce_orden']?.toString() ?? '';
          final ceDesc = ce['ce_descripcion'] ?? '';

          if (ceId.isEmpty) continue;

          raTexto.writeln('  • CE ID "$ceId" (Orden $ceOrden): $ceDesc');
          ceIds.add(ceId);
        }

        if (ceIds.isNotEmpty) {
          raEjemplo.writeln('    "$raId": ${jsonEncode(ceIds)},');
        }
      }
    }

    // Generar EJEMPLOS COMPLETOS con datos reales
    String ejemploUdCompleto = '';
    String ejemploSdaCompleto = '';

    if (bloquesContenidos.isNotEmpty && resultadosAprendizaje.isNotEmpty) {
      // Tomar datos del primer bloque para el ejemplo
      final primerBloque = bloquesContenidos.first as Map;
      final bloqueId = primerBloque['bloque_id']?.toString() ?? '';
      final elementos = primerBloque['elementos'] as List? ?? [];
      final elementosIds = elementos.map((e) => (e as Map)['elemento_id']?.toString() ?? '').where((id) => id.isNotEmpty).toList();

      // Tomar datos del primer RA para el ejemplo
      final primerRa = resultadosAprendizaje.first as Map;
      final raId = primerRa['ra_id']?.toString() ?? '';
      final criterios = primerRa['criterios_evaluacion'] as List? ?? [];
      final ceIds = criterios.map((c) => (c as Map)['ce_id']?.toString() ?? '').where((id) => id.isNotEmpty).toList();

      ejemploUdCompleto =
          '''

═══════════════════════════════════════════════════════════
EJEMPLO REAL DE UNIDAD DIDÁCTICA - COPIA ESTA ESTRUCTURA
═══════════════════════════════════════════════════════════

{
  "id": "UD1",
  "titulo": "Introducción a los Lenguajes de Marcas",
  "descripcion": "Fundamentos de XML, HTML y su aplicación en desarrollo web",
  "horas_estimadas": 24,
  "orden": 1,
  "trimestre": 1,
  "semanas_asignadas": [1, 2, 3, 4, 5, 6],
  "contenidos_por_bloque": {
    "$bloqueId": ${jsonEncode(elementosIds)}
  },
  "ra_ce_asociados": {
    "$raId": ${jsonEncode(ceIds)}
  }
}

OBSERVA:
- USA "contenidos_por_bloque" (NO "bloques_contenido")
- USA "horas_estimadas" (NO "duracion")
- USA "ra_ce_asociados" (NO "resultados_aprendizaje")
- Los IDs "$bloqueId" y "$raId" son REALES del módulo
- Los arrays contienen IDs de elementos y CEs específicos
''';

      ejemploSdaCompleto =
          '''

═══════════════════════════════════════════════════════════
EJEMPLO REAL DE SITUACIÓN DE APRENDIZAJE - COPIA ESTA ESTRUCTURA
═══════════════════════════════════════════════════════════

{
  "id": "SdA1",
  "titulo": "Desarrollo de Catálogo de Productos en XML",
  "descripcion": "Proyecto grupal donde los estudiantes crean un catálogo completo de productos usando XML, DTD y CSS",
  "orden": 1,
  "tipo": "grupal",
  "categoria": "situacion_regular",
  "es_final_integradora": false,
  "es_micro_sda": false,
  "trimestre": 1,
  "semanas_asignadas": [8, 9, 10, 11, 12],
  "sesiones_estimadas": 10,
  "actividades_estimadas": 6,
  "contenidos_por_bloque": {
    "$bloqueId": ${jsonEncode(elementosIds)}
  },
  "ra_ce_asociados": {
    "$raId": ${jsonEncode(ceIds)}
  }
}

OBSERVA:
- MISMA estructura que UDs para contenidos y RA/CE
- "sesiones_estimadas" y "actividades_estimadas" son obligatorios
- Los arrays contienen los MISMOS tipos de IDs que las UDs
''';
    }

    final int totalTrimestres = configuracionTemporal['total_trimestres'] ?? 3;
    final int horasPorSemana = configuracionTemporal['horas_por_semana'] ?? 3;
    final Map<String, dynamic> semanasPorTrimestre = configuracionTemporal['semanas_por_trimestre'] ?? {};

    return '''
Eres un experto en diseño curricular para formación profesional. Tu tarea es crear una planificación didáctica completa basada en el modelo pedagógico seleccionado.

═══════════════════════════════════════════════════════════
INFORMACIÓN DEL MÓDULO
═══════════════════════════════════════════════════════════
- Título: $moduloTitulo
- Duración total: $moduloDuracionHoras horas

═══════════════════════════════════════════════════════════
BLOQUES DE CONTENIDO - DEBES USAR ESTOS IDs EXACTOS
═══════════════════════════════════════════════════════════
$bloquesTexto

═══════════════════════════════════════════════════════════
RESULTADOS DE APRENDIZAJE Y CRITERIOS - DEBES USAR ESTOS IDs EXACTOS
═══════════════════════════════════════════════════════════
$raTexto

═══════════════════════════════════════════════════════════
CONFIGURACIÓN TEMPORAL
═══════════════════════════════════════════════════════════
- Total de trimestres: $totalTrimestres
- Horas por semana: $horasPorSemana
- Distribución de semanas: $semanasPorTrimestre

═══════════════════════════════════════════════════════════
MODELO PEDAGÓGICO SELECCIONADO: $modeloSeleccionado
═══════════════════════════════════════════════════════════

DESCRIPCIÓN DE MODELOS:
- Modelo A (Lineal): Cada UD tiene una SdA individual
- Modelo B (Transversal): Varias UDs asociadas a cada SdA
- Modelo C (Híbrido): Varias UDs por SdA + SdA final integradora
- Modelo D (Competencial): Todas las UDs tienen micro-SdAs + SdA final

$ejemploUdCompleto

$ejemploSdaCompleto

═══════════════════════════════════════════════════════════
REGLAS CRÍTICAS - CUMPLIMIENTO OBLIGATORIO
═══════════════════════════════════════════════════════════

1. USA "contenidos_por_bloque" con estructura: { "bloqueId": ["elem1", "elem2"] }
   NUNCA uses "bloques_contenido": ["bloqueId"]

2. USA "ra_ce_asociados" con estructura: { "raId": ["ce1", "ce2"] }
   NUNCA uses "resultados_aprendizaje": ["raId"]

3. USA "horas_estimadas" para UDs
   NUNCA uses "duracion"

4. INCLUYE los IDs de elementos dentro de cada bloque
   INCLUYE los IDs de CEs dentro de cada RA

5. DISTRIBUYE TODOS los bloques entre las UDs
   DISTRIBUYE TODOS los RAs y CEs entre UDs y SdAs

6. Para SdAs: "sesiones_estimadas" y "actividades_estimadas" obligatorios

═══════════════════════════════════════════════════════════
ESTRUCTURA JSON COMPLETA DE RESPUESTA
═══════════════════════════════════════════════════════════

Devuelve ÚNICAMENTE un JSON válido con esta estructura:

{
  "status": "success",
  "modelo_aplicado": "$modeloSeleccionado",
  "descripcion_modelo_aplicado": "Descripción pedagógica del modelo aplicado",
  "configuracion_temporal": ${jsonEncode(configuracionTemporal)},
  "resumen_distribucion": {
    "total_unidades_didacticas": (número de UDs creadas),
    "total_situaciones_aprendizaje": (número de SdAs creadas),
    "incluye_sda_final_integral": (true para Modelo C/D, false para A/B),
    "distribucion_temporal": {
      "trimestre_1": {
        "numero_trimestre": 1,
        "semanas": (número),
        "unidades_didacticas": ["UD1", "UD2"],
        "situaciones_aprendizaje": ["SdA1"]
      }
      // ... resto de trimestres
    }
  },
  "unidades_didacticas": [
    // Array de UDs siguiendo EXACTAMENTE el EJEMPLO REAL arriba
    // Cada UD debe tener "contenidos_por_bloque" y "ra_ce_asociados"
  ],
  "situaciones_aprendizaje": [
    // Array de SdAs siguiendo EXACTAMENTE el EJEMPLO REAL arriba
    // Cada SdA debe tener "contenidos_por_bloque" y "ra_ce_asociados"
  ],
  "micro_situaciones_aprendizaje": [],
  "sda_final_integradora": {
    "incluida": (true para Modelo C/D, false para A/B),
    "motivo": "Explicación pedagógica",
    "trimestre_asignado": (número o null),
    "sda": (objeto SdA si incluida es true, null si false)
  },
  "validacion": {
    "todos_contenidos_incluidos": true,
    "todos_ra_incluidos": true,
    "todos_ce_incluidos": true,
    "distribucion_temporal_equilibrada": true,
    "observaciones": [
      "Todos los contenidos distribuidos",
      "Todos los RA y CE asignados",
      // ... más observaciones
    ]
  },
  "mensaje_chatgpt": "Explicación completa de la planificación creada y su coherencia pedagógica"
}

═══════════════════════════════════════════════════════════
INSTRUCCIONES FINALES
═══════════════════════════════════════════════════════════

MUY IMPORTANTE:
- NO devuelvas texto adicional fuera del JSON
- NO uses formato markdown (```json```)
- COPIA EXACTAMENTE la estructura de los EJEMPLOS REALES
- NO inventes tu propio formato
- Los IDs de los ejemplos son REALES, úsalos y distribuye el resto
- La planificación debe ser defendible para oposiciones docentes
- Distribuye equilibradamente las horas según los trimestres
- MÍNIMO tiene que haber 8 Unidades Didácticas y 6 Situaciones de Aprendizaje
- TIENES QUE EMPLEAR TODOS LOS CONTENIDOS y RA/CE proporcionados, pero puedes distribuirlo líbremente, siempre que no te dejes nada.

Devuelve SOLO el JSON, comenzando con { y terminando con }
''';
  }

  // MÉTODO AUXILIAR: Validar API Key // No se está usando ???? Bearer $_apiKey
  bool validarApiKey() {
    return _apiKey.isNotEmpty && _apiKey != 'Bearer $_apiKey';
  }
}
