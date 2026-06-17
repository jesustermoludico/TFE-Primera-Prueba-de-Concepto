<?php

namespace App\Models;

use CodeIgniter\Model;

class DiarioClaseModel extends Model
{
    protected $table = 'DIARIO_CLASE';
    protected $primaryKey = 'id_diario';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'id_clase_horario',
        'id_sesion',
        'diario_fecha',
        'diario_descripcion',
        'diario_observaciones'
    ];

    protected bool $allowEmptyInserts = false;
    protected bool $updateOnlyChanged = true;

    protected array $casts = [
        'diario_fecha' => 'date'
    ];
    protected array $castHandlers = [];

    // Dates
    protected $useTimestamps = true;
    protected $dateFormat = 'datetime';
    protected $createdField = 'diario_fecha_creacion';
    protected $updatedField = false;

    // Validation
    protected $validationRules = [
        'id_clase_horario' => 'required|is_natural_no_zero',
        'id_sesion' => 'permit_empty|is_natural_no_zero',
        'diario_fecha' => 'required|valid_date',
        'diario_descripcion' => 'permit_empty',
        'diario_observaciones' => 'permit_empty'
    ];

    protected $validationMessages = [
        'id_clase_horario' => [
            'required' => 'El ID del horario de clase es requerido'
        ],
        'diario_fecha' => [
            'required' => 'La fecha del diario es requerida',
            'valid_date' => 'Debe proporcionar una fecha válida'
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

    public function getDiariosPorDocente($idDocente)
    {
        return $this->select('DIARIO_CLASE.*, CLASE_HORARIO.horario_titulo, DOCENTE.docente_nombre, DOCENTE.docente_apellidos, SESION.sesion_titulo')
                    ->join('CLASE_HORARIO', 'CLASE_HORARIO.id_clase_horario = DIARIO_CLASE.id_clase_horario')
                    ->join('DOCENTE', 'DOCENTE.id_docente = CLASE_HORARIO.id_docente')
                    ->join('SESION', 'SESION.id_sesion = DIARIO_CLASE.id_sesion', 'left')
                    ->where('CLASE_HORARIO.id_docente', $idDocente)
                    ->orderBy('diario_fecha', 'DESC')
                    ->findAll();
    }

    public function getDiariosPorFecha($fecha)
    {
        return $this->select('DIARIO_CLASE.*, CLASE_HORARIO.horario_titulo, DOCENTE.docente_nombre, DOCENTE.docente_apellidos')
                    ->join('CLASE_HORARIO', 'CLASE_HORARIO.id_clase_horario = DIARIO_CLASE.id_clase_horario')
                    ->join('DOCENTE', 'DOCENTE.id_docente = CLASE_HORARIO.id_docente')
                    ->where('diario_fecha', $fecha)
                    ->findAll();
    }

    public function getDiariosPorSesion($idSesion)
    {
        return $this->select('DIARIO_CLASE.*, CLASE_HORARIO.horario_titulo, SESION.sesion_titulo')
                    ->join('CLASE_HORARIO', 'CLASE_HORARIO.id_clase_horario = DIARIO_CLASE.id_clase_horario')
                    ->join('SESION', 'SESION.id_sesion = DIARIO_CLASE.id_sesion')
                    ->where('DIARIO_CLASE.id_sesion', $idSesion)
                    ->orderBy('diario_fecha', 'ASC')
                    ->findAll();
    }
}