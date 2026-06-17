<?php

namespace App\Controllers;

use App\Models\AlumnoModuloModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class AlumnoModuloController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\AlumnoModuloModel';
    protected $format = 'json';

    public function index()
    {
        try {
            $model = new AlumnoModuloModel();
            $matriculas = $model->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $matriculas,
                'message' => 'Matrículas obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener matrículas: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new AlumnoModuloModel();
            $matricula = $model->find($id);

            if (!$matricula) {
                return $this->failNotFound('Matrícula no encontrada');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $matricula,
                'message' => 'Matrícula obtenida correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener matrícula: ' . $e->getMessage(), 500);
        }
    }

    public function create()
    {
        try {
            $model = new AlumnoModuloModel();
            $data = $this->request->getPost();

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $matricula = $model->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $matricula,
                'message' => 'Matrícula creada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear matrícula: ' . $e->getMessage(), 500);
        }
    }

    public function update($id = null)
    {
        try {
            $model = new AlumnoModuloModel();
            $data = $this->request->getPost();

            if (!$model->find($id)) {
                return $this->failNotFound('Matrícula no encontrada');
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $matricula = $model->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $matricula,
                'message' => 'Matrícula actualizada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al actualizar matrícula: ' . $e->getMessage(), 500);
        }
    }

    public function delete($id = null)
    {
        try {
            $model = new AlumnoModuloModel();

            if (!$model->find($id)) {
                return $this->failNotFound('Matrícula no encontrada');
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar matrícula', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Matrícula eliminada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar matrícula: ' . $e->getMessage(), 500);
        }
    }

    // Métodos específicos basados en los métodos del modelo
    public function matriculasPorAlumno($idAlumno = null)
    {
        try {
            if (!$idAlumno) {
                return $this->fail('ID de alumno requerido', 400);
            }

            $model = new AlumnoModuloModel();
            $matriculas = $model->getMatriculasPorAlumno($idAlumno);

            return $this->respond([
                'status' => 'success',
                'data' => $matriculas,
                'message' => 'Matrículas del alumno obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener matrículas del alumno: ' . $e->getMessage(), 500);
        }
    }

    public function matriculasPorModulo($idModulo = null)
    {
        try {
            if (!$idModulo) {
                return $this->fail('ID de módulo requerido', 400);
            }

            $model = new AlumnoModuloModel();
            $matriculas = $model->getMatriculasPorModulo($idModulo);

            return $this->respond([
                'status' => 'success',
                'data' => $matriculas,
                'message' => 'Matrículas del módulo obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener matrículas del módulo: ' . $e->getMessage(), 500);
        }
    }

    public function matriculasPorCurso($idCurso = null)
    {
        try {
            if (!$idCurso) {
                return $this->fail('ID de curso requerido', 400);
            }

            $model = new AlumnoModuloModel();
            $matriculas = $model->getMatriculasPorCurso($idCurso);

            return $this->respond([
                'status' => 'success',
                'data' => $matriculas,
                'message' => 'Matrículas del curso obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener matrículas del curso: ' . $e->getMessage(), 500);
        }
    }
}