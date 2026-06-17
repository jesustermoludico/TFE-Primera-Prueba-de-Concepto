<?php
namespace App\Models;

use CodeIgniter\Model;
use Throwable;

class SesionModel extends Model
{
    // Ajusta el nombre de la tabla si en tu BD es distinto
    protected $table            = 'SESION';
    protected $primaryKey = 'id_sesion';

    // No tenemos created_at/updated_at en la tabla
    protected $useTimestamps = false;

    protected $returnType    = 'array';
    protected $allowedFields = [
        'id_sda',
        'sesion_numero_sesion',
        'sesion_titulo',
        'sesion_objetivos',
        'sesion_descripcion',
        // 'sesion_fecha_creacion' // la maneja la DB con DEFAULT current_timestamp()
    ];

    
    /**
     * Inserta/actualiza sesiones para un SdA.
     *
     * @param int   $idSda
     * @param array $sesiones
     * @return array [['id_sesion' => '...', 'sesion_titulo' => '...'], ...]
     * @throws \RuntimeException|\Throwable
     */
    //public function guardarSesionesPorSda(int $idSda, array $sesiones): array
    //{
    //    $db = $this->db;
    //    $db->transStart(); // inicia transacción
//
    //    $salida = [];
//
    //    try {
    //        foreach ($sesiones as $i => $sesion) {
    //            // Normaliza datos
    //            $idSesion = isset($sesion['id_sesion']) && $sesion['id_sesion'] !== null
    //                ? (int)$sesion['id_sesion']
    //                : null;
//
    //            $row = [
    //                'id_sda'               => $idSda,
    //                'sesion_numero_sesion' => (int)($sesion['sesion_numero_sesion'] ?? 0),
    //                'sesion_titulo'        => trim((string)($sesion['sesion_titulo'] ?? '')),
    //                'sesion_objetivos'     => $sesion['sesion_objetivos']  ?? null,
    //                'sesion_descripcion'   => $sesion['sesion_descripcion'] ?? null,
    //            ];
//
    //            // Validaciones mínimas (evita fallos silenciosos)
    //            if ($row['sesion_numero_sesion'] <= 0 || $row['sesion_titulo'] === '') {
    //                throw new \RuntimeException("Datos inválidos en índice {$i}: 'sesion_numero_sesion' y 'sesion_titulo' son obligatorios.");
    //            }
//
    //            if ($idSesion === null) {
    //                // INSERT
    //                $newId = $this->insert($row, true);
    //                if (!$newId) {
    //                    $err = $db->error();
    //                    throw new \RuntimeException('Error al insertar sesión: ' . ($err['message'] ?? 'desconocido'));
    //                }
    //                $idSesion = (int)$newId;
    //            } else {
    //                // Verifica pertenencia al mismo SdA
    //                $existe = $this->where('id_sesion', $idSesion)->first();
    //                if (!$existe) {
    //                    throw new \RuntimeException("No existe la sesión con id_sesion={$idSesion}.");
    //                }
    //                if ((int)$existe['id_sda'] !== $idSda) {
    //                    throw new \RuntimeException("La sesión {$idSesion} no pertenece al SdA {$idSda}.");
    //                }
//
    //                // UPDATE por PK
    //                $ok = $this->update($idSesion, $row);
    //                if ($ok === false) {
    //                    $err = $db->error();
    //                    throw new \RuntimeException('Error al actualizar sesión: ' . ($err['message'] ?? 'desconocido'));
    //                }
    //            }
//
    //            $salida[] = [
    //                'id_sesion'     => (string)$idSesion,
    //                'sesion_titulo' => $row['sesion_titulo'],
    //            ];
    //        }
//
    //        $db->transComplete(); // commit/rollback automático si falló algo
//
    //        if ($db->transStatus() === false) {
    //            $err = $db->error();
    //            throw new \RuntimeException('Error en la transacción al guardar sesiones. ' . ($err['message'] ?? ''));
    //        }
//
    //        return $salida;
    //    } catch (Throwable $e) {
    //        // Fuerza rollback y propaga
    //        if ($db->transStatus() === true) {
    //            $db->transRollback();
    //        }
    //        throw $e;
    //    }
    //}

