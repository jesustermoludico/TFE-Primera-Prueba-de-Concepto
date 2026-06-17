<?php

namespace App\Controllers;

use App\Models\ProspectivaModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class ProspectivaController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\ProspectivaModel';
    protected $format = 'json';

    public function index()
    {
        try {
            $model = new ProspectivaModel();
            $prospectivas = $model->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $prospectivas,
                'message' => 'Prospectivas obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener prospectivas: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new ProspectivaModel();
            $prospectiva = $model->find($id);

            if (!$prospectiva) {
                return $this->failNotFound('Prospectiva no encontrada');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $prospectiva,
                'message' => 'Prospectiva obtenida correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener prospectiva: ' . $e->getMessage(), 500);
        }
    }

    public function create()
    {
        try {
            $model = new ProspectivaModel();
            $data = $this->request->getJSON(true);

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $prospectiva = $model->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $prospectiva,
                'message' => 'Prospectiva creada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear prospectiva: ' . $e->getMessage(), 500);
        }
    }

    public function update($id = null)
    {
        try {
            $model = new ProspectivaModel();
            $data = $this->request->getJSON(true);

            if (!$model->find($id)) {
                return $this->failNotFound('Prospectiva no encontrada');
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $prospectiva = $model->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $prospectiva,
                'message' => 'Prospectiva actualizada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al actualizar prospectiva: ' . $e->getMessage(), 500);
        }
    }

    public function delete($id = null)
    {
        try {
            $model = new ProspectivaModel();

            if (!$model->find($id)) {
                return $this->failNotFound('Prospectiva no encontrada');
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar prospectiva', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Prospectiva eliminada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar prospectiva: ' . $e->getMessage(), 500);
        }
    }

    public function prospectivasPorCiclo($idCiclo = null)
    {
        try {
            if (!$idCiclo) {
                return $this->fail('ID de ciclo requerido', 400);
            }

            $model = new ProspectivaModel();
            $prospectivas = $model->getProspectivasPorCiclo($idCiclo);

            return $this->respond([
                'status' => 'success',
                'data' => $prospectivas,
                'message' => 'Prospectivas del ciclo obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener prospectivas del ciclo: ' . $e->getMessage(), 500);
        }
    }

    public function conRelaciones()
    {
        try {
            $model = new ProspectivaModel();
            $prospectivas = $model->getProspectivasConCiclo();

            return $this->respond([
                'status' => 'success',
                'data' => $prospectivas,
                'message' => 'Prospectivas con relaciones obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener prospectivas con relaciones: ' . $e->getMessage(), 500);
        }
    }
}