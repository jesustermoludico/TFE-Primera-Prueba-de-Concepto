<?php

namespace App\Controllers;

use App\Models\DocenteModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class DocenteController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\DocenteModel';
    protected $format    = 'json';

    /**
     * GET /api/docentes
     * Listado de todos los docentes.
     */
    public function index()
    {
        try {
            $model = new DocenteModel();
            $docentes = $model
                ->select('id_docente, id_centro, docente_nombre, docente_apellidos, docente_email, docente_telefono, docente_activo, docente_rol, docente_fecha_creacion, docente_fecha_actualizacion')
                ->findAll();

            return $this->respond([
                'status'  => 'success',
                'data'    => $docentes,
                'message' => 'Docentes obtenidos correctamente',
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener docentes: ' . $e->getMessage(), 500);
        }
    }

    /**
     * GET /api/docentes/{id}
     * Detalle de un docente.
     */
    public function show($id = null)
    {
        try {
            $model = new DocenteModel();
            $docente = $model
                ->select('id_docente, id_centro, docente_nombre, docente_apellidos, docente_email, docente_telefono, docente_activo, docente_rol, docente_fecha_creacion, docente_fecha_actualizacion')
                ->find($id);

            if (!$docente) {
                return $this->failNotFound('Docente no encontrado');
            }

            return $this->respond([
                'status'  => 'success',
                'data'    => $docente,
                'message' => 'Docente obtenido correctamente',
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener docente: ' . $e->getMessage(), 500);
        }
    }

    /**
     * POST /api/docentes
     * Creación de un nuevo docente.
     */
    public function create()
    {
        try {
            $model = new DocenteModel();

            // Intentar JSON, luego POST normal, luego raw input
            $data = $this->request->getJSON(true);
            if (empty($data)) {
                $data = $this->request->getPost();
            }
            if (empty($data)) {
                $data = $this->request->getRawInput();
            }

            if (empty($data)) {
                return $this->failValidationErrors('No se han recibido datos para crear el docente.');
            }

            // Permitir también alias "password" desde el front:
            if (isset($data['password']) && !isset($data['docente_password_hash'])) {
                $data['docente_password_hash'] = $data['password'];
                unset($data['password']);
            }

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $docente = $model
                ->select('id_docente, id_centro, docente_nombre, docente_apellidos, docente_email, docente_telefono, docente_activo, docente_rol, docente_fecha_creacion, docente_fecha_actualizacion')
                ->find($insertedId);

            return $this->respondCreated([
                'status'  => 'success',
                'data'    => $docente,
                'message' => 'Docente creado correctamente',
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear docente: ' . $e->getMessage(), 500);
        }
    }

    /**
     * PUT/PATCH /api/docentes/{id}
     * Actualización de un docente.
     */
    public function update($id = null)
    {
        try {
            $model = new DocenteModel();

            if ($id === null) {
                return $this->failValidationErrors('Debe proporcionar un ID de docente.');
            }

            // Intentar JSON, luego PUT form-data, luego raw input
            $data = $this->request->getJSON(true);
            if (empty($data)) {
                $data = $this->request->getRawInput(); // para PUT/PATCH form-urlencoded
            }

            if (empty($data)) {
                return $this->failValidationErrors('No se han enviado datos para actualizar.');
            }

            $docente = $model->find($id);
            if (!$docente) {
                return $this->failNotFound('Docente no encontrado');
            }

            // Alias "password" → docente_password_hash (texto plano)
            if (isset($data['password']) && !isset($data['docente_password_hash'])) {
                $data['docente_password_hash'] = $data['password'];
                unset($data['password']);
            }

            // 1) Si el email es el mismo, no lo enviamos al update (para no disparar is_unique)
            if (isset($data['docente_email']) && $data['docente_email'] === $docente['docente_email']) {
                unset($data['docente_email']);
            }

            // 2) Si el email cambia, inyectamos una regla que ignore este ID
            if (isset($data['docente_email'])) {
                $rules = $model->getValidationRules();
                $rules['docente_email'] = 'required|valid_email|max_length[150]|is_unique[DOCENTE.docente_email,id_docente,' . $id . ']';
                $model->setValidationRules($rules);
            }

            // 3) Evitar re-hashear/guardar password vacío
            if (array_key_exists('docente_password_hash', $data) &&
                ($data['docente_password_hash'] === '' || $data['docente_password_hash'] === null)
            ) {
                unset($data['docente_password_hash']);
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $updated = $model
                ->select('id_docente, id_centro, docente_nombre, docente_apellidos, docente_email, docente_telefono, docente_activo, docente_rol, docente_fecha_creacion, docente_fecha_actualizacion')
                ->find($id);

            return $this->respond([
                'status'  => 'success',
                'data'    => $updated,
                'message' => 'Docente actualizado correctamente',
            ]);
        } catch (\Throwable $e) {
            return $this->fail('Error al actualizar docente: ' . $e->getMessage(), 500);
        }
    }

    /**
     * DELETE /api/docentes/{id}
     * Eliminación de un docente.
     */
    public function delete($id = null)
    {
        try {
            $model = new DocenteModel();

            if ($id === null) {
                return $this->failValidationErrors('Debe proporcionar un ID de docente.');
            }

            if (!$model->find($id)) {
                return $this->failNotFound('Docente no encontrado');
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar docente', 500);
            }

            return $this->respondDeleted([
                'status'  => 'success',
                'message' => 'Docente eliminado correctamente',
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar docente: ' . $e->getMessage(), 500);
        }
    }

    /**
     * GET /api/docentes/centro/{idCentro}
     * Lista de docentes de un centro.
     */
    public function docentesPorCentro($idCentro = null)
    {
        try {
            if (!$idCentro) {
                return $this->fail('ID de centro requerido', 400);
            }

            $model    = new DocenteModel();
            $docentes = $model->getDocentesPorCentro($idCentro);

            // Evitar exponer el hash de la contraseña
            foreach ($docentes as &$d) {
                if (isset($d['docente_password_hash'])) {
                    unset($d['docente_password_hash']);
                }
            }

            return $this->respond([
                'status'  => 'success',
                'data'    => $docentes,
                'message' => 'Docentes del centro obtenidos correctamente',
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener docentes del centro: ' . $e->getMessage(), 500);
        }
    }

    /**
     * POST /api/docentes/login
     * Autenticación de docente.
     *
     * Payload esperado:
     * {
     *   "email": "docente@centro.com",
     *   "password": "xxxxxx"
     * }
     */
    public function login()
    {
        try {
            // Intentar primero JSON
            $data = $this->request->getJSON(true);

            // Si no viene JSON, probamos POST normal (form-urlencoded / multipart)
            if (empty($data)) {
                $data = $this->request->getPost();
            }

            // Como último recurso, rawInput (por si llega como PUT/POST sin tipo)
            if (empty($data)) {
                $data = $this->request->getRawInput();
            }

            $email    = $data['email']    ?? null;
            $password = $data['password'] ?? null;

            if (!$email || !$password) {
                return $this->fail('Email y contraseña son requeridos', 400);
            }

            $model   = new DocenteModel();
            $docente = $model->verificarPassword($email, $password);

            if (!$docente) {
                return $this->fail('Credenciales inválidas', 401);
            }

            if (empty($docente['docente_activo'])) {
                return $this->fail('Cuenta desactivada', 403);
            }

            // Remover password del response
            unset($docente['docente_password_hash']);

            return $this->respond([
                'status'  => 'success',
                'data'    => $docente,
                'message' => 'Login exitoso',
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error en login: ' . $e->getMessage(), 500);
        }
    }

    /**
     * POST /api/docentes/recuperar-password
     * Recuperación de contraseña.
     *
     * Payload:
     * {
     *   "email": "docente@centro.com"
     * }
     */
    public function recuperarPassword()
    {
        try {
            // Igual que en login: JSON, luego POST, luego raw
            $data = $this->request->getJSON(true);
            if (empty($data)) {
                $data = $this->request->getPost();
            }
            if (empty($data)) {
                $data = $this->request->getRawInput();
            }

            $email = $data['email'] ?? null;

            if (!$email) {
                return $this->fail('El campo email es obligatorio', 400);
            }

            $model        = new DocenteModel();
            $tempPassword = $model->generarPasswordTemporal($email);

            if ($tempPassword === null) {
                // Puedes cambiar el mensaje si quieres evitar enumeración de emails
                return $this->failNotFound('No existe ningún docente con ese email.');
            }

            return $this->respond([
                'status'        => 'success',
                'temp_password' => $tempPassword,
                'message'       => 'Se ha generado una contraseña temporal. (Implementa el envío por email en el cliente o en un servicio aparte).',
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al recuperar la contraseña: ' . $e->getMessage(), 500);
        }
    }
}
