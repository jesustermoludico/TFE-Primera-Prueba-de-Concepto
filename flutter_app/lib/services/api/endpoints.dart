/// Centralized endpoints configuration for the ThinkEducation API
/// Based on CodeIgniter server routes
class ApiEndpoints {
  // Base API prefix
  static const String _apiPrefix = '/api';

  // Docentes endpoints
  static const String docentesLogin = '$_apiPrefix/docentes/login';
  static const String docenteDetail = '$_apiPrefix/docentes/{id}';
  static const String docenteRecupass = '$_apiPrefix/docentes/recupass';

  // Educational Centers endpoints
  static const String centers = '$_apiPrefix/centros';
  static const String centersActive = '$_apiPrefix/centros/activos';
  static const String centersByCode = '$_apiPrefix/centros/codigo/{code}';
  static const String centerDetail = '$_apiPrefix/centros/{id}';

  // Teachers endpoints
  static const String teachers = '$_apiPrefix/docentes';
  static const String teachersByCenter = '$_apiPrefix/docentes/centro/{id}';
  static const String teachersLogin = '$_apiPrefix/docentes/login';
  static const String teacherDetail = '$_apiPrefix/docentes/{id}';

  // Students endpoints
  static const String students = '$_apiPrefix/alumnos';
  static const String studentsByCenter = '$_apiPrefix/alumnos/centro/{id}';
  static const String studentsVerified = '$_apiPrefix/alumnos/verificados';
  static const String studentsByEmail = '$_apiPrefix/alumnos/email/{email}';
  static const String studentDetail = '$_apiPrefix/alumnos/{id}';

  // Professional Cycles endpoints
  static const String cycles = '$_apiPrefix/ciclos';
  static const String cyclesByFamily = '$_apiPrefix/ciclos/familia/{id}';
  static const String cyclesByLevel = '$_apiPrefix/ciclos/nivel/{level}';
  static const String cyclesByCode = '$_apiPrefix/ciclos/codigo/{code}';
  static const String cycleDetail = '$_apiPrefix/ciclos/{id}';

  // Modules endpoints
  static const String modules = '$_apiPrefix/modulos';
  static const String modulesByCycle = '$_apiPrefix/modulos/ciclo/{id}';
  static const String modulesByCode = '$_apiPrefix/modulos/codigo/{code}';
  static const String moduleDetail = '$_apiPrefix/modulos/{id}';
  static const String moduleCompleteDetail = '$_apiPrefix/modulos/{id}/completo';
  static const String modulesComplete = '$_apiPrefix/modulos/completos';
  static const String moduleCycle = '$_apiPrefix/modulo-ciclo';
  static const String moduleWithCycleInfo = '$_apiPrefix/modulos/{moduleId}/ciclo/{cycleId}';

  // Learning Situations endpoints
  static const String situations = '$_apiPrefix/situaciones';
  static const String situationsByModule = '$_apiPrefix/situaciones/modulo/{id}';
  static const String situationsByModuleAndTeacher = '$_apiPrefix/situaciones/modulo/{id_module}/docente/{id_docente}';
  static const String situationsByPeriod = '$_apiPrefix/situaciones/temporalizacion/{period}';
  //static const String situationDetail = '$_apiPrefix/situaciones/{id}';
  static const String situationsCreateUpdate = '$_apiPrefix/situaciones';

  // SdAs endpoints
  static const String sdasTotal = '$_apiPrefix/sdasTotal/{id}';
  static const String sdas = '$_apiPrefix/sdas/{id}';
  static const String sdaDetailCompleted = '$_apiPrefix/situaciones/sda/{id_sda}';
  static const String sdaDelete =
    '$_apiPrefix/situaciones/modulo/{id_modulo}/docente/{id_docente}/sda/{id_sda}';



  // Sesions en una SdA endpoints
  static const String saveSessionsForSituation = '$_apiPrefix/sesiones/sda/{idSda}';


