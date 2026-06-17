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
        'id_ciclo',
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
        'modulo_creditos_ects' => 'decimal'
    ];
    protected array $castHandlers = [];

    // Dates
    protected $useTimestamps = true;
    protected $dateFormat = 'datetime';
    protected $createdField = 'modulo_fecha_creacion';
    protected $updatedField = 'modulo_fecha_actualizacion';

    // Validation
    protected $validationRules = [
        'id_ciclo' => 'required|is_natural_no_zero',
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
        $modulo = $this->select('MODULO.*, CICLO_FORMATIVO.cf_nombre, CICLO_FORMATIVO.cf_nivel')
                       ->join('CICLO_FORMATIVO', 'CICLO_FORMATIVO.id_ciclo = MODULO.id_ciclo')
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

        // 5. Ensamblar la respuesta completa
        $modulo['resultados_aprendizaje'] = array_values($resultados);
        $modulo['bloques_contenidos'] = array_values($bloques);
        $modulo['docentes_asignados'] = $docentes;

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
    public function actualizarModuloCompleto($idModulo, $data)
    {
        $db = \Config\Database::connect();
        $db->transBegin();

        try {
            // 1. Actualizar datos básicos del módulo
            $moduloData = [
                'modulo_creditos_ects' => $data['modulo_creditos_ects'] ?? null,
                'modulo_codigo_identificador' => $data['modulo_codigo_identificador'] ?? null,
                'modulo_orientaciones_pedagogicas' => $data['modulo_orientaciones_pedagogicas'] ?? null
            ];

            // Filtrar solo campos que no sean null
            $moduloData = array_filter($moduloData, function($value) {
                return $value !== null;
            });

            if (!empty($moduloData)) {
                $this->update($idModulo, $moduloData);
            }

            // 2. Actualizar resultados de aprendizaje y criterios
            if (isset($data['resultados_aprendizaje'])) {
                // Eliminar RAs existentes (cascade eliminará CEs)
                $db->query("DELETE FROM RESULTADO_APRENDIZAJE WHERE id_modulo = ?", [$idModulo]);

                foreach ($data['resultados_aprendizaje'] as $index => $ra) {
                    // Insertar RA
                    $raData = [
                        'id_modulo' => $idModulo,
                        'ra_descripcion' => $ra['ra_descripcion'],
                        'ra_orden' => $index + 1
                    ];

                    $db->table('RESULTADO_APRENDIZAJE')->insert($raData);
                    $raId = $db->insertID();

                    // Insertar criterios de evaluación
                    if (isset($ra['criterios_evaluacion'])) {
                        foreach ($ra['criterios_evaluacion'] as $ceIndex => $ce) {
                            $ceData = [
                                'id_ra' => $raId,
                                'ce_descripcion' => $ce['ce_descripcion'],
                                'ce_orden' => $ceIndex + 1
                            ];
                            $db->table('CRITERIO_EVALUACION')->insert($ceData);
                        }
                    }
                }
            }

            // 3. Actualizar bloques de contenidos y elementos
            if (isset($data['bloques_contenidos'])) {
                // Eliminar bloques existentes (cascade eliminará elementos)
                $db->query("DELETE FROM BLOQUE_CONTENIDOS WHERE id_modulo = ?", [$idModulo]);

                foreach ($data['bloques_contenidos'] as $index => $bloque) {
                    // Insertar bloque
                    $bloqueData = [
                        'id_modulo' => $idModulo,
                        'contenido_titulo' => $bloque['contenido_titulo'],
                        'contenido_orden' => $index + 1
                    ];

                    $db->table('BLOQUE_CONTENIDOS')->insert($bloqueData);
                    $bloqueId = $db->insertID();

                    // Insertar elementos del bloque
                    if (isset($bloque['elementos'])) {
                        foreach ($bloque['elementos'] as $elemIndex => $elemento) {
                            $elementoData = [
                                'id_bloque' => $bloqueId,
                                'elemento_contenidos_descripcion' => $elemento['elemento_contenidos_descripcion'],
                                'elemento_contenidos_orden' => $elemIndex + 1
                            ];
                            $db->table('ELEMENTO_BLOQUE')->insert($elementoData);
                        }
                    }
                }
            }

            $db->transCommit();
            return true;

        } catch (\Exception $e) {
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
    public function crearModuloCompleto($data)
    {
        $db = \Config\Database::connect();
        $db->transBegin();

        try {
            // 1. Crear módulo básico
            $moduloData = [
                'id_ciclo' => $data['id_ciclo'],
                'modulo_titulo' => $data['modulo_titulo'],
                'modulo_descripcion' => $data['modulo_descripcion'] ?? null,
                'modulo_duracion_horas' => $data['modulo_duracion_horas'],
                'modulo_creditos_ects' => $data['modulo_creditos_ects'] ?? null,
                'modulo_codigo_identificador' => $data['modulo_codigo_identificador'] ?? null,
                'modulo_orientaciones_pedagogicas' => $data['modulo_orientaciones_pedagogicas'] ?? null
            ];

            $idModulo = $this->insert($moduloData);
            if (!$idModulo) {
                throw new \Exception('Error al crear el módulo');
            }

            // 2. Crear resultados de aprendizaje y criterios
            if (isset($data['resultados_aprendizaje'])) {
                foreach ($data['resultados_aprendizaje'] as $index => $ra) {
                    // Insertar RA
                    $raData = [
                        'id_modulo' => $idModulo,
                        'ra_descripcion' => $ra['ra_descripcion'],
                        'ra_orden' => $index + 1
                    ];

                    $db->table('RESULTADO_APRENDIZAJE')->insert($raData);
                    $raId = $db->insertID();

                    // Insertar criterios de evaluación
                    if (isset($ra['criterios_evaluacion'])) {
                        foreach ($ra['criterios_evaluacion'] as $ceIndex => $ce) {
                            $ceData = [
                                'id_ra' => $raId,
                                'ce_descripcion' => $ce['ce_descripcion'],
                                'ce_orden' => $ceIndex + 1
                            ];
                            $db->table('CRITERIO_EVALUACION')->insert($ceData);
                        }
                    }
                }
            }

            // 3. Crear bloques de contenidos y elementos
            if (isset($data['bloques_contenidos'])) {
                foreach ($data['bloques_contenidos'] as $index => $bloque) {
                    // Insertar bloque
                    $bloqueData = [
                        'id_modulo' => $idModulo,
                        'contenido_titulo' => $bloque['contenido_titulo'],
                        'contenido_orden' => $index + 1
                    ];

                    $db->table('BLOQUE_CONTENIDOS')->insert($bloqueData);
                    $bloqueId = $db->insertID();

                    // Insertar elementos del bloque
                    if (isset($bloque['elementos'])) {
                        foreach ($bloque['elementos'] as $elemIndex => $elemento) {
                            $elementoData = [
                                'id_bloque' => $bloqueId,
                                'elemento_contenidos_descripcion' => $elemento['elemento_contenidos_descripcion'],
                                'elemento_contenidos_orden' => $elemIndex + 1
                            ];
                            $db->table('ELEMENTO_BLOQUE')->insert($elementoData);
                        }
                    }
                }
            }

            $db->transCommit();
            return $idModulo;

        } catch (\Exception $e) {
            $db->transRollback();
            throw $e;
        }
    }
}