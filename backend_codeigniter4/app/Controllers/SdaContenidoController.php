<?php

namespace App\Controllers;

use App\Models\SdaContenidoModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class SdaContenidoController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\SdaContenidoModel';
    protected $format = 'json';

    public function index()
    {
        try {
            $model = new SdaContenidoModel();
            $relaciones = $model->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $relaciones,
                'message' => 'Relaciones SDA-Contenido obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener relaciones: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new SdaContenidoModel();
            $relacion = $model->find($id);

            if (!$relacion) {
                return $this->failNotFound('Relación no encontrada');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $relacion,
                'message' => 'Relación obtenida correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener relación: ' . $e->getMessage(), 500);
        }
    }

    public function create()
    {
        try {
            $model = new SdaContenidoModel();
            $data = $this->request->getPost();

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $relacion = $model->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $relacion,
                'message' => 'Relación creada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear relación: ' . $e->getMessage(), 500);
        }
    }

    public function update($id = null)
    {
        try {
            $model = new SdaContenidoModel();
            $data = $this->request->getPost();

            if (!$model->find($id)) {
                return $this->failNotFound('Relación no encontrada');
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $relacion = $model->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $relacion,
                'message' => 'Relación actualizada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al actualizar relación: ' . $e->getMessage(), 500);
        }
    }

    public function delete($id = null)
    {
        try {
            $model = new SdaContenidoModel();

            if (!$model->find($id)) {
                return $this->failNotFound('Relación no encontrada');
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar relación', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Relación eliminada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar relación: ' . $e->getMessage(), 500);
        }
    }

    // Métodos específicos basados en los métodos del modelo
    public function contenidosPorSda($idSda = null)
    {
        try {
            if (!$idSda) {
                return $this->fail('ID de SDA requerido', 400);
            }

            $model = new SdaContenidoModel();
            $contenidos = $model->getContenidosPorSda($idSda);

            return $this->respond([
                'status' => 'success',
                'data' => $contenidos,
                'message' => 'Contenidos de la SDA obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener contenidos de la SDA: ' . $e->getMessage(), 500);
        }
    }

    public function sdasPorContenido($idElemento = null)
    {
        try {
            if (!$idElemento) {
                return $this->fail('ID de elemento requerido', 400);
            }

            $model = new SdaContenidoModel();
            $sdas = $model->getSdasPorContenido($idElemento);

            return $this->respond([
                'status' => 'success',
                'data' => $sdas,
                'message' => 'SDAs del contenido obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener SDAs del contenido: ' . $e->getMessage(), 500);
        }
    }
}