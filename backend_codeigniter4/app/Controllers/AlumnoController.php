<?php

namespace App\Controllers;

use App\Models\AlumnoModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class AlumnoController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\AlumnoModel';
    protected $format = 'json';

    public function index()
    {
        try {
            $model = new AlumnoModel();
            $alumnos = $model->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $alumnos,
                'message' => 'Alumnos obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener alumnos: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new AlumnoModel();
            $alumno = $model->find($id);

            if (!$alumno) {
                return $this->failNotFound('Alumno no encontrado');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $alumno,
                'message' => 'Alumno obtenido correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener alumno: ' . $e->getMessage(), 500);
        }
    }

    public function create()
    {
        try {
            $model = new AlumnoModel();
            $data = $this->request->getJSON(true);

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $alumno = $model->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $alumno,
                'message' => 'Alumno creado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear alumno: ' . $e->getMessage(), 500);
        }
    }

    public function update($id = null)
    {
        try {
            $model = new AlumnoModel();
            $data = $this->request->getJSON(true);

            if (!$model->find($id)) {
                return $this->failNotFound('Alumno no encontrado');
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $alumno = $model->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $alumno,
                'message' => 'Alumno actualizado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al actualizar alumno: ' . $e->getMessage(), 500);
        }
    }

    public function delete($id = null)
    {
        try {
            $model = new AlumnoModel();

            if (!$model->find($id)) {
                return $this->failNotFound('Alumno no encontrado');
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar alumno', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Alumno eliminado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar alumno: ' . $e->getMessage(), 500);
        }
    }

    public function alumnosPorCentro($idCentro = null)
    {
        try {
            if (!$idCentro) {
                return $this->fail('ID de centro requerido', 400);
            }

            $model = new AlumnoModel();
            $alumnos = $model->getAlumnosPorCentro($idCentro);

            return $this->respond([
                'status' => 'success',
                'data' => $alumnos,
                'message' => 'Alumnos del centro obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener alumnos del centro: ' . $e->getMessage(), 500);
        }
    }

    public function verificados()
    {
        try {
            $model = new AlumnoModel();
            $alumnos = $model->getAlumnosVerificados();

            return $this->respond([
                'status' => 'success',
                'data' => $alumnos,
                'message' => 'Alumnos verificados obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener alumnos verificados: ' . $e->getMessage(), 500);
        }
    }

    public function buscarPorEmail($email = null)
    {
        try {
            if (!$email) {
                return $this->fail('Email requerido', 400);
            }

            $model = new AlumnoModel();
            $alumno = $model->buscarPorEmail($email);

            if (!$alumno) {
                return $this->failNotFound('Alumno no encontrado');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $alumno,
                'message' => 'Alumno encontrado'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al buscar alumno: ' . $e->getMessage(), 500);
        }
    }
}