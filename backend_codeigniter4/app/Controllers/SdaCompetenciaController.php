<?php

namespace App\Controllers;

use App\Models\SdaCompetenciaModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class SdaCompetenciaController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\SdaCompetenciaModel';
    protected $format = 'json';

    public function index()
    {
        try {
            $model = new SdaCompetenciaModel();
            $relaciones = $model->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $relaciones,
                'message' => 'Relaciones SDA-Competencia obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener relaciones: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new SdaCompetenciaModel();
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
            $model = new SdaCompetenciaModel();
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
            $model = new SdaCompetenciaModel();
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
            $model = new SdaCompetenciaModel();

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
    public function competenciasPorSda($idSda = null)
    {
        try {
            if (!$idSda) {
                return $this->fail('ID de SDA requerido', 400);
            }

            $model = new SdaCompetenciaModel();
            $competencias = $model->getCompetenciasPorSda($idSda);

            return $this->respond([
                'status' => 'success',
                'data' => $competencias,
                'message' => 'Competencias de la SDA obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener competencias de la SDA: ' . $e->getMessage(), 500);
        }
    }

    public function sdasPorCompetencia($idCompetencia = null)
    {
        try {
            if (!$idCompetencia) {
                return $this->fail('ID de competencia requerido', 400);
            }

            $model = new SdaCompetenciaModel();
            $sdas = $model->getSdasPorCompetencia($idCompetencia);

            return $this->respond([
                'status' => 'success',
                'data' => $sdas,
                'message' => 'SDAs de la competencia obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener SDAs de la competencia: ' . $e->getMessage(), 500);
        }
    }
}