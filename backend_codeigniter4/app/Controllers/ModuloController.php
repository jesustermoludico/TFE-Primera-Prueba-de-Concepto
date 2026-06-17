<?php

namespace App\Controllers;

use App\Models\ModuloModel;
use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;

class ModuloController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = 'App\Models\ModuloModel';
    protected $format = 'json';

    /**
     * Obtiene todos los módulos
     *
     * @return \CodeIgniter\HTTP\ResponseInterface Lista de módulos
     */
    public function index()
    {
        try {
            $model = new ModuloModel();
            $modulos = $model->findAll();

            return $this->respond([
                'status' => 'success',
                'data' => $modulos,
                'message' => 'Módulos obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener módulos: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Obtiene un módulo específico por su ID
     *
     * @param int|null $id ID del módulo
     * @return \CodeIgniter\HTTP\ResponseInterface Datos del módulo
     */
    public function show($id = null)
    {
        try {
            $model = new ModuloModel();
            $modulo = $model->find($id);

            if (!$modulo) {
                return $this->failNotFound('Módulo no encontrado');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $modulo,
                'message' => 'Módulo obtenido correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener módulo: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Crea un nuevo módulo
     *
     * @return \CodeIgniter\HTTP\ResponseInterface Datos del módulo creado
     */
    public function create()
    {
        try {
            $model = new ModuloModel();
            $data = $this->request->getJSON(true);

            if (!$model->insert($data)) {
                return $this->failValidationErrors($model->errors());
            }

            $insertedId = $model->getInsertID();
            $modulo = $model->find($insertedId);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $modulo,
                'message' => 'Módulo creado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear módulo: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Actualiza un módulo existente
     *
     * @param int|null $id ID del módulo a actualizar
     * @return \CodeIgniter\HTTP\ResponseInterface Datos del módulo actualizado
     */
    public function update($id = null)
    {
        try {
            $model = new ModuloModel();
            $data = $this->request->getJSON(true);

            if (!$model->find($id)) {
                return $this->failNotFound('Módulo no encontrado');
            }

            if (!$model->update($id, $data)) {
                return $this->failValidationErrors($model->errors());
            }

            $updated = $model->find($id);

            return $this->respond([
                'status' => 'success',
                'data' => $updated,
                'message' => 'Módulo actualizado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al actualizar módulo: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Elimina un módulo con validación de relaciones
     *
     * Verifica que no existan relaciones con otras tablas antes de eliminar.
     * Si existen relaciones activas, requiere acción del administrador.
     *
     * @param int|null $id ID del módulo a eliminar
     * @return \CodeIgniter\HTTP\ResponseInterface Confirmación de eliminación o error
     */
    public function delete($id = null)
    {
        try {
            $model = new ModuloModel();

            if (!$model->find($id)) {
                return $this->failNotFound('Módulo no encontrado');
            }

            // Verificar si el módulo tiene relaciones activas
            $canDelete = $model->canDeleteModule($id);

            if (!$canDelete['can_delete']) {
                return $this->fail(
                    'No se puede eliminar el módulo. ' . $canDelete['reason'] . ' Requiere acción del administrador del sistema.',
                    409
                );
            }

            if (!$model->delete($id)) {
                return $this->fail('Error al eliminar módulo', 500);
            }

            return $this->respondDeleted([
                'status' => 'success',
                'message' => 'Módulo eliminado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al eliminar módulo: ' . $e->getMessage(), 500);
        }
    }

    /**
     * GET /modulos/ciclo/{idCiclo}
     * Devuelve todos los módulos vinculados a un ciclo formativo.
     */
    public function modulosPorCiclo($idCiclo = null)
    {
        try {
            if ($idCiclo === null || !ctype_digit((string)$idCiclo)) {
                return $this->failValidationErrors('Debe indicar un id_ciclo numérico');
            }

            $db = \Config\Database::connect();
            $idCiclo = (int) $idCiclo;

            // (Opcional) validar que el ciclo existe
            $ciclo = $db->table('CICLO_FORMATIVO')->select('id_ciclo')->where('id_ciclo', $idCiclo)->get()->getFirstRow();
            if (!$ciclo) {
                return $this->failNotFound('Ciclo no encontrado');
            }

            // Join MODULO_CICLO ↔ MODULO
            $rows = $db->table('MODULO_CICLO mc')
                ->select('
                    mc.id_modulo_ciclo,
                    mc.id_ciclo,
                    mc.modulo_ciclo_principal,
                    mc.modulo_ciclo_fecha_asociacion,
                    m.id_modulo,
                    m.modulo_titulo,
                    m.modulo_descripcion,
                    m.modulo_duracion_horas,
                    m.modulo_creditos_ects,
                    m.modulo_codigo_identificador,
                    m.modulo_fecha_creacion,
                    m.modulo_fecha_actualizacion
                ')
                ->join('MODULO m', 'm.id_modulo = mc.id_modulo', 'inner')
                ->where('mc.id_ciclo', $idCiclo)
                ->orderBy('mc.modulo_ciclo_principal', 'DESC') // primero los "principales"
                ->orderBy('m.modulo_titulo', 'ASC')
                ->get()
                ->getResultArray();

            return $this->respond([
                'status' => 'success',
                'data'   => $rows,
                'count'  => count($rows),
            ], 200);
        } catch (\Throwable $e) {
            return $this->fail('Error al obtener módulos del ciclo: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Busca un módulo por su código identificador
     *
     * @param string|null $codigo Código identificador del módulo
     * @return \CodeIgniter\HTTP\ResponseInterface Datos del módulo encontrado
     */
    public function buscarPorCodigo($codigo = null)
    {
        try {
            if (!$codigo) {
                return $this->fail('Código de módulo requerido', 400);
            }

            $model = new ModuloModel();
            $modulo = $model->buscarPorCodigo($codigo);

            if (!$modulo) {
                return $this->failNotFound('Módulo no encontrado');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $modulo,
                'message' => 'Módulo encontrado'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al buscar módulo: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Obtiene un módulo completo con toda su estructura curricular, docentes y alumnos
     *
     * @param int|null $id ID del módulo
     * @return \CodeIgniter\HTTP\ResponseInterface Estructura completa del módulo
     */
    public function moduloCompleto($id = null)
    {
        try {
            if (!$id) {
                return $this->fail('ID de módulo requerido', 400);
            }

            $model = new ModuloModel();
            $moduloCompleto = $model->getModuloCompleto($id);

            if (!$moduloCompleto) {
                return $this->failNotFound('Módulo no encontrado');
            }

            return $this->respond([
                'status' => 'success',
                'data' => $moduloCompleto,
                'message' => 'Módulo completo obtenido correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener módulo completo: ' . $e->getMessage(), 500);
        }
    }


    /**
     * GET /api/modulos/{id_modulo}/ciclo/{id_ciclo}
     * Parámetros de ruta: id_modulo, id_ciclo
     * Respuesta: JSON estructurado con la información solicitada.
     */
     public function detalleModuloCiclo($id_modulo = null, $id_ciclo = null)
    {
        // --- INICIO DE LA CORRECCIÓN ---
        try {
            $idModulo = (int)$id_modulo;
            $idCiclo  = (int)$id_ciclo;

            if ($idModulo <= 0 || $idCiclo <= 0) {
                return $this->failValidationErrors('Parámetros inválidos: id_modulo y id_ciclo deben ser enteros positivos.');
            }

            $model = model(\App\Models\ModuloModel::class);
            $data = $model->getModuloCicloDetalle($idModulo, $idCiclo);

            if (empty($data) || empty($data['informacion_modulo'])) {
                return $this->failNotFound('No se ha encontrado el módulo o el ciclo especificado.');
            }

            // Envolvemos la respuesta en el formato estándar {status, data}
            // que la app Flutter espera.
            return $this->respond([
                'status' => 'success',
                'data' => $data,
                'message' => 'Detalle del módulo y ciclo obtenido correctamente'
            ], 200);

        } catch (\Exception $e) {
            return $this->fail('Error al obtener detalle del módulo: ' . $e->getMessage(), 500);
        }
        // --- FIN DE LA CORRECCIÓN ---
    }

    /**
     * Obtiene todos los módulos con su estructura completa
     *
     * @return \CodeIgniter\HTTP\ResponseInterface Lista de módulos completos
     */
    public function modulosCompletos()
    {
        try {
            $model = new ModuloModel();
            $modulos = $model->findAll();
            $modulosCompletos = [];

            foreach ($modulos as $modulo) {
                $moduloCompleto = $model->getModuloCompleto($modulo['id_modulo']);
                if ($moduloCompleto) {
                    $modulosCompletos[] = $moduloCompleto;
                }
            }

            return $this->respond([
                'status' => 'success',
                'data' => $modulosCompletos,
                'message' => 'Módulos completos obtenidos correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al obtener módulos completos: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Crea un módulo completo con toda su estructura curricular
     *
     * @return \CodeIgniter\HTTP\ResponseInterface Módulo completo creado
     */
    public function crearModuloCompleto()
    {
        try {
            $model = new ModuloModel();
            $payload = $this->request->getJSON(true);

            if (!$payload || !isset($payload['modulo']) || !is_array($payload['modulo'])) {
                return $this->fail('Datos JSON requeridos y objeto "modulo" obligatorio', 400);
            }

            // Validación mínima de campos obligatorios dentro de "modulo"
            $m = $payload['modulo'];
            $requiredFields = [
                'modulo_titulo',
                'modulo_descripcion',
                'modulo_duracion_horas',
                'modulo_creditos_ects',
                'modulo_codigo_identificador',
                'modulo_orientaciones_pedagogicas'
            ];
            foreach ($requiredFields as $field) {
                if (!isset($m[$field]) || $m[$field] === '') {
                    return $this->fail("Campo requerido en 'modulo': {$field}", 400);
                }
            }

            // Crear con el payload completo
            $idModulo = $model->crearModuloCompleto($payload);

            if (!$idModulo) {
                return $this->fail('Error al crear el módulo completo', 500);
            }

            $moduloCreado = $model->getModuloCompleto($idModulo);

            return $this->respondCreated([
                'status' => 'success',
                'data' => $moduloCreado,
                'message' => 'Módulo completo creado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al crear módulo completo: ' . $e->getMessage(), 500);
        }
    }

    /**
     * Actualiza un módulo completo con toda su estructura curricular
     *
     * @param int|null $id ID del módulo a actualizar
     * @return \CodeIgniter\HTTP\ResponseInterface Módulo completo actualizado
     */
    public function actualizarModuloCompleto($id = null)
    {
        try {
            $model = new ModuloModel();
            $payload = $this->request->getJSON(true);

            if (!$payload || !isset($payload['modulo']) || !is_array($payload['modulo'])) {
                return $this->fail('Datos JSON requeridos y objeto "modulo" obligatorio', 400);
            }

            // El ID puede venir como parámetro o dentro de modulo.id_modulo
            $idModulo = $id ?? ($payload['modulo']['id_modulo'] ?? null);
            if (!$idModulo) {
                return $this->fail('ID de módulo requerido (path o modulo.id_modulo)', 400);
            }

            // Verificar existencia
            if (!$model->find($idModulo)) {
                return $this->failNotFound('Módulo no encontrado');
            }

            $ok = $model->actualizarModuloCompleto($idModulo, $payload);
            if (!$ok) {
                return $this->fail('Error al actualizar el módulo completo', 500);
            }

            $moduloActualizado = $model->getModuloCompleto($idModulo);

            return $this->respond([
                'status' => 'success',
                'data' => $moduloActualizado,
                'message' => 'Módulo completo actualizado correctamente'
            ]);
        } catch (\Exception $e) {
            return $this->fail('Error al actualizar módulo completo: ' . $e->getMessage(), 500);
        }
    }



    /**
     * Elimina un módulo y TODA su información relacionada.
     *
     * @param int $idModulo
     * @return bool
     * @throws \Throwable
     */
    public function eliminarModuloCompleto(int $idModulo): bool
    {
        $db = \Config\Database::connect();
        $db->transBegin();

        try {
            // 0) Verifica existencia
            $exists = $this->select('id_modulo')->find($idModulo);
            if (!$exists) {
                throw new \RuntimeException("Módulo {$idModulo} no existe");
            }

            // -----------------------------------
            // 2) Bloques de contenidos y elementos
            // -----------------------------------
            // Elementos de los bloques del módulo
            $db->query("
            DELETE eb FROM ELEMENTO_BLOQUE eb
            INNER JOIN BLOQUE_CONTENIDOS bc ON bc.id_bloque = eb.id_bloque
            WHERE bc.id_modulo = ?", [$idModulo]); // ELEMENTO_BLOQUE → BLOQUE
            // Bloques del módulo
            $db->query("DELETE FROM BLOQUE_CONTENIDOS WHERE id_modulo = ?", [$idModulo]); // BLOQUE → MODULO

            // -----------------------------
            // 3) RAs y CEs del módulo
            // -----------------------------
            // CEs de RAs del módulo
            $db->query("
            DELETE ce FROM CRITERIO_EVALUACION ce
            INNER JOIN RESULTADO_APRENDIZAJE ra ON ra.id_ra = ce.id_ra
            WHERE ra.id_modulo = ?", [$idModulo]); // CE → RA
            // RAs
            $db->query("DELETE FROM RESULTADO_APRENDIZAJE WHERE id_modulo = ?", [$idModulo]); // RA → MODULO

            // -----------------------------
            // 5) Matrículas de alumnos
            // -----------------------------
            $db->query("DELETE FROM ALUMNO_MODULO WHERE id_modulo = ?", [$idModulo]); // ALUMNO_MODULO → MODULO

            // -----------------------------
            // 6) Otras relaciones del módulo
            // -----------------------------
            $db->query("DELETE FROM MODULO_CICLO WHERE id_modulo = ?", [$idModulo]); // MODULO_CICLO (FK ON DELETE CASCADE) 

            // -----------------------------
            // 7) Por último, el propio módulo
            // -----------------------------
            $this->delete($idModulo);

            $db->transCommit();
            return true;

        } catch (\Throwable $e) {
            $db->transRollback();
            throw $e;
        }
    }
}