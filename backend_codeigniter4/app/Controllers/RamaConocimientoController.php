<?php

namespace App\Controllers;

use App\Models\RamaConocimientoModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class RamaConocimientoController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\RamaConocimientoModel';
    protected $format = 'json';

    /**
     * Return an array of resource objects, themselves in array format
     *
     * @return mixed
     */
    public function index()
    {
        try {
            $model = model(RamaConocimientoModel::class);
            $data = $model->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $data,
                'message' => 'Ramas de conocimiento obtenidas correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al obtener las ramas de conocimiento: ' . $e->getMessage()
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
            $model = model(RamaConocimientoModel::class);
            $data = $model->find($id);

            if (!$data) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'Rama de conocimiento no encontrada'
                ], 404);
            }

            return $this->respond([
                'status' => 'success',
                'data' => $data,
                'message' => 'Rama de conocimiento obtenida correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al obtener la rama de conocimiento: ' . $e->getMessage()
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
            $model = model(RamaConocimientoModel::class);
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
                'message' => 'Rama de conocimiento creada correctamente'
            ], 201);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al crear la rama de conocimiento: ' . $e->getMessage()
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
            $model = model(RamaConocimientoModel::class);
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
                    'message' => 'Rama de conocimiento no encontrada'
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
                'message' => 'Rama de conocimiento actualizada correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al actualizar la rama de conocimiento: ' . $e->getMessage()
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
            $model = model(RamaConocimientoModel::class);

            $existing = $model->find($id);
            if (!$existing) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'Rama de conocimiento no encontrada'
                ], 404);
            }

            $result = $model->delete($id);

            if (!$result) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'Error al eliminar la rama de conocimiento'
                ], 500);
            }

            return $this->respond([
                'status' => 'success',
                'data' => null,
                'message' => 'Rama de conocimiento eliminada correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al eliminar la rama de conocimiento: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Search branch by code
     *
     * @param string $codigo
     * @return mixed
     */
    public function porCodigo($codigo = null)
    {
        try {
            if (!$codigo) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'El código es requerido'
                ], 400);
            }

            $model = model(RamaConocimientoModel::class);
            $data = $model->buscarPorCodigo($codigo);

            if (!$data) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'Rama de conocimiento no encontrada con el código: ' . $codigo
                ], 404);
            }

            return $this->respond([
                'status' => 'success',
                'data' => $data,
                'message' => 'Rama de conocimiento obtenida correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al buscar la rama de conocimiento por código: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Get knowledge branches with their cycle count
     *
     * @return mixed
     */
    public function conCiclos()
    {
        try {
            $model = model(RamaConocimientoModel::class);
            $data = $model->getRamasConCiclos();

            return $this->respond([
                'status' => 'success',
                'data' => $data,
                'message' => 'Ramas de conocimiento con ciclos obtenidas correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al obtener las ramas de conocimiento con ciclos: ' . $e->getMessage()
            ], 500);
        }
    }
}