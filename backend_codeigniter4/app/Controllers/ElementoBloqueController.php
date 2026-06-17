<?php

namespace App\Controllers;

use App\Models\ElementoBloqueModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class ElementoBloqueController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\ElementoBloqueModel';
    protected $format = 'json';

    public function index()
    {
        try {
            $model = new ElementoBloqueModel();
            $elementos = $model->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $elementos,
                'message' => 'Elementos de bloque obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener elementos de bloque: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new ElementoBloqueModel();
            $elemento = $model->find($id);

            if (!$elemento) {
                return $this->failNotFound('Elemento de bloque no encontrado');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $elemento,
                'message' => 'Elemento de bloque obtenido correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener elemento de bloque: ' . $e->getMessage(), 500);
        }
    }

    public function create()
    {
        try {
            $model = new ElementoBloqueModel();
            $data = $this->request->getJSON(true);

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $elemento = $model->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $elemento,
                'message' => 'Elemento de bloque creado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear elemento de bloque: ' . $e->getMessage(), 500);
        }
    }

    public function update($id = null)
    {
        try {
            $model = new ElementoBloqueModel();
            $data = $this->request->getJSON(true);

            if (!$model->find($id)) {
                return $this->failNotFound('Elemento de bloque no encontrado');
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $elemento = $model->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $elemento,
                'message' => 'Elemento de bloque actualizado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al actualizar elemento de bloque: ' . $e->getMessage(), 500);
        }
    }

    public function delete($id = null)
    {
        try {
            $model = new ElementoBloqueModel();

            if (!$model->find($id)) {
                return $this->failNotFound('Elemento de bloque no encontrado');
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar elemento de bloque', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Elemento de bloque eliminado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar elemento de bloque: ' . $e->getMessage(), 500);
        }
    }

    public function elementosPorBloque($idBloque = null)
    {
        try {
            if (!$idBloque) {
                return $this->fail('ID de bloque requerido', 400);
            }

            $model = new ElementoBloqueModel();
            $elementos = $model->getElementosPorBloque($idBloque);

            return $this->respond([
                'status' => 'success',
                'data' => $elementos,
                'message' => 'Elementos del bloque obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener elementos del bloque: ' . $e->getMessage(), 500);
        }
    }

    public function elementosPorModulo($idModulo = null)
    {
        try {
            if (!$idModulo) {
                return $this->fail('ID de módulo requerido', 400);
            }

            $model = new ElementoBloqueModel();
            $elementos = $model->getElementosPorModulo($idModulo);

            return $this->respond([
                'status' => 'success',
                'data' => $elementos,
                'message' => 'Elementos del módulo obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener elementos del módulo: ' . $e->getMessage(), 500);
        }
    }

    public function conRelaciones()
    {
        try {
            $model = new ElementoBloqueModel();
            $elementos = $model->getElementosConRelaciones();

            return $this->respond([
                'status' => 'success',
                'data' => $elementos,
                'message' => 'Elementos con relaciones obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener elementos con relaciones: ' . $e->getMessage(), 500);
        }
    }
}