  // Academic Courses endpoints
  static const String courses = '$_apiPrefix/cursos';
  static const String coursesActive = '$_apiPrefix/cursos/activo';
  static const String coursesByYear = '$_apiPrefix/cursos/anio/{year}';
  static const String courseDetail = '$_apiPrefix/cursos/{id}';

  // Professional Families endpoints
  static const String families = '$_apiPrefix/familias';
  static const String familiesByCode = '$_apiPrefix/familias/codigo/{code}';
  static const String familiesWithCycles = '$_apiPrefix/familias/con-ciclos';
  static const String familyDetail = '$_apiPrefix/familias/{id}';

  // Knowledge Branches endpoints
  static const String branches = '$_apiPrefix/ramas';
  static const String branchesByCode = '$_apiPrefix/ramas/codigo/{code}';
  static const String branchesWithCycles = '$_apiPrefix/ramas/con-ciclos';
  static const String branchDetail = '$_apiPrefix/ramas/{id}';

  // CPPS Competencies endpoints
  static const String competencies = '$_apiPrefix/competencias';
  static const String competenciesByCycle = '$_apiPrefix/competencias/ciclo/{id}';
  static const String competenciesWithCycle = '$_apiPrefix/competencias/con-ciclo';
  static const String competencyDetail = '$_apiPrefix/competencias/{id}';

  // Qualifications endpoints
  static const String qualifications = '$_apiPrefix/cualificaciones';
  static const String qualificationsByCycle = '$_apiPrefix/cualificaciones/ciclo/{id}';
  static const String qualificationsByType = '$_apiPrefix/cualificaciones/tipo/{type}';
  static const String qualificationsWithCycle = '$_apiPrefix/cualificaciones/con-ciclo';
  static const String qualificationDetail = '$_apiPrefix/cualificaciones/{id}';

  // Prospects endpoints
  static const String prospects = '$_apiPrefix/prospectivas';
  static const String prospectsByCycle = '$_apiPrefix/prospectivas/ciclo/{id}';
  static const String prospectsWithRelations = '$_apiPrefix/prospectivas/con-relaciones';
  static const String prospectDetail = '$_apiPrefix/prospectivas/{id}';

  // General Objectives endpoints
  static const String objectives = '$_apiPrefix/objetivos';
  static const String objectivesByCycle = '$_apiPrefix/objetivos/ciclo/{id}';
  static const String objectivesWithRelations = '$_apiPrefix/objetivos/con-relaciones';
  static const String objectiveDetail = '$_apiPrefix/objetivos/{id}';

  // Learning Results endpoints
  static const String results = '$_apiPrefix/resultados';
  static const String resultsByModule = '$_apiPrefix/resultados/modulo/{id}';
  static const String resultsWithRelations = '$_apiPrefix/resultados/con-relaciones';
  static const String resultDetail = '$_apiPrefix/resultados/{id}';

  // Evaluation Criteria endpoints
  static const String criteria = '$_apiPrefix/criterios';
  static const String criteriaByRA = '$_apiPrefix/criterios/ra/{id}';
  static const String criteriaByModule = '$_apiPrefix/criterios/modulo/{id}';
  static const String criteriaWithRelations = '$_apiPrefix/criterios/con-relaciones';
  static const String criterionDetail = '$_apiPrefix/criterios/{id}';

  // Content Blocks endpoints
  static const String blocks = '$_apiPrefix/bloques';
  static const String blocksByModule = '$_apiPrefix/bloques/modulo/{id}';
  static const String blocksWithRelations = '$_apiPrefix/bloques/con-relaciones';
  static const String blockDetail = '$_apiPrefix/bloques/{id}';

