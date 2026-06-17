<?php

namespace App\Models;

use CodeIgniter\Model;

/**
 * Modelo para la gestión de docentes
 *
 * Maneja todas las operaciones relacionadas con la entidad DOCENTE,
 * incluyendo autenticación, gestión de passwords y consultas por centro.
 *
 * @package App\Models
 * @author Sistema de Gestión Educativa
 */
class DocenteModel extends Model
{
    protected $table = 'DOCENTE';
    protected $primaryKey = 'id_docente';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;

    protected $allowedFields = [
        'id_centro',
        'docente_nombre',
        'docente_apellidos',
        'docente_email',
        'docente_password_hash',
        'docente_telefono',
        'docente_activo',
        'docente_rol'
    ];

    protected bool $allowEmptyInserts = false;
    protected bool $updateOnlyChanged = true;

    // Fechas
    protected $useTimestamps = true;
    protected $dateFormat = 'datetime';
    protected $createdField = 'docente_fecha_creacion';
    protected $updatedField = 'docente_fecha_actualizacion';

    // Validación
    protected $validationRules = [
        'id_centro'             => 'required|is_natural_no_zero',
        'docente_nombre'        => 'required|max_length[100]',
        'docente_apellidos'     => 'required|max_length[200]',
        // 👇 Cambiado {id_docente} → {id} para que ignore el registro actual
        'docente_email'         => 'required|valid_email|max_length[150]|is_unique[DOCENTE.docente_email,id_docente,{id}]',
        // 👇 Contraseña solo se valida si se envía
        'docente_password_hash' => 'if_exist|max_length[255]',
        'docente_telefono'      => 'permit_empty|max_length[20]',
        'docente_activo'        => 'permit_empty|in_list[0,1]',
        'docente_rol'           => 'permit_empty|in_list[docente,admin_centro,coordinador]'
    ];

    protected $validationMessages = [
        'docente_nombre' => [
            'required' => 'El nombre del docente es requerido'
        ],
        'docente_apellidos' => [
            'required' => 'Los apellidos del docente son requeridos'
        ],
        'docente_email' => [
            'required'     => 'El email es requerido',
            'valid_email'  => 'Debe proporcionar un email válido',
            'is_unique'    => 'Este email ya está registrado'
        ]
    ];

    protected $skipValidation = false;
    protected $cleanValidationRules = true;

    // Callbacks
    protected $allowCallbacks = true;
    protected $beforeInsert = ['hashPassword'];
    protected $beforeUpdate = ['hashPassword'];

    /**
     * Hashea la contraseña antes de insertar o actualizar
     *
     * @param array $data Datos del docente
     * @return array Datos con la contraseña hasheada
     */
    protected function hashPassword(array $data)
    {
        if (isset($data['data']['docente_password_hash'])) {
            $plain = $data['data']['docente_password_hash'];

            // Evita re-hashear si ya parece un hash bcrypt
            if (!is_string($plain) || !preg_match('/^\$2y\$/', $plain)) {
                $data['data']['docente_password_hash'] = password_hash($plain, PASSWORD_DEFAULT);
            }
        }
        return $data;
    }

    /**
     * Obtiene todos los docentes activos de un centro educativo específico
     *
     * @param int $idCentro ID del centro educativo
     * @return array Lista de docentes activos con datos del centro
     */
    public function getDocentesPorCentro($idCentro)
    {
        return $this->select('DOCENTE.*, CENTRO_EDUCATIVO.ce_nombre')
                    ->join('CENTRO_EDUCATIVO', 'CENTRO_EDUCATIVO.id_centro = DOCENTE.id_centro')
                    ->where('DOCENTE.id_centro', $idCentro)
                    ->where('DOCENTE.docente_activo', 1)
                    ->findAll();
    }

    /**
     * Busca un docente por su dirección de email
     *
     * @param string $email Dirección de email del docente
     * @return array|null Datos del docente encontrado o null si no existe
     */
    public function buscarPorEmail($email)
    {
        return $this->where('docente_email', $email)->first();
    }

    /**
     * Verifica las credenciales de un docente para autenticación
     *
     * @param string $email Email del docente
     * @param string $password Contraseña en texto plano
     * @return array|bool Datos del docente si las credenciales son válidas, false en caso contrario
     */
    public function verificarPassword($email, $password)
    {
        $docente = $this->buscarPorEmail($email);
        if ($docente && password_verify($password, $docente['docente_password_hash'])) {
            return $docente;
        }
        return false;
    }

    /*****************************************************************
     * MÉTODOS EXPLÍCITOS DE CRUD (envoltorios sobre Model)
     *****************************************************************/

    /**
     * Obtiene un docente por su ID.
     *
     * @param int $idDocente
     * @return array|null
     */
    public function obtenerDocentePorId(int $idDocente): ?array
    {
        return $this->find($idDocente);
    }

    /**
     * Obtiene todos los docentes (sin filtrar por centro ni estado).
     *
     * @return array
     */
    public function obtenerTodosLosDocentes(): array
    {
        return $this->findAll();
    }

    /**
     * Crea un nuevo docente.
     *
     * IMPORTANTE:
     * - Debes pasar 'docente_password_hash' con la contraseña en CLARO.
     *   El callback hashPassword se encargará de hashearla.
     *
     * @param array $data
     * @return int|false ID insertado o false si falla
     */
    public function crearDocente(array $data)
    {
        // Si no viene el rol, por defecto "docente"
        if (!isset($data['docente_rol'])) {
            $data['docente_rol'] = 'docente';
        }

        // Si no se marca docente_activo, lo activamos por defecto
        if (!isset($data['docente_activo'])) {
            $data['docente_activo'] = 1;
        }

        return $this->insert($data);
    }

    /**
     * Actualiza un docente existente.
     *
     * - Si en $data viene 'docente_password_hash', se interpreta como contraseña en claro
     *   y se hashea gracias al callback hashPassword.
     *
     * @param int   $idDocente
     * @param array $data
     * @return bool
     */
    public function actualizarDocente(int $idDocente, array $data): bool
    {
        return $this->update($idDocente, $data);
    }

    /**
     * Elimina (DELETE) un docente por su ID.
     *
     * @param int $idDocente
     * @return bool
     */
    public function eliminarDocente(int $idDocente): bool
    {
        return $this->delete($idDocente);
    }

    /*****************************************************************
     * GESTIÓN DE CONTRASEÑAS
     *****************************************************************/

    /**
     * Actualiza la contraseña de un docente recibiendo la contraseña en claro.
     *
     * @param int    $idDocente
     * @param string $plainPassword
     * @return bool
     */
    public function actualizarPassword(int $idDocente, string $plainPassword): bool
    {
        // Al pasar docente_password_hash con la contraseña en claro,
        // el callback hashPassword se encarga de hashearla.
        return $this->update($idDocente, [
            'docente_password_hash' => $plainPassword,
        ]);
    }

    /**
     * Genera una contraseña temporal para un docente a partir de su email,
     * la guarda (hasheada por el callback) y devuelve la contraseña en claro
     * para que el controlador pueda enviarla por email o mostrarla según tu lógica.
     *
     * @param string $email
     * @return string|null Contraseña temporal en claro o null si el docente no existe
     */
    public function generarPasswordTemporal(string $email): ?string
    {
        $docente = $this->buscarPorEmail($email);
        if (!$docente) {
            return null;
        }

        // 8 caracteres hexadecimales (4 bytes)
        $tempPassword = bin2hex(random_bytes(4));

        $ok = $this->actualizarPassword((int) $docente['id_docente'], $tempPassword);

        if (!$ok) {
            return null;
        }

        return $tempPassword;
    }
}
