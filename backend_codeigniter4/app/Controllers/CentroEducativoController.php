<?php

namespace App\Controllers;

use App\Models\CentroEducativoModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class CentroEducativoController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\CentroEducativoModel';
    protected $format = 'json';

    public function index()
    {
        try {
            $model = new CentroEducativoModel();
            $centros = $model->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $centros,
                'message' => 'Centros educativos obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener centros educativos: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new CentroEducativoModel();
            $centro = $model->find($id);

            if (!$centro) {
                return $this->failNotFound('Centro educativo no encontrado');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $centro,
                'message' => 'Centro educativo obtenido correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener centro educativo: ' . $e->getMessage(), 500);
        }
    }

    public function create()
    {
        try {
            $model = new CentroEducativoModel();
            $data = $this->request->getJSON(true);
            //$data = $this->request->getPost();

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $centro = $model->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $centro,
                'message' => 'Centro educativo creado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear centro educativo: ' . $e->getMessage(), 500);
        }
    }

    public function update($id = null)
    {
        try {
            $model = new CentroEducativoModel();
            $data = $this->request->getJSON(true);
            //$data = $this->request->getPost();
        

            if (!$model->find($id)) {
                return $this->failNotFound('Centro educativo no encontrado');
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $centro = $model->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $centro,
                'message' => 'Centro educativo actualizado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al actualizar centro educativo: ' . $e->getMessage(), 500);
        }
    }

    public function delete($id = null)
    {
        try {
            $model = new CentroEducativoModel();

            if (!$model->find($id)) {
                return $this->failNotFound('Centro educativo no encontrado');
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar centro educativo', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Centro educativo eliminado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar centro educativo: ' . $e->getMessage(), 500);
        }
    }

    public function activos()
    {
        try {
            $model = new CentroEducativoModel();
            $centros = $model->getCentrosActivos();

            return $this->respond([
                'status' => 'success',
                'data' => $centros,
                'message' => 'Centros educativos activos obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener centros activos: ' . $e->getMessage(), 500);
        }
    }

    public function buscarPorCodigo($codigo = null)
    {
        try {
            if (!$codigo) {
                return $this->fail('Código de centro requerido', 400);
            }

            $model = new CentroEducativoModel();
            $centro = $model->buscarPorCodigo($codigo);

            if (!$centro) {
                return $this->failNotFound('Centro educativo no encontrado');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $centro,
                'message' => 'Centro educativo encontrado'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al buscar centro: ' . $e->getMessage(), 500);
        }
    }
}