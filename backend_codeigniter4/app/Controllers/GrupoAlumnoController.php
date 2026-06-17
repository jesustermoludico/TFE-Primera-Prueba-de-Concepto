<?php

namespace App\Controllers;

use App\Models\GrupoAlumnoModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class GrupoAlumnoController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\GrupoAlumnoModel';
    protected $format = 'json';

    public function index()
    {
        try {
            $model = new GrupoAlumnoModel();
            $asignaciones = $model->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $asignaciones,
                'message' => 'Asignaciones de grupos y alumnos obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener asignaciones: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new GrupoAlumnoModel();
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
            $model = new GrupoAlumnoModel();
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
            $model = new GrupoAlumnoModel();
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
            $model = new GrupoAlumnoModel();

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
    public function alumnosPorGrupo($idGrupo = null)
    {
        try {
            if (!$idGrupo) {
                return $this->fail('ID de grupo requerido', 400);
            }

            $model = new GrupoAlumnoModel();
            $alumnos = $model->getAlumnosPorGrupo($idGrupo);

            return $this->respond([
                'status' => 'success',
                'data' => $alumnos,
                'message' => 'Alumnos del grupo obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener alumnos del grupo: ' . $e->getMessage(), 500);
        }
    }

    public function gruposPorAlumno($idAlumno = null)
    {
        try {
            if (!$idAlumno) {
                return $this->fail('ID de alumno requerido', 400);
            }

            $model = new GrupoAlumnoModel();
            $grupos = $model->getGruposPorAlumno($idAlumno);

            return $this->respond([
                'status' => 'success',
                'data' => $grupos,
                'message' => 'Grupos del alumno obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener grupos del alumno: ' . $e->getMessage(), 500);
        }
    }
}