  // Block Elements endpoints
  static const String elements = '$_apiPrefix/elementos';
  static const String elementsByBlock = '$_apiPrefix/elementos/bloque/{id}';
  static const String elementsByModule = '$_apiPrefix/elementos/modulo/{id}';
  static const String elementsWithRelations = '$_apiPrefix/elementos/con-relaciones';
  static const String elementDetail = '$_apiPrefix/elementos/{id}';

  // Student-Module enrollments endpoints
  static const String enrollments = '$_apiPrefix/matriculas';
  static const String enrollmentsByStudent = '$_apiPrefix/matriculas/alumno/{id}';
  static const String enrollmentsByModule = '$_apiPrefix/matriculas/modulo/{id}';
  static const String enrollmentsByCourse = '$_apiPrefix/matriculas/curso/{id}';
  static const String enrollmentDetail = '$_apiPrefix/matriculas/{id}';

  // Module-Teacher assignments endpoints
  static const String assignments = '$_apiPrefix/asignaciones';
  static const String assignmentsByTeacher = '$_apiPrefix/asignaciones/docente/{id}';
  static const String assignmentsByModule = '$_apiPrefix/asignaciones/modulo/{id}';
  static const String assignmentsByCourse = '$_apiPrefix/asignaciones/curso/{id}';
  static const String assignmentDetail = '$_apiPrefix/asignaciones/{id}';

  // Groups endpoints
  static const String groups = '$_apiPrefix/grupos';
  static const String groupsByTeacher = '$_apiPrefix/grupos/docente/{id}';
  static const String groupsByModule = '$_apiPrefix/grupos/modulo/{id}';
  static const String groupsByCourse = '$_apiPrefix/grupos/curso/{id}';
  static const String groupDetail = '$_apiPrefix/grupos/{id}';

  // Group-Student relationships endpoints
  static const String groupStudents = '$_apiPrefix/grupo-alumnos';
  static const String studentsByGroup = '$_apiPrefix/grupo-alumnos/grupo/{id}';
  static const String groupsByStudent = '$_apiPrefix/grupo-alumnos/alumno/{id}';
  static const String groupStudentDetail = '$_apiPrefix/grupo-alumnos/{id}';

  // SDA-RA-CE relationships endpoints
  static const String sdaRaCe = '$_apiPrefix/sda-ra-ce';
  static const String criteriaByLearningsituation = '$_apiPrefix/sda-ra-ce/sda/{id}';
  static const String learningSituationsByCriterion = '$_apiPrefix/sda-ra-ce/criterio/{id}';
  static const String sdaRaCeDetail = '$_apiPrefix/sda-ra-ce/{id}';

  // SDA-Content relationships endpoints
  static const String sdaContents = '$_apiPrefix/sda-contenidos';
  static const String contentsByLearingSituation = '$_apiPrefix/sda-contenidos/sda/{id}';
  static const String learningSituationsByContent = '$_apiPrefix/sda-contenidos/elemento/{id}';
  static const String sdaContentDetail = '$_apiPrefix/sda-contenidos/{id}';

  // SDA-Competency relationships endpoints
  static const String sdaCompetencies = '$_apiPrefix/sda-competencias';
  static const String competenciesByLearningSituation = '$_apiPrefix/sda-competencias/sda/{id}';
  static const String learningSituationsByCompetency = '$_apiPrefix/sda-competencias/competencia/{id}';
  static const String sdaCompetencyDetail = '$_apiPrefix/sda-competencias/{id}';

  // SDA-Objective relationships endpoints
  static const String sdaObjectives = '$_apiPrefix/sda-objetivos';
  static const String objectivesByLearningSituation = '$_apiPrefix/sda-objetivos/sda/{id}';
  static const String learningSituationsByObjective = '$_apiPrefix/sda-objetivos/objetivo/{id}';
  static const String sdaObjectiveDetail = '$_apiPrefix/sda-objetivos/{id}';

