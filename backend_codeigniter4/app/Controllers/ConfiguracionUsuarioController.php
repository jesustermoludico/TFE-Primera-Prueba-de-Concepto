<?php

namespace App\Controllers;

use App\Models\ConfiguracionUsuarioModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class ConfiguracionUsuarioController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\ConfiguracionUsuarioModel';
    protected $format = 'json';

    public function index()
    {
        try {
            $model = new ConfiguracionUsuarioModel();
            $configuraciones = $model->select('id_configuracion, id_docente, config_tema, config_idioma, config_notificaciones, config_fecha_actualizacion')
                                    ->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $configuraciones,
                'message' => 'Configuraciones de usuario obtenidas correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener configuraciones de usuario: ' . $e->getMessage(), 500);
        }
    }

    public function show($id = null)
    {
        try {
            $model = new ConfiguracionUsuarioModel();
            $configuracion = $model->select('id_configuracion, id_docente, config_tema, config_idioma, config_notificaciones, config_fecha_actualizacion')
                                  ->find($id);

            if (!$configuracion) {
                return $this->failNotFound('Configuración de usuario no encontrada');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $configuracion,
                'message' => 'Configuración de usuario obtenida correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener configuración de usuario: ' . $e->getMessage(), 500);
        }
    }

    public function create()
    {
        try {
            $model = new ConfiguracionUsuarioModel();
            $data = $this->request->getPost();

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $configuracion = $model->select('id_configuracion, id_docente, config_tema, config_idioma, config_notificaciones, config_fecha_actualizacion')
                                  ->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $configuracion,
                'message' => 'Configuración de usuario creada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear configuración de usuario: ' . $e->getMessage(), 500);
        }
    }

    public function update($id = null)
    {
        try {
            $model = new ConfiguracionUsuarioModel();
            $data = $this->request->getPost();

            if (!$model->find($id)) {
                return $this->failNotFound('Configuración de usuario no encontrada');
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $configuracion = $model->select('id_configuracion, id_docente, config_tema, config_idioma, config_notificaciones, config_fecha_actualizacion')
                                  ->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $configuracion,
                'message' => 'Configuración de usuario actualizada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al actualizar configuración de usuario: ' . $e->getMessage(), 500);
        }
    }

    public function delete($id = null)
    {
        try {
            $model = new ConfiguracionUsuarioModel();

            if (!$model->find($id)) {
                return $this->failNotFound('Configuración de usuario no encontrada');
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar configuración de usuario', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Configuración de usuario eliminada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar configuración de usuario: ' . $e->getMessage(), 500);
        }
    }

    public function configuracionPorDocente($idDocente = null)
    {
        try {
            if (!$idDocente) {
                return $this->fail('ID de docente requerido', 400);
            }

            $model = new ConfiguracionUsuarioModel();
            $configuracion = $model->getConfiguracionPorDocente($idDocente);

            if (!$configuracion) {
                return $this->failNotFound('Configuración de usuario no encontrada para este docente');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $configuracion,
                'message' => 'Configuración del docente obtenida correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener configuración del docente: ' . $e->getMessage(), 500);
        }
    }

    public function crearConfiguracionDefecto()
    {
        try {
            $data = $this->request->getPost();
            $idDocente = $data['id_docente'] ?? null;

            if (!$idDocente) {
                return $this->fail('ID de docente requerido', 400);
            }

            $model = new ConfiguracionUsuarioModel();

            // Verificar si ya existe configuración para este docente
            $existente = $model->getConfiguracionPorDocente($idDocente);
            if ($existente) {
                return $this->fail('Ya existe configuración para este docente', 400);
            }

            $insertedId = $model->crearConfiguracionDefecto($idDocente);

            if (!$insertedId) {
                return $this->fail('Error al crear configuración por defecto', 500);
            }

            $configuracion = $model->select('id_configuracion, id_docente, config_tema, config_idioma, config_notificaciones, config_fecha_actualizacion')
                                  ->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $configuracion,
                'message' => 'Configuración por defecto creada correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear configuración por defecto: ' . $e->getMessage(), 500);
        }
    }
}