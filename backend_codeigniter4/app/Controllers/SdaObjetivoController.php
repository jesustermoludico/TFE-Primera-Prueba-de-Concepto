<?php

namespace App\Controllers;

use App\Models\SdaObjetivoModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class SdaObjetivoController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\SdaObjetivoModel';
    protected $format = 'json';

    public function index()
    {
        try {
            $model = new SdaObjetivoModel();
            $relaciones = $model->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $relaciones,
                'message' => 'Relaciones SDA-Objetivo obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener relaciones: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new SdaObjetivoModel();
            $relacion = $model->find($id);

            if (!$relacion) {
                return $this->failNotFound('Relación no encontrada');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $relacion,
                'message' => 'Relación obtenida correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener relación: ' . $e->getMessage(), 500);
        }
    }

    public function create()
    {
        try {
            $model = new SdaObjetivoModel();
            $data = $this->request->getPost();

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $relacion = $model->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $relacion,
                'message' => 'Relación creada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear relación: ' . $e->getMessage(), 500);
        }
    }

    public function update($id = null)
    {
        try {
            $model = new SdaObjetivoModel();
            $data = $this->request->getPost();

            if (!$model->find($id)) {
                return $this->failNotFound('Relación no encontrada');
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $relacion = $model->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $relacion,
                'message' => 'Relación actualizada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al actualizar relación: ' . $e->getMessage(), 500);
        }
    }

    public function delete($id = null)
    {
        try {
            $model = new SdaObjetivoModel();

            if (!$model->find($id)) {
                return $this->failNotFound('Relación no encontrada');
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar relación', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Relación eliminada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar relación: ' . $e->getMessage(), 500);
        }
    }

    // Métodos específicos basados en los métodos del modelo
    public function objetivosPorSda($idSda = null)
    {
        try {
            if (!$idSda) {
                return $this->fail('ID de SDA requerido', 400);
            }

            $model = new SdaObjetivoModel();
            $objetivos = $model->getObjetivosPorSda($idSda);

            return $this->respond([
                'status' => 'success',
                'data' => $objetivos,
                'message' => 'Objetivos de la SDA obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener objetivos de la SDA: ' . $e->getMessage(), 500);
        }
    }

    public function sdasPorObjetivo($idObjetivo = null)
    {
        try {
            if (!$idObjetivo) {
                return $this->fail('ID de objetivo requerido', 400);
            }

            $model = new SdaObjetivoModel();
            $sdas = $model->getSdasPorObjetivo($idObjetivo);

            return $this->respond([
                'status' => 'success',
                'data' => $sdas,
                'message' => 'SDAs del objetivo obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener SDAs del objetivo: ' . $e->getMessage(), 500);
        }
    }
}