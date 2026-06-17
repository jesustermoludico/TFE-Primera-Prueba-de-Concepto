<?php

namespace App\Controllers;

use App\Models\DiarioClaseModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class DiarioClaseController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\DiarioClaseModel';
    protected $format = 'json';

    public function index()
    {
        try {
            $model = new DiarioClaseModel();
            $diarios = $model->select('id_diario, id_clase_horario, id_sesion, diario_fecha, diario_descripcion, diario_observaciones, diario_fecha_creacion')
                            ->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $diarios,
                'message' => 'Diarios de clase obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener diarios de clase: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new DiarioClaseModel();
            $diario = $model->select('id_diario, id_clase_horario, id_sesion, diario_fecha, diario_descripcion, diario_observaciones, diario_fecha_creacion')
                           ->find($id);

            if (!$diario) {
                return $this->failNotFound('Diario de clase no encontrado');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $diario,
                'message' => 'Diario de clase obtenido correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener diario de clase: ' . $e->getMessage(), 500);
        }
    }

    public function create()
    {
        try {
            $model = new DiarioClaseModel();
            $data = $this->request->getPost();

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $diario = $model->select('id_diario, id_clase_horario, id_sesion, diario_fecha, diario_descripcion, diario_observaciones, diario_fecha_creacion')
                           ->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $diario,
                'message' => 'Diario de clase creado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear diario de clase: ' . $e->getMessage(), 500);
        }
    }

    public function update($id = null)
    {
        try {
            $model = new DiarioClaseModel();
            $data = $this->request->getPost();

            if (!$model->find($id)) {
                return $this->failNotFound('Diario de clase no encontrado');
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $diario = $model->select('id_diario, id_clase_horario, id_sesion, diario_fecha, diario_descripcion, diario_observaciones, diario_fecha_creacion')
                           ->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $diario,
                'message' => 'Diario de clase actualizado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al actualizar diario de clase: ' . $e->getMessage(), 500);
        }
    }

    public function delete($id = null)
    {
        try {
            $model = new DiarioClaseModel();

            if (!$model->find($id)) {
                return $this->failNotFound('Diario de clase no encontrado');
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar diario de clase', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Diario de clase eliminado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar diario de clase: ' . $e->getMessage(), 500);
        }
    }

    public function diariosPorDocente($idDocente = null)
    {
        try {
            if (!$idDocente) {
                return $this->fail('ID de docente requerido', 400);
            }

            $model = new DiarioClaseModel();
            $diarios = $model->getDiariosPorDocente($idDocente);

            return $this->respond([
                'status' => 'success',
                'data' => $diarios,
                'message' => 'Diarios del docente obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener diarios del docente: ' . $e->getMessage(), 500);
        }
    }

    public function diariosPorFecha($fecha = null)
    {
        try {
            if (!$fecha) {
                return $this->fail('Fecha requerida', 400);
            }

            $model = new DiarioClaseModel();
            $diarios = $model->getDiariosPorFecha($fecha);

            return $this->respond([
                'status' => 'success',
                'data' => $diarios,
                'message' => 'Diarios de la fecha obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener diarios de la fecha: ' . $e->getMessage(), 500);
        }
    }

    public function diariosPorSesion($idSesion = null)
    {
        try {
            if (!$idSesion) {
                return $this->fail('ID de sesión requerido', 400);
            }

            $model = new DiarioClaseModel();
            $diarios = $model->getDiariosPorSesion($idSesion);

            return $this->respond([
                'status' => 'success',
                'data' => $diarios,
                'message' => 'Diarios de la sesión obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener diarios de la sesión: ' . $e->getMessage(), 500);
        }
    }
}