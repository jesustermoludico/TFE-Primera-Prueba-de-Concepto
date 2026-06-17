<?php

namespace App\Controllers;

use App\Models\GrupoModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class GrupoController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\GrupoModel';
    protected $format = 'json';

    public function index()
    {
        try {
            $model = new GrupoModel();
            $grupos = $model->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $grupos,
                'message' => 'Grupos obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener grupos: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new GrupoModel();
            $grupo = $model->find($id);

            if (!$grupo) {
                return $this->failNotFound('Grupo no encontrado');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $grupo,
                'message' => 'Grupo obtenido correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener grupo: ' . $e->getMessage(), 500);
        }
    }

    public function create()
    {
        try {
            $model = new GrupoModel();
            $data = $this->request->getPost();

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $grupo = $model->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $grupo,
                'message' => 'Grupo creado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear grupo: ' . $e->getMessage(), 500);
        }
    }

    public function update($id = null)
    {
        try {
            $model = new GrupoModel();
            $data = $this->request->getPost();

            if (!$model->find($id)) {
                return $this->failNotFound('Grupo no encontrado');
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $grupo = $model->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $grupo,
                'message' => 'Grupo actualizado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al actualizar grupo: ' . $e->getMessage(), 500);
        }
    }

    public function delete($id = null)
    {
        try {
            $model = new GrupoModel();

            if (!$model->find($id)) {
                return $this->failNotFound('Grupo no encontrado');
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar grupo', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Grupo eliminado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar grupo: ' . $e->getMessage(), 500);
        }
    }

    // Métodos específicos basados en los métodos del modelo
    public function gruposPorDocente($idDocente = null)
    {
        try {
            if (!$idDocente) {
                return $this->fail('ID de docente requerido', 400);
            }

            $model = new GrupoModel();
            $grupos = $model->getGruposPorDocente($idDocente);

            return $this->respond([
                'status' => 'success',
                'data' => $grupos,
                'message' => 'Grupos del docente obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener grupos del docente: ' . $e->getMessage(), 500);
        }
    }

    public function gruposPorModulo($idModulo = null)
    {
        try {
            if (!$idModulo) {
                return $this->fail('ID de módulo requerido', 400);
            }

            $model = new GrupoModel();
            $grupos = $model->getGruposPorModulo($idModulo);

            return $this->respond([
                'status' => 'success',
                'data' => $grupos,
                'message' => 'Grupos del módulo obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener grupos del módulo: ' . $e->getMessage(), 500);
        }
    }

    public function gruposPorCurso($idCurso = null)
    {
        try {
            if (!$idCurso) {
                return $this->fail('ID de curso requerido', 400);
            }

            $model = new GrupoModel();
            $grupos = $model->getGruposPorCurso($idCurso);

            return $this->respond([
                'status' => 'success',
                'data' => $grupos,
                'message' => 'Grupos del curso obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener grupos del curso: ' . $e->getMessage(), 500);
        }
    }
}