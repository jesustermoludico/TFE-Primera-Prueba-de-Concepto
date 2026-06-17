<?php

namespace App\Models;

use CodeIgniter\Model;

class SituacionAprendizajeModel extends Model
{
    protected $table = 'SITUACION_APRENDIZAJE';
    protected $primaryKey = 'id_sda';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;

    protected $allowedFields = [
        'id_docente',
        'id_modulo',
        'sda_numero',
        'sda_titulo',
        'sda_objetivos',
        'sda_descripcion',
        'sda_contexto_justificacion',
        'sda_contexto_vida_cotidiana',
        'sda_centro_interes',
        'sda_reto_desafio',
        'sda_producto_final',
        'sda_temporalizacion',
        'sda_activacion_conocimientos_previos',
    ];

    protected bool $allowEmptyInserts = false;
    protected bool $updateOnlyChanged = true;

    // Timestamps
    protected $useTimestamps = true;
    protected $dateFormat = 'datetime';
    protected $createdField = 'sda_fecha_creacion';
    protected $updatedField = 'sda_fecha_actualizacion';

    protected $validationRules = [
        'id_docente' => 'required|is_natural_no_zero',
        'id_modulo' => 'required|is_natural_no_zero',
        'sda_numero' => 'permit_empty|is_natural',
        'sda_titulo' => 'required|max_length[300]',
        'sda_descripcion' => 'permit_empty',
        'sda_objetivos' => 'permit_empty',
        'sda_contexto_justificacion' => 'permit_empty',
        'sda_contexto_vida_cotidiana' => 'permit_empty',
        'sda_centro_interes' => 'permit_empty',
        'sda_reto_desafio' => 'permit_empty|max_length[500]',
        'sda_producto_final' => 'permit_empty|max_length[300]',
        'sda_temporalizacion' => 'permit_empty|max_length[50]',
        'sda_activacion_conocimientos_previos' => 'permit_empty',
    ];

    protected $validationMessages = [
        'id_docente' => [
            'required' => 'id_docente es obligatorio',
        ],
        'id_modulo' => [
            'required' => 'id_modulo es obligatorio',
        ],
        'sda_titulo' => [
            'required' => 'El título de la situación de aprendizaje es requerido',
            'max_length' => 'El título no puede superar 300 caracteres',
        ],
        'sda_reto_desafio' => [
            'max_length' => 'El reto/desafío no puede superar 500 caracteres',
        ],
        'sda_producto_final' => [
            'max_length' => 'El producto final no puede superar 300 caracteres',
        ],
        'sda_temporalizacion' => [
            'max_length' => 'La temporalización no puede superar 50 caracteres',
        ],
    ];

    protected $skipValidation = false;
    protected $cleanValidationRules = true;

    // Callbacks
    protected $allowCallbacks = true;
    protected $afterFind = ['addModuleAndCycleData'];

    /**
     * Añade info de módulo y ciclo a los resultados find()
     */
    protected function addModuleAndCycleData(array $data)
    {
        if (empty($data['data'])) {
            return $data;
        }

        $db = \Config\Database::connect();
        $isList = is_array($data['data'][0] ?? null);
        $sdas = $isList ? $data['data'] : [$data['data']];

        $moduleIds = array_unique(array_column($sdas, 'id_modulo'));
        if (!$moduleIds) {
            return $data;
        }

        $moduleInfo = $db->table('MODULO AS m')
            ->select('m.id_modulo, m.modulo_titulo, cf.cf_nombre, cf.id_ciclo')
            ->join('MODULO_CICLO AS mc', 'mc.id_modulo = m.id_modulo', 'left')
            ->join('CICLO_FORMATIVO AS cf', 'cf.id_ciclo = mc.id_ciclo', 'left')
            ->whereIn('m.id_modulo', $moduleIds)
            ->groupBy('m.id_modulo')
            ->get()
            ->getResultArray();

        $moduleMap = array_column($moduleInfo, null, 'id_modulo');

        $result = [];
        foreach ($sdas as $sda) {
            $mid = $sda['id_modulo'];
            if (isset($moduleMap[$mid])) {
                $sda['modulo_titulo'] = $moduleMap[$mid]['modulo_titulo'];
                $sda['cf_nombre'] = $moduleMap[$mid]['cf_nombre'];
                $sda['id_ciclo'] = $moduleMap[$mid]['id_ciclo'];
            } else {
                $fallback = $db->table('MODULO')
                    ->select('modulo_titulo')
                    ->where('id_modulo', $mid)
                    ->get()
                    ->getRow();
                $sda['modulo_titulo'] = $fallback ? $fallback->modulo_titulo : 'N/A';
                $sda['cf_nombre'] = 'N/A';
                $sda['id_ciclo'] = null;
            }
            $result[] = $sda;
        }

        $data['data'] = $isList ? $result : $result[0];
        return $data;
    }

    // ------------------------------------------------------------
    // Consultas personalizadas con seguridad por docente + módulo
    // ------------------------------------------------------------

    /**
     * SdA de un módulo para un docente concreto.
     */
    public function getSituacionesPorModulo(int $idModulo, int $idDocente)
    {
        return $this->where('id_modulo', $idModulo)
            ->where('id_docente', $idDocente)
            ->orderBy('sda_numero', 'ASC')
            ->findAll();
    }

