<?php

namespace App\Models;

use CodeIgniter\Model;
use Exception;

class ActividadModel extends Model
{
    protected $table = 'ACTIVIDAD';
    protected $primaryKey = 'id_actividad';
    protected $allowedFields = [
        'id_sesion',
        'actividad_titulo',
        'actividad_descripcion',
        'actividad_orden'
    ];

    /**
     * Procesa un lote de actividades:
     * - Agrupa por id_sesion
     * - Reconcilia ACTIVIDAD por sesión (crea/actualiza y elimina en cascada lo que no llega)
     * - Fusiona y sincroniza relaciones de la SESION_* (una sola vez por sesión)
     * - Procesa evaluaciones por actividad
     */
    public function processActividades(array $actividadesJSON): array
    {
        $db = $this->db;
        $db->transStart();

        // 1) Agrupar actividades por id_sesion
        $porSesion = [];
        foreach ($actividadesJSON as $act) {
            $sid = (int) $act['id_sesion'];
            $porSesion[$sid][] = $act;
        }

        $resultado = [];

        foreach ($porSesion as $idSesion => $actividadesDeSesion) {

            // 2) Reconciliar ACTIVIDAD de la sesión (borrar las que no vengan en payload)
            $existentes = $db->table('ACTIVIDAD')
                ->select('id_actividad')
                ->where('id_sesion', $idSesion)
                ->get()->getResultArray();
            $idsExistentes = array_map('intval', array_column($existentes, 'id_actividad'));

            $idsEntrada = [];
            foreach ($actividadesDeSesion as $a) {
                if (!empty($a['id_actividad'])) {
                    $idsEntrada[] = (int) $a['id_actividad'];
                }
            }
            $idsEntrada = array_values(array_unique($idsEntrada));

            $idsParaBorrar = array_diff($idsExistentes, $idsEntrada);
            foreach ($idsParaBorrar as $idActBorrar) {
                $this->deleteActividadCascade((int) $idActBorrar);
            }

            // 3) Procesar/crear cada ACTIVIDAD y sus evaluaciones
            $procesadasSesion = [];
            foreach ($actividadesDeSesion as $actJSON) {
                $procesadasSesion[] = $this->processActividad($actJSON);
            }
            $resultado = array_merge($resultado, $procesadasSesion);

            // 4) Fusionar y sincronizar relaciones de la SESION_* (una vez por sesión)
            //    - Si la clave NO aparece en ninguna actividad => NO tocar
            //    - Si aparece con [] => sincronizar a vacío para esa relación
            $merged = $this->mergeSesionRelations($actividadesDeSesion);

            if ($merged['has_relacion_ce']) {
                $this->_syncRelacionesSesion(
                    $idSesion,
                    $merged['relacion_ce'],
                    'SESION_CE',
                    'id_ce',
                    'id_sesion'
                );
            }
            if ($merged['has_relacion_contenidos']) {
                $this->_syncRelacionesSesion(
                    $idSesion,
                    $merged['relacion_contenidos'],
                    'SESION_CONTENIDO',
                    'id_elemento',
                    'id_sesion'
                );
            }
            if ($merged['has_relacion_cpps']) {
                $this->_syncRelacionesSesion(
                    $idSesion,
                    $merged['relacion_cpps'],
                    'SESION_COMPETENCIA',
                    'id_competencia',
                    'id_sesion'
                );
            }
            if ($merged['has_relacion_metodologias']) {
                $this->_syncRelacionesSesion(
                    $idSesion,
                    $merged['relacion_metodologias'],
                    'SESION_METODOLOGIA',
                    'id_metodologia',
                    'id_sesion'
                );
            }
            if ($merged['has_relacion_skills']) {
                $this->_syncRelacionesSesion(
                    $idSesion,
                    $merged['relacion_skills'],
                    'SESION_SOFTSKILLS',
                    'id_softskills_items',
                    'id_sesion'
                );
            }
            if ($merged['has_relacion_ods']) {
                $this->_syncRelacionesSesion(
                    $idSesion,
                    $merged['relacion_ods'],
                    'SESION_ODS_META',
                    'id_meta',
                    'id_sesion'
                );
            }
            if ($merged['has_relacion_xxi']) {
                $this->_syncRelacionesSesion(
                    $idSesion,
                    $merged['relacion_xxi'],
                    'SESION_RETO',
                    'id_reto',
                    'id_sesion'
                );
            }
            if ($merged['has_relacion_objetivos']) {
                $this->_syncRelacionesSesion(
                    $idSesion,
                    $merged['relacion_objetivos'],
                    'SESION_OBJETIVO',
                    'id_objetivo_general',
                    'id_sesion'
                );
            }
        }

        $db->transComplete();
        if ($db->transStatus() === false) {
            throw new Exception('Error de transacción al procesar actividades.');
        }

        return $resultado;
    }

