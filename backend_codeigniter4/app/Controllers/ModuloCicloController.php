<?php

namespace App\Controllers;

use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class ModuloCicloController extends ResourceController
{
    use ResponseTrait;

    protected $table = 'MODULO_CICLO';

    /**
     * Inserta una vinculación módulo ↔ ciclo
     * JSON esperado:
     * {
     *   "id_modulo": 3,
     *   "id_ciclo": 1,
     *   "modulo_ciclo_principal": 1
     * }
     */
    public function create()
    {
        try {
            $db = \Config\Database::connect();
            $data = $this->request->getJSON(true);

            if (empty($data['id_modulo']) || empty($data['id_ciclo'])) {
                return $this->failValidationErrors('Faltan id_modulo o id_ciclo');
            }

            $row = [
                'id_modulo'                => (int)$data['id_modulo'],
                'id_ciclo'                 => (int)$data['id_ciclo'],
                'modulo_ciclo_principal'   => !empty($data['modulo_ciclo_principal']) ? 1 : 0,
            ];

            $db->table($this->table)->insert($row);
            $insertedId = $db->insertID();

            return $this->respondCreated([
                'status'  => 'success',
                'data'    => ['id_modulo_ciclo' => $insertedId] + $row,
                'message' => 'Módulo vinculado correctamente al ciclo'
            ]);
        } catch (\Throwable $e) {
            return $this->fail('Error al vincular módulo al ciclo: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Elimina una vinculación módulo ↔ ciclo
     * Puede hacerse por id_modulo_ciclo o por id_modulo + id_ciclo
     */
    public function delete($id = null)
    {
        try {
            $db = \Config\Database::connect();

            // Permitir borrar por composite key
            $data = $this->request->getJSON(true);
            if ($id === null && (!isset($data['id_modulo']) || !isset($data['id_ciclo']))) {
                return $this->failValidationErrors('Debe indicar id_modulo_ciclo o (id_modulo + id_ciclo)');
            }

            $builder = $db->table($this->table);

            if ($id !== null) {
                $builder->where('id_modulo_ciclo', (int)$id);
            } else {
                $builder->where('id_modulo', (int)$data['id_modulo'])
                        ->where('id_ciclo', (int)$data['id_ciclo']);
            }

            $deleted = $builder->delete();

            if (!$deleted) {
                return $this->failNotFound('No se encontró la vinculación especificada');
            }

            return $this->respondDeleted([
                'status'  => 'success',
                'message' => 'Vinculación módulo ↔ ciclo eliminada correctamente'
            ]);
        } catch (\Throwable $e) {
            return $this->fail('Error al eliminar vinculación módulo ↔ ciclo: ' . $e->getMessage(), 500);
        }
    }
    
}
