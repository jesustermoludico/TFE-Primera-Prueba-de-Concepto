<?php

namespace App\Models;

use CodeIgniter\Model;

class ClaseHorarioModel extends Model
{
    protected $table = 'CLASE_HORARIO';
    protected $primaryKey = 'id_clase_horario';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'id_docente',
        'id_grupo',
        'id_centro',
        'horario_tipo',
        'horario_titulo',
        'horario_dia_semana',
        'horario_hora_inicio',
        'horario_hora_fin',
        'horario_aula',
        'horario_observaciones',
        'horario_color_hex'
    ];

    protected bool $allowEmptyInserts = false;
    protected bool $updateOnlyChanged = true;

    protected array $casts = [
        'horario_hora_inicio' => 'time',
        'horario_hora_fin' => 'time'
    ];
    protected array $castHandlers = [];

    // Dates
    protected $useTimestamps = true;
    protected $dateFormat = 'datetime';
    protected $createdField = 'horario_fecha_creacion';
    protected $updatedField = false;

    // Validation
    protected $validationRules = [
        'id_docente' => 'required|is_natural_no_zero',
        'id_grupo' => 'permit_empty|is_natural_no_zero',
        'id_centro' => 'required|is_natural_no_zero',
        'horario_tipo' => 'required|in_list[Clase,Descanso,Recreo,Viaje,Otro]',
        'horario_titulo' => 'required|max_length[300]',
        'horario_dia_semana' => 'required|greater_than[0]|less_than[8]',
        'horario_hora_inicio' => 'required',
        'horario_hora_fin' => 'required',
        'horario_aula' => 'permit_empty|max_length[100]',
        'horario_observaciones' => 'permit_empty',
        'horario_color_hex' => 'permit_empty|max_length[7]'
    ];

    protected $validationMessages = [
        'id_docente' => [
            'required' => 'El ID del docente es requerido'
        ],
        'id_centro' => [
            'required' => 'El ID del centro es requerido'
        ],
        'horario_tipo' => [
            'required' => 'El tipo de horario es requerido',
            'in_list' => 'El tipo debe ser: Clase, Descanso, Recreo, Viaje u Otro'
        ],
        'horario_titulo' => [
            'required' => 'El título del horario es requerido'
        ],
        'horario_dia_semana' => [
            'required' => 'El día de la semana es requerido',
            'greater_than' => 'El día debe estar entre 1 y 7',
            'less_than' => 'El día debe estar entre 1 y 7'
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

    public function getHorariosPorDocente($idDocente)
    {
        return $this->select('CLASE_HORARIO.*, DOCENTE.docente_nombre, DOCENTE.docente_apellidos, GRUPO.grupo_nombre, CENTRO_EDUCATIVO.ce_nombre')
                    ->join('DOCENTE', 'DOCENTE.id_docente = CLASE_HORARIO.id_docente')
                    ->join('GRUPO', 'GRUPO.id_grupo = CLASE_HORARIO.id_grupo', 'left')
                    ->join('CENTRO_EDUCATIVO', 'CENTRO_EDUCATIVO.id_centro = CLASE_HORARIO.id_centro')
                    ->where('CLASE_HORARIO.id_docente', $idDocente)
                    ->orderBy('horario_dia_semana', 'ASC')
                    ->orderBy('horario_hora_inicio', 'ASC')
                    ->findAll();
    }

    public function getHorariosPorCentro($idCentro)
    {
        return $this->select('CLASE_HORARIO.*, DOCENTE.docente_nombre, DOCENTE.docente_apellidos, GRUPO.grupo_nombre')
                    ->join('DOCENTE', 'DOCENTE.id_docente = CLASE_HORARIO.id_docente')
                    ->join('GRUPO', 'GRUPO.id_grupo = CLASE_HORARIO.id_grupo', 'left')
                    ->where('CLASE_HORARIO.id_centro', $idCentro)
                    ->orderBy('horario_dia_semana', 'ASC')
                    ->orderBy('horario_hora_inicio', 'ASC')
                    ->findAll();
    }

    public function getHorariosPorDia($diaSemana)
    {
        return $this->where('horario_dia_semana', $diaSemana)
                    ->orderBy('horario_hora_inicio', 'ASC')
                    ->findAll();
    }
}