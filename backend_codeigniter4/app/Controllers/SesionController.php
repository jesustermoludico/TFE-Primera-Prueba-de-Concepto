<?php

namespace App\Controllers;

use App\Models\SesionModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class SesionController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\SesionModel';
    protected $format = 'json';

    /**
     * Recibe un array de sesiones para una SdA y las crea o actualiza (Upsert).
     * Ruta: POST /api/situaciones/{idSda}/sesiones
     *
     * @param int|null $idSda El ID de la SdA
     * @return \CodeIgniter\HTTP\ResponseInterface
     */
    public function guardarSesionesPorSda($idSda = null)
    {
        if ($idSda === null)
            return $this->fail('Debe proporcionar un ID de SdA.', 400);

        try {
            $data = $this->request->getJSON(true);


            if (empty($data['sesiones']) || !is_array($data['sesiones'])) {
                return $this->fail('El payload debe contener un array "sesiones".', 400);
            }

            $sesionesGuardadas = $this->model->guardarSesionesPorSda((int) $idSda, $data['sesiones']);

            $message = '';
            if ($data['sesiones'][0]['id_sesion'] !== null) {
                $message = 'Sesiones actualizadas correctamente';
            } else {
                $message = 'Sesiones creadas correctamente';
            }
            ;

            return $this->respondUpdated([
                'status' => 'success',
                'data' => $sesionesGuardadas,
                'message' => $message
            ]);
        } catch (\Throwable $e) { // atrapa también errores fatales de PHP
            return $this->fail('Error al guardar las sesiones: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Obtiene todas las sesiones de una SdA específica.
     * Ruta: GET /api/sesiones/sda/{idSda}
     */
    public function sesionesPorSda($idSda = null)
    {
        try {
            if (!$idSda) {
                return $this->fail('ID de SdA requerido', 400);
            }

            $model = new SesionModel();
            $sesiones = $model->where('id_sda', $idSda)
                ->orderBy('sesion_numero_sesion', 'ASC')
                ->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $sesiones,
                'message' => 'Sesiones obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener sesiones: ' . $e->getMessage(), 500);
        }
    }

   




    // --- MÉTODOS 'resource' ESTÁNDAR ---
    // (Necesarios porque definiste 'resource('sesiones')' en tus rutas)

    public function index()
    {
        return $this->fail('Acceso no permitido. Use /sesiones/sda/[idSda] para obtener sesiones.', 403);
    }

    public function show($id = null)
    {
        try {
            $model = new SesionModel();
            $sesion = $model->find($id);

            if (!$sesion) {
                return $this->failNotFound('Sesión no encontrada');
            }

            return $this->respond(['status' => 'success', 'data' => $sesion]);
        } catch (\Exception $e) {
            return $this->fail($e->getMessage(), 500);
        }
    }

    public function create()
    {
        try {
            $model = new SesionModel();
            $data = $this->request->getJSON(true);

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $sesion = $model->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $sesion,
                'message' => 'Sesión creada'
            ]);
        } catch (\Exception $e) {
            return $this->fail($e->getMessage(), 500);
        }
    }

    public function update($id = null)
    {
        try {
            $model = new SesionModel();
            $data = $this->request->getJSON(true);

            if (!$model->find($id)) {
                return $this->failNotFound('Sesión no encontrada');
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $sesion = $model->find($id);
            return $this->respond(['status' => 'success', 'data' => $sesion, 'message' => 'Sesión actualizada']);
        } catch (\Exception $e) {
            return $this->fail($e->getMessage(), 500);
        }
    }

    public function delete($id = null)
    {
        try {
            $model = new SesionModel();
            if (!$model->find($id)) {
                return $this->failNotFound('Sesión no encontrada');
            }
            $model->delete($id);
            return $this->respondDeleted(['status' => 'success', 'message' => 'Sesión eliminada']);
        } catch (\Exception $e) {
            return $this->fail($e->getMessage(), 500);
        }
    }
}