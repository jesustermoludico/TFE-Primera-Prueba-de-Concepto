class ModuleProfessionalCycle {
  final String idCiclo;
  final String cfNombre;
  final String? cfCodigoCiclo;
  final String cfNivel;
  final String cfDuracionHoras;
  final String cfCreditosEcts;
  final String familiaProfesional;
  final String ramaConocimiento;
  final String moduloCicloPrincipal;
  final String moduloCicloFechaAsociacion;

  const ModuleProfessionalCycle({
    required this.idCiclo,
    required this.cfNombre,
    this.cfCodigoCiclo,
    required this.cfNivel,
    required this.cfDuracionHoras,
    required this.cfCreditosEcts,
    required this.familiaProfesional,
    required this.ramaConocimiento,
    required this.moduloCicloPrincipal,
    required this.moduloCicloFechaAsociacion,
  });

  factory ModuleProfessionalCycle.fromJson(Map<String, dynamic> json) {
    return ModuleProfessionalCycle(
      idCiclo: json['id_ciclo']?.toString() ?? '',
      cfNombre: json['cf_nombre']?.toString() ?? '',
      cfCodigoCiclo: json['cf_codigo_ciclo']?.toString(),
      cfNivel: json['cf_nivel']?.toString() ?? '',
      cfDuracionHoras: json['cf_duracion_horas']?.toString() ?? '',
      cfCreditosEcts: json['cf_creditos_ects']?.toString() ?? '',
      familiaProfesional: json['familia_profesional']?.toString() ?? '',
      ramaConocimiento: json['rama_conocimiento']?.toString() ?? '',
      moduloCicloPrincipal: json['modulo_ciclo_principal']?.toString() ?? '0',
      moduloCicloFechaAsociacion: json['modulo_ciclo_fecha_asociacion']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_ciclo': idCiclo,
      'cf_nombre': cfNombre,
      'cf_codigo_ciclo': cfCodigoCiclo,
      'cf_nivel': cfNivel,
      'cf_duracion_horas': cfDuracionHoras,
      'cf_creditos_ects': cfCreditosEcts,
      'familia_profesional': familiaProfesional,
      'rama_conocimiento': ramaConocimiento,
      'modulo_ciclo_principal': moduloCicloPrincipal,
      'modulo_ciclo_fecha_asociacion': moduloCicloFechaAsociacion,
    };
  }

  ModuleProfessionalCycle copyWith({
    String? idCiclo,
    String? cfNombre,
    String? cfCodigoCiclo,
    String? cfNivel,
    String? cfDuracionHoras,
    String? cfCreditosEcts,
    String? familiaProfesional,
    String? ramaConocimiento,
    String? moduloCicloPrincipal,
    String? moduloCicloFechaAsociacion,
  }) {
    return ModuleProfessionalCycle(
      idCiclo: idCiclo ?? this.idCiclo,
      cfNombre: cfNombre ?? this.cfNombre,
      cfCodigoCiclo: cfCodigoCiclo ?? this.cfCodigoCiclo,
      cfNivel: cfNivel ?? this.cfNivel,
      cfDuracionHoras: cfDuracionHoras ?? this.cfDuracionHoras,
      cfCreditosEcts: cfCreditosEcts ?? this.cfCreditosEcts,
      familiaProfesional: familiaProfesional ?? this.familiaProfesional,
      ramaConocimiento: ramaConocimiento ?? this.ramaConocimiento,
      moduloCicloPrincipal: moduloCicloPrincipal ?? this.moduloCicloPrincipal,
      moduloCicloFechaAsociacion: moduloCicloFechaAsociacion ?? this.moduloCicloFechaAsociacion,
    );
  }

  bool get isPrincipalCycle => moduloCicloPrincipal == '1';

  @override
  String toString() => 'ModuleProfessionalCycle{id: $idCiclo, nombre: $cfNombre, nivel: $cfNivel}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ModuleProfessionalCycle &&
          runtimeType == other.runtimeType &&
          idCiclo == other.idCiclo;

  @override
  int get hashCode => idCiclo.hashCode;
}