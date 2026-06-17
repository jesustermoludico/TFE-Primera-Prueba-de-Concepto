<?php

namespace App\Controllers;

use App\Models\SituacionAprendizajeModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class SituacionAprendizajeController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\SituacionAprendizajeModel';
    protected $format = 'json';

    /**
     * Valida que id_modulo e id_docente sean válidos (>0).
     */
    private function validateModuloDocente(int $idModulo, int $idDocente)
    {
        $errors = [];

        if ($idModulo <= 0) {
            $errors['id_modulo'] = 'id_modulo es requerido y debe ser un entero positivo';
        }
        if ($idDocente <= 0) {
            $errors['id_docente'] = 'id_docente es requerido y debe ser un entero positivo';
        }

        if (!empty($errors)) {
            return $this->failValidationErrors($errors);
        }

        return null;
    }

    /**
     * Valida que, si el JSON trae id_modulo / id_docente, coincidan con la URL.
     * Siempre sobreescribimos al final con los de la URL por seguridad.
     */
    private function syncIdsFromUrlToPayload(array &$data, int $idModulo, int $idDocente)
    {
        if (isset($data['id_modulo']) && (int) $data['id_modulo'] !== $idModulo) {
            throw new \InvalidArgumentException('El id_modulo del body no coincide con el de la URL');
        }

        if (isset($data['id_docente']) && (int) $data['id_docente'] !== $idDocente) {
            throw new \InvalidArgumentException('El id_docente del body no coincide con el de la URL');
        }

        // Fuerza ownership desde backend
        $data['id_modulo'] = $idModulo;
        $data['id_docente'] = $idDocente;
    }

    // ============================================================
    // LISTADO GENERAL (SdA de un docente en un módulo)
    // GET /api/situaciones/modulo/{id_modulo}/docente/{id_docente}
    // ============================================================
    public function index($idModulo = null, $idDocente = null)
    {
        try {
            $idModulo = (int) $idModulo;
            $idDocente = (int) $idDocente;

            if ($resp = $this->validateModuloDocente($idModulo, $idDocente)) {
                return $resp;
            }

            $model = new SituacionAprendizajeModel();
            $situaciones = $model->getSituacionesPorModulo($idModulo, $idDocente);

            return $this->respond([
                'status' => 'success',
                'data' => $situaciones,
                'message' => 'Situaciones de aprendizaje obtenidas correctamente'
            ]);
        } catch (\Throwable $e) {
            return $this->fail('Error al obtener situaciones de aprendizaje: ' . $e->getMessage(), 500);
        }
    }

    // ============================================================
    // DETALLE DE UNA SdA
    // GET /api/situaciones/sda/{id_sda}
    // ============================================================
    public function show($idSda = null)
    {
        try {
            $idSda = (int) $idSda;

            if ($idSda <= 0) {
                return $this->failValidationErrors('Parámetro id_sda inválido');
            }

            $model = new SituacionAprendizajeModel();
            $detalle = $model->getSdaCompletaPorId($idSda);

            if (!$detalle) {
                return $this->failNotFound('Situación de aprendizaje no encontrada');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $detalle,
                'message' => 'Situación de aprendizaje obtenida correctamente'
            ]);
        } catch (\Throwable $e) {
            return $this->fail('Error al obtener situación de aprendizaje: ' . $e->getMessage(), 500);
        }
    }



    // ============================================================
    // UPSERT (INSERT o UPDATE según venga id_sda en el body)
    // POST /api/situaciones/modulo/{id_modulo}/docente/{id_docente}
    // ============================================================
    public function upsert()
    {
        try {
            $model = new SituacionAprendizajeModel();
            $payload = $this->request->getJSON(true) ?? [];

            // ----------------------------------------------------
            // 1. Extraer y validar id_docente e id_modulo del JSON
            // ----------------------------------------------------
            $idDocente = isset($payload['id_docente']) ? (int) $payload['id_docente'] : 0;
            $idModulo = isset($payload['id_modulo']) ? (int) $payload['id_modulo'] : 0;

            $errors = [];
            if ($idDocente <= 0) {
                $errors['id_docente'] = 'id_docente es requerido y debe ser un entero positivo';
            }
            if ($idModulo <= 0) {
                $errors['id_modulo'] = 'id_modulo es requerido y debe ser un entero positivo';
            }
            if (!empty($errors)) {
                return $this->failValidationErrors($errors);
            }

            // ----------------------------------------------------
            // 2. Detectar si es INSERT o UPDATE según id_sda
            // ----------------------------------------------------
            $idSda = isset($payload['id_sda']) ? (int) $payload['id_sda'] : null;
            unset($payload['id_sda']); // nunca se actualiza el PK por mass-assignment

           

            // ----------------------------------------------------
            // 3. Normalizar campos permitidos
            //     (incluyendo id_docente e id_modulo)
            // ----------------------------------------------------
            $data = array_intersect_key($payload, array_flip([
                'sda_titulo',
                'sda_descripcion',
                'sda_numero',
                'sda_objetivos',
                'sda_contexto_justificacion',
                'sda_contexto_vida_cotidiana',
                'sda_centro_interes',
                'sda_reto_desafio',
                'sda_producto_final',
                'sda_temporalizacion',
                // si tienes más campos nuevos, los añades aquí
            ]));

            // Forzar siempre docente y módulo desde el JSON validado
            $data['id_docente'] = $idDocente;
            $data['id_modulo'] = $idModulo;

            // ====================================================
            // INSERT
            // ====================================================
            if ($idSda === null) {
                if (!isset($data['sda_titulo']) || trim($data['sda_titulo']) === '') {
                    return $this->failValidationErrors([
                        'sda_titulo' => 'sda_titulo es requerido para insertar'
                    ]);
                }

                if (!$model->insert($data)) {
                    return $this->failValidationErrors($model->errors());
                }


                $insertedId = (int) $model->getInsertID();

                return $this->respondCreated([
                    'status' => 'success',
                    'data' => ['id_sda' => $insertedId],
                    'message' => 'Situación de aprendizaje creada correctamente'
                ]);


            }

            // ====================================================
            // UPDATE
            // ====================================================
            if ($idSda <= 0) {
                return $this->failValidationErrors('Parámetro id_sda inválido');
            }

            // Verificar que la SdA existe y pertenece a ese docente + módulo
            $existing = $model
                ->where('id_sda', $idSda)
                ->where('id_docente', $idDocente)
                ->where('id_modulo', $idModulo)
                ->first();

            if (!$existing) {
                return $this->failNotFound(
                    'Situación de aprendizaje no encontrada para el docente y módulo indicados'
                );
            }

            if (empty($data)) {
                return $this->failValidationErrors('No se han proporcionado campos para actualizar');
            }

            if (!$model->update($idSda, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $situacion = $model->find($idSda);

            return $this->respond([
                'status' => 'success',
                'data' => $situacion,
                'message' => 'Situación de aprendizaje actualizada correctamente'
            ]);

        } catch (\Throwable $e) {
            return $this->fail('Error al procesar la solicitud: ' . $e->getMessage(), 500);
        }
    }







    // ============================================================
    // LISTAR SdA POR MÓDULO (alias de index, por si quieres otro endpoint)
    // GET /api/situaciones/modulo/{id_modulo}/docente/{id_docente}/listado
    // ============================================================
    //public function situacionesPorModulo($idModulo = null, $idDocente = null)
    //{
    //    try {
    //        $idModulo = (int) $idModulo;
    //        $idDocente = (int) $idDocente;
//
    //        if ($resp = $this->validateModuloDocente($idModulo, $idDocente)) {
    //            return $resp;
    //        }
//
    //        $model = new SituacionAprendizajeModel();
    //        $situaciones = $model->getSituacionesPorModulo($idModulo, $idDocente);
//
    //        return $this->respond([
    //            'status' => 'success',
    //            'data' => $situaciones,
    //            'message' => 'Situaciones del módulo obtenidas correctamente'
    //        ]);
    //    } catch (\Throwable $e) {
    //        return $this->fail('Error al obtener situaciones por módulo: ' . $e->getMessage(), 500);
    //    }
    //}

    // ============================================================
    // LISTAR SdA POR TEMPORALIZACIÓN
    // GET /api/situaciones/temporalizacion/{temp}/modulo/{id_modulo}/docente/{id_docente}
    // ============================================================
    //public function situacionesPorTemporalizacion($temporalizacion = null, $idModulo = null, $idDocente = null)
    //{
    //    try {
    //        if (!$temporalizacion) {
    //            return $this->fail('Temporalización requerida', 400);
    //        }
//
    //        $idModulo = (int) $idModulo;
    //        $idDocente = (int) $idDocente;
//
    //        if ($resp = $this->validateModuloDocente($idModulo, $idDocente)) {
    //            return $resp;
    //        }
//
    //        $model = new SituacionAprendizajeModel();
    //        $situaciones = $model->getSituacionesPorTemporalizacion($temporalizacion, $idModulo, $idDocente);
//
    //        return $this->respond([
    //            'status' => 'success',
    //            'data' => $situaciones,
    //            'message' => 'Situaciones de la temporalización obtenidas correctamente'
    //        ]);
    //    } catch (\Throwable $e) {
    //        return $this->fail('Error al obtener situaciones por temporalización: ' . $e->getMessage(), 500);
    //    }
    //}

    // ============================================================
    // CREAR SdA
    // POST /api/situaciones/modulo/{id_modulo}/docente/{id_docente}
    // ============================================================
    public function create($idModulo = null, $idDocente = null)
    {
        try {
            $idModulo = (int) $idModulo;
            $idDocente = (int) $idDocente;

            if ($resp = $this->validateModuloDocente($idModulo, $idDocente)) {
                return $resp;
            }

            $model = new SituacionAprendizajeModel();
            $data = $this->request->getJSON(true) ?? [];

            try {
                $this->syncIdsFromUrlToPayload($data, $idModulo, $idDocente);
            } catch (\InvalidArgumentException $e) {
                return $this->failValidationErrors($e->getMessage());
            }

            if (!isset($data['sda_titulo'])) {
                return $this->failValidationErrors([
                    'sda_titulo' => 'sda_titulo es requerido para insertar'
                ]);
            }

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = (int) $model->getInsertID();

            return $this->respondCreated([
                'status' => 'success',
                'data' => ['id_sda' => $insertedId],
                'message' => 'Situación de aprendizaje creada correctamente'
            ]);
        } catch (\Throwable $e) {
            return $this->fail('Error al crear situación de aprendizaje: ' . $e->getMessage(), 500);
        }
    }

    // ============================================================
    // UPSERT (UPDATE mediante POST)
    // POST /api/situaciones/modulo/{id_modulo}/docente/{id_docente}/sda/{id_sda}
    // ============================================================
    //public function upsert($idSda = null, $idModulo = null, $idDocente = null)
    //{
    //    try {
    //        $idSda = (int) $idSda;
    //        $idModulo = (int) $idModulo;
    //        $idDocente = (int) $idDocente;
//
    //        if ($idSda <= 0) {
    //            return $this->failValidationErrors('Parámetro id_sda inválido');
    //        }
    //        if ($resp = $this->validateModuloDocente($idModulo, $idDocente)) {
    //            return $resp;
    //        }
//
    //        $model = new SituacionAprendizajeModel();
    //        $payload = $this->request->getJSON(true) ?? [];
//
    //        try {
    //            $this->syncIdsFromUrlToPayload($payload, $idModulo, $idDocente);
    //        } catch (\InvalidArgumentException $e) {
    //            return $this->failValidationErrors($e->getMessage());
    //        }
//
    //        // Normalizamos campos permitidos (sin permitir cambiar docente/módulo)
    //        $data = array_intersect_key($payload, array_flip([
    //            'id_docente',
    //            'id_modulo',
    //            'sda_titulo',
    //            'sda_descripcion',
    //            'sda_numero',
    //            'sda_contexto_justificacion',
    //            'sda_contexto_vida_cotidiana',
    //            'sda_centro_interes',
    //            'sda_reto_desafio',
    //            'sda_producto_final',
    //            'sda_temporalizacion',
    //            'sda_activacion_conocimientos_previos'
    //        ]));
//
    //        // Verificar que la SdA existe y pertenece a ese docente + módulo
    //        $existing = $model
    //            ->where('id_sda', $idSda)
    //            ->where('id_modulo', $idModulo)
    //            ->where('id_docente', $idDocente)
    //            ->first();
//
    //        if (!$existing) {
    //            return $this->failNotFound('Situación de aprendizaje no encontrada para el docente/módulo indicados');
    //        }
//
    //        if (empty($data)) {
    //            return $this->failValidationErrors('No se han proporcionado campos para actualizar');
    //        }
//
    //        if (!$model->update($idSda, $data)) {
    //            return $this->failValidationErrors($model->errors());
    //        }
//
    //        $situacion = $model->find($idSda);
//
    //        return $this->respond([
    //            'status' => 'success',
    //            'data' => $situacion,
    //            'message' => 'Situación de aprendizaje actualizada correctamente'
    //        ]);
    //    } catch (\Throwable $e) {
    //        return $this->fail('Error al procesar la solicitud: ' . $e->getMessage(), 500);
    //    }
    //}

    // ============================================================
    // DELETE
    // DELETE /api/situaciones/modulo/{id_modulo}/docente/{id_docente}/sda/{id_sda}
    // ============================================================
    public function delete($idSda = null, $idModulo = null, $idDocente = null)
    {
        try {
            $idSda = (int) $idSda;
            $idModulo = (int) $idModulo;
            $idDocente = (int) $idDocente;

            if ($idSda <= 0) {
                return $this->failValidationErrors('Parámetro id_sda inválido');
            }
            if ($resp = $this->validateModuloDocente($idModulo, $idDocente)) {
                return $resp;
            }

            $model = new SituacionAprendizajeModel();

            $existing = $model
                ->where('id_sda', $idSda)
                ->where('id_modulo', $idModulo)
                ->where('id_docente', $idDocente)
                ->first();

            if (!$existing) {
                return $this->failNotFound('Situación de aprendizaje no encontrada para el docente/módulo indicados');
            }

            if (!$model->delete($idSda)) {
                return $this->fail('Error al eliminar situación de aprendizaje', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Situación de aprendizaje eliminada correctamente'
            ]);
        } catch (\Throwable $e) {
            return $this->fail('Error al eliminar situación de aprendizaje: ' . $e->getMessage(), 500);
        }
    }

    // ============================================================
    // RESUMEN POR MÓDULO (igual que antes, solo por módulo)
    // GET /api/modulos/{id_modulo}/situaciones-aprendizaje/resumen
    // ============================================================
    public function resumenPorModulo($idModulo = null)
    {
        $idModulo = (int) $idModulo;
        if ($idModulo <= 0) {
            return $this->failValidationErrors('Parámetro id_modulo inválido');
        }

        $model = new SituacionAprendizajeModel();
        $data = $model->getSdaModuloResumen($idModulo);

        if ($data === null) {
            return $this->failNotFound('Módulo no encontrado');
        }

        return $this->respond($data, 200);
    }

    // ============================================================
    // POR MÓDULO (JSON anidado completo: mantiene tu lógica previa)
    // GET /api/sdas/{id_modulo}  (o el endpoint que ya tengas definido)
    // ============================================================
    public function porModulo($idModulo = null)
    {
        $idModulo = (int) $idModulo;
        if ($idModulo <= 0) {
            return $this->failValidationErrors('Parámetro id_modulo inválido');
        }

        $model = new SituacionAprendizajeModel();
        $data = $model->getSdaModuloCompleto($idModulo);

        if ($data === null) {
            return $this->failNotFound('Módulo no encontrado');
        }

        return $this->respond($data, 200);
    }
}



//
//namespace App\Controllers;
//
//use App\Models\SituacionAprendizajeModel;
//use CodeIgniter\RESTful\ResourceController;
//use CodeIgniter\API\ResponseTrait;
//
//class SituacionAprendizajeController extends ResourceController
//{
//    use ResponseTrait;
//
//    protected $modelName = 'App\Models\SituacionAprendizajeModel';
//    protected $format = 'json';
//
//    // index() ... (sin cambios)
//    public function index()
//    {
//        try {
//            $model = new SituacionAprendizajeModel();
//            $situaciones = $model->getSituacionesConModulo();
//
//            return $this->respond([
//                'status' => 'success',
//                'data' => $situaciones,
//                'message' => 'Situaciones de aprendizaje obtenidas correctamente'
//            ]);
//        } catch (\Exception $e) {
//            return $this->fail('Error al obtener situaciones de aprendizaje: ' . $e->getMessage(), 500);
//        }
//    }
//
//    // show($id = null) ... (sin cambios)
//    public function show($id = null)
//    {
//        try {
//            $model = new SituacionAprendizajeModel();
//            $situacion = $model->find($id); // 'afterFind' se ejecuta aquí
//
//            if (!$situacion) {
//                return $this->failNotFound('Situación de aprendizaje no encontrada');
//            }
//
//            return $this->respond([
//                'status' => 'success',
//                'data' => $situacion,
//                'message' => 'Situación de aprendizaje obtenida correctamente'
//            ]);
//        } catch (\Exception $e) {
//            return $this->fail('Error al obtener situación de aprendizaje: ' . $e->getMessage(), 500);
//        }
//    }
//
//
//    /**
//     * Crea una nueva SdA y devuelve solo el ID.
//     */
//    public function create()
//    {
//        try {
//            $model = new SituacionAprendizajeModel();
//            $data = $this->request->getJSON(true);
//
//            // El modelo validará solo los campos enviados (id_modulo, sda_titulo, sda_descripcion)
//            if (!$model->insert($data)) {
//                return $this->failValidationErrors($model->errors());
//            }
//
//            $insertedId = $model->getInsertID();
//
//            // --- TU LÓGICA ---
//            // No llamamos a find(). Devolvemos solo el ID.
//            // La app de Flutter (SdaPage) espera un objeto 'data', 
//            // así que devolvemos el ID dentro de él.
//
//            // Creamos un objeto de respuesta mínimo.
//            // La app ya tiene el título y la descripción.
//            $responseData = [
//                'id_sda' => $insertedId
//            ];
//
//            return $this->respondCreated([
//                'status' => 'success',
//                'data' => $responseData, // Devuelve solo el ID
//                'message' => 'Situación de aprendizaje creada correctamente'
//            ]);
//        } catch (\Exception $e) {
//            return $this->fail('Error al crear situación de aprendizaje: ' . $e->getMessage(), 500);
//        }
//    }
//   
//
//
//    // update($id = null) ... (sin cambios)
//    public function update($id = null)
//    {
//        try {
//            $model = new SituacionAprendizajeModel();
//            $data = $this->request->getJSON(true);
//
//            if (!$model->find($id)) {
//                return $this->failNotFound('Situación de aprendizaje no encontrada');
//            }
//
//            if (!$model->update($id, $data)) {
//                return $this->failValidationErrors($model->errors());
//            }
//
//            $situacion = $model->find($id);
//
//            return $this->respond([
//                'status' => 'success',
//                'data' => $situacion,
//                'message' => 'Situación de aprendizaje actualizada correctamente'
//            ]);
//        } catch (\Exception $e) {
//            return $this->fail('Error al actualizar situación de aprendizaje: ' . $e->getMessage(), 500);
//        }
//    }
//
//    // delete($id = null) ... (sin cambios)
//    public function delete($id = null)
//    {
//        try {
//            $model = new SituacionAprendizajeModel();
//
//            if (!$model->find($id)) {
//                return $this->failNotFound('Situación de aprendizaje no encontrada');
//            }
//
//            if (!$model->delete($id)) {
//                return $this->fail('Error al eliminar situación de aprendizaje', 500);
//            }
//
//            return $this->respondDeleted([
//                'status' => 'success',
//                'message' => 'Situación de aprendizaje eliminada correctamente'
//            ]);
//        } catch (\Exception $e) {
//            return $this->fail('Error al eliminar situación de aprendizaje: ' . $e->getMessage(), 500);
//        }
//    }
//
//    // situacionesPorModulo($idModulo = null) ... (sin cambios)
//    public function situacionesPorModulo($idModulo = null)
//    {
//        try {
//            if (!$idModulo) {
//                return $this->fail('ID de módulo requerido', 400);
//            }
//
//            $model = new SituacionAprendizajeModel();
//            $situaciones = $model->getSituacionesPorModulo($idModulo);
//
//            return $this->respond([
//                'status' => 'success',
//                'data' => $situaciones,
//                'message' => 'Situaciones del módulo obtenidas correctamente'
//            ]);
//        } catch (\Exception $e) {
//            return $this->fail('Error al obtener situaciones por módulo: ' . $e->getMessage(), 500);
//        }
//    }
//
//    // situacionesPorTemporalizacion($temporalizacion = null) ... (sin cambios)
//    public function situacionesPorTemporalizacion($temporalizacion = null)
//    {
//        try {
//            if (!$temporalizacion) {
//                return $this->fail('Temporalización requerida', 400);
//            }
//
//            $model = new SituacionAprendizajeModel();
//            $situaciones = $model->getSituacionesPorTemporalizacion($temporalizacion);
//
//            return $this->respond([
//                'status' => 'success',
//                'data' => $situaciones,
//                'message' => 'Situaciones de la temporalización obtenidas correctamente'
//            ]);
//        } catch (\Exception $e) {
//            return $this->fail('Error al obtener situaciones por temporalización: ' . $e->getMessage(), 500);
//        }
//    }
//
//    /**
//     * GET /modulos/{id_modulo}/situaciones-aprendizaje/resumen
//     * Devuelve: lista simplificada de SdA del módulo con nº sesiones y nº actividades.
//     */
//    public function resumenPorModulo($idModulo = null)
//    {
//        $idModulo = (int) $idModulo;
//        if ($idModulo <= 0) {
//            return $this->failValidationErrors('Parámetro id_modulo inválido');
//        }
//
//        $model = new \App\Models\SituacionAprendizajeModel();
//        $data = $model->getSdaModuloResumen($idModulo);
//
//        if ($data === null) {
//            return $this->failNotFound('Módulo no encontrado');
//        }
//
//        return $this->respond($data, 200);
//    }
//
//    /**
//     * GET /modulos/{id_modulo}/situaciones-aprendizaje
//     * Devuelve el JSON anidado la información del módulo y sus SdAs.
//     */
//    public function porModulo($idModulo = null)
//    {
//        $idModulo = (int) $idModulo;
//        if ($idModulo <= 0) {
//            return $this->failValidationErrors('Parámetro id_modulo inválido');
//        }
//
//        $model = new SituacionAprendizajeModel();
//        $data = $model->getSdaModuloCompleto($idModulo);
//
//        if ($data === null) {
//            return $this->failNotFound('Módulo no encontrado');
//        }
//
//        return $this->respond($data, 200);
//    }
//
//    /**
//     * POST /situaciones        (insert)
//     * POST /situaciones/{id}   (update)
//     *
//     * Body esperado (mínimo):
//     * {
//     *   "id_modulo": 30,
//     *   "sda_titulo": "Proyecto ...",
//     *   "sda_descripcion": "Descripción ..."
//     * }
//     *
//     * Respuestas:
//     * - Insert: { status, data: { id_sda }, message }
//     * - Update: { status, data: { ...registroActualizado }, message }
//     */
//    public function upsert($id = null)
//    {
//        try {
//            $model = new SituacionAprendizajeModel();
//            $payload = $this->request->getJSON(true) ?? [];
//
//            // Normalizamos campos permitidos (seguridad extra)
//            $data = array_intersect_key($payload, array_flip([
//                'id_modulo', 'sda_titulo', 'sda_descripcion',
//                'sda_numero', 'sda_contexto_justificacion', 'sda_contexto_vida_cotidiana',
//                'sda_centro_interes', 'sda_reto_desafio', 'sda_producto_final',
//                'sda_temporalizacion', 'sda_activacion_conocimientos_previos'
//            ]));
//
//            // INSERT si no hay id en la URL
//            if ($id === null) {
//                // Requisito mínimo para crear: id_modulo y sda_titulo
//                if (!isset($data['id_modulo']) || !isset($data['sda_titulo'])) {
//                    return $this->failValidationErrors([
//                        'id_modulo'  => 'id_modulo es requerido para insertar',
//                        'sda_titulo' => 'sda_titulo es requerido para insertar'
//                    ]);
//                }
//
//                if (!$model->insert($data)) {
//                    return $this->failValidationErrors($model->errors());
//                }
//
//                $insertedId = (int)$model->getInsertID();
//
//                return $this->respondCreated([
//                    'status'  => 'success',
//                    'data'    => ['id_sda' => $insertedId],
//                    'message' => 'Situación de aprendizaje creada correctamente'
//                ]);
//            }
//
//            // UPDATE si hay id en la URL
//            $id = (int)$id;
//
//            if ($id <= 0) {
//                return $this->failValidationErrors('Parámetro id_sda inválido');
//            }
//
//            if (!$model->find($id)) {
//                return $this->failNotFound('Situación de aprendizaje no encontrada');
//            }
//
//            // Si el body está vacío, no hay nada que actualizar
//            if (empty($data)) {
//                return $this->failValidationErrors('No se han proporcionado campos para actualizar');
//            }
//
//            if (!$model->update($id, $data)) {
//                return $this->failValidationErrors($model->errors());
//            }
//
//            $situacion = $model->find($id);
//
//            return $this->respond([
//                'status'  => 'success',
//                'data'    => $situacion,
//                'message' => 'Situación de aprendizaje actualizada correctamente'
//            ]);
//        } catch (\Throwable $e) {
//            return $this->fail('Error al procesar la solicitud: ' . $e->getMessage(), 500);
//        }
//    }
//
//}