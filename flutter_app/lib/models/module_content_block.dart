class ContentElement {
  final String id;
  final String description;
  final int order;

  ContentElement({
    required this.id,
    required this.description,
    required this.order,
  });

  ContentElement copyWith({
    String? id,
    String? description,
    int? order,
  }) {
    return ContentElement(
      id: id ?? this.id,
      description: description ?? this.description,
      order: order ?? this.order,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_elemento': id,
      'elemento_contenidos_descripcion': description,
      'elemento_contenidos_orden': order,
    };
  }

  factory ContentElement.fromJson(Map<String, dynamic> json) {
    return ContentElement(
      id: json['id_elemento']?.toString() ?? '0',
      description: json['elemento_contenidos_descripcion']?.toString() ?? '',
      order: int.tryParse(json['elemento_contenidos_orden']?.toString() ?? '0') ?? 0,
    );
  }
}

class ContentBlock {
  final String id;
  final String title;
  final int order;
  final List<ContentElement> elements;

  ContentBlock({
    required this.id,
    required this.title,
    required this.order,
    required this.elements,
  });

  ContentBlock copyWith({
    String? id,
    String? title,
    int? order,
    List<ContentElement>? elements,
  }) {
    return ContentBlock(
      id: id ?? this.id,
      title: title ?? this.title,
      order: order ?? this.order,
      elements: elements ?? this.elements,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_bloque': id,
      'contenido_titulo': title,
      'contenido_orden': order,
      'elementos': elements.map((e) => e.toJson()).toList(),
    };
  }

  factory ContentBlock.fromJson(Map<String, dynamic> json) {
    return ContentBlock(
      id: json['id_bloque']?.toString() ?? '0',
      title: json['contenido_titulo']?.toString() ?? '',
      order: int.tryParse(json['contenido_orden']?.toString() ?? '0') ?? 0,
      elements: (json['elementos'] as List<dynamic>? ?? [])
          .map((e) => ContentElement.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}