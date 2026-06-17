class EvaluationCriteria {
  final String id;
  final String description;
  final int order;

  EvaluationCriteria({
    required this.id,
    required this.description,
    required this.order,
  });

  EvaluationCriteria copyWith({
    String? id,
    String? description,
    int? order,
  }) {
    return EvaluationCriteria(
      id: id ?? this.id,
      description: description ?? this.description,
      order: order ?? this.order,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_ce': id,
      'ce_descripcion': description,
      'ce_orden': order,
    };
  }

  factory EvaluationCriteria.fromJson(Map<String, dynamic> json) {
    return EvaluationCriteria(
      id: json['id_ce']?.toString() ?? '0',
      description: json['ce_descripcion']?.toString() ?? '',
      order: int.tryParse(json['ce_orden']?.toString() ?? '0') ?? 0,
    );
  }
}

class LearningOutcome {
  final String id;
  final String description;
  final int order;
  final List<EvaluationCriteria> evaluationCriteria;

  LearningOutcome({
    required this.id,
    required this.description,
    required this.order,
    required this.evaluationCriteria,
  });

  LearningOutcome copyWith({
    String? id,
    String? description,
    int? order,
    List<EvaluationCriteria>? evaluationCriteria,
  }) {
    return LearningOutcome(
      id: id ?? this.id,
      description: description ?? this.description,
      order: order ?? this.order,
      evaluationCriteria: evaluationCriteria ?? this.evaluationCriteria,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_ra': id,
      'ra_descripcion': description,
      'ra_orden': order,
      'criterios_evaluacion': evaluationCriteria.map((e) => e.toJson()).toList(),
    };
  }

  factory LearningOutcome.fromJson(Map<String, dynamic> json) {
    return LearningOutcome(
      id: json['id_ra']?.toString() ?? '0',
      description: json['ra_descripcion']?.toString() ?? '',
      order: int.tryParse(json['ra_orden']?.toString() ?? '0') ?? 0,
      evaluationCriteria: (json['criterios_evaluacion'] as List<dynamic>? ?? [])
          .map((e) => EvaluationCriteria.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}