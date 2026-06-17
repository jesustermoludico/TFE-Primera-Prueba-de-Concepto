class Teacher {
  final String id;
  final String centerId;
  final String firstName;
  final String lastName;
  final String email;
  final String passwordHash;
  final String? phoneNumber;
  final bool isActive;
  final String role;
  final DateTime createdAt;
  final DateTime updatedAt;

  Teacher({
    required this.id,
    required this.centerId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.passwordHash,
    this.phoneNumber,
    this.isActive = true,
    this.role = 'docente',
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullName => '$firstName $lastName';

  // ===== helpers de parseo robusto =====
  static String? _asString(dynamic v) => v == null ? null : v.toString();
  static String _asStringRequired(dynamic v) => v?.toString() ?? '0';
  static bool _asBool01(dynamic v) {
    if (v is bool) return v;
    if (v is num) return v != 0;
    final s = v?.toString().toLowerCase();
    return s == '1' || s == 'true';
  }
  static DateTime _asDate(dynamic v) {
    if (v is DateTime) return v;
    final s = v?.toString();
    if (s == null || s.isEmpty) return DateTime.fromMillisecondsSinceEpoch(0);
    // Soporta "YYYY-MM-DD HH:MM:SS" de MySQL y ISO con 'T'
    final iso = s.contains('T') ? s : s.replaceFirst(' ', 'T');
    return DateTime.tryParse(iso) ?? DateTime.fromMillisecondsSinceEpoch(0);
  }

  Teacher copyWith({
    String? id,
    String? centerId,
    String? firstName,
    String? lastName,
    String? email,
    String? passwordHash,
    String? phoneNumber,
    bool? isActive,
    String? role,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Teacher(
      id: id ?? this.id,
      centerId: centerId ?? this.centerId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      isActive: isActive ?? this.isActive,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    final json = <String, dynamic>{
      'id_centro': centerId,
      'docente_nombre': firstName,
      'docente_apellidos': lastName,
      'docente_email': email,
      'docente_telefono': phoneNumber,
      'docente_activo': isActive ? 1 : 0,
      'docente_rol': role,
    };

    // Solo incluir password para creación, no para actualización
    if (!includeId && passwordHash.isNotEmpty) {
      json['docente_password_hash'] = passwordHash;
    }

    if (includeId && id != '0' && id.isNotEmpty) {
      json['id_docente'] = id;
    }

    return json;
  }

  factory Teacher.fromJson(Map<String, dynamic> json) {
    return Teacher(
      id: _asStringRequired(json['id_docente']),
      centerId: _asStringRequired(json['id_centro']),
      firstName: _asString(json['docente_nombre']) ?? '',
      lastName: _asString(json['docente_apellidos']) ?? '',
      email: _asString(json['docente_email']) ?? '',
      passwordHash: _asString(json['docente_password_hash']) ?? '', // Not typically returned from server
      phoneNumber: _asString(json['docente_telefono']),
      isActive: _asBool01(json['docente_activo']),
      role: _asString(json['docente_rol']) ?? 'docente',
      createdAt: _asDate(json['docente_fecha_creacion']),
      updatedAt: _asDate(json['docente_fecha_actualizacion']),
    );
  }

  /// Create Teacher list from server response
  static List<Teacher> fromServerResponse(Map<String, dynamic> resp) {
    final data = resp['data'];
    if (resp['status'] == 'success' && data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(Teacher.fromJson)
          .toList();
    }
    return [];
  }
}