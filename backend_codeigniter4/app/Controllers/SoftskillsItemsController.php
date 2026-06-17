<?php

namespace App\Controllers;

use App\Models\SoftskillsItemsModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class SoftskillsItemsController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\SoftskillsItemsModel';
    protected $format = 'json';

    public function index()
    {
        try {
            $model = new SoftskillsItemsModel();
            $items = $model->select('id_softskills_items, id_categoria, sk_item_titulo, sk_item_descripcion')
                          ->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $items,
                'message' => 'Items de softskills obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener items de softskills: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new SoftskillsItemsModel();
            $item = $model->select('id_softskills_items, id_categoria, sk_item_titulo, sk_item_descripcion')
                         ->find($id);

            if (!$item) {
                return $this->failNotFound('Item de softskills no encontrado');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $item,
                'message' => 'Item de softskills obtenido correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener item de softskills: ' . $e->getMessage(), 500);
        }
    }

    public function create()
    {
        try {
            $model = new SoftskillsItemsModel();
            $data = $this->request->getPost();

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $item = $model->select('id_softskills_items, id_categoria, sk_item_titulo, sk_item_descripcion')
                         ->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $item,
                'message' => 'Item de softskills creado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear item de softskills: ' . $e->getMessage(), 500);
        }
    }

    public function update($id = null)
    {
        try {
            $model = new SoftskillsItemsModel();
            $data = $this->request->getPost();

            if (!$model->find($id)) {
                return $this->failNotFound('Item de softskills no encontrado');
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $item = $model->select('id_softskills_items, id_categoria, sk_item_titulo, sk_item_descripcion')
                         ->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $item,
                'message' => 'Item de softskills actualizado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al actualizar item de softskills: ' . $e->getMessage(), 500);
        }
    }

    public function delete($id = null)
    {
        try {
            $model = new SoftskillsItemsModel();

            if (!$model->find($id)) {
                return $this->failNotFound('Item de softskills no encontrado');
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar item de softskills', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Item de softskills eliminado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar item de softskills: ' . $e->getMessage(), 500);
        }
    }

    public function itemsPorCategoria($idCategoria = null)
    {
        try {
            if (!$idCategoria) {
                return $this->fail('ID de categoría requerido', 400);
            }

            $model = new SoftskillsItemsModel();
            $items = $model->getItemsPorCategoria($idCategoria);

            return $this->respond([
                'status' => 'success',
                'data' => $items,
                'message' => 'Items de la categoría obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener items de la categoría: ' . $e->getMessage(), 500);
        }
    }

    public function itemsConCategoria()
    {
        try {
            $model = new SoftskillsItemsModel();
            $items = $model->getItemsConCategoria();

            return $this->respond([
                'status' => 'success',
                'data' => $items,
                'message' => 'Items con información de categoría obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener items con información de categoría: ' . $e->getMessage(), 500);
        }
    }
}