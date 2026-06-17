class EducationalCenter {
  final String id;
  final String name;
  final String? centerCode;
  final String? address;
  final String? city;
  final String? province;
  final String? postalCode;
  final String? phoneNumber;
  final String? email;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  EducationalCenter({
    required this.id,
    required this.name,
    this.centerCode,
    this.address,
    this.city,
    this.province,
    this.postalCode,
    this.phoneNumber,
    this.email,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });


  //static List<EducationalCenter> fromServerResponse(Map<String, dynamic> resp) {
  //  final data = resp['data'];
  //  if (resp['status'] == 'success' && data is List) {
  //    final out = <EducationalCenter>[];
  //    for (var i = 0; i < data.length; i++) {
  //      final item = data[i];
  //      if (item is Map<String, dynamic>) {
  //        try {
  //          out.add(EducationalCenter.fromJson(item));
  //        } catch (e, st) {
  //          print('❌ Parse error en índice $i: $e');
  //          print('   item: $item');
  //          rethrow; // quítalo si quieres continuar con los demás sin romper
  //        }
  //      } else {
  //        print('⚠️ Item no es Map en índice $i: ${item.runtimeType} -> $item');
  //      }
  //    }
  //    return out;
  //  }
  //  return [];
  //}

  // ===== helpers de parseo robusto =====
  static String? _asString(dynamic v) => v == null ? null : v.toString();
  static int _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v?.toString() ?? '') ?? 0;
  }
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

  Map<String, dynamic> toJson({bool includeId = true}) {
    final map = <String, dynamic>{
      'ce_nombre': name,
      'ce_codigo_centro': centerCode,
      'ce_direccion': address,
      'ce_ciudad': city,
      'ce_provincia': province,
      'ce_codigo_postal': postalCode,
      'ce_telefono': phoneNumber,
      'ce_email': email,
      'ce_activo': isActive ? 1 : 0, // el backend espera 0/1
    };
    if (includeId && _asInt(id) > 0) map['id_centro'] = id;
    return map;
  }

  factory EducationalCenter.fromJson(Map<String, dynamic> json) {
    return EducationalCenter(
      //id: _asInt(json['id_centro']),
      id: _asString(json['id_centro']) ?? '0',
      name: _asString(json['ce_nombre']) ?? '',
      centerCode: _asString(json['ce_codigo_centro']),
      address: _asString(json['ce_direccion']),
      city: _asString(json['ce_ciudad']),
      province: _asString(json['ce_provincia']),
      postalCode: _asString(json['ce_codigo_postal']),
      phoneNumber: _asString(json['ce_telefono']),
      email: _asString(json['ce_email']),
      isActive: _asBool01(json['ce_activo']),
      createdAt: _asDate(json['ce_fecha_creacion']),
      updatedAt: _asDate(json['ce_fecha_actualizacion']),
    );
  }

  static List<EducationalCenter> fromServerResponse(Map<String, dynamic> resp) {
    final data = resp['data'];
    if (resp['status'] == 'success' && data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(EducationalCenter.fromJson)
          .toList();
    }
    return [];
  }

  EducationalCenter copyWith({
    int? id,
    String? name,
    String? centerCode,
    String? address,
    String? city,
    String? province,
    String? postalCode,
    String? phoneNumber,
    String? email,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return EducationalCenter(
      id: id?.toString() ?? this.id,
      name: name ?? this.name,
      centerCode: centerCode ?? this.centerCode,
      address: address ?? this.address,
      city: city ?? this.city,
      province: province ?? this.province,
      postalCode: postalCode ?? this.postalCode,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
