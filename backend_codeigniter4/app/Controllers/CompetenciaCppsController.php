<?php

namespace App\Controllers;

use App\Models\CompetenciaCppsModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class CompetenciaCppsController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\CompetenciaCppsModel';
    protected $format = 'json';

    /**
     * Return an array of resource objects, themselves in array format
     *
     * @return mixed
     */
    public function index()
    {
        try {
            $model = model(CompetenciaCppsModel::class);
            $data = $model->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $data,
                'message' => 'Competencias CPPS obtenidas correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al obtener las competencias CPPS: ' . $e->getMessage()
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
            $model = model(CompetenciaCppsModel::class);
            $data = $model->find($id);

            if (!$data) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'Competencia CPPS no encontrada'
                ], 404);
            }

            return $this->respond([
                'status' => 'success',
                'data' => $data,
                'message' => 'Competencia CPPS obtenida correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al obtener la competencia CPPS: ' . $e->getMessage()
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
            $model = model(CompetenciaCppsModel::class);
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
                'message' => 'Competencia CPPS creada correctamente'
            ], 201);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al crear la competencia CPPS: ' . $e->getMessage()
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
            $model = model(CompetenciaCppsModel::class);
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
                    'message' => 'Competencia CPPS no encontrada'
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
                'message' => 'Competencia CPPS actualizada correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al actualizar la competencia CPPS: ' . $e->getMessage()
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
            $model = model(CompetenciaCppsModel::class);

            $existing = $model->find($id);
            if (!$existing) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'Competencia CPPS no encontrada'
                ], 404);
            }

            $result = $model->delete($id);

            if (!$result) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'Error al eliminar la competencia CPPS'
                ], 500);
            }

            return $this->respond([
                'status' => 'success',
                'data' => null,
                'message' => 'Competencia CPPS eliminada correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al eliminar la competencia CPPS: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Get competencies by cycle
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

            $model = model(CompetenciaCppsModel::class);
            $data = $model->getCompetenciasPorCiclo($idCiclo);

            return $this->respond([
                'status' => 'success',
                'data' => $data,
                'message' => 'Competencias CPPS del ciclo obtenidas correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al obtener las competencias CPPS por ciclo: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Get all competencies with their cycle information
     *
     * @return mixed
     */
    public function conCiclo()
    {
        try {
            $model = model(CompetenciaCppsModel::class);
            $data = $model->getCompetenciasConCiclo();

            return $this->respond([
                'status' => 'success',
                'data' => $data,
                'message' => 'Competencias CPPS con información del ciclo obtenidas correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al obtener las competencias CPPS con ciclo: ' . $e->getMessage()
            ], 500);
        }
    }
}