    /**
     * Procesa una ACTIVIDAD individual (insert/update) y sus EVALUACIONES (insert/update/delete).
     * Ya NO sincroniza relaciones de ACTIVIDAD_* (han pasado a SESION_*).
     */
    public function processActividad(array $actividadJSON): array
    {
        $db = $this->db;

        $idActividad = $actividadJSON['id_actividad'] ?? null;

        $actividadData = [
            'id_sesion' => (int) $actividadJSON['id_sesion'],
            'actividad_titulo' => $actividadJSON['actividad_titulo'],
            'actividad_descripcion' => $actividadJSON['actividad_descripcion'] ?? null,
            'actividad_orden' => (int) ($actividadJSON['actividad_orden'] ?? 1),
        ];

        if ($idActividad) {
            $this->update((int) $idActividad, $actividadData);
        } else {
            $this->insert($actividadData);
            $idActividad = (int) $this->getInsertID();
        }

        if (!$idActividad) {
            throw new Exception('No se pudo crear o actualizar la actividad.');
        }

        $actividadJSON['id_actividad'] = $idActividad;

        // --- EVALUACIONES (reconciliar por id_actividad)
        $evaluacionesEntrada = $actividadJSON['evaluaciones'] ?? [];

        // Leer evaluaciones existentes
        $evalExistentes = $db->table('EVALUACION')
            ->select('id_evaluacion')
            ->where('id_actividad', $idActividad)
            ->get()->getResultArray();
        $idsEvalExistentes = array_map('intval', array_column($evalExistentes, 'id_evaluacion'));

        // Ids que llegan en entrada
        $idsEvalEntrada = [];
        foreach ($evaluacionesEntrada as $ev) {
            if (!empty($ev['id_evaluacion'])) {
                $idsEvalEntrada[] = (int) $ev['id_evaluacion'];
            }
        }
        $idsEvalEntrada = array_values(array_unique($idsEvalEntrada));

        // Borrar evaluaciones que estén en BD y no lleguen
        $idsEvalParaBorrar = array_diff($idsEvalExistentes, $idsEvalEntrada);
        foreach ($idsEvalParaBorrar as $idEvBorrar) {
            $this->deleteEvaluacionCascade((int) $idEvBorrar);
        }

        // Upsert de las que llegan
        $processedEvaluaciones = [];
        if (is_array($evaluacionesEntrada)) {
            foreach ($evaluacionesEntrada as $evaluacionJSON) {
                $processedEvaluaciones[] = $this->_processEvaluacion($evaluacionJSON, $idActividad);
            }
        }
        $actividadJSON['evaluaciones'] = $processedEvaluaciones;

        return $actividadJSON;
    }

