<?php

namespace App\Controllers;

use App\Models\ModuloDocenteModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class ModuloDocenteController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\ModuloDocenteModel';
    protected $format = 'json';

    public function index()
    {
        try {
            $model = new ModuloDocenteModel();
            $asignaciones = $model->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $asignaciones,
                'message' => 'Asignaciones obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener asignaciones: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new ModuloDocenteModel();
            $asignacion = $model->find($id);

            if (!$asignacion) {
                return $this->failNotFound('Asignación no encontrada');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $asignacion,
                'message' => 'Asignación obtenida correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener asignación: ' . $e->getMessage(), 500);
        }
    }

    public function create()
    {
        try {
            $model = new ModuloDocenteModel();
            $data = $this->request->getPost();

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $asignacion = $model->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $asignacion,
                'message' => 'Asignación creada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear asignación: ' . $e->getMessage(), 500);
        }
    }

    public function update($id = null)
    {
        try {
            $model = new ModuloDocenteModel();
            $data = $this->request->getPost();

            if (!$model->find($id)) {
                return $this->failNotFound('Asignación no encontrada');
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $asignacion = $model->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $asignacion,
                'message' => 'Asignación actualizada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al actualizar asignación: ' . $e->getMessage(), 500);
        }
    }

    public function delete($id = null)
    {
        try {
            $model = new ModuloDocenteModel();

            if (!$model->find($id)) {
                return $this->failNotFound('Asignación no encontrada');
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar asignación', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Asignación eliminada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar asignación: ' . $e->getMessage(), 500);
        }
    }

    // Métodos específicos basados en los métodos del modelo
    public function asignacionesPorDocente($idDocente = null)
    {
        try {
            if (!$idDocente) {
                return $this->fail('ID de docente requerido', 400);
            }

            $model = new ModuloDocenteModel();
            $asignaciones = $model->getAsignacionesPorDocente($idDocente);

            return $this->respond([
                'status' => 'success',
                'data' => $asignaciones,
                'message' => 'Asignaciones del docente obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener asignaciones del docente: ' . $e->getMessage(), 500);
        }
    }

    public function asignacionesPorModulo($idModulo = null)
    {
        try {
            if (!$idModulo) {
                return $this->fail('ID de módulo requerido', 400);
            }

            $model = new ModuloDocenteModel();
            $asignaciones = $model->getAsignacionesPorModulo($idModulo);

            return $this->respond([
                'status' => 'success',
                'data' => $asignaciones,
                'message' => 'Asignaciones del módulo obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener asignaciones del módulo: ' . $e->getMessage(), 500);
        }
    }

    public function asignacionesPorCurso($idCurso = null)
    {
        try {
            if (!$idCurso) {
                return $this->fail('ID de curso requerido', 400);
            }

            $model = new ModuloDocenteModel();
            $asignaciones = $model->getAsignacionesPorCurso($idCurso);

            return $this->respond([
                'status' => 'success',
                'data' => $asignaciones,
                'message' => 'Asignaciones del curso obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener asignaciones del curso: ' . $e->getMessage(), 500);
        }
    }
}