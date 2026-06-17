<?php

namespace App\Controllers;

use App\Models\SdaMetodologiaModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class SdaMetodologiaController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\SdaMetodologiaModel';
    protected $format = 'json';

    public function index()
    {
        try {
            $model = new SdaMetodologiaModel();
            $relaciones = $model->select('id_sda_metodologia, id_sda, id_metodologia, sda_metodologia_notas_personalizacion, sda_metodologia_recursos_especificos, sda_metodologia_tic_utilizadas, sda_metodologia_trabajo_individual, sda_metodologia_trabajo_parejas, sda_metodologia_trabajo_grupo_medio, sda_metodologia_trabajo_grupo_grande')
                               ->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $relaciones,
                'message' => 'Relaciones SDA-metodología obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener relaciones SDA-metodología: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new SdaMetodologiaModel();
            $relacion = $model->select('id_sda_metodologia, id_sda, id_metodologia, sda_metodologia_notas_personalizacion, sda_metodologia_recursos_especificos, sda_metodologia_tic_utilizadas, sda_metodologia_trabajo_individual, sda_metodologia_trabajo_parejas, sda_metodologia_trabajo_grupo_medio, sda_metodologia_trabajo_grupo_grande')
                             ->find($id);

            if (!$relacion) {
                return $this->failNotFound('Relación SDA-metodología no encontrada');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $relacion,
                'message' => 'Relación SDA-metodología obtenida correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener relación SDA-metodología: ' . $e->getMessage(), 500);
        }
    }

    public function create()
    {
        try {
            $model = new SdaMetodologiaModel();
            $data = $this->request->getPost();

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $relacion = $model->select('id_sda_metodologia, id_sda, id_metodologia, sda_metodologia_notas_personalizacion, sda_metodologia_recursos_especificos, sda_metodologia_tic_utilizadas, sda_metodologia_trabajo_individual, sda_metodologia_trabajo_parejas, sda_metodologia_trabajo_grupo_medio, sda_metodologia_trabajo_grupo_grande')
                             ->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $relacion,
                'message' => 'Relación SDA-metodología creada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear relación SDA-metodología: ' . $e->getMessage(), 500);
        }
    }

    public function update($id = null)
    {
        try {
            $model = new SdaMetodologiaModel();
            $data = $this->request->getPost();

            if (!$model->find($id)) {
                return $this->failNotFound('Relación SDA-metodología no encontrada');
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $relacion = $model->select('id_sda_metodologia, id_sda, id_metodologia, sda_metodologia_notas_personalizacion, sda_metodologia_recursos_especificos, sda_metodologia_tic_utilizadas, sda_metodologia_trabajo_individual, sda_metodologia_trabajo_parejas, sda_metodologia_trabajo_grupo_medio, sda_metodologia_trabajo_grupo_grande')
                             ->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $relacion,
                'message' => 'Relación SDA-metodología actualizada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al actualizar relación SDA-metodología: ' . $e->getMessage(), 500);
        }
    }

    public function delete($id = null)
    {
        try {
            $model = new SdaMetodologiaModel();

            if (!$model->find($id)) {
                return $this->failNotFound('Relación SDA-metodología no encontrada');
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar relación SDA-metodología', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Relación SDA-metodología eliminada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar relación SDA-metodología: ' . $e->getMessage(), 500);
        }
    }

    public function metodologiasPorSda($idSda = null)
    {
        try {
            if (!$idSda) {
                return $this->fail('ID de situación de aprendizaje requerido', 400);
            }

            $model = new SdaMetodologiaModel();
            $metodologias = $model->getMetodologiasPorSda($idSda);

            return $this->respond([
                'status' => 'success',
                'data' => $metodologias,
                'message' => 'Metodologías de la SDA obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener metodologías de la SDA: ' . $e->getMessage(), 500);
        }
    }

    public function sdasPorMetodologia($idMetodologia = null)
    {
        try {
            if (!$idMetodologia) {
                return $this->fail('ID de metodología requerido', 400);
            }

            $model = new SdaMetodologiaModel();
            $sdas = $model->getSdasPorMetodologia($idMetodologia);

            return $this->respond([
                'status' => 'success',
                'data' => $sdas,
                'message' => 'SDAs de la metodología obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener SDAs de la metodología: ' . $e->getMessage(), 500);
        }
    }
}