    /**
     * Upsert de una EVALUACION y sincronización de sus relaciones.
     */
    private function _processEvaluacion(array $evaluacionJSON, int $idActividadPadre): array
    {
        $idEvaluacion = $evaluacionJSON['id_evaluacion'] ?? null;

        $data = [
            'id_actividad' => (int) $idActividadPadre,
            'evaluacion_titulo' => $evaluacionJSON['evaluacion_titulo'],
            'evaluacion_descripcion' => $evaluacionJSON['evaluacion_descripcion'] ?? null,
            'evaluacion_tipo' => $evaluacionJSON['evaluacion_tipo'],      // 'lista_control'|'lista_valoracion'
            'evaluacion_vinculo' => $evaluacionJSON['evaluacion_vinculo'],   // 'ce'|'skills'
            'evaluacion_evaluador' => $evaluacionJSON['evaluacion_evaluador'], // 'profesor'|'alumno'|'coevaluacion'
        ];

        if ($idEvaluacion) {
            $this->db->table('EVALUACION')
                ->where('id_evaluacion', (int) $idEvaluacion)
                ->update($data);
        } else {
            $this->db->table('EVALUACION')->insert($data);
            $idEvaluacion = (int) $this->db->insertID();
        }

        if (!$idEvaluacion) {
            throw new Exception('No se pudo crear o actualizar la evaluación.');
        }

        $evaluacionJSON['id_evaluacion'] = $idEvaluacion;

        // Sincronizar relaciones de evaluación
        $this->_syncRelaciones(
            $idEvaluacion,
            $evaluacionJSON['evaluacion_ce_seleccionados'] ?? [],
            'EVALUACION_CE',
            'id_ce',
            'id_evaluacion'
        );
        $this->_syncRelaciones(
            $idEvaluacion,
            $evaluacionJSON['evaluacion_skills_seleccionados'] ?? [],
            'EVALUACION_SOFTSKILLS',
            'id_softskills_items',
            'id_evaluacion'
        );

        return $evaluacionJSON;
    }

    /**
     * Borrado en cascada de una ACTIVIDAD:
     * - Borra evaluaciones y sus relaciones
     * - Borra la actividad
     * (YA NO toca tablas ACTIVIDAD_* porque han sido sustituidas por SESION_*)
     */
    private function deleteActividadCascade(int $idActividad): void
    {
        $db = $this->db;

        // Borrar evaluaciones y sus relaciones
        $evals = $db->table('EVALUACION')
            ->select('id_evaluacion')
            ->where('id_actividad', $idActividad)
            ->get()->getResultArray();

        foreach ($evals as $ev) {
            $this->deleteEvaluacionCascade((int) $ev['id_evaluacion']);
        }

        // Borrar la actividad
        $db->table('ACTIVIDAD')->where('id_actividad', $idActividad)->delete();
    }

    /**
     * Borrado en cascada de una EVALUACION.
     */
    private function deleteEvaluacionCascade(int $idEvaluacion): void
    {
        $db = $this->db;
        $db->table('EVALUACION_CE')->where('id_evaluacion', $idEvaluacion)->delete();
        $db->table('EVALUACION_SOFTSKILLS')->where('id_evaluacion', $idEvaluacion)->delete();
        $db->table('EVALUACION')->where('id_evaluacion', $idEvaluacion)->delete();
    }

    /**
     * Sincronización genérica para EVALUACION_* (igual que antes).
     */
    private function _syncRelaciones(
        int $idPadre,
        array $idsJSON,
        string $tablaJunction,
        string $columnaIdHijo,
        string $columnaIdPadre
    ): void {
        $idsJSON = array_values(array_unique(array_map('intval', $idsJSON)));

        $idsEnDB = $this->db->table($tablaJunction)
            ->select($columnaIdHijo)
            ->where($columnaIdPadre, $idPadre)
            ->get()->getResultArray();

        $idsEnDB = array_map('intval', array_column($idsEnDB, $columnaIdHijo));

        $idsParaBorrar = array_diff($idsEnDB, $idsJSON);
        $idsParaInsertar = array_diff($idsJSON, $idsEnDB);

        if (!empty($idsParaBorrar)) {
            $this->db->table($tablaJunction)
                ->where($columnaIdPadre, $idPadre)
                ->whereIn($columnaIdHijo, $idsParaBorrar)
                ->delete();
        }

        if (!empty($idsParaInsertar)) {
            $batch = [];
            foreach ($idsParaInsertar as $idHijo) {
                $batch[] = [
                    $columnaIdPadre => $idPadre,
                    $columnaIdHijo => (int) $idHijo,
                ];
            }
            $this->db->table($tablaJunction)->insertBatch($batch);
        }
    }

