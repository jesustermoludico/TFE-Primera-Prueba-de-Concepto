<?php

namespace App\Controllers;

use App\Models\CursoAcademicoModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class CursoAcademicoController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\CursoAcademicoModel';
    protected $format = 'json';

    /**
     * Return an array of resource objects, themselves in array format
     *
     * @return mixed
     */
    public function index()
    {
        try {
            $model = model(CursoAcademicoModel::class);
            $data = $model->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $data,
                'message' => 'Cursos académicos obtenidos correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al obtener los cursos académicos: ' . $e->getMessage()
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
            $model = model(CursoAcademicoModel::class);
            $data = $model->find($id);

            if (!$data) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'Curso académico no encontrado'
                ], 404);
            }

            return $this->respond([
                'status' => 'success',
                'data' => $data,
                'message' => 'Curso académico obtenido correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al obtener el curso académico: ' . $e->getMessage()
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
            $model = model(CursoAcademicoModel::class);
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
                'message' => 'Curso académico creado correctamente'
            ], 201);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al crear el curso académico: ' . $e->getMessage()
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
            $model = model(CursoAcademicoModel::class);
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
                    'message' => 'Curso académico no encontrado'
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
                'message' => 'Curso académico actualizado correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al actualizar el curso académico: ' . $e->getMessage()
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
            $model = model(CursoAcademicoModel::class);

            $existing = $model->find($id);
            if (!$existing) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'Curso académico no encontrado'
                ], 404);
            }

            $result = $model->delete($id);

            if (!$result) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'Error al eliminar el curso académico'
                ], 500);
            }

            return $this->respond([
                'status' => 'success',
                'data' => null,
                'message' => 'Curso académico eliminado correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al eliminar el curso académico: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Get the active academic year
     *
     * @return mixed
     */
    public function activo()
    {
        try {
            $model = model(CursoAcademicoModel::class);
            $data = $model->getCursoActivo();

            if (!$data) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'No hay curso académico activo'
                ], 404);
            }

            return $this->respond([
                'status' => 'success',
                'data' => $data,
                'message' => 'Curso académico activo obtenido correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al obtener el curso académico activo: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Get academic years by year
     *
     * @param int $anio
     * @return mixed
     */
    public function porAnio($anio = null)
    {
        try {
            if (!$anio) {
                return $this->respond([
                    'status' => 'error',
                    'data' => null,
                    'message' => 'El año es requerido'
                ], 400);
            }

            $model = model(CursoAcademicoModel::class);
            $data = $model->getCursosPorAnio($anio);

            return $this->respond([
                'status' => 'success',
                'data' => $data,
                'message' => 'Cursos académicos obtenidos correctamente para el año ' . $anio
            ], 200);

        } catch (\Exception $e) {
            return $this->respond([
                'status' => 'error',
                'data' => null,
                'message' => 'Error al obtener los cursos académicos por año: ' . $e->getMessage()
            ], 500);
        }
    }
}