    /**
     * Listado general de SdA, opcionalmente filtrado por docente y/o módulo.
     * Llamadas antiguas sin parámetros seguirán funcionando.
     */
    public function getSituacionesConModulo(?int $idDocente = null, ?int $idModulo = null)
    {
        $builder = $this;

        if ($idModulo !== null) {
            $builder = $builder->where('id_modulo', $idModulo);
        }
        if ($idDocente !== null) {
            $builder = $builder->where('id_docente', $idDocente);
        }

        return $builder
            ->orderBy('id_modulo', 'ASC')
            ->orderBy('sda_numero', 'ASC')
            ->findAll();
    }

    /**
     * SdA por temporalización, filtrando por módulo y docente.
     */
    public function getSituacionesPorTemporalizacion(string $temporalizacion, int $idModulo, int $idDocente)
    {
        return $this->where('sda_temporalizacion', $temporalizacion)
            ->where('id_modulo', $idModulo)
            ->where('id_docente', $idDocente)
            ->orderBy('sda_numero', 'ASC')
            ->findAll();
    }

    /**
     * Resumen de SdA por módulo (se mantiene igual, sin filtro por docente).
     */
    public function getSdaModuloResumen(int $idModulo): ?array
    {
        $db = \Config\Database::connect();

        $modulo = $db->table('MODULO')
            ->select('id_modulo, modulo_titulo')
            ->where('id_modulo', $idModulo)
            ->get()
            ->getRowArray();

        if (!$modulo) {
            return null;
        }

        $rows = $db->table('SITUACION_APRENDIZAJE sa')
            ->select("
                sa.id_sda,
                sa.sda_numero,
                sa.sda_temporalizacion,
                sa.sda_titulo,
                COUNT(DISTINCT s.id_sesion) AS num_sesiones,
                COUNT(a.id_actividad) AS num_actividades
            ")
            ->join('SESION s', 's.id_sda = sa.id_sda', 'left')
            ->join('ACTIVIDAD a', 'a.id_sesion = s.id_sesion', 'left')
            ->where('sa.id_modulo', $idModulo)
            ->groupBy('sa.id_sda, sa.sda_numero, sa.sda_temporalizacion, sa.sda_titulo')
            ->orderBy('sa.sda_numero', 'ASC')
            ->get()
            ->getResultArray();

        $resumen = [];
        foreach ($rows as $r) {
            $resumen[] = [
                'id_sda' => (int) $r['id_sda'],
                'sda_numero' => isset($r['sda_numero']) ? (int) $r['sda_numero'] : null,
                'sda_temporalizacion' => $r['sda_temporalizacion'],
                'sda_titulo' => $r['sda_titulo'],
                'num_sesiones' => (int) $r['num_sesiones'],
                'num_actividades' => (int) $r['num_actividades'],
            ];
        }

        return [
            'id_modulo' => (int) $modulo['id_modulo'],
            'modulo_titulo' => $modulo['modulo_titulo'],
            'resumen_sdas' => $resumen,
        ];
    }


    /**
     * Summary of getSituacionPorId
     * @param int $idSda
     * @return array|object|null
     */
    public function getSituacionPorId(int $idSda): ?array
    {
        return $this->where('id_sda', $idSda)
            ->first();   // disparará afterFind y añadirá info de módulo/ciclo
    }



    /**
 * Devuelve el detalle COMPLETO de una SdA:
 * - Información del módulo (id_modulo, modulo_titulo)
 * - Toda la estructura anidada de esa SdA:
 *   sesiones, actividades, evaluaciones, contenidos, competencias, etc.
 *
 * Estructura de retorno:
 * [
 *   'id_modulo'            => int,
 *   'modulo_titulo'        => string,
 *   'situacion_aprendizaje' => { ... árbol completo de ESA SdA ... }
 * ]
 */
public function getSdaCompletaPorId(int $idSda): ?array
{
    $db = \Config\Database::connect();

    // 1) Localizar la SdA y su módulo
    $sdaRow = $db->table('SITUACION_APRENDIZAJE')
        ->select('*')
        ->where('id_sda', $idSda)
        ->get()
        ->getRowArray();

    if (!$sdaRow) {
        return null;
    }

    $idModulo = (int)$sdaRow['id_modulo'];

    // 2) Reutilizar el método existente que monta todo el árbol por módulo
    $moduloData = $this->getSdaModuloCompleto($idModulo);

    if ($moduloData === null || empty($moduloData['situaciones_aprendizaje'])) {
        return null;
    }

    // 3) Buscar dentro de ese árbol SOLO la SdA que nos interesa
    foreach ($moduloData['situaciones_aprendizaje'] as $sdaNode) {
        if ((int)$sdaNode['id_sda'] === $idSda) {
            return [
                'id_modulo'             => $moduloData['id_modulo'],
                'modulo_titulo'         => $moduloData['modulo_titulo'],
                'situacion_aprendizaje' => $sdaNode,
            ];
        }
    }

    // Por coherencia: si no la encontramos en el árbol, devolvemos null
    return null;
}


    /**
     * Devuelve el JSON anidado de SdA para un módulo:
     * SDA → Sesiones (ordenadas) → Competencias / Contenidos (bloque→elementos) / Metodologías / Objetivos / Retos
     *                         → Actividades (ordenadas) → Evaluaciones
     *                              → si vinculo='ce' : RA → CE
     *                              → si vinculo='skills' : Categorías → Ítems
     *
     * @param int $idModulo
     * @return array|null
     */
    public function getSdaModuloCompleto(int $idModulo): ?array
    {
        $db = \Config\Database::connect();

        // 0) Información del módulo
        $modulo = $db->table('MODULO')
            ->select('id_modulo, modulo_titulo')
            ->where('id_modulo', $idModulo)
            ->get()->getRowArray();

        if (!$modulo) {
            return null;
        }

        // 1) SdA del módulo
        $sdas = $db->table('SITUACION_APRENDIZAJE sa')
            ->select('sa.*')
            ->where('sa.id_modulo', $idModulo)
            ->orderBy('sa.sda_numero', 'ASC')
            ->get()->getResultArray();

        if (!$sdas) {
            return [
                'id_modulo' => (int) $modulo['id_modulo'],
                'modulo_titulo' => $modulo['modulo_titulo'],
                'situaciones_aprendizaje' => []
            ];
        }

        // 2) Sesiones de todos los SdA (para batch)
        $sdaIds = array_column($sdas, 'id_sda');

        $sesiones = $db->table('SESION s')
            ->select('s.*')
            ->whereIn('s.id_sda', $sdaIds)
            ->orderBy('s.sesion_numero_sesion', 'ASC')
            ->get()->getResultArray();

        // Index por id_sda
        $sesionesBySda = [];
        foreach ($sesiones as $ses) {
            $sesionesBySda[$ses['id_sda']][] = $ses;
        }

        // 3) Cargar relaciones de SESIÓN en batch:

        // 3.1) Competencias de sesión → COMPETENCIA_CPPS (via SESION_COMPETENCIA) :contentReference[oaicite:1]{index=1}
        $sesionIds = array_column($sesiones, 'id_sesion');
        $competenciasBySesion = [];
        if ($sesionIds) {
            $rows = $db->table('SESION_COMPETENCIA sc')
                ->select('sc.id_sesion, c.id_competencia, c.ccps_letra, c.ccps_descripcion')
                ->join('COMPETENCIA_CPPS c', 'c.id_competencia = sc.id_competencia')
                ->whereIn('sc.id_sesion', $sesionIds)
                ->get()->getResultArray();
            foreach ($rows as $r) {
                $competenciasBySesion[$r['id_sesion']][] = [
                    'id_competencia' => (int) $r['id_competencia'],
                    'ccps_letra' => $r['ccps_letra'],
                    'ccps_descripcion' => $r['ccps_descripcion'],
                ];
            }
        }

        // 3.2) Contenidos de sesión → ELEMENTO_BLOQUE → BLOQUE_CONTENIDOS, agrupando por bloque con array de elementos :contentReference[oaicite:2]{index=2}
        $contenidosBySesion = [];
        if ($sesionIds) {
            $rows = $db->table('SESION_CONTENIDO scn')
                ->select('scn.id_sesion, eb.id_elemento, eb.elemento_contenidos_descripcion, eb.elemento_contenidos_orden, b.id_bloque, b.contenido_titulo, b.contenido_orden')
                ->join('ELEMENTO_BLOQUE eb', 'eb.id_elemento = scn.id_elemento')
                ->join('BLOQUE_CONTENIDOS b', 'b.id_bloque = eb.id_bloque')
                ->whereIn('scn.id_sesion', $sesionIds)
                ->orderBy('b.contenido_orden', 'ASC')
                ->orderBy('eb.elemento_contenidos_orden', 'ASC')
                ->get()->getResultArray();

            // Agrupar por sesión → bloque → elementos
            foreach ($rows as $r) {
                $sid = $r['id_sesion'];
                $bid = $r['id_bloque'];
                if (!isset($contenidosBySesion[$sid][$bid])) {
                    $contenidosBySesion[$sid][$bid] = [
                        'id_bloque' => (int) $r['id_bloque'],
                        'contenido_titulo' => $r['contenido_titulo'],
                        'contenido_orden' => $r['contenido_orden'] !== null ? (int) $r['contenido_orden'] : null,
                        'elementos' => []
                    ];
                }
                $contenidosBySesion[$sid][$bid]['elementos'][] = [
                    'id_elemento' => (int) $r['id_elemento'],
                    'elemento_contenidos_descripcion' => $r['elemento_contenidos_descripcion'],
                    'elemento_contenidos_orden' => $r['elemento_contenidos_orden'] !== null ? (int) $r['elemento_contenidos_orden'] : null
                ];
            }

            // normalizar a array de bloques
            foreach ($contenidosBySesion as $sid => $bloquesMap) {
                $contenidosBySesion[$sid] = array_values($bloquesMap);
            }
        }

        // 3.3) Metodologías de sesión :contentReference[oaicite:3]{index=3}
        $metodologiasBySesion = [];
        if ($sesionIds) {
            $rows = $db->table('SESION_METODOLOGIA sm')
                ->select('sm.id_sesion, m.id_metodologia, m.metodologia_titulo, m.metodologia_descripcion, m.metodologia_sugerencias_implementacion, m.metodologia_consejos')
                ->join('METODOLOGIA m', 'm.id_metodologia = sm.id_metodologia')
                ->whereIn('sm.id_sesion', $sesionIds)
                ->get()->getResultArray();
            foreach ($rows as $r) {
                $metodologiasBySesion[$r['id_sesion']][] = [
                    'id_metodologia' => (int) $r['id_metodologia'],
                    'metodologia_titulo' => $r['metodologia_titulo'],
                    'metodologia_descripcion' => $r['metodologia_descripcion'],
                    'metodologia_sugerencias_implementacion' => $r['metodologia_sugerencias_implementacion'],
                    'metodologia_consejos' => $r['metodologia_consejos'],
                ];
            }
        }

        // 3.4) Objetivos generales de sesión :contentReference[oaicite:4]{index=4}
        $objetivosBySesion = [];
        if ($sesionIds) {
            $rows = $db->table('SESION_OBJETIVO so')
                ->select('so.id_sesion, og.id_objetivo_general, og.og_descripcion, og.og_orden')
                ->join('OBJETIVO_GENERAL og', 'og.id_objetivo_general = so.id_objetivo_general')
                ->whereIn('so.id_sesion', $sesionIds)
                ->orderBy('og.og_orden', 'ASC')
                ->get()->getResultArray();
            foreach ($rows as $r) {
                $objetivosBySesion[$r['id_sesion']][] = [
                    'id_objetivo_general' => (int) $r['id_objetivo_general'],
                    'og_descripcion' => $r['og_descripcion'],
                    'og_orden' => $r['og_orden'] !== null ? (int) $r['og_orden'] : null,
                ];
            }
        }

        // 3.5) Retos XXI de sesión :contentReference[oaicite:5]{index=5}
        $retosBySesion = [];
        if ($sesionIds) {
            $rows = $db->table('SESION_RETO sr')
                ->select('sr.id_sesion, r.id_reto, r.reto_titulo, r.reto_slug, r.reto_descripcion, r.reto_orden')
                ->join('RETO_XXI r', 'r.id_reto = sr.id_reto')
                ->whereIn('sr.id_sesion', $sesionIds)
                ->orderBy('r.reto_orden', 'ASC')
                ->get()->getResultArray();
            foreach ($rows as $r) {
                $retosBySesion[$r['id_sesion']][] = [
                    'id_reto' => (int) $r['id_reto'],
                    'reto_titulo' => $r['reto_titulo'],
                    'reto_slug' => $r['reto_slug'],
                    'reto_descripcion' => $r['reto_descripcion'],
                    'reto_orden' => $r['reto_orden'] !== null ? (int) $r['reto_orden'] : null,
                ];
            }
        }

        // 4) Actividades por sesión (ordenadas) :contentReference[oaicite:6]{index=6}
        $actividadesBySesion = [];
        if ($sesionIds) {
            $acts = $db->table('ACTIVIDAD a')
                ->select('a.*')
                ->whereIn('a.id_sesion', $sesionIds)
                ->orderBy('a.actividad_orden', 'ASC')
                ->get()->getResultArray();

            foreach ($acts as $a) {
                $actividadesBySesion[$a['id_sesion']][] = $a;
            }
        }

        // 5) Evaluaciones por actividad y sus vínculos CE/Skills :contentReference[oaicite:7]{index=7}
        // Prefetch evaluaciones
        $actividadIds = [];
        foreach ($actividadesBySesion as $sid => $arr) {
            foreach ($arr as $a) {
                $actividadIds[] = $a['id_actividad'];
            }
        }

        $evaluacionesByActividad = [];
        $evalsCeIds = [];
        $evalsSkillIds = [];

        if ($actividadIds) {
            $evals = $db->table('EVALUACION e')
                ->select('e.*')
                ->whereIn('e.id_actividad', $actividadIds)
                ->get()->getResultArray();

            foreach ($evals as $e) {
                $evaluacionesByActividad[$e['id_actividad']][] = $e;
                if ($e['evaluacion_vinculo'] === 'ce') {
                    $evalsCeIds[] = $e['id_evaluacion'];
                } else {
                    $evalsSkillIds[] = $e['id_evaluacion'];
                }
            }
        }

        // 5.1) CE → CE → RA, agrupando por RA :contentReference[oaicite:8]{index=8}
        $vincCeByEval = [];
        if ($evalsCeIds) {
            $rows = $db->table('EVALUACION_CE ec')
                ->select('ec.id_evaluacion, ce.id_ce, ce.ce_descripcion, ce.ce_orden, ra.id_ra, ra.ra_descripcion, ra.ra_orden')
                ->join('CRITERIO_EVALUACION ce', 'ce.id_ce = ec.id_ce')
                ->join('RESULTADO_APRENDIZAJE ra', 'ra.id_ra = ce.id_ra')
                ->whereIn('ec.id_evaluacion', $evalsCeIds)
                ->orderBy('ra.ra_orden', 'ASC')
                ->orderBy('ce.ce_orden', 'ASC')
                ->get()->getResultArray();

            foreach ($rows as $r) {
                $eid = $r['id_evaluacion'];
                $rid = $r['id_ra'];
                if (!isset($vincCeByEval[$eid]['resultados_aprendizaje'][$rid])) {
                    $vincCeByEval[$eid]['resultados_aprendizaje'][$rid] = [
                        'id_ra' => (int) $r['id_ra'],
                        'ra_descripcion' => $r['ra_descripcion'],
                        'ra_orden' => $r['ra_orden'] !== null ? (int) $r['ra_orden'] : null,
                        'criterios' => []
                    ];
                }
                $vincCeByEval[$eid]['resultados_aprendizaje'][$rid]['criterios'][] = [
                    'id_ce' => (int) $r['id_ce'],
                    'ce_descripcion' => $r['ce_descripcion'],
                    'ce_orden' => $r['ce_orden'] !== null ? (int) $r['ce_orden'] : null,
                ];
            }

            // normalizar a array
            foreach ($vincCeByEval as $eid => $data) {
                $vincCeByEval[$eid] = [
                    'resultados_aprendizaje' => array_values($data['resultados_aprendizaje'])
                ];
            }
        }

        // 5.2) Skills → Categoría → Ítems (EVALUACION_SOFTSKILLS → SOFTSKILLS_ITEMS → CATEGORIA_SOFTSKILLS) :contentReference[oaicite:9]{index=9}
        $vincSkillsByEval = [];
        if ($evalsSkillIds) {
            $rows = $db->table('EVALUACION_SOFTSKILLS es')
                ->select('es.id_evaluacion, i.id_softskills_items, i.sk_item_titulo, i.sk_item_descripcion, c.id_categoria, c.sk_cat_nombre, c.sk_cat_descripcion')
                ->join('SOFTSKILLS_ITEMS i', 'i.id_softskills_items = es.id_softskills_items')
                ->join('CATEGORIA_SOFTSKILLS c', 'c.id_categoria = i.id_categoria')
                ->whereIn('es.id_evaluacion', $evalsSkillIds)
                ->orderBy('c.id_categoria', 'ASC')
                ->get()->getResultArray();

            foreach ($rows as $r) {
                $eid = $r['id_evaluacion'];
                $cid = $r['id_categoria'];
                if (!isset($vincSkillsByEval[$eid][$cid])) {
                    $vincSkillsByEval[$eid][$cid] = [
                        'id_categoria' => (int) $r['id_categoria'],
                        'sk_cat_nombre' => $r['sk_cat_nombre'],
                        'sk_cat_descripcion' => $r['sk_cat_descripcion'],
                        'items' => []
                    ];
                }
                $vincSkillsByEval[$eid][$cid]['items'][] = [
                    'id_softskills_items' => (int) $r['id_softskills_items'],
                    'sk_item_titulo' => $r['sk_item_titulo'],
                    'sk_item_descripcion' => $r['sk_item_descripcion'],
                ];
            }
            // normalizar a array
            foreach ($vincSkillsByEval as $eid => $cats) {
                $vincSkillsByEval[$eid] = array_values($cats);
            }
        }

        // 6) Montaje final
        $out = [
            'id_modulo' => (int) $modulo['id_modulo'],
            'modulo_titulo' => $modulo['modulo_titulo'],
            'situaciones_aprendizaje' => []
        ];

        foreach ($sdas as $sda) {
            $sdaNode = [
                'id_sda' => (int) $sda['id_sda'],
                'sda_numero' => $sda['sda_numero'] !== null ? (int) $sda['sda_numero'] : null,
                'sda_titulo' => $sda['sda_titulo'],
                'sda_objetivos' => $sda['sda_objetivos'],
                'sda_descripcion' => $sda['sda_descripcion'],
                'sda_contexto_justificacion' => $sda['sda_contexto_justificacion'],
                'sda_contexto_vida_cotidiana' => $sda['sda_contexto_vida_cotidiana'],
                'sda_centro_interes' => $sda['sda_centro_interes'],
                'sda_reto_desafio' => $sda['sda_reto_desafio'],
                'sda_producto_final' => $sda['sda_producto_final'],
                'sda_temporalizacion' => $sda['sda_temporalizacion'],
                'sesiones' => []
            ];

            foreach ($sesionesBySda[$sda['id_sda']] ?? [] as $ses) {
                $sesNode = [
                    'id_sesion' => (int) $ses['id_sesion'],
                    'sesion_numero_sesion' => (int) $ses['sesion_numero_sesion'],
                    'sesion_titulo' => $ses['sesion_titulo'],
                    'sesion_objetivos' => $ses['sesion_objetivos'],
                    'sesion_descripcion' => $ses['sesion_descripcion'],
                    'competencias' => $competenciasBySesion[$ses['id_sesion']] ?? [],
                    'contenidos' => $contenidosBySesion[$ses['id_sesion']] ?? [],
                    'metodologias' => $metodologiasBySesion[$ses['id_sesion']] ?? [],
                    'objetivos_generales' => $objetivosBySesion[$ses['id_sesion']] ?? [],
                    'retos_xxi' => $retosBySesion[$ses['id_sesion']] ?? [],
                    'actividades' => []
                ];

                foreach ($actividadesBySesion[$ses['id_sesion']] ?? [] as $act) {
                    $actNode = [
                        'id_actividad' => (int) $act['id_actividad'],
                        'actividad_titulo' => $act['actividad_titulo'],
                        'actividad_descripcion' => $act['actividad_descripcion'],
                        'actividad_orden' => $act['actividad_orden'] !== null ? (int) $act['actividad_orden'] : null,
                        'evaluaciones' => []
                    ];

                    foreach ($evaluacionesByActividad[$act['id_actividad']] ?? [] as $ev) {
                        $evNode = [
                            'id_evaluacion' => (int) $ev['id_evaluacion'],
                            'evaluacion_titulo' => $ev['evaluacion_titulo'],
                            'evaluacion_descripcion' => $ev['evaluacion_descripcion'],
                            'evaluacion_tipo' => $ev['evaluacion_tipo'],
                            'evaluacion_vinculo' => $ev['evaluacion_vinculo'],
                            'evaluacion_evaluador' => $ev['evaluacion_evaluador'],
                        ];

                        if ($ev['evaluacion_vinculo'] === 'ce') {
                            $evNode['vinculaciones_ce'] = $vincCeByEval[$ev['id_evaluacion']] ?? ['resultados_aprendizaje' => []];
                        } else {
                            $evNode['vinculaciones_skills'] = $vincSkillsByEval[$ev['id_evaluacion']] ?? [];
                        }

                        $actNode['evaluaciones'][] = $evNode;
                    }

                    $sesNode['actividades'][] = $actNode;
                }

                $sdaNode['sesiones'][] = $sesNode;
            }

            $out['situaciones_aprendizaje'][] = $sdaNode;
        }

        return $out;
    }
}




//
//namespace App\Models;
//
//use CodeIgniter\Model;
//
//class SituacionAprendizajeModel extends Model
//{
//    protected $table            = 'SITUACION_APRENDIZAJE';
//    protected $primaryKey       = 'id_sda';
//    protected $useAutoIncrement = true;
//    protected $returnType       = 'array';
//    protected $useSoftDeletes   = false;
//    protected $protectFields    = true;
//
//    // Campos existentes en tu tabla (ver dump SQL)
//    protected $allowedFields = [
//        'id_modulo',
//        'sda_numero',
//        'sda_titulo',
//        'sda_descripcion',
//        'sda_contexto_justificacion',
//        'sda_contexto_vida_cotidiana',
//        'sda_centro_interes',
//        'sda_reto_desafio',
//        'sda_producto_final',
//        'sda_temporalizacion',
//        'sda_activacion_conocimientos_previos',
//    ];
//
//    protected bool $allowEmptyInserts   = false;
//    protected bool $updateOnlyChanged   = true;
//
//    protected $useTimestamps = true;
//    protected $dateFormat    = 'datetime';
//    protected $createdField  = 'sda_fecha_creacion';
//    protected $updatedField  = 'sda_fecha_actualizacion';
//
//    // Validación: 'if_exist' para permitir updates parciales
//    protected $validationRules = [
//        'id_modulo'                        => 'if_exist|is_natural_no_zero',
//        'sda_numero'                       => 'if_exist|is_natural',
//        'sda_titulo'                       => 'if_exist|max_length[300]',
//        'sda_descripcion'                  => 'if_exist',
//        'sda_contexto_justificacion'       => 'if_exist',
//        'sda_contexto_vida_cotidiana'      => 'if_exist',
//        'sda_centro_interes'               => 'if_exist',
//        'sda_reto_desafio'                 => 'if_exist|max_length[500]',
//        'sda_producto_final'               => 'if_exist|max_length[300]',
//        'sda_temporalizacion'              => 'if_exist|max_length[50]',
//        'sda_activacion_conocimientos_previos' => 'if_exist',
//    ];
//
//    protected $validationMessages = [
//        'sda_titulo' => [
//            'max_length' => 'El título no puede superar 300 caracteres'
//        ],
//        'sda_reto_desafio' => [
//            'max_length' => 'El reto/desafío no puede superar 500 caracteres'
//        ],
//        'sda_producto_final' => [
//            'max_length' => 'El producto final no puede superar 300 caracteres'
//        ],
//        'sda_temporalizacion' => [
//            'max_length' => 'La temporalización no puede superar 50 caracteres'
//        ],
//    ];
//
//    protected $skipValidation      = false;
//    protected $cleanValidationRules = true;
//
//    // Callbacks
//    protected $allowCallbacks = true;
//    protected $afterFind      = ['addModuleAndCycleData'];
//
//    /**
//     * Añade info de módulo y ciclo a los resultados find()
//     */
//    protected function addModuleAndCycleData(array $data)
//    {
//        if (empty($data['data'])) {
//            return $data;
//        }
//
//        $db      = \Config\Database::connect();
//        $isList  = is_array($data['data'][0] ?? null);
//        $sdas    = $isList ? $data['data'] : [$data['data']];
//
//        $moduleIds = array_unique(array_column($sdas, 'id_modulo'));
//        if (!$moduleIds) return $data;
//
//        $moduleInfo = $db->table('MODULO AS m')
//            ->select('m.id_modulo, m.modulo_titulo, cf.cf_nombre, cf.id_ciclo')
//            ->join('MODULO_CICLO AS mc', 'mc.id_modulo = m.id_modulo', 'left')
//            ->join('CICLO_FORMATIVO AS cf', 'cf.id_ciclo = mc.id_ciclo', 'left')
//            ->whereIn('m.id_modulo', $moduleIds)
//            ->groupBy('m.id_modulo')
//            ->get()->getResultArray();
//
//        $moduleMap = array_column($moduleInfo, null, 'id_modulo');
//
//        $result = [];
//        foreach ($sdas as $sda) {
//            $mid = $sda['id_modulo'];
//            if (isset($moduleMap[$mid])) {
//                $sda['modulo_titulo'] = $moduleMap[$mid]['modulo_titulo'];
//                $sda['cf_nombre']     = $moduleMap[$mid]['cf_nombre'];
//                $sda['id_ciclo']      = $moduleMap[$mid]['id_ciclo'];
//            } else {
//                $fallback = $db->table('MODULO')->select('modulo_titulo')->where('id_modulo', $mid)->get()->getRow();
//                $sda['modulo_titulo'] = $fallback ? $fallback->modulo_titulo : 'N/A';
//                $sda['cf_nombre']     = 'N/A';
//                $sda['id_ciclo']      = null;
//            }
//            $result[] = $sda;
//        }
//
//        $data['data'] = $isList ? $result : $result[0];
//        return $data;
//    }
//
//    // ---- Consultas personalizadas ----
//
//    public function getSituacionesPorModulo($idModulo)
//    {
//        return $this->where('id_modulo', (int)$idModulo)
//            ->orderBy('sda_numero', 'ASC')
//            ->findAll();
//    }
//
//    public function getSituacionesConModulo()
//    {
//        return $this->orderBy('id_modulo', 'ASC')
//            ->orderBy('sda_numero', 'ASC')
//            ->findAll();
//    }
//
//    public function getSituacionesPorTemporalizacion($temporalizacion)
//    {
//        return $this->where('sda_temporalizacion', $temporalizacion)->findAll();
//    }
//
//    // (Se mantienen tus métodos getSdaModuloResumen y getSdaModuloCompleto tal cual)
//    public function getSdaModuloResumen(int $idModulo): ?array
//    {
//        $db = \Config\Database::connect();
//
//        $modulo = $db->table('MODULO')
//            ->select('id_modulo, modulo_titulo')
//            ->where('id_modulo', $idModulo)
//            ->get()->getRowArray();
//
//        if (!$modulo) return null;
//
//        $rows = $db->table('SITUACION_APRENDIZAJE sa')
//            ->select("
//                sa.id_sda,
//                sa.sda_numero,
//                sa.sda_temporalizacion,
//                sa.sda_titulo,
//                COUNT(DISTINCT s.id_sesion) AS num_sesiones,
//                COUNT(a.id_actividad) AS num_actividades
//            ")
//            ->join('SESION s', 's.id_sda = sa.id_sda', 'left')
//            ->join('ACTIVIDAD a', 'a.id_sesion = s.id_sesion', 'left')
//            ->where('sa.id_modulo', $idModulo)
//            ->groupBy('sa.id_sda, sa.sda_numero, sa.sda_temporalizacion, sa.sda_titulo')
//            ->orderBy('sa.sda_numero', 'ASC')
//            ->get()->getResultArray();
//
//        $resumen = [];
//        foreach ($rows as $r) {
//            $resumen[] = [
//                'id_sda'           => (int)$r['id_sda'],
//                'sda_numero'       => isset($r['sda_numero']) ? (int)$r['sda_numero'] : null,
//                'sda_temporalizacion' => $r['sda_temporalizacion'],
//                'sda_titulo'       => $r['sda_titulo'],
//                'num_sesiones'     => (int)$r['num_sesiones'],
//                'num_actividades'  => (int)$r['num_actividades'],
//            ];
//        }
//
//        return [
//            'id_modulo'      => (int)$modulo['id_modulo'],
//            'modulo_titulo'  => $modulo['modulo_titulo'],
//            'resumen_sdas'   => $resumen
//        ];
//    }


/*
namespace App\Models;

use CodeIgniter\Model;

class SituacionAprendizajeModel extends Model
{
    protected $table = 'SITUACION_APRENDIZAJE';
    protected $primaryKey = 'id_sda';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;

    // --- CAMBIO 1: Alineado 100% con tu captura de pantalla ---
    // He quitado todos los campos que ya no existen en tu tabla.
    protected $allowedFields = [
        'id_modulo',
        'sda_numero',
        'sda_titulo',
        'sda_descripcion',
        'sda_contexto_justificacion',
        'sda_contexto_vida_cotidiana',
        'sda_centro_interes',
        'sda_reto_desafio',
        'sda_producto_final',
        'sda_temporalizacion',
        'sda_activacion_conocimientos_previos',
    ];

    protected bool $allowEmptyInserts = false;
    protected bool $updateOnlyChanged = true;

    protected array $casts = [];
    protected array $castHandlers = [];

    // Dates
    protected $useTimestamps = true;
    protected $dateFormat = 'datetime';
    protected $createdField = 'sda_fecha_creacion';
    protected $updatedField = 'sda_fecha_actualizacion';

    // --- CAMBIO 2: Reglas de validación alineadas con allowedFields ---
    // He quitado las reglas de los campos que ya no existen.
    protected $validationRules = [
        'id_modulo' => 'required|is_natural_no_zero',
        'sda_numero' => 'permit_empty|is_natural',
        'sda_titulo' => 'required|max_length[300]',
        'sda_descripcion' => 'permit_empty',
        'sda_contexto_justificacion' => 'permit_empty',
        'sda_contexto_vida_cotidiana' => 'permit_empty',
        'sda_centro_interes' => 'permit_empty',
        'sda_reto_desafio' => 'permit_empty|max_length[500]',
        'sda_producto_final' => 'permit_empty|max_length[300]',
        'sda_temporalizacion' => 'permit_empty|max_length[50]',
        'sda_activacion_conocimientos_previos' => 'permit_empty',
    ];

    protected $validationMessages = [
        'sda_titulo' => [
            'required' => 'El título de la situación de aprendizaje es requerido'
        ],
    ];

    protected $skipValidation = false;
    protected $cleanValidationRules = true;

    // Callbacks
    protected $allowCallbacks = true;
    // Mantenemos el callback, pero lo corregimos
    protected $afterFind = ['addModuleAndCycleData'];

    /**
     * Enriquece automáticamente los resultados de la SdA con los nombres del Módulo y Ciclo.
     * Se ejecuta después de cualquier consulta 'find'.
     */
//    protected function addModuleAndCycleData(array $data)
//    {
//        // Si no hay datos (ej. un find fallido) o es una llamada de 'delete', no hacer nada.
//        if (empty($data['data'])) {
//            return $data;
//        }
//
//        $db = \Config\Database::connect();
//
//        $isList = is_array($data['data'][0] ?? null);
//        $sdas = $isList ? $data['data'] : [$data['data']];
//
//        // 1. Obtenemos los IDs de los módulos de las SdA encontradas
//        $moduleIds = array_unique(array_column($sdas, 'id_modulo'));
//
//        if (empty($moduleIds)) {
//            return $data; // No hay nada que buscar
//        }
//
//        // 2. Buscamos la info del módulo y ciclo usando la tabla pívot MODULO_CICLO
//        $moduleInfo = $db->table('MODULO AS m')
//            ->select('m.id_modulo, m.modulo_titulo, cf.cf_nombre, cf.id_ciclo')
//            ->join('MODULO_CICLO AS mc', 'mc.id_modulo = m.id_modulo', 'left')
//            ->join('CICLO_FORMATIVO AS cf', 'cf.id_ciclo = mc.id_ciclo', 'left')
//            ->whereIn('m.id_modulo', $moduleIds)
//            ->groupBy('m.id_modulo') // Agrupamos por módulo
//            ->get()
//            ->getResultArray();
//
//        // 3. Creamos un mapa para buscar fácilmente por id_modulo
//        $moduleMap = array_column($moduleInfo, null, 'id_modulo');
//
//        // 4. Inyectamos los datos en los resultados
//        $result = [];
//        foreach ($sdas as $sda) {
//            $moduleId = $sda['id_modulo'];
//            if (isset($moduleMap[$moduleId])) {
//                // Datos encontrados
//                $sda['modulo_titulo'] = $moduleMap[$moduleId]['modulo_titulo'];
//                $sda['cf_nombre'] = $moduleMap[$moduleId]['cf_nombre'];
//                $sda['id_ciclo'] = $moduleMap[$moduleId]['id_ciclo'];
//            } else {
//                // Fallback por si un módulo no está en MODULO_CICLO
//                $moduleFallback = $db->table('MODULO')->select('modulo_titulo')->where('id_modulo', $moduleId)->get()->getRow();
//                $sda['modulo_titulo'] = $moduleFallback ? $moduleFallback->modulo_titulo : 'N/A';
//                $sda['cf_nombre'] = 'N/A';
//                $sda['id_ciclo'] = null;
//            }
//            $result[] = $sda;
//        }
//
//        // Devolver los datos en el formato original (lista o individual)
//        $data['data'] = $isList ? $result : $result[0];
//        return $data;
//    }
//
//    // Funciones personalizadas (no cambian)
//    public function getSituacionesPorModulo($idModulo)
//    {
//        return $this->where('id_modulo', $idModulo)
//            ->orderBy('sda_numero', 'ASC')
//            ->findAll(); // El afterFind se encargará de los JOINs
//    }
//
//    public function getSituacionesConModulo()
//    {
//        return $this->orderBy('id_modulo', 'ASC')
//            ->orderBy('sda_numero', 'ASC')
//            ->findAll(); // El afterFind se encargará de los JOINs y los nombres
//    }
//
//    public function getSituacionesPorTemporalizacion($temporalizacion)
//    {
//        return $this->where('sda_temporalizacion', $temporalizacion)
//            ->findAll(); // El afterFind se encargará de los JOINs
//    }
//
//
//    /**
//     * Devuelve un resumen de SdA para un módulo:
//     * - sda_numero
//     * - sda_temporalizacion
//     * - sda_titulo
//     * - num_sesiones (DISTINCT sesiones por SdA)
//     * - num_actividades (todas las actividades de las sesiones de esa SdA)
//     *
//     * @param int $idModulo
//     * @return array|null
//     */
//    public function getSdaModuloResumen(int $idModulo): ?array
//    {
//        $db = \Config\Database::connect();
//
//        // 0) Información del módulo
//        $modulo = $db->table('MODULO')
//            ->select('id_modulo, modulo_titulo')
//            ->where('id_modulo', $idModulo)
//            ->get()->getRowArray();
//
//        if (!$modulo) {
//            return null;
//        }
//
//        // 1) Resumen por SdA (LEFT JOIN para no perder SdA sin sesiones/actividades)
//        $rows = $db->table('SITUACION_APRENDIZAJE sa')
//            ->select("
//            sa.id_sda,
//            sa.sda_numero,
//            sa.sda_temporalizacion,
//            sa.sda_titulo,
//            COUNT(DISTINCT s.id_sesion) AS num_sesiones,
//            COUNT(a.id_actividad) AS num_actividades
//        ")
//            ->join('SESION s', 's.id_sda = sa.id_sda', 'left')
//            ->join('ACTIVIDAD a', 'a.id_sesion = s.id_sesion', 'left')
//            ->where('sa.id_modulo', $idModulo)
//            ->groupBy('sa.id_sda, sa.sda_numero, sa.sda_temporalizacion, sa.sda_titulo')
//            ->orderBy('sa.sda_numero', 'ASC')
//            ->get()->getResultArray();
//
//        // 2) Ensamblar salida
//        $resumen = [];
//        foreach ($rows as $r) {
//            $resumen[] = [
//                'id_sda' => (int) $r['id_sda'],
//                'sda_numero' => isset($r['sda_numero']) ? (int) $r['sda_numero'] : null,
//                'sda_temporalizacion' => $r['sda_temporalizacion'],
//                'sda_titulo' => $r['sda_titulo'],
//                'num_sesiones' => (int) $r['num_sesiones'],
//                'num_actividades' => (int) $r['num_actividades'],
//            ];
//        }
//
//        return [
//            'id_modulo' => (int) $modulo['id_modulo'],
//            'modulo_titulo' => $modulo['modulo_titulo'],
//            'resumen_sdas' => $resumen
//        ];
//    }
//}*/