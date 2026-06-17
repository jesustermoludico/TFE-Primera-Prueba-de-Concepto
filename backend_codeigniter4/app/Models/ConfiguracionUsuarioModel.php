<?php

namespace App\Models;

use CodeIgniter\Model;

class ConfiguracionUsuarioModel extends Model
{
    protected $table = 'CONFIGURACION_USUARIO';
    protected $primaryKey = 'id_configuracion';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'id_docente',
        'config_tema',
        'config_idioma',
        'config_notificaciones'
    ];

    protected bool $allowEmptyInserts = false;
    protected bool $updateOnlyChanged = true;

    protected array $casts = [];
    protected array $castHandlers = [];

    // Dates
    protected $useTimestamps = true;
    protected $dateFormat = 'datetime';
    protected $createdField = false;
    protected $updatedField = 'config_fecha_actualizacion';

    // Validation
    protected $validationRules = [
        'id_docente' => 'required|is_natural_no_zero|is_unique[CONFIGURACION_USUARIO.id_docente,id_configuracion,{id_configuracion}]',
        'config_tema' => 'permit_empty|in_list[light,dark]',
        'config_idioma' => 'permit_empty|max_length[10]',
        'config_notificaciones' => 'permit_empty|in_list[0,1]'
    ];

    protected $validationMessages = [
        'id_docente' => [
            'required' => 'El ID del docente es requerido',
            'is_unique' => 'Este docente ya tiene configuración'
        ],
        'config_tema' => [
            'in_list' => 'El tema debe ser light o dark'
        ]
    ];

    protected $skipValidation = false;
    protected $cleanValidationRules = true;

    // Callbacks
    protected $allowCallbacks = true;
    protected $beforeInsert = [];
    protected $afterInsert = [];
    protected $beforeUpdate = [];
    protected $afterUpdate = [];
    protected $beforeFind = [];
    protected $afterFind = [];
    protected $beforeDelete = [];
    protected $afterDelete = [];

    public function getConfiguracionPorDocente($idDocente)
    {
        return $this->select('CONFIGURACION_USUARIO.*, DOCENTE.docente_nombre, DOCENTE.docente_apellidos')
                    ->join('DOCENTE', 'DOCENTE.id_docente = CONFIGURACION_USUARIO.id_docente')
                    ->where('CONFIGURACION_USUARIO.id_docente', $idDocente)
                    ->first();
    }

    public function crearConfiguracionDefecto($idDocente)
    {
        $data = [
            'id_docente' => $idDocente,
            'config_tema' => 'light',
            'config_idioma' => 'es',
            'config_notificaciones' => 1
        ];

        return $this->insert($data);
    }
}