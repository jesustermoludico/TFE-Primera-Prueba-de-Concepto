<?php

namespace App\Controllers;

use App\Models\BloqueContenidosModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class BloqueContenidosController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\BloqueContenidosModel';
    protected $format = 'json';

    public function index()
    {
        try {
            $model = new BloqueContenidosModel();
            $bloques = $model->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $bloques,
                'message' => 'Bloques de contenidos obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener bloques de contenidos: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new BloqueContenidosModel();
            $bloque = $model->find($id);

            if (!$bloque) {
                return $this->failNotFound('Bloque de contenidos no encontrado');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $bloque,
                'message' => 'Bloque de contenidos obtenido correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener bloque de contenidos: ' . $e->getMessage(), 500);
        }
    }

    public function create()
    {
        try {
            $model = new BloqueContenidosModel();
            $data = $this->request->getJSON(true);

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $bloque = $model->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $bloque,
                'message' => 'Bloque de contenidos creado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear bloque de contenidos: ' . $e->getMessage(), 500);
        }
    }

    public function update($id = null)
    {
        try {
            $model = new BloqueContenidosModel();
            $data = $this->request->getJSON(true);

            if (!$model->find($id)) {
                return $this->failNotFound('Bloque de contenidos no encontrado');
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $bloque = $model->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $bloque,
                'message' => 'Bloque de contenidos actualizado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al actualizar bloque de contenidos: ' . $e->getMessage(), 500);
        }
    }

    public function delete($id = null)
    {
        try {
            $model = new BloqueContenidosModel();

            if (!$model->find($id)) {
                return $this->failNotFound('Bloque de contenidos no encontrado');
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar bloque de contenidos', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Bloque de contenidos eliminado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar bloque de contenidos: ' . $e->getMessage(), 500);
        }
    }

    public function bloquesPorModulo($idModulo = null)
    {
        try {
            if (!$idModulo) {
                return $this->fail('ID de módulo requerido', 400);
            }

            $model = new BloqueContenidosModel();
            $bloques = $model->getBloquesPorModulo($idModulo);

            return $this->respond([
                'status' => 'success',
                'data' => $bloques,
                'message' => 'Bloques de contenidos del módulo obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener bloques de contenidos del módulo: ' . $e->getMessage(), 500);
        }
    }

    public function conRelaciones()
    {
        try {
            $model = new BloqueContenidosModel();
            $bloques = $model->getBloquesConModulo();

            return $this->respond([
                'status' => 'success',
                'data' => $bloques,
                'message' => 'Bloques de contenidos con relaciones obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener bloques de contenidos con relaciones: ' . $e->getMessage(), 500);
        }
    }
}