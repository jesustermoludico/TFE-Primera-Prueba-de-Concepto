class StudentFormField {
  final String id;
  final String label;
  final String fieldType;
  final bool isRequired;
  final bool isEnabled;
  final List<String>? options;
  final String? placeholder;

  StudentFormField({
    required this.id,
    required this.label,
    required this.fieldType,
    this.isRequired = false,
    this.isEnabled = true,
    this.options,
    this.placeholder,
  });

  StudentFormField copyWith({
    String? id,
    String? label,
    String? fieldType,
    bool? isRequired,
    bool? isEnabled,
    List<String>? options,
    String? placeholder,
  }) {
    return StudentFormField(
      id: id ?? this.id,
      label: label ?? this.label,
      fieldType: fieldType ?? this.fieldType,
      isRequired: isRequired ?? this.isRequired,
      isEnabled: isEnabled ?? this.isEnabled,
      options: options ?? this.options,
      placeholder: placeholder ?? this.placeholder,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'fieldType': fieldType,
      'isRequired': isRequired,
      'isEnabled': isEnabled,
      'options': options,
      'placeholder': placeholder,
    };
  }

  factory StudentFormField.fromJson(Map<String, dynamic> json) {
    return StudentFormField(
      id: json['id'],
      label: json['label'],
      fieldType: json['fieldType'],
      isRequired: json['isRequired'] ?? false,
      isEnabled: json['isEnabled'] ?? true,
      options: json['options'] != null ? List<String>.from(json['options']) : null,
      placeholder: json['placeholder'],
    );
  }
}

class StudentFormConfig {
  final String id;
  final String name;
  final List<StudentFormField> fields;
  final DateTime createdAt;
  final DateTime updatedAt;

  StudentFormConfig({
    required this.id,
    required this.name,
    required this.fields,
    required this.createdAt,
    required this.updatedAt,
  });

  static StudentFormConfig getDefaultConfig() {
    final now = DateTime.now();
    return StudentFormConfig(
      id: 'default',
      name: 'Configuración por Defecto',
      fields: [
        StudentFormField(
          id: 'firstName',
          label: 'Nombre',
          fieldType: 'text',
          isRequired: true,
          isEnabled: true,
          placeholder: 'Introduce el nombre',
        ),
        StudentFormField(
          id: 'lastName',
          label: 'Apellidos',
          fieldType: 'text',
          isRequired: true,
          isEnabled: true,
          placeholder: 'Introduce los apellidos',
        ),
        StudentFormField(
          id: 'email',
          label: 'Correo Electrónico',
          fieldType: 'email',
          isRequired: true,
          isEnabled: true,
          placeholder: 'ejemplo@correo.com',
        ),
        StudentFormField(
          id: 'phoneNumber',
          label: 'Teléfono',
          fieldType: 'phone',
          isRequired: false,
          isEnabled: true,
          placeholder: '+34 123 456 789',
        ),
        StudentFormField(
          id: 'dateOfBirth',
          label: 'Fecha de Nacimiento',
          fieldType: 'date',
          isRequired: false,
          isEnabled: true,
        ),
        StudentFormField(
          id: 'address',
          label: 'Dirección',
          fieldType: 'text',
          isRequired: false,
          isEnabled: false,
          placeholder: 'Calle, número, ciudad',
        ),
        StudentFormField(
          id: 'emergencyContact',
          label: 'Contacto de Emergencia',
          fieldType: 'text',
          isRequired: false,
          isEnabled: false,
          placeholder: 'Nombre y teléfono',
        ),
        StudentFormField(
          id: 'medicalConditions',
          label: 'Condiciones Médicas',
          fieldType: 'multiline',
          isRequired: false,
          isEnabled: false,
          placeholder: 'Alergias, medicamentos, etc.',
        ),
        StudentFormField(
          id: 'parentalConsent',
          label: 'Consentimiento Parental',
          fieldType: 'checkbox',
          isRequired: false,
          isEnabled: false,
        ),
        StudentFormField(
          id: 'previousEducation',
          label: 'Educación Previa',
          fieldType: 'select',
          isRequired: false,
          isEnabled: false,
          options: [
            'ESO',
            'Bachillerato',
            'FP Grado Medio',
            'FP Grado Superior',
            'Universidad',
            'Otros'
          ],
        ),
      ],
      createdAt: now,
      updatedAt: now,
    );
  }

  StudentFormConfig copyWith({
    String? id,
    String? name,
    List<StudentFormField>? fields,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return StudentFormConfig(
      id: id ?? this.id,
      name: name ?? this.name,
      fields: fields ?? this.fields,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'fields': fields.map((f) => f.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory StudentFormConfig.fromJson(Map<String, dynamic> json) {
    return StudentFormConfig(
      id: json['id'],
      name: json['name'],
      fields: (json['fields'] as List)
          .map((f) => StudentFormField.fromJson(f))
          .toList(),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}