<?php

namespace App\Models;

use CodeIgniter\Model;

/**
 * Modelo para la gestión de módulos educativos
 *
 * Maneja todas las operaciones relacionadas con la entidad MODULO,
 * incluyendo consultas por ciclo formativo y búsqueda por código identificador.
 *
 * @package App\Models
 * @author Sistema de Gestión Educativa
 */
class ModuloModel extends Model
{
    protected $table = 'MODULO';
    protected $primaryKey = 'id_modulo';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'modulo_titulo',
        'modulo_descripcion',
        'modulo_duracion_horas',
        'modulo_creditos_ects',
        'modulo_codigo_identificador',
        'modulo_orientaciones_pedagogicas'
    ];

    protected bool $allowEmptyInserts = false;
    protected bool $updateOnlyChanged = true;

    protected array $casts = [
        'modulo_creditos_ects' => 'float'
    ];
    protected array $castHandlers = [];

    // Dates
    protected $useTimestamps = true;
    protected $dateFormat = 'datetime';
    protected $createdField = 'modulo_fecha_creacion';
    protected $updatedField = 'modulo_fecha_actualizacion';

    // Validation
    protected $validationRules = [
        'modulo_titulo' => 'required|max_length[300]',
        'modulo_descripcion' => 'permit_empty',
        'modulo_duracion_horas' => 'required|is_natural_no_zero',
        'modulo_creditos_ects' => 'permit_empty|decimal',
        'modulo_codigo_identificador' => 'permit_empty|max_length[50]'
    ];

    protected $validationMessages = [
        'modulo_titulo' => [
            'required' => 'El título del módulo es requerido'
        ],
        'modulo_duracion_horas' => [
            'required' => 'La duración en horas es requerida',
            'is_natural_no_zero' => 'La duración debe ser un número mayor a 0'
        ]
    ];

    protected $skipValidation = false;
    protected $cleanValidationRules = true;

    // Callbacks
    protected $allowCallbacks = true;
    protected $beforeInsert = [];
    protected $afterInsert = [];
    protected $beforeUpdate = [];
    protected $afterUpdate = [];
    protected $beforeFind = [];
    protected $afterFind = [];
    protected $beforeDelete = [];
    protected $afterDelete = [];

    /**
     * Obtiene todos los módulos de un ciclo formativo específico
     *
     * Realiza una consulta con JOIN para obtener los datos del módulo
     * junto con el nombre del ciclo formativo.
     *
     * @param int $idCiclo ID del ciclo formativo
     * @return array Lista de módulos con datos del ciclo
     */
    public function getModulosPorCiclo($idCiclo)
    {
        return $this->select('MODULO.*, CICLO_FORMATIVO.cf_nombre')
            ->join('CICLO_FORMATIVO', 'CICLO_FORMATIVO.id_ciclo = MODULO.id_ciclo')
            ->where('MODULO.id_ciclo', $idCiclo)
            ->findAll();
    }

    /**
     * Obtiene todos los módulos con información de su ciclo formativo
     *
     * Realiza una consulta con JOIN para obtener los datos del módulo
     * junto con el nombre y nivel del ciclo formativo asociado.
     *
     * @return array Lista de todos los módulos con datos del ciclo formativo
     */
    public function getModulosConCiclo()
    {
        return $this->select('MODULO.*, CICLO_FORMATIVO.cf_nombre, CICLO_FORMATIVO.cf_nivel')
            ->join('CICLO_FORMATIVO', 'CICLO_FORMATIVO.id_ciclo = MODULO.id_ciclo')
            ->findAll();
    }

    /**
     * Busca un módulo por su código identificador
     *
     * @param string $codigo Código identificador del módulo
     * @return array|null Datos del módulo encontrado o null si no existe
     */
    public function buscarPorCodigo($codigo)
    {
        return $this->where('modulo_codigo_identificador', $codigo)->first();
    }

    /**
     * Obtiene un módulo completo con toda su estructura curricular y docentes asignados
     *
     * Retorna el módulo con:
     * - Información básica del módulo y ciclo formativo
     * - Resultados de aprendizaje con sus criterios de evaluación
     * - Bloques de contenidos con sus elementos
     * - Docentes asignados al módulo
     *
     * @param int $idModulo ID del módulo
     * @return array|null Estructura completa del módulo o null si no existe
     */
    public function getModuloCompleto($idModulo)
    {
        $db = \Config\Database::connect();

        // 1. Obtener información básica del módulo
        $modulo = $this->select('MODULO.*')
            ->find($idModulo);

        if (!$modulo) {
            return null;
        }

        // 2. Obtener resultados de aprendizaje con criterios de evaluación
        $resultadosQuery = $db->query("
            SELECT
                ra.id_ra,
                ra.ra_descripcion,
                ra.ra_orden,
                ce.id_ce,
                ce.ce_descripcion,
                ce.ce_orden
            FROM RESULTADO_APRENDIZAJE ra
            LEFT JOIN CRITERIO_EVALUACION ce ON ce.id_ra = ra.id_ra
            WHERE ra.id_modulo = ?
            ORDER BY ra.ra_orden ASC, ce.ce_orden ASC
        ", [$idModulo]);

        $resultadosData = $resultadosQuery->getResultArray();

        // Agrupar criterios por resultado de aprendizaje
        $resultados = [];
        foreach ($resultadosData as $row) {
            $raId = $row['id_ra'];

            if (!isset($resultados[$raId])) {
                $resultados[$raId] = [
                    'id_ra' => $row['id_ra'],
                    'ra_descripcion' => $row['ra_descripcion'],
                    'ra_orden' => $row['ra_orden'],
                    'criterios_evaluacion' => []
                ];
            }

            if ($row['id_ce']) {
                $resultados[$raId]['criterios_evaluacion'][] = [
                    'id_ce' => $row['id_ce'],
                    'ce_descripcion' => $row['ce_descripcion'],
                    'ce_orden' => $row['ce_orden']
                ];
            }
        }

        // 3. Obtener bloques de contenidos con elementos
        $bloquesQuery = $db->query("
            SELECT
                bc.id_bloque,
                bc.contenido_titulo,
                bc.contenido_orden,
                eb.id_elemento,
                eb.elemento_contenidos_descripcion,
                eb.elemento_contenidos_orden
            FROM BLOQUE_CONTENIDOS bc
            LEFT JOIN ELEMENTO_BLOQUE eb ON eb.id_bloque = bc.id_bloque
            WHERE bc.id_modulo = ?
            ORDER BY bc.contenido_orden ASC, eb.elemento_contenidos_orden ASC
        ", [$idModulo]);

        $bloquesData = $bloquesQuery->getResultArray();

        // Agrupar elementos por bloque
        $bloques = [];
        foreach ($bloquesData as $row) {
            $bloqueId = $row['id_bloque'];

            if (!isset($bloques[$bloqueId])) {
                $bloques[$bloqueId] = [
                    'id_bloque' => $row['id_bloque'],
                    'contenido_titulo' => $row['contenido_titulo'],
                    'contenido_orden' => $row['contenido_orden'],
                    'elementos' => []
                ];
            }

            if ($row['id_elemento']) {
                $bloques[$bloqueId]['elementos'][] = [
                    'id_elemento' => $row['id_elemento'],
                    'elemento_contenidos_descripcion' => $row['elemento_contenidos_descripcion'],
                    'elemento_contenidos_orden' => $row['elemento_contenidos_orden']
                ];
            }
        }

        // 4. Obtener docentes asignados al módulo
        $docentesQuery = $db->query("
            SELECT DISTINCT
                d.id_docente,
                d.docente_nombre,
                d.docente_apellidos,
                d.docente_email,
                d.docente_telefono,
                d.docente_rol,
                ca.ca_codigo as curso_academico,
                md.modulo_docente_fecha_asignacion
            FROM MODULO_DOCENTE md
            INNER JOIN DOCENTE d ON d.id_docente = md.id_docente
            INNER JOIN CURSO_ACADEMICO ca ON ca.id_curso = md.id_curso
            WHERE md.id_modulo = ? AND d.docente_activo = 1
            ORDER BY md.modulo_docente_fecha_asignacion DESC
        ", [$idModulo]);

        $docentes = $docentesQuery->getResultArray();

        // 5. Obtener alumnos matriculados en el módulo
        $alumnosQuery = $db->query("
            SELECT DISTINCT
                a.id_alumno,
                a.alumno_nombre,
                a.alumno_apellidos,
                a.alumno_email_corporativo,
                a.alumno_telefono,
                a.alumno_activo,
                a.alumno_verificado,
                ca.ca_codigo as curso_academico,
                am.alumno_modulo_fecha_matricula
            FROM ALUMNO_MODULO am
            INNER JOIN ALUMNO a ON a.id_alumno = am.id_alumno
            INNER JOIN CURSO_ACADEMICO ca ON ca.id_curso = am.id_curso
            WHERE am.id_modulo = ? AND a.alumno_activo = 1
            ORDER BY am.alumno_modulo_fecha_matricula DESC
        ", [$idModulo]);

        $alumnos = $alumnosQuery->getResultArray();


        // 6. Obtener ciclos formativos asociados al módulo
        $ciclosQuery = $db->query("
                SELECT
                    cf.id_ciclo,
                    cf.cf_nombre,
                    cf.cf_codigo_ciclo,
                    cf.cf_nivel,
                    cf.cf_duracion_horas,
                    cf.cf_creditos_ects,
                    fp.fp_nombre AS familia_profesional,
                    rc.rc_nombre AS rama_conocimiento,
                    mc.modulo_ciclo_principal,
                    mc.modulo_ciclo_fecha_asociacion
                FROM MODULO_CICLO mc
                INNER JOIN CICLO_FORMATIVO cf ON cf.id_ciclo = mc.id_ciclo
                LEFT JOIN FAMILIA_PROFESIONAL fp ON fp.id_familia = cf.cf_id_familia
                LEFT JOIN RAMA_CONOCIMIENTO rc ON rc.id_rama = cf.cf_id_rama
                WHERE mc.id_modulo = ?
                ORDER BY mc.modulo_ciclo_principal DESC, cf.cf_nombre ASC
            ", [$idModulo]);

        $ciclosFormativos = $ciclosQuery->getResultArray();

        // 6. Ensamblar la respuesta completa
        $modulo['resultados_aprendizaje'] = array_values($resultados);
        $modulo['bloques_contenidos'] = array_values($bloques);
        $modulo['docentes_asignados'] = $docentes;
        $modulo['alumnos_matriculados'] = $alumnos;
        $modulo['ciclos_formativos'] = $ciclosFormativos;

        return $modulo;
    }

    /**
     * Actualiza un módulo con toda su estructura curricular completa
     *
     * Actualiza en transacción:
     * - Información básica del módulo
     * - Resultados de aprendizaje con criterios de evaluación
     * - Bloques de contenidos con elementos
     *
     * @param int $idModulo ID del módulo a actualizar
     * @param array $data Datos completos del módulo
     * @return bool True si la actualización fue exitosa
     */
    public function actualizarModuloCompleto($idModulo, $payload)
    {
        $db = \Config\Database::connect();
        $db->transBegin();

        try {
            // -----------------------------
            // 1) Actualizar datos del módulo
            // -----------------------------
            $m = $payload['modulo'] ?? [];
            $moduloData = array_filter([
                'modulo_titulo' => $m['modulo_titulo'] ?? null,
                'modulo_descripcion' => $m['modulo_descripcion'] ?? null,
                'modulo_duracion_horas' => $m['modulo_duracion_horas'] ?? null,
                'modulo_creditos_ects' => $m['modulo_creditos_ects'] ?? null,
                'modulo_codigo_identificador' => $m['modulo_codigo_identificador'] ?? null,
                'modulo_orientaciones_pedagogicas' => $m['modulo_orientaciones_pedagogicas'] ?? null,
            ], static fn($v) => $v !== null);

            if (!empty($moduloData)) {
                $this->update($idModulo, $moduloData);
            }

            // -------------------------------------------------
            // 2) RA/CE: UPSERT por id (sin borrado masivo)
            // -------------------------------------------------
            if (!empty($payload['resultados_aprendizaje']) && is_array($payload['resultados_aprendizaje'])) {
                $raTable = $db->table('RESULTADO_APRENDIZAJE');
                $ceTable = $db->table('CRITERIO_EVALUACION');

                foreach ($payload['resultados_aprendizaje'] as $idx => $ra) {
                    $ordenRa = $ra['ra_orden'] ?? ($idx + 1);

                    if (!empty($ra['id_ra'])) {
                        // verificar pertenencia
                        $own = $raTable->select('id_ra')->where([
                            'id_ra' => $ra['id_ra'],
                            'id_modulo' => $idModulo
                        ])->get()->getRowArray();
                        if (!$own) {
                            throw new \RuntimeException("El RA {$ra['id_ra']} no pertenece al módulo {$idModulo}");
                        }

                        $raUpdate = array_filter([
                            'ra_descripcion' => $ra['ra_descripcion'] ?? null,
                            'ra_orden' => $ordenRa,
                        ], static fn($v) => $v !== null);

                        if (!empty($raUpdate)) {
                            $raTable->where('id_ra', $ra['id_ra'])->update($raUpdate);
                        }
                        $raId = (int) $ra['id_ra'];
                    } else {
                        $raInsert = [
                            'id_modulo' => $idModulo,
                            'ra_descripcion' => $ra['ra_descripcion'] ?? '',
                            'ra_orden' => $ordenRa,
                        ];
                        $raTable->insert($raInsert);
                        $raId = (int) $db->insertID();
                    }

                    if (!empty($ra['criterios_evaluacion']) && is_array($ra['criterios_evaluacion'])) {
                        foreach ($ra['criterios_evaluacion'] as $cIdx => $ce) {
                            $ordenCe = $ce['ce_orden'] ?? ($cIdx + 1);

                            if (!empty($ce['id_ce'])) {
                                $ceUpdate = array_filter([
                                    'id_ra' => $raId, // asegura pertenencia/movimiento de CE
                                    'ce_descripcion' => $ce['ce_descripcion'] ?? null,
                                    'ce_orden' => $ordenCe,
                                ], static fn($v) => $v !== null);

                                if (!empty($ceUpdate)) {
                                    $ceTable->where('id_ce', $ce['id_ce'])->update($ceUpdate);
                                }
                            } else {
                                $ceInsert = [
                                    'id_ra' => $raId,
                                    'ce_descripcion' => $ce['ce_descripcion'] ?? '',
                                    'ce_orden' => $ordenCe,
                                ];
                                $ceTable->insert($ceInsert);
                            }
                        }
                    }
                }
            }

            // -------------------------------------------------------
            // 3) Bloques/Elementos: UPSERT por id (sin borrado masivo)
            //     Nota: clave de payload = "bloques_contenido"
            // -------------------------------------------------------
            if (!empty($payload['bloques_contenido']) && is_array($payload['bloques_contenido'])) {
                $bloqueTable = $db->table('BLOQUE_CONTENIDOS');
                $elementoTable = $db->table('ELEMENTO_BLOQUE');

                foreach ($payload['bloques_contenido'] as $bIdx => $bloque) {
                    $ordenBloque = $bloque['contenido_orden'] ?? ($bIdx + 1);

                    if (!empty($bloque['id_bloque'])) {
                        $own = $bloqueTable->select('id_bloque')->where([
                            'id_bloque' => $bloque['id_bloque'],
                            'id_modulo' => $idModulo
                        ])->get()->getRowArray();
                        if (!$own) {
                            throw new \RuntimeException("El bloque {$bloque['id_bloque']} no pertenece al módulo {$idModulo}");
                        }

                        $bloqueUpdate = array_filter([
                            'contenido_titulo' => $bloque['contenido_titulo'] ?? null,
                            'contenido_orden' => $ordenBloque,
                        ], static fn($v) => $v !== null);

                        if (!empty($bloqueUpdate)) {
                            $bloqueTable->where('id_bloque', $bloque['id_bloque'])->update($bloqueUpdate);
                        }

                        $bloqueId = (int) $bloque['id_bloque'];
                    } else {
                        $bloqueInsert = [
                            'id_modulo' => $idModulo,
                            'contenido_titulo' => $bloque['contenido_titulo'] ?? '',
                            'contenido_orden' => $ordenBloque,
                        ];
                        $bloqueTable->insert($bloqueInsert);
                        $bloqueId = (int) $db->insertID();
                    }

                    if (!empty($bloque['elementos']) && is_array($bloque['elementos'])) {
                        foreach ($bloque['elementos'] as $eIdx => $elem) {
                            $ordenElem = $elem['elemento_contenidos_orden'] ?? ($eIdx + 1);

                            if (!empty($elem['id_elemento'])) {
                                $elemUpdate = array_filter([
                                    'id_bloque' => $bloqueId, // asegura pertenencia/movimiento
                                    'elemento_contenidos_descripcion' => $elem['elemento_contenidos_descripcion'] ?? null,
                                    'elemento_contenidos_orden' => $ordenElem,
                                ], static fn($v) => $v !== null);

                                if (!empty($elemUpdate)) {
                                    $elementoTable->where('id_elemento', $elem['id_elemento'])->update($elemUpdate);
                                }
                            } else {
                                $elemInsert = [
                                    'id_bloque' => $bloqueId,
                                    'elemento_contenidos_descripcion' => $elem['elemento_contenidos_descripcion'] ?? '',
                                    'elemento_contenidos_orden' => $ordenElem,
                                ];
                                $elementoTable->insert($elemInsert);
                            }
                        }
                    }
                }
            }

            $db->transCommit();
            return true;

        } catch (\Throwable $e) {
            $db->transRollback();
            throw $e;
        }
    }



    /**
     * Crea un módulo completo con toda su estructura curricular
     *
     * Crea en transacción:
     * - Módulo básico
     * - Resultados de aprendizaje con criterios de evaluación
     * - Bloques de contenidos con elementos
     *
     * @param array $data Datos completos del módulo
     * @return int|bool ID del módulo creado o false si falló
     */
    public function crearModuloCompleto($payload)
    {
        $db = \Config\Database::connect();
        $db->transBegin();

        try {
            // -------------------------
            // 1) Insertar MODULO
            // -------------------------
            $m = $payload['modulo'] ?? [];
            $moduloData = [
                'modulo_titulo' => $m['modulo_titulo'] ?? null,
                'modulo_descripcion' => $m['modulo_descripcion'] ?? null,
                'modulo_duracion_horas' => $m['modulo_duracion_horas'] ?? null,
                'modulo_creditos_ects' => $m['modulo_creditos_ects'] ?? null,
                'modulo_codigo_identificador' => $m['modulo_codigo_identificador'] ?? null,
                'modulo_orientaciones_pedagogicas' => $m['modulo_orientaciones_pedagogicas'] ?? null,
            ];

            // Validación por el propio Model
            $idModulo = $this->insert($moduloData);
            if (!$idModulo) {
                throw new \RuntimeException('Error al crear el módulo');
            }

            // ----------------------------------------
            // 2) RA/CE (creación simple con orden)
            // ----------------------------------------
            if (!empty($payload['resultados_aprendizaje']) && is_array($payload['resultados_aprendizaje'])) {
                $raTable = $db->table('RESULTADO_APRENDIZAJE');
                $ceTable = $db->table('CRITERIO_EVALUACION');

                foreach ($payload['resultados_aprendizaje'] as $idx => $ra) {
                    $raInsert = [
                        'id_modulo' => $idModulo,
                        'ra_descripcion' => $ra['ra_descripcion'] ?? '',
                        'ra_orden' => $ra['ra_orden'] ?? ($idx + 1),
                    ];
                    $raTable->insert($raInsert);
                    $raId = (int) $db->insertID();

                    if (!empty($ra['criterios_evaluacion']) && is_array($ra['criterios_evaluacion'])) {
                        foreach ($ra['criterios_evaluacion'] as $cIdx => $ce) {
                            $ceInsert = [
                                'id_ra' => $raId,
                                'ce_descripcion' => $ce['ce_descripcion'] ?? '',
                                'ce_orden' => $ce['ce_orden'] ?? ($cIdx + 1),
                            ];
                            $ceTable->insert($ceInsert);
                        }
                    }
                }
            }

            // ------------------------------------------------
            // 3) Bloques/Elementos (nota: clave = bloques_contenido)
            // ------------------------------------------------
            if (!empty($payload['bloques_contenido']) && is_array($payload['bloques_contenido'])) {
                $bloqueTable = $db->table('BLOQUE_CONTENIDOS');
                $elementoTable = $db->table('ELEMENTO_BLOQUE');

                foreach ($payload['bloques_contenido'] as $bIdx => $bloque) {
                    $bloqueInsert = [
                        'id_modulo' => $idModulo,
                        'contenido_titulo' => $bloque['contenido_titulo'] ?? '',
                        'contenido_orden' => $bloque['contenido_orden'] ?? ($bIdx + 1),
                    ];
                    $bloqueTable->insert($bloqueInsert);
                    $bloqueId = (int) $db->insertID();

                    if (!empty($bloque['elementos']) && is_array($bloque['elementos'])) {
                        foreach ($bloque['elementos'] as $eIdx => $elem) {
                            $elemInsert = [
                                'id_bloque' => $bloqueId,
                                'elemento_contenidos_descripcion' => $elem['elemento_contenidos_descripcion'] ?? '',
                                'elemento_contenidos_orden' => $elem['elemento_contenidos_orden'] ?? ($eIdx + 1),
                            ];
                            $elementoTable->insert($elemInsert);
                        }
                    }
                }
            }

            $db->transCommit();
            return $idModulo;

        } catch (\Throwable $e) {
            $db->transRollback();
            throw $e;
        }
    }

    /**
     * Verifica si un módulo puede ser eliminado
     *
     * Comprueba la existencia de relaciones activas que impidan
     * la eliminación del módulo.
     *
     * @param int $idModulo ID del módulo a verificar
     * @return array Array con 'can_delete' (bool) y 'reason' (string)
     */
    public function canDeleteModule($idModulo)
    {
        $db = \Config\Database::connect();

        // Verificar si hay alumnos matriculados
        $alumnosQuery = $db->query("
            SELECT COUNT(*) as total
            FROM ALUMNO_MODULO am
            INNER JOIN ALUMNO a ON a.id_alumno = am.id_alumno
            WHERE am.id_modulo = ? AND a.alumno_activo = 1
        ", [$idModulo]);

        $alumnosCount = $alumnosQuery->getRow()->total;

        if ($alumnosCount > 0) {
            return [
                'can_delete' => false,
                'reason' => "Existen {$alumnosCount} alumnos matriculados en este módulo."
            ];
        }

        // Verificar si hay docentes asignados
        $docentesQuery = $db->query("
            SELECT COUNT(*) as total
            FROM MODULO_DOCENTE md
            INNER JOIN DOCENTE d ON d.id_docente = md.id_docente
            WHERE md.id_modulo = ? AND d.docente_activo = 1
        ", [$idModulo]);

        $docentesCount = $docentesQuery->getRow()->total;

        if ($docentesCount > 0) {
            return [
                'can_delete' => false,
                'reason' => "Existen {$docentesCount} docentes asignados a este módulo."
            ];
        }

        // Verificar si hay situaciones de aprendizaje asociadas
        $sdasQuery = $db->query("
            SELECT COUNT(*) as total
            FROM SITUACION_APRENDIZAJE
            WHERE id_modulo = ?
        ", [$idModulo]);

        $sdasCount = $sdasQuery->getRow()->total;

        if ($sdasCount > 0) {
            return [
                'can_delete' => false,
                'reason' => "Existen {$sdasCount} situaciones de aprendizaje asociadas a este módulo."
            ];
        }

        // Si no hay relaciones activas, se puede eliminar
        return [
            'can_delete' => true,
            'reason' => ''
        ];
    }



    public function getModuloCicloDetalle(int $id_modulo, int $id_ciclo): array
    {
        $db = \Config\Database::connect();

        // 1) Módulo
        $modulo = $db->table('MODULO')
            ->where('id_modulo', $id_modulo)
            ->get()->getRowArray() ?? [];

        // 2) Ciclo
        $ciclo = $db->table('CICLO_FORMATIVO')
            ->where('id_ciclo', $id_ciclo)
            ->get()->getRowArray() ?? [];

        // 3) RA + CE (uso de query directo para evitar problemas de escape)
        $rows = $db->query("
        SELECT ra.id_ra, ra.ra_descripcion, ra.ra_orden,
               ce.id_ce, ce.ce_descripcion, ce.ce_orden
        FROM RESULTADO_APRENDIZAJE ra
        LEFT JOIN CRITERIO_EVALUACION ce ON ce.id_ra = ra.id_ra
        WHERE ra.id_modulo = ?
        ORDER BY COALESCE(ra.ra_orden, 9999), ra.id_ra,
                 COALESCE(ce.ce_orden, 9999), ce.id_ce
    ", [$id_modulo])->getResultArray();

        $grupoRA = [];
        foreach ($rows as $r) {
            $idRa = (int) $r['id_ra'];
            $grupoRA[$idRa] ??= [
                'id_ra' => $idRa,
                'ra_descripcion' => $r['ra_descripcion'],
                'ra_orden' => isset($r['ra_orden']) ? (int) $r['ra_orden'] : null,
                'criterios_evaluacion' => []
            ];
            if (!empty($r['id_ce'])) {
                $grupoRA[$idRa]['criterios_evaluacion'][] = [
                    'id_ce' => (int) $r['id_ce'],
                    'ce_descripcion' => $r['ce_descripcion'],
                    'ce_orden' => isset($r['ce_orden']) ? (int) $r['ce_orden'] : null
                ];
            }
        }
        $grupoRA = array_values($grupoRA);

        // 4) Bloques + elementos (escape desactivado)
        $bloques = $db->table('BLOQUE_CONTENIDOS')
            ->select('id_bloque, contenido_titulo, contenido_orden')
            ->where('id_modulo', $id_modulo)
            ->orderBy('COALESCE(contenido_orden, 9999) ASC', '', false)
            ->orderBy('id_bloque', 'ASC')
            ->get()->getResultArray();

        $bloquesConElementos = [];
        if (!empty($bloques)) {
            $ids = array_map(fn($b) => (int) $b['id_bloque'], $bloques);
            $elems = $db->table('ELEMENTO_BLOQUE')
                ->select('id_elemento, id_bloque, elemento_contenidos_descripcion, elemento_contenidos_orden')
                ->whereIn('id_bloque', $ids)
                ->orderBy('COALESCE(elemento_contenidos_orden, 9999) ASC', '', false)
                ->orderBy('id_elemento', 'ASC')
                ->get()->getResultArray();
            $mapElems = [];
            foreach ($elems as $e) {
                $mapElems[(int) $e['id_bloque']][] = [
                    'id_elemento' => (int) $e['id_elemento'],
                    'elemento_contenidos_descripcion' => $e['elemento_contenidos_descripcion'],
                    'elemento_contenidos_orden' => isset($e['elemento_contenidos_orden']) ? (int) $e['elemento_contenidos_orden'] : null
                ];
            }
            foreach ($bloques as $b) {
                $bid = (int) $b['id_bloque'];
                $bloquesConElementos[] = [
                    'id_bloque' => $bid,
                    'contenido_titulo' => $b['contenido_titulo'],
                    'contenido_orden' => isset($b['contenido_orden']) ? (int) $b['contenido_orden'] : null,
                    'elementos_bloque' => $mapElems[$bid] ?? []
                ];
            }
        }

        // 5) Objetivos (escape desactivado)
        $objetivos = $db->table('OBJETIVO_GENERAL')
            ->select('id_objetivo_general, og_descripcion, og_orden')
            ->where('id_ciclo', $id_ciclo)
            ->orderBy('COALESCE(og_orden, 9999) ASC', '', false)
            ->orderBy('id_objetivo_general', 'ASC')
            ->get()->getResultArray();
        $objetivos = array_map(fn($r) => [
            'id_objetivo_general' => (int) $r['id_objetivo_general'],
            'og_descripcion' => $r['og_descripcion'],
            'og_orden' => isset($r['og_orden']) ? (int) $r['og_orden'] : null
        ], $objetivos);

        // 6) Competencias (escape desactivado)
        $competencias = $db->table('COMPETENCIA_CPPS')
            ->select('id_competencia, ccps_letra, ccps_descripcion, ccps_orden')
            ->where('id_ciclo', $id_ciclo)
            ->orderBy('COALESCE(ccps_orden, 9999) ASC', '', false)
            ->orderBy('id_competencia', 'ASC')
            ->get()->getResultArray();
        $competencias = array_map(fn($r) => [
            'id_competencia' => (int) $r['id_competencia'],
            'ccps_letra' => $r['ccps_letra'],
            'ccps_descripcion' => $r['ccps_descripcion'],
            'ccps_orden' => isset($r['ccps_orden']) ? (int) $r['ccps_orden'] : null
        ], $competencias);

        // 7) Metodologías
        $metodos = $db->table('METODOLOGIA')
            ->select('id_metodologia, metodologia_titulo, metodologia_descripcion, metodologia_sugerencias_implementacion, metodologia_consejos, metodologia_categoria')
            ->where('metodologia_activa', 1)
            ->orderBy('metodologia_titulo', 'ASC')
            ->get()->getResultArray();
        //$metGrupo = $metInd = [];
        //foreach ($metodos as $m) {
        //    $cat = mb_strtolower((string) ($m['metodologia_categoria'] ?? ''));
        //    $item = [
        //        'id_metodologia' => (int) $m['id_metodologia'],
        //        'metodologia_titulo' => $m['metodologia_titulo'],
        //        'metodologia_descripcion' => $m['metodologia_descripcion'],
        //        'metodologia_sugerencias_implementacion' => $m['metodologia_sugerencias_implementacion'],
        //        'metodologia_consejos' => $m['metodologia_consejos'],
        //        'metodologia_categoria' => $m['metodologia_categoria']
        //    ];
        //    if (strpos($cat, 'colaborativo') !== false || strpos($cat, 'colabor') !== false || strpos($cat, 'cooper') !== false)
        //        $metGrupo[] = $item;
        //    if (strpos($cat, 'individual') !== false || strpos($cat, 'autón') !== false)
        //        $metInd[] = $item;
        //}

        // 8) Softskills
        $categorias = $db->table('CATEGORIA_SOFTSKILLS')
            ->select('id_categoria, sk_cat_nombre, sk_cat_descripcion')
            ->orderBy('id_categoria', 'ASC')
            ->get()->getResultArray();
        $softskills = [];
        if (!empty($categorias)) {
            $ids = array_map(fn($c) => (int) $c['id_categoria'], $categorias);
            $items = $db->table('SOFTSKILLS_ITEMS')
                ->select('id_softskills_items, id_categoria, sk_item_titulo, sk_item_descripcion')
                ->whereIn('id_categoria', $ids)
                ->orderBy('id_categoria', 'ASC')
                ->orderBy('sk_item_titulo', 'ASC')
                ->get()->getResultArray();
            $map = [];
            foreach ($items as $it) {
                $map[(int) $it['id_categoria']][] = [
                    'id_softskills_items' => (int) $it['id_softskills_items'],
                    'sk_item_titulo' => $it['sk_item_titulo'],
                    'sk_item_descripcion' => $it['sk_item_descripcion']
                ];
            }
            foreach ($categorias as $c) {
                $cid = (int) $c['id_categoria'];
                $softskills[] = [
                    'id_categoria' => $cid,
                    'sk_cat_nombre' => $c['sk_cat_nombre'],
                    'sk_cat_descripcion' => $c['sk_cat_descripcion'],
                    'softskills_items' => $map[$cid] ?? []
                ];
            }
        }

        // 9) ODS + metas (escape desactivado en CAST)
        $odsList = $db->table('ODS')
            ->select('id_ods, ods_codigo, ods_titulo, ods_descripcion, ods_color_hex')
            ->orderBy('CAST(ods_codigo AS UNSIGNED) ASC', '', false)
            ->get()->getResultArray();
        $odsConMetas = [];
        if (!empty($odsList)) {
            $ids = array_map(fn($o) => (int) $o['id_ods'], $odsList);
            $metas = $db->table('ODS_META')
                ->select('id_meta, id_ods, meta_codigo, meta_descripcion')
                ->whereIn('id_ods', $ids)
                ->orderBy('id_ods', 'ASC')
                ->orderBy('meta_codigo', 'ASC')
                ->get()->getResultArray();
            $map = [];
            foreach ($metas as $m) {
                $map[(int) $m['id_ods']][] = [
                    'id_meta' => (int) $m['id_meta'],
                    'meta_codigo' => $m['meta_codigo'],
                    'meta_descripcion' => $m['meta_descripcion']
                ];
            }
            foreach ($odsList as $o) {
                $oid = (int) $o['id_ods'];
                $odsConMetas[] = [
                    'id_ods' => $oid,
                    'ods_codigo' => $o['ods_codigo'],
                    'ods_titulo' => $o['ods_titulo'],
                    'ods_descripcion' => $o['ods_descripcion'],
                    'ods_color_hex' => $o['ods_color_hex'],
                    'metas' => $map[$oid] ?? []
                ];
            }
        }

        // 10) Retos (escape desactivado en COALESCE)
        $retos = $db->table('RETO_XXI')
            ->select('id_reto, reto_titulo, reto_slug, reto_descripcion, reto_orden, reto_activo')
            ->where('reto_activo', 1)
            ->orderBy('COALESCE(reto_orden, 9999) ASC', '', false)
            ->orderBy('reto_titulo', 'ASC')
            ->get()->getResultArray();
        $retos = array_map(fn($r) => [
            'id_reto' => (int) $r['id_reto'],
            'reto_titulo' => $r['reto_titulo'],
            'reto_slug' => $r['reto_slug'],
            'reto_descripcion' => $r['reto_descripcion'],
            'reto_orden' => isset($r['reto_orden']) ? (int) $r['reto_orden'] : null,
            'reto_activo' => (int) $r['reto_activo'] === 1
        ], $retos);

        return [
            'informacion_modulo' => $modulo,
            'informacion_ciclo' => $ciclo,
            'orientaciones_pedagogicas' => $modulo['modulo_orientaciones_pedagogicas'] ?? null,
            'grupo_ra_con_sus_ce' => $grupoRA,
            'bloques_contenidos' => $bloquesConElementos,
            'objetivos_generales_del_ciclo' => $objetivos,
            'competencias_profesionales_personales_sociales_del_ciclo' => $competencias,
            'metodologias' => $metodos,
            //'metodologias' => [
            //    'trabajo_en_grupo' => $metGrupo,
            //    'trabajo_individual' => $metInd
            //],
            'softskills' => $softskills,
            'ods' => $odsConMetas,
            'retos_siglo_xxi' => $retos
        ];
    }

}