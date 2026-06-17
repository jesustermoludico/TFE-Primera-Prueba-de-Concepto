<?php

namespace App\Controllers;

use App\Models\CicloFormativoModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class CicloFormativoController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\CicloFormativoModel';
    protected $format = 'json';

    // === Campos del ciclo permitidos (whitelist) ===
    private array $cicloFields = [
        'cf_nombre','cf_codigo_ciclo','cf_nivel','cf_duracion_horas','cf_creditos_ects',
        'cf_id_familia','cf_id_rama','cf_competencias_texto_inicial','cf_prospectiva_descripcion',
        'cf_fecha_creacion','cf_fecha_actualizacion'
    ];


    public function index()
    {
        try {
            $model = new CicloFormativoModel();
            $ciclos = $model->getCiclosConRelacionesConModulos();

            return $this->respond([
                'status' => 'success',
                'data' => $ciclos,
                'message' => 'Ciclos formativos obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener ciclos formativos: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new CicloFormativoModel();
            $ciclo = $model->select('CICLO_FORMATIVO.*, FAMILIA_PROFESIONAL.fp_nombre, RAMA_CONOCIMIENTO.rc_nombre')
                          ->join('FAMILIA_PROFESIONAL', 'FAMILIA_PROFESIONAL.id_familia = CICLO_FORMATIVO.cf_id_familia')
                          ->join('RAMA_CONOCIMIENTO', 'RAMA_CONOCIMIENTO.id_rama = CICLO_FORMATIVO.cf_id_rama')
                          ->find($id);

            if (!$ciclo) {
                return $this->failNotFound('Ciclo formativo no encontrado');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $ciclo,
                'message' => 'Ciclo formativo obtenido correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener ciclo formativo: ' . $e->getMessage(), 500);
        }
    }

    //public function create()
    //{
    //    try {
    //        $model = new CicloFormativoModel();
    //        $data = $this->request->getJSON(true);
//
    //        if (!$model->insert($data)) {
    //            return $this->failValidationErrors($model->errors());
    //        }
//
    //        $insertedId = $model->getInsertID();
    //        $ciclo = $model->select('CICLO_FORMATIVO.*, FAMILIA_PROFESIONAL.fp_nombre, RAMA_CONOCIMIENTO.rc_nombre')
    //                      ->join('FAMILIA_PROFESIONAL', 'FAMILIA_PROFESIONAL.id_familia = CICLO_FORMATIVO.cf_id_familia')
    //                      ->join('RAMA_CONOCIMIENTO', 'RAMA_CONOCIMIENTO.id_rama = CICLO_FORMATIVO.cf_id_rama')
    //                      ->find($insertedId);
//
    //        return $this->respondCreated([
    //            'status' => 'success',
    //            'data' => $ciclo,
    //            'message' => 'Ciclo formativo creado correctamente'
    //        ]);
    //    } catch (\Exception $e) {
    //        return $this->fail('Error al crear ciclo formativo: ' . $e->getMessage(), 500);
    //    }
    //}

    //public function update($id = null)
    //{
    //    try {
    //        $model = new CicloFormativoModel();
    //        $data = $this->request->getJSON(true);
//
    //        if (!$model->find($id)) {
    //            return $this->failNotFound('Ciclo formativo no encontrado');
    //        }
//
    //        if (!$model->update($id, $data)) {
    //            return $this->failValidationErrors($model->errors());
    //        }
//
    //        $ciclo = $model->select('CICLO_FORMATIVO.*, FAMILIA_PROFESIONAL.fp_nombre, RAMA_CONOCIMIENTO.rc_nombre')
    //                      ->join('FAMILIA_PROFESIONAL', 'FAMILIA_PROFESIONAL.id_familia = CICLO_FORMATIVO.cf_id_familia')
    //                      ->join('RAMA_CONOCIMIENTO', 'RAMA_CONOCIMIENTO.id_rama = CICLO_FORMATIVO.cf_id_rama')
    //                      ->find($id);
//
    //        return $this->respond([
    //            'status' => 'success',
    //            'data' => $ciclo,
    //            'message' => 'Ciclo formativo actualizado correctamente'
    //        ]);
    //    } catch (\Exception $e) {
    //        return $this->fail('Error al actualizar ciclo formativo: ' . $e->getMessage(), 500);
    //    }
    //}

    public function delete($id = null)
    {
        try {
            $model = new CicloFormativoModel();

            if (!$model->find($id)) {
                return $this->failNotFound('Ciclo formativo no encontrado');
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar ciclo formativo', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Ciclo formativo eliminado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar ciclo formativo: ' . $e->getMessage(), 500);
        }
    }

    public function ciclosPorFamilia($idFamilia = null)
    {
        try {
            if (!$idFamilia) {
                return $this->fail('ID de familia profesional requerido', 400);
            }

            $model = new CicloFormativoModel();
            $ciclos = $model->getCiclosPorFamilia($idFamilia);

            return $this->respond([
                'status' => 'success',
                'data' => $ciclos,
                'message' => 'Ciclos de la familia profesional obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener ciclos por familia: ' . $e->getMessage(), 500);
        }
    }

    public function ciclosPorNivel($nivel = null)
    {
        try {
            if (!$nivel) {
                return $this->fail('Nivel requerido', 400);
            }

            $model = new CicloFormativoModel();
            $ciclos = $model->getCiclosPorNivel($nivel);

            return $this->respond([
                'status' => 'success',
                'data' => $ciclos,
                'message' => 'Ciclos del nivel obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener ciclos por nivel: ' . $e->getMessage(), 500);
        }
    }

    public function buscarPorCodigo($codigo = null)
    {
        try {
            if (!$codigo) {
                return $this->fail('Código de ciclo requerido', 400);
            }

            $model = new CicloFormativoModel();
            $ciclo = $model->buscarPorCodigo($codigo);

            if (!$ciclo) {
                return $this->failNotFound('Ciclo formativo no encontrado');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $ciclo,
                'message' => 'Ciclo formativo encontrado'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al buscar ciclo: ' . $e->getMessage(), 500);
        }
    }



    public function create()
    {
        $db = \Config\Database::connect();
        $db->transStart();

        try {
            $model = new CicloFormativoModel();
            $payload = $this->request->getJSON(true) ?? [];

            // 1) Datos base del ciclo
            $base = array_intersect_key($payload, array_flip($this->cicloFields));

            if (!$model->insert($base)) {
                $db->transRollback();
                return $this->failValidationErrors($model->errors());
            }

            $idCiclo = (int)$model->getInsertID();

            // 2) Colecciones hijas (si vienen en el JSON)
            $this->upsertCompetencias($db, $idCiclo, $payload['competencias_cpps'] ?? []);
            $this->upsertCualificaciones($db, $idCiclo, $payload['cualificaciones'] ?? ['completas'=>[], 'incompletas'=>[]]);
            $this->upsertProspectiva($db, $idCiclo, $payload['prospectiva'] ?? []);
            $this->upsertObjetivos($db, $idCiclo, $payload['objetivos_generales'] ?? []);

            $db->transComplete();

            if ($db->transStatus() === false) {
                return $this->fail('Error al crear ciclo formativo (transacción).', 500);
            }

            $ciclo = $this->getCicloCompleto($idCiclo); // ciclo + familia + rama + colecciones
            return $this->respondCreated([
                'status'  => 'success',
                'data'    => $ciclo,
                'message' => 'Ciclos formativos insertado o actualizado correctamente'
            ]);

        } catch (\Throwable $e) {
            $db->transRollback();
            return $this->fail('Error al crear ciclo formativo: ' . $e->getMessage(), 500);
        }
    }

    public function update($id = null)
    {
        if ($id === null) {
            return $this->failValidationErrors(['id' => 'ID de ciclo requerido']);
        }

        $db = \Config\Database::connect();
        $db->transStart();

        try {
            $model = new CicloFormativoModel();
            $payload = $this->request->getJSON(true) ?? [];

            if (!$model->find($id)) {
                $db->transRollback();
                return $this->failNotFound('Ciclo formativo no encontrado');
            }

            // 1) Actualizar datos base (si vienen)
            $base = array_intersect_key($payload, array_flip($this->cicloFields));
            if (!empty($base)) {
                if (!$model->update($id, $base)) {
                    $db->transRollback();
                    return $this->failValidationErrors($model->errors());
                }
            }

            // 2) Upsert colecciones (por ID si viene, si no INSERT)
            if (array_key_exists('competencias_cpps', $payload)) {
                //$this->upsertCompetencias($db, (int)$id, $payload['competencias_cpps'] ?? []);
                $this->syncCompetencias($db, (int)$id, $payload['competencias_cpps'] ?? []);
            }
            if (array_key_exists('cualificaciones', $payload)) {
                //$this->upsertCualificaciones($db, (int)$id, $payload['cualificaciones'] ?? ['completas'=>[], 'incompletas'=>[]]);
                $this->syncCualificaciones($db, (int)$id, $payload['cualificaciones'] ?? ['completas'=>[], 'incompletas'=>[]]);
            }
            if (array_key_exists('prospectiva', $payload)) {
               // $this->upsertProspectiva($db, (int)$id, $payload['prospectiva'] ?? []);
                $this->syncProspectiva($db, (int)$id, $payload['prospectiva'] ?? []);
            }
            if (array_key_exists('objetivos_generales', $payload)) {
                //$this->upsertObjetivos($db, (int)$id, $payload['objetivos_generales'] ?? []);
                $this->syncObjetivos($db, (int)$id, $payload['objetivos_generales'] ?? []);
            }

            $db->transComplete();

            if ($db->transStatus() === false) {
                return $this->fail('Error al actualizar ciclo formativo (transacción).', 500);
            }

            $ciclo = $this->getCicloCompleto((int)$id);
            return $this->respond([
                'status'  => 'success',
                'data'    => $ciclo,
                'message' => 'Ciclos formativos insertado o actualizado correctamente'
            ]);

        } catch (\Throwable $e) {
            $db->transRollback();
            return $this->fail('Error al actualizar ciclo formativo: ' . $e->getMessage(), 500);
        }
    }

    // ================== HELPERS DE PERSISTENCIA ==================

    /**
     * Upsert de COMPETENCIA_CPPS
     * Si viene id_competencia -> UPDATE; si no -> INSERT
     */
    private function upsertCompetencias($db, int $idCiclo, array $items): void
    {
        $tb = $db->table('COMPETENCIA_CPPS');
        foreach ($items as $it) {
            $row = [
                'id_ciclo'        => $idCiclo,
                'ccps_letra'      => $it['ccps_letra']      ?? null,
                'ccps_descripcion'=> $it['ccps_descripcion']?? null,
                'ccps_orden'      => $it['ccps_orden']      ?? null,
            ];
            if (!empty($it['id_competencia'])) {
                $tb->where('id_competencia', (int)$it['id_competencia'])->update($row);
            } else {
                $tb->insert($row);
            }
        }
    }

    /**
     * Upsert de CUALIFICACION, fusionando completas/incompletas
     */
    
    private function upsertCualificaciones($db, int $idCiclo, array $cualif): void
    {
        $tb = $db->table('CUALIFICACION');

        $merge = [];
        foreach (($cualif['completas'] ?? []) as $q) {
            $q['cualificacion_tipo'] = 'completa';
            $merge[] = $q;
        }
        foreach (($cualif['incompletas'] ?? []) as $q) {
            $q['cualificacion_tipo'] = 'incompleta';
            $merge[] = $q;
        }

        foreach ($merge as $q) {
            $row = [
                'id_ciclo'                         => $idCiclo,
                'cualificacion_tipo'               => $q['cualificacion_tipo'] ?? null,
                'cualificacion_titulo_cualificacion' => $q['cualificacion_titulo_cualificacion'] ?? null,
                'cualificacion_codigo'             => $q['cualificacion_codigo'] ?? null,
                'cualificacion_titulo_asociado'    => $q['cualificacion_titulo_asociado'] ?? null,
            ];
            if (!empty($q['id_cualificacion'])) {
                $tb->where('id_cualificacion', (int)$q['id_cualificacion'])->update($row);
            } else {
                $tb->insert($row);
            }
        }
    }

    /**
     * Upsert de PROSPECTIVA
     */
    private function upsertProspectiva($db, int $idCiclo, array $items): void
    {
        $tb = $db->table('PROSPECTIVA');
        foreach ($items as $p) {
            $row = [
                'id_ciclo'               => $idCiclo,
                'prospectiva_descripcion'=> $p['prospectiva_descripcion'] ?? null,
                'prospectiva_orden'      => $p['prospectiva_orden'] ?? null,
            ];
            if (!empty($p['id_prospectiva'])) {
                $tb->where('id_prospectiva', (int)$p['id_prospectiva'])->update($row);
            } else {
                $tb->insert($row);
            }
        }
    }

    /**
     * Upsert de OBJETIVO_GENERAL
     */
    private function upsertObjetivos($db, int $idCiclo, array $items): void
    {
        $tb = $db->table('OBJETIVO_GENERAL');
        foreach ($items as $og) {
            $row = [
                'id_ciclo'      => $idCiclo,
                'og_descripcion'=> $og['og_descripcion'] ?? null,
                'og_orden'      => $og['og_orden'] ?? null,
            ];
            if (!empty($og['id_objetivo_general'])) {
                $tb->where('id_objetivo_general', (int)$og['id_objetivo_general'])->update($row);
            } else {
                $tb->insert($row);
            }
        }
    }

    // ================== HELPER DE LECTURA / RESPUESTA ==================

    /**
     * Reconstruye el ciclo completo: ciclo + familia + rama + colecciones
     */
    private function getCicloCompleto(int $idCiclo): array
    {
        $db = \Config\Database::connect();

        // Ciclo + familia + rama
        $ciclo = $db->table('CICLO_FORMATIVO cf')
            ->select('cf.*, FAMILIA_PROFESIONAL.fp_nombre, RAMA_CONOCIMIENTO.rc_nombre')
            ->join('FAMILIA_PROFESIONAL', 'FAMILIA_PROFESIONAL.id_familia = cf.cf_id_familia')
            ->join('RAMA_CONOCIMIENTO', 'RAMA_CONOCIMIENTO.id_rama = cf.cf_id_rama')
            ->where('cf.id_ciclo', $idCiclo)
            ->get()->getRowArray();

        if (!$ciclo) {
            return [];
        }

        // Colecciones
        $competencias = $db->table('COMPETENCIA_CPPS')
            ->where('id_ciclo', $idCiclo)
            ->orderBy('ccps_orden', 'ASC')->get()->getResultArray();

        $cualifAll = $db->table('CUALIFICACION')
            ->where('id_ciclo', $idCiclo)
            ->orderBy('cualificacion_titulo_cualificacion', 'ASC')->get()->getResultArray();

        $cualificaciones = ['completas'=>[], 'incompletas'=>[]];
        foreach ($cualifAll as $q) {
            $tipo = strtolower(trim((string)($q['cualificacion_tipo'] ?? '')));
            if ($tipo === 'completa') {
                $cualificaciones['completas'][] = $q;
            } else {
                $cualificaciones['incompletas'][] = $q;
            }
        }

        $prospectiva = $db->table('PROSPECTIVA')
            ->where('id_ciclo', $idCiclo)
            ->orderBy('prospectiva_orden', 'ASC')->get()->getResultArray();

        $objetivos = $db->table('OBJETIVO_GENERAL')
            ->where('id_ciclo', $idCiclo)
            ->orderBy('og_orden', 'ASC')->get()->getResultArray();

        // Armar respuesta
        $ciclo['competencias_cpps']   = $competencias;
        $ciclo['cualificaciones']     = $cualificaciones;
        $ciclo['prospectiva']         = $prospectiva;
        $ciclo['objetivos_generales'] = $objetivos;

        return $ciclo;
    }


    /// ****** UTILS DE BORRADO DE ELEMENTOS NO ENVIADOS ******
    private function deleteMissingByIds(\CodeIgniter\Database\BaseConnection $db, string $table, string $pk, int $idCiclo, array $idsKeep): void
{
    // Cargar IDs existentes
    $existing = $db->table($table)
        ->select($pk)
        ->where('id_ciclo', $idCiclo)
        ->get()->getResultArray();

    $existingIds = array_map('intval', array_column($existing, $pk));
    $idsKeep     = array_values(array_unique(array_map('intval', $idsKeep)));

    $toDelete = array_diff($existingIds, $idsKeep);
    if (!empty($toDelete)) {
        $db->table($table)->whereIn($pk, $toDelete)->delete();
    }
}

private function syncCompetencias($db, int $idCiclo, array $items): void
{
    $tb = $db->table('COMPETENCIA_CPPS');
    $idsKeep = [];

    foreach ($items as $it) {
        $row = [
            'id_ciclo'         => $idCiclo,
            'ccps_letra'       => $it['ccps_letra']       ?? null,
            'ccps_descripcion' => $it['ccps_descripcion'] ?? null,
            'ccps_orden'       => $it['ccps_orden']       ?? null,
        ];

        if (!empty($it['id_competencia'])) {
            $id = (int)$it['id_competencia'];
            $tb->where('id_competencia', $id)->update($row);
            $idsKeep[] = $id;
        } else {
            $tb->insert($row);
            $idsKeep[] = (int)$db->insertID();
        }
    }

    // Borrar los existentes que no vinieron en el payload
    $this->deleteMissingByIds($db, 'COMPETENCIA_CPPS', 'id_competencia', $idCiclo, $idsKeep);
}

private function syncCualificaciones($db, int $idCiclo, array $cualif): void
{
    $tb = $db->table('CUALIFICACION');
    $idsKeep = [];

    $merge = [];
    foreach (($cualif['completas'] ?? []) as $q)   { $q['cualificacion_tipo'] = 'completa';   $merge[] = $q; }
    foreach (($cualif['incompletas'] ?? []) as $q){ $q['cualificacion_tipo'] = 'incompleta'; $merge[] = $q; }

    foreach ($merge as $q) {
        $row = [
            'id_ciclo'                           => $idCiclo,
            'cualificacion_tipo'                 => $q['cualificacion_tipo'] ?? null,
            'cualificacion_titulo_cualificacion' => $q['cualificacion_titulo_cualificacion'] ?? null,
            'cualificacion_codigo'               => $q['cualificacion_codigo'] ?? null,
            'cualificacion_titulo_asociado'      => $q['cualificacion_titulo_asociado'] ?? null,
        ];

        if (!empty($q['id_cualificacion'])) {
            $id = (int)$q['id_cualificacion'];
            $tb->where('id_cualificacion', $id)->update($row);
            $idsKeep[] = $id;
        } else {
            $tb->insert($row);
            $idsKeep[] = (int)$db->insertID();
        }
    }

    $this->deleteMissingByIds($db, 'CUALIFICACION', 'id_cualificacion', $idCiclo, $idsKeep);
}

private function syncProspectiva($db, int $idCiclo, array $items): void
{
    $tb = $db->table('PROSPECTIVA');
    $idsKeep = [];

    foreach ($items as $p) {
        $row = [
            'id_ciclo'                => $idCiclo,
            'prospectiva_descripcion' => $p['prospectiva_descripcion'] ?? null,
            'prospectiva_orden'       => $p['prospectiva_orden'] ?? null,
        ];

        if (!empty($p['id_prospectiva'])) {
            $id = (int)$p['id_prospectiva'];
            $tb->where('id_prospectiva', $id)->update($row);
            $idsKeep[] = $id;
        } else {
            $tb->insert($row);
            $idsKeep[] = (int)$db->insertID();
        }
    }

    $this->deleteMissingByIds($db, 'PROSPECTIVA', 'id_prospectiva', $idCiclo, $idsKeep);
}


private function syncObjetivos($db, int $idCiclo, array $items): void
{
    $tb = $db->table('OBJETIVO_GENERAL');
    $idsKeep = [];

    foreach ($items as $og) {
        $row = [
            'id_ciclo'       => $idCiclo,
            'og_descripcion' => $og['og_descripcion'] ?? null,
            'og_orden'       => $og['og_orden'] ?? null,
        ];

        if (!empty($og['id_objetivo_general'])) {
            $id = (int)$og['id_objetivo_general'];
            $tb->where('id_objetivo_general', $id)->update($row);
            $idsKeep[] = $id;
        } else {
            $tb->insert($row);
            $idsKeep[] = (int)$db->insertID();
        }
    }

    $this->deleteMissingByIds($db, 'OBJETIVO_GENERAL', 'id_objetivo_general', $idCiclo, $idsKeep);
}


}