    /**
     * Sincronización genérica para SESION_* (nuevo).
     */
    private function _syncRelacionesSesion(
        int $idSesion,
        array $idsJSON,
        string $tablaJunction,
        string $columnaIdHijo,
        string $columnaIdPadre = 'id_sesion'
    ): void {
        $idsJSON = array_values(array_unique(array_map('intval', $idsJSON)));

        $idsEnDB = $this->db->table($tablaJunction)
            ->select($columnaIdHijo)
            ->where($columnaIdPadre, $idSesion)
            ->get()->getResultArray();

        $idsEnDB = array_map('intval', array_column($idsEnDB, $columnaIdHijo));

        $idsParaBorrar = array_diff($idsEnDB, $idsJSON);
        $idsParaInsertar = array_diff($idsJSON, $idsEnDB);

        if (!empty($idsParaBorrar)) {
            $this->db->table($tablaJunction)
                ->where($columnaIdPadre, $idSesion)
                ->whereIn($columnaIdHijo, $idsParaBorrar)
                ->delete();
        }

        if (!empty($idsParaInsertar)) {
            $batch = [];
            foreach ($idsParaInsertar as $idHijo) {
                $batch[] = [
                    $columnaIdPadre => $idSesion,
                    $columnaIdHijo => (int) $idHijo,
                ];
            }
            $this->db->table($tablaJunction)->insertBatch($batch);
        }
    }

    /**
     * Fusiona (UNION) por sesión las relaciones que vengan en las actividades.
     * Devuelve flags "has_*" para saber si esa clave ha aparecido en alguna actividad.
     */
    private function mergeSesionRelations(array $actividadesDeSesion): array
    {
        $keys = [
            'relacion_ce',
            'relacion_contenidos',
            'relacion_cpps',
            'relacion_metodologias',
            'relacion_skills',
            'relacion_ods',
            'relacion_xxi',
            'relacion_objetivos'
        ];

        $result = [];
        foreach ($keys as $k) {
            $result[$k] = [];
            $result["has_$k"] = false;
        }

        foreach ($actividadesDeSesion as $a) {
            foreach ($keys as $k) {
                if (array_key_exists($k, $a)) {
                    $result["has_$k"] = true;
                    if (is_array($a[$k])) {
                        $result[$k] = array_merge($result[$k], array_map('intval', $a[$k]));
                    }
                }
            }
        }

        // Unificar y limpiar duplicados
        foreach ($keys as $k) {
            $result[$k] = array_values(array_unique($result[$k]));
        }

        return $result;
    }


