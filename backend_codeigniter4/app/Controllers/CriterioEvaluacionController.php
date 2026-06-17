<?php

namespace App\Controllers;

use App\Models\CriterioEvaluacionModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class CriterioEvaluacionController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\CriterioEvaluacionModel';
    protected $format = 'json';

    public function index()
    {
        try {
            $model = new CriterioEvaluacionModel();
            $criterios = $model->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $criterios,
                'message' => 'Criterios de evaluación obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener criterios de evaluación: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new CriterioEvaluacionModel();
            $criterio = $model->find($id);

            if (!$criterio) {
                return $this->failNotFound('Criterio de evaluación no encontrado');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $criterio,
                'message' => 'Criterio de evaluación obtenido correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener criterio de evaluación: ' . $e->getMessage(), 500);
        }
    }

    public function create()
    {
        try {
            $model = new CriterioEvaluacionModel();
            $data = $this->request->getJSON(true);

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $criterio = $model->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $criterio,
                'message' => 'Criterio de evaluación creado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear criterio de evaluación: ' . $e->getMessage(), 500);
        }
    }

    public function update($id = null)
    {
        try {
            $model = new CriterioEvaluacionModel();
            $data = $this->request->getJSON(true);

            if (!$model->find($id)) {
                return $this->failNotFound('Criterio de evaluación no encontrado');
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $criterio = $model->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $criterio,
                'message' => 'Criterio de evaluación actualizado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al actualizar criterio de evaluación: ' . $e->getMessage(), 500);
        }
    }

    public function delete($id = null)
    {
        try {
            $model = new CriterioEvaluacionModel();

            if (!$model->find($id)) {
                return $this->failNotFound('Criterio de evaluación no encontrado');
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar criterio de evaluación', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Criterio de evaluación eliminado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar criterio de evaluación: ' . $e->getMessage(), 500);
        }
    }

    public function criteriosPorRA($idRa = null)
    {
        try {
            if (!$idRa) {
                return $this->fail('ID de resultado de aprendizaje requerido', 400);
            }

            $model = new CriterioEvaluacionModel();
            $criterios = $model->getCriteriosPorRA($idRa);

            return $this->respond([
                'status' => 'success',
                'data' => $criterios,
                'message' => 'Criterios de evaluación del resultado de aprendizaje obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener criterios de evaluación del resultado de aprendizaje: ' . $e->getMessage(), 500);
        }
    }

    public function criteriosPorModulo($idModulo = null)
    {
        try {
            if (!$idModulo) {
                return $this->fail('ID de módulo requerido', 400);
            }

            $model = new CriterioEvaluacionModel();
            $criterios = $model->getCriteriosPorModulo($idModulo);

            return $this->respond([
                'status' => 'success',
                'data' => $criterios,
                'message' => 'Criterios de evaluación del módulo obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener criterios de evaluación del módulo: ' . $e->getMessage(), 500);
        }
    }

    public function conRelaciones()
    {
        try {
            $model = new CriterioEvaluacionModel();
            $criterios = $model->getCriteriosConRelaciones();

            return $this->respond([
                'status' => 'success',
                'data' => $criterios,
                'message' => 'Criterios de evaluación con relaciones obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener criterios de evaluación con relaciones: ' . $e->getMessage(), 500);
        }
    }
}