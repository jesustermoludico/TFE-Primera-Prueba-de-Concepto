<?php

namespace App\Controllers;

use App\Models\ObjetivoGeneralModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class ObjetivoGeneralController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\ObjetivoGeneralModel';
    protected $format = 'json';

    public function index()
    {
        try {
            $model = new ObjetivoGeneralModel();
            $objetivos = $model->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $objetivos,
                'message' => 'Objetivos generales obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener objetivos generales: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new ObjetivoGeneralModel();
            $objetivo = $model->find($id);

            if (!$objetivo) {
                return $this->failNotFound('Objetivo general no encontrado');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $objetivo,
                'message' => 'Objetivo general obtenido correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener objetivo general: ' . $e->getMessage(), 500);
        }
    }

    public function create()
    {
        try {
            $model = new ObjetivoGeneralModel();
            $data = $this->request->getJSON(true);

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $objetivo = $model->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $objetivo,
                'message' => 'Objetivo general creado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear objetivo general: ' . $e->getMessage(), 500);
        }
    }

    public function update($id = null)
    {
        try {
            $model = new ObjetivoGeneralModel();
            $data = $this->request->getJSON(true);

            if (!$model->find($id)) {
                return $this->failNotFound('Objetivo general no encontrado');
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $objetivo = $model->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $objetivo,
                'message' => 'Objetivo general actualizado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al actualizar objetivo general: ' . $e->getMessage(), 500);
        }
    }

    public function delete($id = null)
    {
        try {
            $model = new ObjetivoGeneralModel();

            if (!$model->find($id)) {
                return $this->failNotFound('Objetivo general no encontrado');
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar objetivo general', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Objetivo general eliminado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar objetivo general: ' . $e->getMessage(), 500);
        }
    }

    public function objetivosPorCiclo($idCiclo = null)
    {
        try {
            if (!$idCiclo) {
                return $this->fail('ID de ciclo requerido', 400);
            }

            $model = new ObjetivoGeneralModel();
            $objetivos = $model->getObjetivosPorCiclo($idCiclo);

            return $this->respond([
                'status' => 'success',
                'data' => $objetivos,
                'message' => 'Objetivos generales del ciclo obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener objetivos generales del ciclo: ' . $e->getMessage(), 500);
        }
    }

    public function conRelaciones()
    {
        try {
            $model = new ObjetivoGeneralModel();
            $objetivos = $model->getObjetivosConCiclo();

            return $this->respond([
                'status' => 'success',
                'data' => $objetivos,
                'message' => 'Objetivos generales con relaciones obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener objetivos generales con relaciones: ' . $e->getMessage(), 500);
        }
    }
}