    public function getActividadesPorSesion(int $idSesion): array
    {
        $db = $this->db;

        // 1) Recuperar ACTIVIDADES de la sesión
        $actividades = $db->table('ACTIVIDAD')
            ->select('id_actividad, id_sesion, actividad_titulo, actividad_descripcion, actividad_orden')
            ->where('id_sesion', $idSesion)
            ->orderBy('actividad_orden', 'ASC')
            ->orderBy('id_actividad', 'ASC')
            ->get()
            ->getResultArray();

        if (empty($actividades)) {
            return [];
        }

        // Lista de IDs de actividad
        $idsActividades = array_map('intval', array_column($actividades, 'id_actividad'));

        // 2) Recuperar EVALUACIONES de esas actividades
        $evaluaciones = $db->table('EVALUACION')
            ->select('id_evaluacion, id_actividad, evaluacion_titulo, evaluacion_descripcion, evaluacion_tipo, evaluacion_vinculo, evaluacion_evaluador')
            ->whereIn('id_actividad', $idsActividades)
            ->orderBy('id_actividad', 'ASC')
            ->orderBy('id_evaluacion', 'ASC')
            ->get()
            ->getResultArray();

        // Si no hay evaluaciones, devolvemos actividades sin evaluaciones
        if (empty($evaluaciones)) {
            foreach ($actividades as &$act) {
                $act['evaluaciones'] = [];
            }
            return $actividades;
        }

        // Índice de evaluaciones por id_actividad
        $evalPorActividad = [];
        $idsEvaluaciones = [];

        foreach ($evaluaciones as $ev) {
            $idAct = (int) $ev['id_actividad'];
            $idEv = (int) $ev['id_evaluacion'];

            $evalPorActividad[$idAct][] = $ev;
            $idsEvaluaciones[] = $idEv;
        }

        $idsEvaluaciones = array_values(array_unique($idsEvaluaciones));

        // 3) Recuperar CRITERIOS DE EVALUACIÓN (EVALUACION_CE + CE + RA)
        $criteriosPorEval = [];
        if (!empty($idsEvaluaciones)) {
            $rowsCE = $db->table('EVALUACION_CE ec')
                ->select(
                    'ec.id_evaluacion,
                 ce.id_ce,
                 ce.ce_descripcion,
                 ra.id_ra,
                 ra.ra_descripcion'
                )
                ->join('CRITERIO_EVALUACION ce', 'ce.id_ce = ec.id_ce')
                ->join('RESULTADO_APRENDIZAJE ra', 'ra.id_ra = ce.id_ra')
                ->whereIn('ec.id_evaluacion', $idsEvaluaciones)
                ->get()
                ->getResultArray();

            foreach ($rowsCE as $row) {
                $idEval = (int) $row['id_evaluacion'];

                $criteriosPorEval[$idEval][] = [
                    'id_ce' => (int) $row['id_ce'],
                    'ce_descripcion' => $row['ce_descripcion'],
                    'id_ra' => (int) $row['id_ra'],
                    'ra_descripcion' => $row['ra_descripcion'],
                ];
            }
        }

        // 4) Recuperar SOFTSKILLS (EVALUACION_SOFTSKILLS + SOFTSKILLS_ITEMS + CATEGORIA_SOFTSKILLS)
        $skillsPorEval = [];
        if (!empty($idsEvaluaciones)) {
            $rowsSK = $db->table('EVALUACION_SOFTSKILLS es')
                ->select(
                    'es.id_evaluacion,
                 s.id_softskills_items,
                 s.id_categoria,
                 s.sk_item_titulo,
                 s.sk_item_descripcion,
                 c.sk_cat_nombre,
                 c.sk_cat_descripcion'
                )
                ->join('SOFTSKILLS_ITEMS s', 's.id_softskills_items = es.id_softskills_items')
                ->join('CATEGORIA_SOFTSKILLS c', 'c.id_categoria = s.id_categoria')
                ->whereIn('es.id_evaluacion', $idsEvaluaciones)
                ->get()
                ->getResultArray();

            foreach ($rowsSK as $row) {
                $idEval = (int) $row['id_evaluacion'];

                $skillsPorEval[$idEval][] = [
                    'id_softskills_items' => (int) $row['id_softskills_items'],
                    'sk_item_titulo' => $row['sk_item_titulo'],
                    'sk_item_descripcion' => $row['sk_item_descripcion'],
                    'id_categoria' => (int) $row['id_categoria'],
                    'categoria_softskills' => [
                        'sk_cat_nombre' => $row['sk_cat_nombre'],
                        'sk_cat_descripcion' => $row['sk_cat_descripcion'],
                    ],
                ];
            }
        }

        // 5) Montar la estructura final: actividades → evaluaciones → criterios_evaluacion / softskills
        $resultado = [];

        foreach ($actividades as $act) {
            $idAct = (int) $act['id_actividad'];

            $evaluacionesActividad = $evalPorActividad[$idAct] ?? [];
            $evaluacionesEnriquecidas = [];

            foreach ($evaluacionesActividad as $ev) {
                $idEval = (int) $ev['id_evaluacion'];

                $evaluacionesEnriquecidas[] = [
                    'id_evaluacion' => $idEval,
                    'evaluacion_titulo' => $ev['evaluacion_titulo'],
                    'evaluacion_descripcion' => $ev['evaluacion_descripcion'],
                    'evaluacion_tipo' => $ev['evaluacion_tipo'],
                    'evaluacion_vinculo' => $ev['evaluacion_vinculo'],
                    'evaluacion_evaluador' => $ev['evaluacion_evaluador'],
                    'criterios_evaluacion' => $criteriosPorEval[$idEval] ?? [],
                    'softskills' => $skillsPorEval[$idEval] ?? [],
                ];
            }

            $resultado[] = [
                'id_actividad' => $idAct,
                'id_sesion' => (int) $act['id_sesion'],
                'actividad_titulo' => $act['actividad_titulo'],
                'actividad_descripcion' => $act['actividad_descripcion'],
                'actividad_orden' => (int) $act['actividad_orden'],
                'evaluaciones' => $evaluacionesEnriquecidas,
            ];
        }

        return $resultado;
    }

}