     public function guardarSesionesPorSda(int $idSda, array $sesiones): array
    {
        $db = $this->db;
        $db->transStart(); // inicia transacción

        $salida = [];

        try {
            // 1) Obtener todas las sesiones existentes para esa SdA
            $existentes = $this->where('id_sda', $idSda)
                ->select('id_sesion')
                ->findAll();

            $idsExistentes = array_map('intval', array_column($existentes, 'id_sesion'));

            // 2) Recoger los id_sesion que llegan en la entrada (para UPDATE)
            $idsEntrada = [];
            foreach ($sesiones as $sesion) {
                if (isset($sesion['id_sesion']) && $sesion['id_sesion'] !== null) {
                    $idsEntrada[] = (int) $sesion['id_sesion'];
                }
            }
            $idsEntrada = array_values(array_unique($idsEntrada));

            // 3) Determinar qué sesiones hay que borrar (existen en BD pero no llegan)
            $idsParaBorrar = array_diff($idsExistentes, $idsEntrada);
            if (!empty($idsParaBorrar)) {
                // ON DELETE CASCADE en FK de SESION se encargará de limpiar ACTIVIDAD, SESION_* etc.
                foreach ($idsParaBorrar as $idBorrar) {
                    $this->delete((int) $idBorrar);
                }
            }

            // 4) Insertar / actualizar cada sesión del payload
            foreach ($sesiones as $i => $sesion) {

                $idSesion = isset($sesion['id_sesion']) && $sesion['id_sesion'] !== null
                    ? (int) $sesion['id_sesion']
                    : null;

                $row = [
                    'id_sda' => $idSda,
                    'sesion_numero_sesion' => (int) ($sesion['sesion_numero_sesion'] ?? 0),
                    'sesion_titulo' => trim((string) ($sesion['sesion_titulo'] ?? '')),
                    'sesion_objetivos' => $sesion['sesion_objetivos'] ?? null,
                    'sesion_descripcion' => $sesion['sesion_descripcion'] ?? null,
                ];

                // Validaciones mínimas
                if ($row['sesion_numero_sesion'] <= 0 || $row['sesion_titulo'] === '') {
                    throw new \RuntimeException("Datos inválidos en índice {$i}: 'sesion_numero_sesion' y 'sesion_titulo' son obligatorios.");
                }

                if ($idSesion === null) {
                    // INSERT
                    $newId = $this->insert($row, true);
                    if (!$newId) {
                        $err = $db->error();
                        throw new \RuntimeException('Error al insertar sesión: ' . ($err['message'] ?? 'desconocido'));
                    }
                    $idSesion = (int) $newId;
                } else {
                    // Verifica pertenencia al mismo SdA
                    $existe = $this->where('id_sesion', $idSesion)->first();
                    if (!$existe) {
                        throw new \RuntimeException("No existe la sesión con id_sesion={$idSesion}.");
                    }
                    if ((int) $existe['id_sda'] !== $idSda) {
                        throw new \RuntimeException("La sesión {$idSesion} no pertenece al SdA {$idSda}.");
                    }

                    // UPDATE
                    $ok = $this->update($idSesion, $row);
                    if ($ok === false) {
                        $err = $db->error();
                        throw new \RuntimeException('Error al actualizar sesión: ' . ($err['message'] ?? 'desconocido'));
                    }
                }

                $salida[] = [
                    'id_sesion' => (string) $idSesion,
                    'sesion_titulo' => $row['sesion_titulo'],
                ];
            }

            $db->transComplete();

            if ($db->transStatus() === false) {
                $err = $db->error();
                throw new \RuntimeException('Error en la transacción al guardar sesiones. ' . ($err['message'] ?? ''));
            }

            return $salida;

        } catch (Throwable $e) {
            if ($db->transStatus() === true) {
                $db->transRollback();
            }
            throw $e;
        }
    }
}
