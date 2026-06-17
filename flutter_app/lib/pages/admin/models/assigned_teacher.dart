class AssignedTeacher {
  final String id;
  final String name;
  final String lastName;
  final String email;
  final String phone;
  final String role;
  final String academicYear;
  final DateTime assignmentDate;

  AssignedTeacher({
    required this.id,
    required this.name,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.role,
    required this.academicYear,
    required this.assignmentDate,
  });

  AssignedTeacher copyWith({
    String? id,
    String? name,
    String? lastName,
    String? email,
    String? phone,
    String? role,
    String? academicYear,
    DateTime? assignmentDate,
  }) {
    return AssignedTeacher(
      id: id ?? this.id,
      name: name ?? this.name,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      academicYear: academicYear ?? this.academicYear,
      assignmentDate: assignmentDate ?? this.assignmentDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_docente': id,
      'docente_nombre': name,
      'docente_apellidos': lastName,
      'docente_email': email,
      'docente_telefono': phone,
      'docente_rol': role,
      'curso_academico': academicYear,
      'modulo_docente_fecha_asignacion': assignmentDate.toIso8601String(),
    };
  }

  factory AssignedTeacher.fromJson(Map<String, dynamic> json) {
    return AssignedTeacher(
      id: json['id_docente']?.toString() ?? '0',
      name: json['docente_nombre']?.toString() ?? '',
      lastName: json['docente_apellidos']?.toString() ?? '',
      email: json['docente_email']?.toString() ?? '',
      phone: json['docente_telefono']?.toString() ?? '',
      role: json['docente_rol']?.toString() ?? '',
      academicYear: json['curso_academico']?.toString() ?? '',
      assignmentDate: _parseDate(json['modulo_docente_fecha_asignacion']),
    );
  }

  static DateTime _parseDate(dynamic v) {
    if (v is DateTime) return v;
    final s = v?.toString();
    if (s == null || s.isEmpty) return DateTime.fromMillisecondsSinceEpoch(0);
    // Soporta "YYYY-MM-DD HH:MM:SS" de MySQL y ISO con 'T'
    final iso = s.contains('T') ? s : s.replaceFirst(' ', 'T');
    return DateTime.tryParse(iso) ?? DateTime.fromMillisecondsSinceEpoch(0);
  }

  String get fullName => '$name $lastName';

  String get roleDisplayName {
    switch (role) {
      case 'admin_centro':
        return 'Administrador del Centro';
      case 'coordinador':
        return 'Coordinador';
      case 'docente':
        return 'Docente';
      default:
        return role;
    }
  }
}