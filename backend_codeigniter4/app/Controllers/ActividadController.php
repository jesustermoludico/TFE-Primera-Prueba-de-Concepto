<?php
namespace App\Controllers;

use CodeIgniter\RESTful\ResourceController;
use CodeIgniter\API\ResponseTrait;
use App\Models\ActividadModel;
use Throwable;

class ActividadController extends ResourceController
{
    use ResponseTrait;

    protected $modelName = ActividadModel::class;
    protected $format = 'json';

    public function ping()
    {
        return $this->respond(['ok' => true, 'service' => 'actividad-sync', 'ts' => time()]);
    }

    /**
     * Entrada:
     * {
     *   "actividades": [ { ...actividad... }, ... ]
     * }
     *
     * - Normaliza tipos
     * - Delegación a ActividadModel::processActividades()
     * - Devuelve payload con IDs consolidados
     */
    public function sync()
    {
        try {
            $payload = $this->request->getJSON(true);

            if (empty($payload) || !isset($payload['actividades']) || !is_array($payload['actividades'])) {
                return $this->failValidationErrors('Estructura JSON inválida. Se esperaba el array "actividades".');
            }

            $actividades = array_map([$this, 'normalizeActividad'], $payload['actividades']);

            /** @var ActividadModel $model */
            $model = model(ActividadModel::class);

            $procesadas = $model->processActividades($actividades);

            return $this->respondCreated(['actividades' => $procesadas]);

        } catch (Throwable $e) {
            log_message('error', '[ERROR_SYNC_ACTIVIDAD] {msg}', ['msg' => $e->getMessage()]);
            return $this->failServerError('Error interno del servidor: ' . $e->getMessage());
        }
    }

    /**
     * Normalización mínima:
     * - Requeridos: id_sesion, actividad_titulo
     * - Tipos: int para id_sesion, id_actividad, actividad_orden
     * - Forzar ints en arrays de relaciones si llegan
     * - Forzar ints en arrays de evaluaciones seleccionadas si llegan
     */
    private function normalizeActividad(array $a): array
    {
        foreach (['id_sesion', 'actividad_titulo'] as $req) {
            if (!array_key_exists($req, $a)) {
                throw \CodeIgniter\Exceptions\PageNotFoundException::forPageNotFound(
                    "Falta el campo requerido '$req' en la actividad."
                );
            }
        }

        $a['id_sesion'] = isset($a['id_sesion']) ? (int) $a['id_sesion'] : null;
        $a['id_actividad'] = isset($a['id_actividad']) ? (int) $a['id_actividad'] : null;
        $a['actividad_orden'] = isset($a['actividad_orden']) ? (int) $a['actividad_orden'] : 1;

        $relationKeys = [
            'relacion_ce',
            'relacion_contenidos',
            'relacion_cpps',
            'relacion_metodologias',
            'relacion_skills',
            'relacion_ods',
            'relacion_xxi',
            'relacion_objetivos',
        ];
        foreach ($relationKeys as $k) {
            if (isset($a[$k]) && is_array($a[$k])) {
                $a[$k] = array_values(array_unique(array_map('intval', $a[$k])));
            }
        }

        if (isset($a['evaluaciones']) && is_array($a['evaluaciones'])) {
            $a['evaluaciones'] = array_map(function ($e) {
                $e['id_evaluacion'] = isset($e['id_evaluacion']) ? (int) $e['id_evaluacion'] : null;

                if (isset($e['evaluacion_ce_seleccionados']) && is_array($e['evaluacion_ce_seleccionados'])) {
                    $e['evaluacion_ce_seleccionados'] = array_values(array_unique(array_map('intval', $e['evaluacion_ce_seleccionados'])));
                }
                if (isset($e['evaluacion_skills_seleccionados']) && is_array($e['evaluacion_skills_seleccionados'])) {
                    $e['evaluacion_skills_seleccionados'] = array_values(array_unique(array_map('intval', $e['evaluacion_skills_seleccionados'])));
                }
                return $e;
            }, $a['evaluaciones']);
        }

        return $a;
    }



    /**
     * Devuelve las actividades asociadas a una sesión dada.
     * Entrada: id_sesion (entero positivo)
     * Salida:
     * {
     *  "id_sesion": 123,
     * "actividades": [ { ...actividad... }, ... ]
     * }  
     */

    public function actividadesPorSesion($idSesion)
    {
        $idSesion = (int) $idSesion;

        if ($idSesion <= 0) {
            return $this->failValidationErrors('El id_sesion debe ser un entero positivo.');
        }

        try {
            /** @var ActividadModel $model */
            $model = model(ActividadModel::class);

            $actividades = $model->getActividadesPorSesion($idSesion);

            return $this->respond([
                'id_sesion' => $idSesion,
                'actividades' => $actividades,
            ]);

        } catch (\Throwable $e) {
            log_message('error', '[ERROR_GET_ACTIVIDADES_SESION] {msg}', ['msg' => $e->getMessage()]);
            return $this->failServerError('Error interno del servidor al recuperar las actividades de la sesión.');
        }
    }

}
