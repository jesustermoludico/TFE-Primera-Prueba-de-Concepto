<?php

namespace App\Controllers;

use App\Models\MetodologiaModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class MetodologiaController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\MetodologiaModel';
    protected $format = 'json';

    public function index()
    {
        try {
            $model = new MetodologiaModel();
            $metodologias = $model->select('id_metodologia, metodologia_titulo, metodologia_descripcion, metodologia_sugerencias_implementacion, metodologia_consejos, metodologia_categoria, metodologia_activa, metodologia_fecha_creacion')
                                 ->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $metodologias,
                'message' => 'Metodologías obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener metodologías: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new MetodologiaModel();
            $metodologia = $model->select('id_metodologia, metodologia_titulo, metodologia_descripcion, metodologia_sugerencias_implementacion, metodologia_consejos, metodologia_categoria, metodologia_activa, metodologia_fecha_creacion')
                                ->find($id);

            if (!$metodologia) {
                return $this->failNotFound('Metodología no encontrada');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $metodologia,
                'message' => 'Metodología obtenida correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener metodología: ' . $e->getMessage(), 500);
        }
    }

    public function create()
    {
        try {
            $model = new MetodologiaModel();
            $data = $this->request->getPost();

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $metodologia = $model->select('id_metodologia, metodologia_titulo, metodologia_descripcion, metodologia_sugerencias_implementacion, metodologia_consejos, metodologia_categoria, metodologia_activa, metodologia_fecha_creacion')
                                ->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $metodologia,
                'message' => 'Metodología creada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear metodología: ' . $e->getMessage(), 500);
        }
    }

    public function update($id = null)
    {
        try {
            $model = new MetodologiaModel();
            $data = $this->request->getPost();

            if (!$model->find($id)) {
                return $this->failNotFound('Metodología no encontrada');
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $metodologia = $model->select('id_metodologia, metodologia_titulo, metodologia_descripcion, metodologia_sugerencias_implementacion, metodologia_consejos, metodologia_categoria, metodologia_activa, metodologia_fecha_creacion')
                                ->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $metodologia,
                'message' => 'Metodología actualizada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al actualizar metodología: ' . $e->getMessage(), 500);
        }
    }

    public function delete($id = null)
    {
        try {
            $model = new MetodologiaModel();

            if (!$model->find($id)) {
                return $this->failNotFound('Metodología no encontrada');
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar metodología', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Metodología eliminada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar metodología: ' . $e->getMessage(), 500);
        }
    }

    public function metodologiasActivas()
    {
        try {
            $model = new MetodologiaModel();
            $metodologias = $model->getMetodologiasActivas();

            return $this->respond([
                'status' => 'success',
                'data' => $metodologias,
                'message' => 'Metodologías activas obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener metodologías activas: ' . $e->getMessage(), 500);
        }
    }

    public function metodologiasPorCategoria($categoria = null)
    {
        try {
            if (!$categoria) {
                return $this->fail('Categoría requerida', 400);
            }

            $model = new MetodologiaModel();
            $metodologias = $model->getMetodologiasPorCategoria($categoria);

            return $this->respond([
                'status' => 'success',
                'data' => $metodologias,
                'message' => 'Metodologías de la categoría obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener metodologías de la categoría: ' . $e->getMessage(), 500);
        }
    }
}