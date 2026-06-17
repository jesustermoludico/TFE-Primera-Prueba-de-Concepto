class EvaluationCriteria {
  final String id;
  final String description;

  EvaluationCriteria({
    required this.id,
    required this.description,
  });

  EvaluationCriteria copyWith({
    String? id,
    String? description,
  }) {
    return EvaluationCriteria(
      id: id ?? this.id,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
    };
  }

  factory EvaluationCriteria.fromJson(Map<String, dynamic> json) {
    return EvaluationCriteria(
      id: json['id'],
      description: json['description'],
    );
  }
}

class LearningOutcome {
  final String id;
  final String description;
  final List<EvaluationCriteria> evaluationCriteria;

  LearningOutcome({
    required this.id,
    required this.description,
    required this.evaluationCriteria,
  });

  LearningOutcome copyWith({
    String? id,
    String? description,
    List<EvaluationCriteria>? evaluationCriteria,
  }) {
    return LearningOutcome(
      id: id ?? this.id,
      description: description ?? this.description,
      evaluationCriteria: evaluationCriteria ?? this.evaluationCriteria,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'evaluationCriteria': evaluationCriteria.map((e) => e.toJson()).toList(),
    };
  }

  factory LearningOutcome.fromJson(Map<String, dynamic> json) {
    return LearningOutcome(
      id: json['id'],
      description: json['description'],
      evaluationCriteria: (json['evaluationCriteria'] as List)
          .map((e) => EvaluationCriteria.fromJson(e))
          .toList(),
    );
  }
}

class ContentBlock {
  final String id;
  final String title;
  final List<String> items;

  ContentBlock({
    required this.id,
    required this.title,
    required this.items,
  });

  ContentBlock copyWith({
    String? id,
    String? title,
    List<String>? items,
  }) {
    return ContentBlock(
      id: id ?? this.id,
      title: title ?? this.title,
      items: items ?? this.items,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'items': items,
    };
  }

  factory ContentBlock.fromJson(Map<String, dynamic> json) {
    return ContentBlock(
      id: json['id'],
      title: json['title'],
      items: List<String>.from(json['items']),
    );
  }
}

class BasicContent {
  final String id;
  final List<ContentBlock> contentBlocks;

  BasicContent({
    required this.id,
    required this.contentBlocks,
  });

  BasicContent copyWith({
    String? id,
    List<ContentBlock>? contentBlocks,
  }) {
    return BasicContent(
      id: id ?? this.id,
      contentBlocks: contentBlocks ?? this.contentBlocks,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'contentBlocks': contentBlocks.map((e) => e.toJson()).toList(),
    };
  }

  factory BasicContent.fromJson(Map<String, dynamic> json) {
    return BasicContent(
      id: json['id'],
      contentBlocks: (json['contentBlocks'] as List)
          .map((e) => ContentBlock.fromJson(e))
          .toList(),
    );
  }
}

class CurricularDesign {
  final String id;
  final String courseId;
  final String ectsCreditsEquivalence;
  final String identificationCode;
  final List<LearningOutcome> learningOutcomes;
  final BasicContent basicContent;
  final String pedagogicalOrientations;
  final DateTime createdAt;
  final DateTime updatedAt;

  CurricularDesign({
    required this.id,
    required this.courseId,
    required this.ectsCreditsEquivalence,
    required this.identificationCode,
    required this.learningOutcomes,
    required this.basicContent,
    required this.pedagogicalOrientations,
    required this.createdAt,
    required this.updatedAt,
  });

  CurricularDesign copyWith({
    String? id,
    String? courseId,
    String? ectsCreditsEquivalence,
    String? identificationCode,
    List<LearningOutcome>? learningOutcomes,
    BasicContent? basicContent,
    String? pedagogicalOrientations,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CurricularDesign(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      ectsCreditsEquivalence: ectsCreditsEquivalence ?? this.ectsCreditsEquivalence,
      identificationCode: identificationCode ?? this.identificationCode,
      learningOutcomes: learningOutcomes ?? this.learningOutcomes,
      basicContent: basicContent ?? this.basicContent,
      pedagogicalOrientations: pedagogicalOrientations ?? this.pedagogicalOrientations,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'courseId': courseId,
      'ectsCreditsEquivalence': ectsCreditsEquivalence,
      'identificationCode': identificationCode,
      'learningOutcomes': learningOutcomes.map((e) => e.toJson()).toList(),
      'basicContent': basicContent.toJson(),
      'pedagogicalOrientations': pedagogicalOrientations,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory CurricularDesign.fromJson(Map<String, dynamic> json) {
    return CurricularDesign(
      id: json['id'],
      courseId: json['courseId'],
      ectsCreditsEquivalence: json['ectsCreditsEquivalence'],
      identificationCode: json['identificationCode'],
      learningOutcomes: (json['learningOutcomes'] as List)
          .map((e) => LearningOutcome.fromJson(e))
          .toList(),
      basicContent: BasicContent.fromJson(json['basicContent']),
      pedagogicalOrientations: json['pedagogicalOrientations'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}