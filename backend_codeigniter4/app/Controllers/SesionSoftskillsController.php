<?php

namespace App\Controllers;

use App\Models\SesionSoftskillsModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class SesionSoftskillsController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\SesionSoftskillsModel';
    protected $format = 'json';

    public function index()
    {
        try {
            $model = new SesionSoftskillsModel();
            $relaciones = $model->select('id_sesion_softskills, id_sesion, id_softskills_items')
                               ->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $relaciones,
                'message' => 'Relaciones sesión-softskills obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener relaciones sesión-softskills: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new SesionSoftskillsModel();
            $relacion = $model->select('id_sesion_softskills, id_sesion, id_softskills_items')
                             ->find($id);

            if (!$relacion) {
                return $this->failNotFound('Relación sesión-softskills no encontrada');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $relacion,
                'message' => 'Relación sesión-softskills obtenida correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener relación sesión-softskills: ' . $e->getMessage(), 500);
        }
    }

    public function create()
    {
        try {
            $model = new SesionSoftskillsModel();
            $data = $this->request->getPost();

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $relacion = $model->select('id_sesion_softskills, id_sesion, id_softskills_items')
                             ->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $relacion,
                'message' => 'Relación sesión-softskills creada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear relación sesión-softskills: ' . $e->getMessage(), 500);
        }
    }

    public function update($id = null)
    {
        try {
            $model = new SesionSoftskillsModel();
            $data = $this->request->getPost();

            if (!$model->find($id)) {
                return $this->failNotFound('Relación sesión-softskills no encontrada');
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $relacion = $model->select('id_sesion_softskills, id_sesion, id_softskills_items')
                             ->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $relacion,
                'message' => 'Relación sesión-softskills actualizada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al actualizar relación sesión-softskills: ' . $e->getMessage(), 500);
        }
    }

    public function delete($id = null)
    {
        try {
            $model = new SesionSoftskillsModel();

            if (!$model->find($id)) {
                return $this->failNotFound('Relación sesión-softskills no encontrada');
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar relación sesión-softskills', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Relación sesión-softskills eliminada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar relación sesión-softskills: ' . $e->getMessage(), 500);
        }
    }

    public function softskillsPorSesion($idSesion = null)
    {
        try {
            if (!$idSesion) {
                return $this->fail('ID de sesión requerido', 400);
            }

            $model = new SesionSoftskillsModel();
            $softskills = $model->getSoftskillsPorSesion($idSesion);

            return $this->respond([
                'status' => 'success',
                'data' => $softskills,
                'message' => 'Softskills de la sesión obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener softskills de la sesión: ' . $e->getMessage(), 500);
        }
    }

    public function sesionesPorSoftskill($idSoftskillItem = null)
    {
        try {
            if (!$idSoftskillItem) {
                return $this->fail('ID de softskill item requerido', 400);
            }

            $model = new SesionSoftskillsModel();
            $sesiones = $model->getSesionesPorSoftskill($idSoftskillItem);

            return $this->respond([
                'status' => 'success',
                'data' => $sesiones,
                'message' => 'Sesiones del softskill obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener sesiones del softskill: ' . $e->getMessage(), 500);
        }
    }
}