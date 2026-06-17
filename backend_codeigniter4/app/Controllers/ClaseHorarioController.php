<?php

namespace App\Controllers;

use App\Models\ClaseHorarioModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class ClaseHorarioController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\ClaseHorarioModel';
    protected $format = 'json';

    public function index()
    {
        try {
            $model = new ClaseHorarioModel();
            $horarios = $model->select('id_clase_horario, id_docente, id_grupo, id_centro, horario_tipo, horario_titulo, horario_dia_semana, horario_hora_inicio, horario_hora_fin, horario_aula, horario_observaciones, horario_color_hex, horario_fecha_creacion')
                             ->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $horarios,
                'message' => 'Horarios de clase obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener horarios de clase: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new ClaseHorarioModel();
            $horario = $model->select('id_clase_horario, id_docente, id_grupo, id_centro, horario_tipo, horario_titulo, horario_dia_semana, horario_hora_inicio, horario_hora_fin, horario_aula, horario_observaciones, horario_color_hex, horario_fecha_creacion')
                            ->find($id);

            if (!$horario) {
                return $this->failNotFound('Horario de clase no encontrado');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $horario,
                'message' => 'Horario de clase obtenido correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener horario de clase: ' . $e->getMessage(), 500);
        }
    }

    public function create()
    {
        try {
            $model = new ClaseHorarioModel();
            $data = $this->request->getPost();

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $horario = $model->select('id_clase_horario, id_docente, id_grupo, id_centro, horario_tipo, horario_titulo, horario_dia_semana, horario_hora_inicio, horario_hora_fin, horario_aula, horario_observaciones, horario_color_hex, horario_fecha_creacion')
                            ->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $horario,
                'message' => 'Horario de clase creado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear horario de clase: ' . $e->getMessage(), 500);
        }
    }

    public function update($id = null)
    {
        try {
            $model = new ClaseHorarioModel();
            $data = $this->request->getPost();

            if (!$model->find($id)) {
                return $this->failNotFound('Horario de clase no encontrado');
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $horario = $model->select('id_clase_horario, id_docente, id_grupo, id_centro, horario_tipo, horario_titulo, horario_dia_semana, horario_hora_inicio, horario_hora_fin, horario_aula, horario_observaciones, horario_color_hex, horario_fecha_creacion')
                            ->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $horario,
                'message' => 'Horario de clase actualizado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al actualizar horario de clase: ' . $e->getMessage(), 500);
        }
    }

    public function delete($id = null)
    {
        try {
            $model = new ClaseHorarioModel();

            if (!$model->find($id)) {
                return $this->failNotFound('Horario de clase no encontrado');
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar horario de clase', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Horario de clase eliminado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar horario de clase: ' . $e->getMessage(), 500);
        }
    }

    public function horariosPorDocente($idDocente = null)
    {
        try {
            if (!$idDocente) {
                return $this->fail('ID de docente requerido', 400);
            }

            $model = new ClaseHorarioModel();
            $horarios = $model->getHorariosPorDocente($idDocente);

            return $this->respond([
                'status' => 'success',
                'data' => $horarios,
                'message' => 'Horarios del docente obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener horarios del docente: ' . $e->getMessage(), 500);
        }
    }

    public function horariosPorCentro($idCentro = null)
    {
        try {
            if (!$idCentro) {
                return $this->fail('ID de centro requerido', 400);
            }

            $model = new ClaseHorarioModel();
            $horarios = $model->getHorariosPorCentro($idCentro);

            return $this->respond([
                'status' => 'success',
                'data' => $horarios,
                'message' => 'Horarios del centro obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener horarios del centro: ' . $e->getMessage(), 500);
        }
    }

    public function horariosPorDia($diaSemana = null)
    {
        try {
            if (!$diaSemana) {
                return $this->fail('Día de la semana requerido', 400);
            }

            $model = new ClaseHorarioModel();
            $horarios = $model->getHorariosPorDia($diaSemana);

            return $this->respond([
                'status' => 'success',
                'data' => $horarios,
                'message' => 'Horarios del día obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener horarios del día: ' . $e->getMessage(), 500);
        }
    }
}