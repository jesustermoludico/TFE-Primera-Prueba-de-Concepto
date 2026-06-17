import 'package:flutter/foundation.dart';
import 'dart:convert';

class GptPlanDesignerResponse {
  final String status;
  final String modeloAplicado;
  final List<GptUnit> unidades;
  final List<GptSda> sdas;

  GptPlanDesignerResponse({required this.status, required this.modeloAplicado, required this.unidades, required this.sdas});

  factory GptPlanDesignerResponse.fromJson(Map<String, dynamic> json) {
    return GptPlanDesignerResponse(
      status: json['status'] ?? '',
      modeloAplicado: json['modelo_aplicado'] ?? '',
      unidades: (json['unidades_didacticas'] as List? ?? []).map((e) => GptUnit.fromJson(e)).toList(),
      sdas: (json['situaciones_aprendizaje'] as List? ?? []).map((e) => GptSda.fromJson(e)).toList(),
    );
  }
}

class GptUnit {
  final String id;
  final String titulo;
  final String descripcion;
  final int horas;
  final Map<String, List<String>> contenidos;
  final Map<String, List<String>> raCe;

  GptUnit({required this.id, required this.titulo, required this.descripcion, required this.horas, required this.contenidos, required this.raCe});

  factory GptUnit.fromJson(Map<String, dynamic> json) {
    // ID
    final id = (json['id'] ?? json['ud_id'] ?? '').toString();

    // Título y descripción
    final titulo = (json['titulo'] ?? json['unidad_titulo'] ?? '').toString();
    final descripcion = (json['descripcion'] ?? json['descripcion_ud'] ?? '').toString();

    // Horas - MÚLTIPLES VARIANTES
    final horas =
        int.tryParse(
          (json['horas_estimadas'] ??
                  json['horas'] ??
                  json['duracion'] ?? // ← GPT usa "duracion"
                  json['duracion_horas'] ??
                  '0')
              .toString(),
        ) ??
        0;

    // CONTENIDOS - Manejar AMBOS formatos
    Map<String, List<String>> contenidos = {};

    // FORMATO 1: contenidos_por_bloque (el esperado)
    if (json.containsKey('contenidos_por_bloque')) {
      contenidos = _mapNestedList(json['contenidos_por_bloque']);
    }
    // FORMATO 2: bloques_contenido (el que GPT está usando)
    else if (json.containsKey('bloques_contenido')) {
      final bloques = json['bloques_contenido'];

      if (bloques is List) {
        // GPT devuelve: "bloques_contenido": ["49", "50"]
        // Necesitamos convertir a: {"49": [], "50": []}
        // (vacío porque GPT no especifica los elementos)
        for (var bloqueId in bloques) {
          contenidos[bloqueId.toString()] = [];
        }
      } else if (bloques is Map) {
        contenidos = _mapNestedList(bloques);
      }
    }

    // RA/CE - Manejar AMBOS formatos
    Map<String, List<String>> raCe = {};

    // FORMATO 1: ra_ce_asociados (el esperado)
    if (json.containsKey('ra_ce_asociados')) {
      raCe = _mapNestedList(json['ra_ce_asociados']);
    }
    // FORMATO 2: resultados_aprendizaje como lista (el que GPT está usando)
    else if (json.containsKey('resultados_aprendizaje')) {
      final ras = json['resultados_aprendizaje'];

      if (ras is List) {
        // GPT devuelve: "resultados_aprendizaje": ["40", "41"]
        // Necesitamos convertir a: {"40": [], "41": []}
        // (vacío porque GPT no especifica los CEs en las UDs)
        for (var raId in ras) {
          raCe[raId.toString()] = [];
        }
      } else if (ras is Map) {
        raCe = _mapNestedList(ras);
      }
    }

    return GptUnit(id: id, titulo: titulo, descripcion: descripcion, horas: horas, contenidos: contenidos, raCe: raCe);
  }
}

class GptSda {
  final String id;
  final String titulo;
  final String descripcion;
  final int sesiones;
  final int actividades;
  final bool esFinal;
  final Map<String, List<String>> raCe;

  GptSda({required this.id, required this.titulo, required this.descripcion, required this.sesiones, required this.actividades, required this.esFinal, required this.raCe});

  factory GptSda.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? json['sda_id'] ?? '').toString();
    final titulo = (json['titulo'] ?? json['sda_titulo'] ?? '').toString();
    final descripcion = (json['descripcion'] ?? json['descripcion_sda'] ?? '').toString();

    final sesiones = int.tryParse((json['sesiones_estimadas'] ?? json['sesiones'] ?? json['numero_sesiones'] ?? '0').toString()) ?? 0;

    final actividades = int.tryParse((json['actividades_estimadas'] ?? json['actividades'] ?? json['numero_actividades'] ?? '0').toString()) ?? 0;

    final esFinal = json['es_final_integradora'] == true || json['es_capstone'] == true || json['es_final'] == true;

    // RA/CE - Manejar AMBOS formatos
    Map<String, List<String>> raCe = {};

    // FORMATO 1: ra_ce_asociados
    if (json.containsKey('ra_ce_asociados')) {
      raCe = _mapNestedList(json['ra_ce_asociados']);
    }
    // FORMATO 2: resultados_aprendizaje + criterios_evaluacion
    else if (json.containsKey('resultados_aprendizaje') && json.containsKey('criterios_evaluacion')) {
      // GPT devuelve:
      // "resultados_aprendizaje": ["40"],
      // "criterios_evaluacion": ["91", "92", "93"]

      final ras = json['resultados_aprendizaje'];
      final ces = json['criterios_evaluacion'];

      if (ras is List && ces is List) {
        // Asumir que todos los CEs aplican a todos los RAs
        // (no es perfecto pero es lo mejor que podemos hacer con este formato)
        for (var raId in ras) {
          raCe[raId.toString()] = ces.map((e) => e.toString()).toList();
        }
      }
    }

    return GptSda(id: id, titulo: titulo, descripcion: descripcion, sesiones: sesiones, actividades: actividades, esFinal: esFinal, raCe: raCe);
  }
}

/// Helper para convertir estructuras variadas en Map<String, List<String>>
Map<String, List<String>> _mapNestedList(dynamic input) {
  if (input == null) return {};

  // CASO 1: Map directo { "51": ["436", "437"], "52": ["439"] }
  if (input is Map) {
    return input.map((k, v) {
      if (v is List) {
        return MapEntry(k.toString(), v.map((e) => e.toString()).toList());
      }
      return MapEntry(k.toString(), <String>[]);
    });
  }

  // CASO 2: Lista de objetos estructurados
  if (input is List) {
    if (input.isEmpty) return {};

    Map<String, List<String>> result = {};

    for (var item in input) {
      if (item is Map) {
        String key = (item['bloque_id'] ?? item['ra_id'] ?? item['id_bloque'] ?? item['id_ra'] ?? item['id'] ?? '').toString();

        List rawValues = item['elementos'] ?? item['criterios_evaluacion'] ?? item['ce'] ?? item['ids_elementos'] ?? item['ids_ce'] ?? item['contenidos'] ?? [];

        if (key.isNotEmpty) {
          result[key] = rawValues
              .map((e) {
                if (e is Map) {
                  return (e['elemento_id'] ?? e['ce_id'] ?? e['id_elemento'] ?? e['id_ce'] ?? e['id'] ?? '').toString();
                }
                return e.toString();
              })
              .where((s) => s.isNotEmpty)
              .toList();
        }
      }
    }

    return result;
  }

  return {};
}
