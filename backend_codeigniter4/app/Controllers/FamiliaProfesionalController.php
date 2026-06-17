<?php

namespace App\Controllers;

use App\Models\FamiliaProfesionalModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class FamiliaProfesionalController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\FamiliaProfesionalModel';
    protected $format = 'json';

    /**
     * Return an array of resource objects, themselves in array format
     *
     * @return mixed
     */
    public function index()
    {
        try {
            $model = model(FamiliaProfesionalModel::class);
            $data = $model->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $data,
                'message' => 'Familias profesionales obtenidas correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al obtener las familias profesionales: ' . $e->getMessage()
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
            $model = model(FamiliaProfesionalModel::class);
            $data = $model->find($id);

            if (!$data) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'Familia profesional no encontrada'
                ], 404);
            }

            return $this->respond([
                'status' => 'success',
                'data' => $data,
                'message' => 'Familia profesional obtenida correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al obtener la familia profesional: ' . $e->getMessage()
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
            $model = model(FamiliaProfesionalModel::class);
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
                'message' => 'Familia profesional creada correctamente'
            ], 201);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al crear la familia profesional: ' . $e->getMessage()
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
            $model = model(FamiliaProfesionalModel::class);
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
                    'message' => 'Familia profesional no encontrada'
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
                'message' => 'Familia profesional actualizada correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al actualizar la familia profesional: ' . $e->getMessage()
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
            $model = model(FamiliaProfesionalModel::class);

            $existing = $model->find($id);
            if (!$existing) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'Familia profesional no encontrada'
                ], 404);
            }

            $result = $model->delete($id);

            if (!$result) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'Error al eliminar la familia profesional'
                ], 500);
            }

            return $this->respond([
                'status' => 'success',
                'data' => null,
                'message' => 'Familia profesional eliminada correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al eliminar la familia profesional: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Search family by code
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

            $model = model(FamiliaProfesionalModel::class);
            $data = $model->buscarPorCodigo($codigo);

            if (!$data) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'Familia profesional no encontrada con el código: ' . $codigo
                ], 404);
            }

            return $this->respond([
                'status' => 'success',
                'data' => $data,
                'message' => 'Familia profesional obtenida correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al buscar la familia profesional por código: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Get families with their cycle count
     *
     * @return mixed
     */
    public function conCiclos()
    {
        try {
            $model = model(FamiliaProfesionalModel::class);
            $data = $model->getFamiliasConCiclos();

            return $this->respond([
                'status' => 'success',
                'data' => $data,
                'message' => 'Familias profesionales con ciclos obtenidas correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al obtener las familias profesionales con ciclos: ' . $e->getMessage()
            ], 500);
        }
    }
}