<?php

use CodeIgniter\Router\RouteCollection;

/**
 * @var RouteCollection $routes
 */
$routes->get('/', 'Home::index');

// API Routes
$routes->group('api', function ($routes) {


    // Centro Educativo Routes
    $routes->get('centros/activos', 'CentroEducativoController::activos');
    $routes->get('centros/codigo/(:segment)', 'CentroEducativoController::buscarPorCodigo/$1');
    $routes->resource('centros', ['controller' => 'CentroEducativoController']);


    // Docente Routes
    $routes->get('docentes/centro/(:num)', 'DocenteController::docentesPorCentro/$1');
    $routes->post('docentes/login', 'DocenteController::login');
    $routes->post('docentes/recupass', 'DocenteController::recuperarPassword');
    $routes->resource('docentes', ['controller' => 'DocenteController']);

    //$routes->get('docentes/centro/(:num)', 'DocenteController::docentesPorCentro/$1');
    //$routes->post('docentes/login', 'DocenteController::login');
    //$routes->resource('docentes', ['controller' => 'DocenteController']);

    // Alumno Routes
    $routes->get('alumnos/centro/(:num)', 'AlumnoController::alumnosPorCentro/$1');
    $routes->get('alumnos/verificados', 'AlumnoController::verificados');
    $routes->get('alumnos/email/(:segment)', 'AlumnoController::buscarPorEmail/$1');
    $routes->resource('alumnos', ['controller' => 'AlumnoController']);


    $routes->get('ciclos/familia/(:num)', 'CicloFormativoController::ciclosPorFamilia/$1');
    $routes->get('ciclos/nivel/(:segment)', 'CicloFormativoController::ciclosPorNivel/$1');
    $routes->get('ciclos/codigo/(:segment)', 'CicloFormativoController::buscarPorCodigo/$1');

    $routes->resource('ciclos', ['controller' => 'CicloFormativoController']);
    // POST   /ciclos        -> create()
    // PUT    /ciclos/1      -> update($1)
    // PATCH  /ciclos/1      -> update($1)
    // GET    /ciclos        -> index()
    // GET    /ciclos/1      -> show($1)
    // DELETE /ciclos/1      -> delete($1)


    // Módulo Routes
    //$routes->get('modulos/(:num)/completo', 'ModuloController::moduloCompleto/$1');
    //$routes->get('modulos/completos', 'ModuloController::modulosCompletos'); // Obtener todos los módulos con su estructura completa
    //$routes->get('modulos/ciclo/(:num)', 'ModuloController::modulosPorCiclo/$1');
    //$routes->get('modulos/codigo/(:segment)', 'ModuloController::buscarPorCodigo/$1');
    //$routes->resource('modulos', ['controller' => 'ModuloController']);

    // Módulo Routes

    $routes->get('modulos/(:num)/ciclo/(:num)', 'ModuloController::detalleModuloCiclo/$1/$2');

    $routes->get('modulos/(:num)/completo', 'ModuloController::moduloCompleto/$1'); // VERIFICADO
    $routes->get('modulos/completos', 'ModuloController::modulosCompletos'); // VERIFICADO // Obtener todos los módulos con su estructura completa
    $routes->post('modulos/completo', 'ModuloController::crearModuloCompleto'); // VERIFICADO // Crear módulo con estructura completa
    $routes->put('modulos/(:num)/completo', 'ModuloController::actualizarModuloCompleto/$1'); // VERIFICADO // Actualizar módulo con estructura completa

    $routes->get('modulos/ciclo/(:num)', 'ModuloController::modulosPorCiclo/$1');
    $routes->get('modulos/codigo/(:segment)', 'ModuloController::buscarPorCodigo/$1');

    $routes->delete('modulos/deleteAll/(:segment)', 'ModuloController::eliminarModuloCompleto/$1');
    $routes->resource('modulos', ['controller' => 'ModuloController']);


    // Vinculación módulo ↔ ciclo
    $routes->post('modulo-ciclo', 'ModuloCicloController::create');       // INSERT
    $routes->delete('modulo-ciclo/(:num)', 'ModuloCicloController::delete/$1'); // DELETE por id_modulo_ciclo
    $routes->delete('modulo-ciclo', 'ModuloCicloController::delete');     // DELETE por JSON id_modulo + id_ciclo


    // ============================================================
    // SITUACIONES DE APRENDIZAJE (SdA)
    // Todas las operaciones requieren: id_docente + id_modulo
    // ============================================================

    // 1. LISTADO GENERAL de SdA de un docente en un módulo  
    // GET /api/situaciones/modulo/30/docente/11
    $routes->get(
        'situaciones/modulo/(:num)/docente/(:num)',
        'SituacionAprendizajeController::index/$1/$2'
    );

    // 2. DETALLE de una SdA de un docente en un módulo  
    // GET /api/situaciones/sda/5
    $routes->get(
        'situaciones/sda/(:num)',
        'SituacionAprendizajeController::show/$1'
    );
    //^id_sda   ^id_modulo ^id_docente (orden que recibirá el método)


    // UPSERT SdA (insertar o actualizar según venga id_sda en el body)
    // POST /api/situaciones/modulo/30/docente/11
    $routes->post(
        'situaciones',
        'SituacionAprendizajeController::upsert'
    );

    $routes->delete(
        'situaciones/modulo/(:num)/docente/(:num)/sda/(:num)',
        'SituacionAprendizajeController::delete/$3/$1/$2'
    );

    //$routes->post(
    //    'situaciones/(:num)',
    //    'SituacionAprendizajeController::upsert/$1'
    //);
    //                              ^id_sda   ^id_modulo ^id_docente

    // 3. LISTAR SdA por módulo (alias más semántico, si quieres separar de index)
    // GET /api/situaciones/modulo/30/docente/11/listado
    //$routes->get(
    //    'situaciones/modulo/(:num)/docente/(:num)/listado',
    //    'SituacionAprendizajeController::situacionesPorModulo/$1/$2'
    //);

    // 4. LISTAR SdA por temporalización para un módulo y un docente  
    // GET /api/situaciones/temporalizacion/T1/modulo/30/docente/11
    //$routes->get(
    //    'situaciones/temporalizacion/(:segment)/modulo/(:num)/docente/(:num)',
    //    'SituacionAprendizajeController::situacionesPorTemporalizacion/$1/$2/$3'
    //);
    //                                ^temp           ^id_modulo ^id_docente

    

    // 7. DELETE de una SdA concreta  
    // DELETE /api/situaciones/modulo/30/docente/11/sda/5
    $routes->delete(
        'situaciones/modulo/(:num)/docente/(:num)/sda/(:num)',
        'SituacionAprendizajeController::delete/$3/$1/$2'
    );

    /**
     * SITUACIONES DE APRENDIZAJE ELIMINADAS
     */
    //// Situación de Aprendizaje Routes
    ////$routes->get('situaciones/modulo/(:num)', 'SituacionAprendizajeController::situacionesPorModulo/$1');
    ////$routes->get('situaciones/temporalizacion/(:segment)', 'SituacionAprendizajeController::situacionesPorTemporalizacion/$1');
    ////$routes->resource('situaciones', ['controller' => 'SituacionAprendizajeController']);
//
    //// Situación de Aprendizaje Routes (explícitas para evitar conflictos)
    //$routes->get('situaciones/modulo/(:num)', 'SituacionAprendizajeController::situacionesPorModulo/$1');
    //$routes->get('situaciones/temporalizacion/(:segment)', 'SituacionAprendizajeController::situacionesPorTemporalizacion/$1');
//
    //// Listado y detalle (GET)
    //$routes->get('situaciones', 'SituacionAprendizajeController::index');
    //$routes->get('situaciones/(:num)', 'SituacionAprendizajeController::show/$1');
//
    //// NUEVO: Upsert por POST
    //// POST /situaciones              => Insert (sin id)
    //// POST /situaciones/{id_sda}     => Update (con id en la URL)
    //$routes->post('situaciones', 'SituacionAprendizajeController::upsert');
    //$routes->post('situaciones/(:num)', 'SituacionAprendizajeController::upsert/$1');

    // (Opcional) Elimina el resource para evitar solapes del router
// $routes->resource('situaciones', ['controller' => 'SituacionAprendizajeController']);


    // Sesiones de Situación de Aprendizaje Routes
    /**
     * Define las rutas personalizadas para manejar TODAS las sesiones
     * pertenecientes a una Situación de Aprendizaje (SdA).
     * * Usamos '/sda/' para diferenciar el ID de la SdA del ID de la sesión.
     */

    // Ruta para OBTENER todas las sesiones de una SdA
    // GET /sesiones/sda/[id_sda]
    $routes->get('sesiones/sda/(:num)', 'SesionController::sesionesPorSda/$1');

    // Ruta para GUARDAR (Crear/Actualizar) todas las sesiones de una SdA
    // POST /sesiones/sda/[id_sda]
    $routes->post('sesiones/sda/(:num)', 'SesionController::guardarSesionesPorSda/$1');
    /**
     * Define las rutas RESTful para una SESIÓN INDIVIDUAL.
     * GET    /sesiones           -> SesionController::index()
     * GET    /sesiones/(:num)    -> SesionController::show($1)
     * POST   /sesiones           -> SesionController::create()
     * PUT    /sesiones/(:num)    -> SesionController::update($1)
     * DELETE /sesiones/(:num)    -> SesionController::delete($1)
     */
    $routes->resource('sesiones', ['controller' => 'SesionController']);

    /**
     * Actividades Routes
     */
    $routes->post('actividades/sync', 'ActividadController::sync');
    $routes->get('actividades/ping', 'ActividadController::ping'); // opcional
    $routes->get('actividades/sesion/(:num)', 'ActividadController::actividadesPorSesion/$1');
    $routes->resource('actividades', ['controller' => 'ActividadController']);


    // Curso Académico Routes
    $routes->get('cursos/activo', 'CursoAcademicoController::activo');
    $routes->get('cursos/anio/(:num)', 'CursoAcademicoController::porAnio/$1');
    $routes->resource('cursos', ['controller' => 'CursoAcademicoController']);

    // Familia Profesional Routes
    $routes->get('familias/codigo/(:segment)', 'FamiliaProfesionalController::porCodigo/$1');
    $routes->get('familias/con-ciclos', 'FamiliaProfesionalController::conCiclos');
    $routes->resource('familias', ['controller' => 'FamiliaProfesionalController']);

    // Rama de Conocimiento Routes
    $routes->get('ramas/codigo/(:segment)', 'RamaConocimientoController::porCodigo/$1');
    $routes->get('ramas/con-ciclos', 'RamaConocimientoController::conCiclos');
    $routes->resource('ramas', ['controller' => 'RamaConocimientoController']);

    // Competencias CPPS Routes
    $routes->get('competencias/ciclo/(:num)', 'CompetenciaCppsController::porCiclo/$1');
    $routes->get('competencias/con-ciclo', 'CompetenciaCppsController::conCiclo');
    $routes->resource('competencias', ['controller' => 'CompetenciaCppsController']);

    // Cualificación Routes
    $routes->get('cualificaciones/ciclo/(:num)', 'CualificacionController::porCiclo/$1');
    $routes->get('cualificaciones/tipo/(:segment)', 'CualificacionController::porTipo/$1');
    $routes->get('cualificaciones/con-ciclo', 'CualificacionController::conCiclo');
    $routes->resource('cualificaciones', ['controller' => 'CualificacionController']);

    // Prospectiva Routes
    $routes->get('prospectivas/ciclo/(:num)', 'ProspectivaController::prospectivasPorCiclo/$1');
    $routes->get('prospectivas/con-relaciones', 'ProspectivaController::conRelaciones');
    $routes->resource('prospectivas', ['controller' => 'ProspectivaController']);

    // Objetivo General Routes
    $routes->get('objetivos/ciclo/(:num)', 'ObjetivoGeneralController::objetivosPorCiclo/$1');
    $routes->get('objetivos/con-relaciones', 'ObjetivoGeneralController::conRelaciones');
    $routes->resource('objetivos', ['controller' => 'ObjetivoGeneralController']);

    // Resultado de Aprendizaje Routes
    $routes->get('resultados/modulo/(:num)', 'ResultadoAprendizajeController::resultadosPorModulo/$1');
    $routes->get('resultados/con-relaciones', 'ResultadoAprendizajeController::conRelaciones');
    $routes->resource('resultados', ['controller' => 'ResultadoAprendizajeController']);

    // Criterio de Evaluación Routes
    $routes->get('criterios/ra/(:num)', 'CriterioEvaluacionController::criteriosPorRA/$1');
    $routes->get('criterios/modulo/(:num)', 'CriterioEvaluacionController::criteriosPorModulo/$1');
    $routes->get('criterios/con-relaciones', 'CriterioEvaluacionController::conRelaciones');
    $routes->resource('criterios', ['controller' => 'CriterioEvaluacionController']);

    // Bloque de Contenidos Routes
    $routes->get('bloques/modulo/(:num)', 'BloqueContenidosController::bloquesPorModulo/$1');
    $routes->get('bloques/con-relaciones', 'BloqueContenidosController::conRelaciones');
    $routes->resource('bloques', ['controller' => 'BloqueContenidosController']);

    // Elemento de Bloque Routes
    $routes->get('elementos/bloque/(:num)', 'ElementoBloqueController::elementosPorBloque/$1');
    $routes->get('elementos/modulo/(:num)', 'ElementoBloqueController::elementosPorModulo/$1');
    $routes->get('elementos/con-relaciones', 'ElementoBloqueController::conRelaciones');
    $routes->resource('elementos', ['controller' => 'ElementoBloqueController']);

    // Alumno-Módulo Routes
    $routes->get('matriculas/alumno/(:num)', 'AlumnoModuloController::matriculasPorAlumno/$1');
    $routes->get('matriculas/modulo/(:num)', 'AlumnoModuloController::matriculasPorModulo/$1');
    $routes->get('matriculas/curso/(:num)', 'AlumnoModuloController::matriculasPorCurso/$1');
    $routes->resource('matriculas', ['controller' => 'AlumnoModuloController']);

    // Módulo-Docente Routes
    $routes->get('asignaciones/docente/(:num)', 'ModuloDocenteController::asignacionesPorDocente/$1');
    $routes->get('asignaciones/modulo/(:num)', 'ModuloDocenteController::asignacionesPorModulo/$1');
    $routes->get('asignaciones/curso/(:num)', 'ModuloDocenteController::asignacionesPorCurso/$1');
    $routes->resource('asignaciones', ['controller' => 'ModuloDocenteController']);

    // Grupo Routes
    $routes->get('grupos/docente/(:num)', 'GrupoController::gruposPorDocente/$1');
    $routes->get('grupos/modulo/(:num)', 'GrupoController::gruposPorModulo/$1');
    $routes->get('grupos/curso/(:num)', 'GrupoController::gruposPorCurso/$1');
    $routes->resource('grupos', ['controller' => 'GrupoController']);

    // Grupo-Alumno Routes
    $routes->get('grupo-alumnos/grupo/(:num)', 'GrupoAlumnoController::alumnosPorGrupo/$1');
    $routes->get('grupo-alumnos/alumno/(:num)', 'GrupoAlumnoController::gruposPorAlumno/$1');
    $routes->resource('grupo-alumnos', ['controller' => 'GrupoAlumnoController']);

    // SDA-RA-CE Routes
    $routes->get('sda-ra-ce/sda/(:num)', 'SdaRaCeController::criteriosPorSda/$1');
    $routes->get('sda-ra-ce/criterio/(:num)', 'SdaRaCeController::sdasPorCriterio/$1');
    $routes->resource('sda-ra-ce', ['controller' => 'SdaRaCeController']);

    // SDA-Contenido Routes
    //Devuelve las SdAs de un módulo
    $routes->get(
        'sdasTotal/(:num)',
        'SituacionAprendizajeController::resumenPorModulo/$1'
    );

    //Devuelve la info anidada de las SdAs de un módulo
    $routes->get(
        'sdas/(:num)',
        'SituacionAprendizajeController::porModulo/$1'
    );
    $routes->get('sda-contenidos/sda/(:num)', 'SdaContenidoController::contenidosPorSda/$1');
    $routes->get('sda-contenidos/elemento/(:num)', 'SdaContenidoController::sdasPorContenido/$1');
    $routes->resource('sda-contenidos', ['controller' => 'SdaContenidoController']);

    // SDA-Competencia Routes
    $routes->get('sda-competencias/sda/(:num)', 'SdaCompetenciaController::competenciasPorSda/$1');
    $routes->get('sda-competencias/competencia/(:num)', 'SdaCompetenciaController::sdasPorCompetencia/$1');
    $routes->resource('sda-competencias', ['controller' => 'SdaCompetenciaController']);

    // SDA-Objetivo Routes
    $routes->get('sda-objetivos/sda/(:num)', 'SdaObjetivoController::objetivosPorSda/$1');
    $routes->get('sda-objetivos/objetivo/(:num)', 'SdaObjetivoController::sdasPorObjetivo/$1');
    $routes->resource('sda-objetivos', ['controller' => 'SdaObjetivoController']);

    // Sesión Routes
    $routes->get('sesiones/sda/(:num)', 'SesionController::sesionesPorSda/$1');
    $routes->get('sesiones/con-sda', 'SesionController::sesionesConSda');
    $routes->resource('sesiones', ['controller' => 'SesionController']);

    // Clase Horario Routes
    $routes->get('horarios/docente/(:num)', 'ClaseHorarioController::horariosPorDocente/$1');
    $routes->get('horarios/centro/(:num)', 'ClaseHorarioController::horariosPorCentro/$1');
    $routes->get('horarios/dia/(:num)', 'ClaseHorarioController::horariosPorDia/$1');
    $routes->resource('horarios', ['controller' => 'ClaseHorarioController']);

    // Diario de Clase Routes
    $routes->get('diarios/docente/(:num)', 'DiarioClaseController::diariosPorDocente/$1');
    $routes->get('diarios/fecha/(:segment)', 'DiarioClaseController::diariosPorFecha/$1');
    $routes->get('diarios/sesion/(:num)', 'DiarioClaseController::diariosPorSesion/$1');
    $routes->resource('diarios', ['controller' => 'DiarioClaseController']);

    // Categoría Softskills Routes
    $routes->get('categorias-softskills/con-items', 'CategoriaSoftskillsController::categoriasConItems');
    $routes->resource('categorias-softskills', ['controller' => 'CategoriaSoftskillsController']);

    // Softskills Items Routes
    $routes->get('softskills-items/categoria/(:num)', 'SoftskillsItemsController::itemsPorCategoria/$1');
    $routes->get('softskills-items/con-categoria', 'SoftskillsItemsController::itemsConCategoria');
    $routes->resource('softskills-items', ['controller' => 'SoftskillsItemsController']);

    // Sesión-Softskills Routes
    $routes->get('sesion-softskills/sesion/(:num)', 'SesionSoftskillsController::softskillsPorSesion/$1');
    $routes->get('sesion-softskills/softskill/(:num)', 'SesionSoftskillsController::sesionesPorSoftskill/$1');
    $routes->resource('sesion-softskills', ['controller' => 'SesionSoftskillsController']);

    // Metodología Routes
    $routes->get('metodologias/activas', 'MetodologiaController::metodologiasActivas');
    $routes->get('metodologias/categoria/(:segment)', 'MetodologiaController::metodologiasPorCategoria/$1');
    $routes->resource('metodologias', ['controller' => 'MetodologiaController']);

    // SDA-Metodología Routes
    $routes->get('sda-metodologias/sda/(:num)', 'SdaMetodologiaController::metodologiasPorSda/$1');
    $routes->get('sda-metodologias/metodologia/(:num)', 'SdaMetodologiaController::sdasPorMetodologia/$1');
    $routes->resource('sda-metodologias', ['controller' => 'SdaMetodologiaController']);

    // Configuración Usuario Routes
    $routes->get('configuraciones/docente/(:num)', 'ConfiguracionUsuarioController::configuracionPorDocente/$1');
    $routes->post('configuraciones/crear-defecto', 'ConfiguracionUsuarioController::crearConfiguracionDefecto');
    $routes->resource('configuraciones', ['controller' => 'ConfiguracionUsuarioController']);
});
