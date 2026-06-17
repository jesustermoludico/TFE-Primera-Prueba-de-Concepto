class Course {
  final String id;
  final String title;
  final String description;
  final String instructor;
  final String category;
  final int duration; // in hours
  final String difficulty; // Beginner, Intermediate, Advanced
  final String imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;
  final double rating;
  final int enrolledStudents;

  Course({
    required this.id,
    required this.title,
    required this.description,
    required this.instructor,
    required this.category,
    required this.duration,
    required this.difficulty,
    required this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
    this.rating = 0.0,
    this.enrolledStudents = 0,
  });

  Course copyWith({
    String? id,
    String? title,
    String? description,
    String? instructor,
    String? category,
    int? duration,
    String? difficulty,
    String? imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
    double? rating,
    int? enrolledStudents,
  }) {
    return Course(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      instructor: instructor ?? this.instructor,
      category: category ?? this.category,
      duration: duration ?? this.duration,
      difficulty: difficulty ?? this.difficulty,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      rating: rating ?? this.rating,
      enrolledStudents: enrolledStudents ?? this.enrolledStudents,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'instructor': instructor,
      'category': category,
      'duration': duration,
      'difficulty': difficulty,
      'imageUrl': imageUrl,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isActive': isActive,
      'rating': rating,
      'enrolledStudents': enrolledStudents,
    };
  }

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      instructor: json['instructor'],
      category: json['category'],
      duration: json['duration'],
      difficulty: json['difficulty'],
      imageUrl: json['imageUrl'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      isActive: json['isActive'] ?? true,
      rating: json['rating']?.toDouble() ?? 0.0,
      enrolledStudents: json['enrolledStudents'] ?? 0,
    );
  }
}