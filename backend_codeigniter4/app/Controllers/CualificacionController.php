<?php

namespace App\Controllers;

use App\Models\CualificacionModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class CualificacionController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\CualificacionModel';
    protected $format = 'json';

    /**
     * Return an array of resource objects, themselves in array format
     *
     * @return mixed
     */
    public function index()
    {
        try {
            $model = model(CualificacionModel::class);
            $data = $model->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $data,
                'message' => 'Cualificaciones obtenidas correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al obtener las cualificaciones: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Return the properties of a resource object
     *
     * @return mixed
     */
    public function show($id = null)
    {
        try {
            $model = model(CualificacionModel::class);
            $data = $model->find($id);

            if (!$data) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'Cualificación no encontrada'
                ], 404);
            }

            return $this->respond([
                'status' => 'success',
                'data' => $data,
                'message' => 'Cualificación obtenida correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al obtener la cualificación: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Create a new resource object, from "posted" parameters
     *
     * @return mixed
     */
    public function create()
    {
        try {
            $model = model(CualificacionModel::class);
            $data = $this->request->getJSON(true);

            if (!$data) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'No se recibieron datos válidos'
                ], 400);
            }

            $id = $model->insert($data);

            if (!$id) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'Error de validación',
                    'errors' => $model->errors()
                ], 400);
            }

            $createdData = $model->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $createdData,
                'message' => 'Cualificación creada correctamente'
            ], 201);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al crear la cualificación: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Add or update a model resource, from "posted" properties
     *
     * @return mixed
     */
    public function update($id = null)
    {
        try {
            $model = model(CualificacionModel::class);
            $data = $this->request->getJSON(true);

            if (!$data) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'No se recibieron datos válidos'
                ], 400);
            }

            $existing = $model->find($id);
            if (!$existing) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'Cualificación no encontrada'
                ], 404);
            }

            $result = $model->update($id, $data);

            if (!$result) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'Error de validación',
                    'errors' => $model->errors()
                ], 400);
            }

            $updatedData = $model->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $updatedData,
                'message' => 'Cualificación actualizada correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al actualizar la cualificación: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Delete the designated resource object from the model
     *
     * @return mixed
     */
    public function delete($id = null)
    {
        try {
            $model = model(CualificacionModel::class);

            $existing = $model->find($id);
            if (!$existing) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'Cualificación no encontrada'
                ], 404);
            }

            $result = $model->delete($id);

            if (!$result) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'Error al eliminar la cualificación'
                ], 500);
            }

            return $this->respond([
                'status' => 'success',
                'data' => null,
                'message' => 'Cualificación eliminada correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al eliminar la cualificación: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Get qualifications by cycle
     *
     * @param int $idCiclo
     * @return mixed
     */
    public function porCiclo($idCiclo = null)
    {
        try {
            if (!$idCiclo) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'El ID del ciclo es requerido'
                ], 400);
            }

            $model = model(CualificacionModel::class);
            $data = $model->getCualificacionesPorCiclo($idCiclo);

            return $this->respond([
                'status' => 'success',
                'data' => $data,
                'message' => 'Cualificaciones del ciclo obtenidas correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al obtener las cualificaciones por ciclo: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Get qualifications by type
     *
     * @param string $tipo
     * @return mixed
     */
    public function porTipo($tipo = null)
    {
        try {
            if (!$tipo) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'El tipo de cualificación es requerido'
                ], 400);
            }

            if (!in_array($tipo, ['completa', 'incompleta'])) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'El tipo debe ser "completa" o "incompleta"'
                ], 400);
            }

            $model = model(CualificacionModel::class);
            $data = $model->getCualificacionesPorTipo($tipo);

            return $this->respond([
                'status' => 'success',
                'data' => $data,
                'message' => 'Cualificaciones de tipo ' . $tipo . ' obtenidas correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al obtener las cualificaciones por tipo: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Get all qualifications with their cycle information
     *
     * @return mixed
     */
    public function conCiclo()
    {
        try {
            $model = model(CualificacionModel::class);
            $data = $model->getCualificacionesConCiclo();

            return $this->respond([
                'status' => 'success',
                'data' => $data,
                'message' => 'Cualificaciones con información del ciclo obtenidas correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al obtener las cualificaciones con ciclo: ' . $e->getMessage()
            ], 500);
        }
    }
}