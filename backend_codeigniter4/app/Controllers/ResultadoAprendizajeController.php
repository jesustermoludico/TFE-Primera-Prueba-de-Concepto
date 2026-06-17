<?php

namespace App\Controllers;

use App\Models\ResultadoAprendizajeModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class ResultadoAprendizajeController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\ResultadoAprendizajeModel';
    protected $format = 'json';

    public function index()
    {
        try {
            $model = new ResultadoAprendizajeModel();
            $resultados = $model->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $resultados,
                'message' => 'Resultados de aprendizaje obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener resultados de aprendizaje: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new ResultadoAprendizajeModel();
            $resultado = $model->find($id);

            if (!$resultado) {
                return $this->failNotFound('Resultado de aprendizaje no encontrado');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $resultado,
                'message' => 'Resultado de aprendizaje obtenido correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener resultado de aprendizaje: ' . $e->getMessage(), 500);
        }
    }

    public function create()
    {
        try {
            $model = new ResultadoAprendizajeModel();
            $data = $this->request->getJSON(true);

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $resultado = $model->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $resultado,
                'message' => 'Resultado de aprendizaje creado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear resultado de aprendizaje: ' . $e->getMessage(), 500);
        }
    }

    public function update($id = null)
    {
        try {
            $model = new ResultadoAprendizajeModel();
            $data = $this->request->getJSON(true);

            if (!$model->find($id)) {
                return $this->failNotFound('Resultado de aprendizaje no encontrado');
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $resultado = $model->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $resultado,
                'message' => 'Resultado de aprendizaje actualizado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al actualizar resultado de aprendizaje: ' . $e->getMessage(), 500);
        }
    }

    public function delete($id = null)
    {
        try {
            $model = new ResultadoAprendizajeModel();

            if (!$model->find($id)) {
                return $this->failNotFound('Resultado de aprendizaje no encontrado');
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar resultado de aprendizaje', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Resultado de aprendizaje eliminado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar resultado de aprendizaje: ' . $e->getMessage(), 500);
        }
    }

    public function resultadosPorModulo($idModulo = null)
    {
        try {
            if (!$idModulo) {
                return $this->fail('ID de módulo requerido', 400);
            }

            $model = new ResultadoAprendizajeModel();
            $resultados = $model->getResultadosPorModulo($idModulo);

            return $this->respond([
                'status' => 'success',
                'data' => $resultados,
                'message' => 'Resultados de aprendizaje del módulo obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener resultados de aprendizaje del módulo: ' . $e->getMessage(), 500);
        }
    }

    public function conRelaciones()
    {
        try {
            $model = new ResultadoAprendizajeModel();
            $resultados = $model->getResultadosConModulo();

            return $this->respond([
                'status' => 'success',
                'data' => $resultados,
                'message' => 'Resultados de aprendizaje con relaciones obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener resultados de aprendizaje con relaciones: ' . $e->getMessage(), 500);
        }
    }
}