  // Sessions endpoints
  static const String sessions = '$_apiPrefix/sesiones';
  static const String sessionsByLearningSituation = '$_apiPrefix/sesiones/sda/{id}';
  static const String sessionsWithSda = '$_apiPrefix/sesiones/con-sda';
  static const String sessionDetail = '$_apiPrefix/sesiones/{id}';

  // Activities endpoints
  static const String activitiesSync = '$_apiPrefix/actividades/sync';
  static const String activitiesBySession = '$_apiPrefix/actividades/sesion/{id_sesion}';

  // Class Schedule endpoints
  static const String schedules = '$_apiPrefix/horarios';
  static const String schedulesByTeacher = '$_apiPrefix/horarios/docente/{id}';
  static const String schedulesByCenter = '$_apiPrefix/horarios/centro/{id}';
  static const String schedulesByDay = '$_apiPrefix/horarios/dia/{day}';
  static const String scheduleDetail = '$_apiPrefix/horarios/{id}';

  // Class Diary endpoints
  static const String diaries = '$_apiPrefix/diarios';
  static const String diariesByTeacher = '$_apiPrefix/diarios/docente/{id}';
  static const String diariesByDate = '$_apiPrefix/diarios/fecha/{date}';
  static const String diariesBySession = '$_apiPrefix/diarios/sesion/{id}';
  static const String diaryDetail = '$_apiPrefix/diarios/{id}';

  // Softskills Categories endpoints
  static const String softskillsCategories = '$_apiPrefix/categorias-softskills';
  static const String softskillsCategoriesWithItems = '$_apiPrefix/categorias-softskills/con-items';
  static const String softskillsCategoryDetail = '$_apiPrefix/categorias-softskills/{id}';

  // Softskills Items endpoints
  static const String softskillsItems = '$_apiPrefix/softskills-items';
  static const String softskillsItemsByCategory = '$_apiPrefix/softskills-items/categoria/{id}';
  static const String softskillsItemsWithCategory = '$_apiPrefix/softskills-items/con-categoria';
  static const String softskillsItemDetail = '$_apiPrefix/softskills-items/{id}';

  // Session-Softskills relationships endpoints
  static const String sessionSoftskills = '$_apiPrefix/sesion-softskills';
  static const String softskillsBySession = '$_apiPrefix/sesion-softskills/sesion/{id}';
  static const String sessionsBySoftskill = '$_apiPrefix/sesion-softskills/softskill/{id}';
  static const String sessionSoftskillDetail = '$_apiPrefix/sesion-softskills/{id}';

  // Methodologies endpoints
  static const String methodologies = '$_apiPrefix/metodologias';
  static const String methodologiesActive = '$_apiPrefix/metodologias/activas';
  static const String methodologiesByCategory = '$_apiPrefix/metodologias/categoria/{category}';
  static const String methodologyDetail = '$_apiPrefix/metodologias/{id}';

  // SDA-Methodology relationships endpoints
  static const String sdaMethodologies = '$_apiPrefix/sda-metodologias';
  static const String methodologiesByLearningSituation = '$_apiPrefix/sda-metodologias/sda/{id}';
  static const String learningSituationsByMethodology = '$_apiPrefix/sda-metodologias/metodologia/{id}';
  static const String sdaMethodologyDetail = '$_apiPrefix/sda-metodologias/{id}';

  // User Configuration endpoints
  static const String configurations = '$_apiPrefix/configuraciones';
  static const String configurationsByTeacher = '$_apiPrefix/configuraciones/docente/{id}';
  static const String createDefaultConfiguration = '$_apiPrefix/configuraciones/crear-defecto';
  static const String configurationDetail = '$_apiPrefix/configuraciones/{id}';

  /// Replace path parameters in endpoint URL
  static String replacePathParams(String endpoint, Map<String, dynamic> params) {
    String processedEndpoint = endpoint;
    params.forEach((key, value) {
      processedEndpoint = processedEndpoint.replaceAll('{$key}', value.toString());
    });
    return processedEndpoint;
  }
}