<?php

namespace App\Controllers;

use App\Models\CategoriaSoftskillsModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class CategoriaSoftskillsController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\CategoriaSoftskillsModel';
    protected $format = 'json';

    public function index()
    {
        try {
            $model = new CategoriaSoftskillsModel();
            $categorias = $model->select('id_categoria, sk_cat_nombre, sk_cat_descripcion')
                               ->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $categorias,
                'message' => 'Categorías de softskills obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener categorías de softskills: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new CategoriaSoftskillsModel();
            $categoria = $model->select('id_categoria, sk_cat_nombre, sk_cat_descripcion')
                              ->find($id);

            if (!$categoria) {
                return $this->failNotFound('Categoría de softskills no encontrada');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $categoria,
                'message' => 'Categoría de softskills obtenida correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener categoría de softskills: ' . $e->getMessage(), 500);
        }
    }

    public function create()
    {
        try {
            $model = new CategoriaSoftskillsModel();
            $data = $this->request->getPost();

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $categoria = $model->select('id_categoria, sk_cat_nombre, sk_cat_descripcion')
                              ->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $categoria,
                'message' => 'Categoría de softskills creada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear categoría de softskills: ' . $e->getMessage(), 500);
        }
    }

    public function update($id = null)
    {
        try {
            $model = new CategoriaSoftskillsModel();
            $data = $this->request->getPost();

            if (!$model->find($id)) {
                return $this->failNotFound('Categoría de softskills no encontrada');
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $categoria = $model->select('id_categoria, sk_cat_nombre, sk_cat_descripcion')
                              ->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $categoria,
                'message' => 'Categoría de softskills actualizada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al actualizar categoría de softskills: ' . $e->getMessage(), 500);
        }
    }

    public function delete($id = null)
    {
        try {
            $model = new CategoriaSoftskillsModel();

            if (!$model->find($id)) {
                return $this->failNotFound('Categoría de softskills no encontrada');
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar categoría de softskills', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Categoría de softskills eliminada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar categoría de softskills: ' . $e->getMessage(), 500);
        }
    }

    public function categoriasConItems()
    {
        try {
            $model = new CategoriaSoftskillsModel();
            $categorias = $model->getCategoriasConItems();

            return $this->respond([
                'status' => 'success',
                'data' => $categorias,
                'message' => 'Categorías con información de items obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener categorías con información de items: ' . $e->getMessage(), 500);
        }
    }
}