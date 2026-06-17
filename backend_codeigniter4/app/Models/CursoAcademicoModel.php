<?php

namespace App\Models;

use CodeIgniter\Model;

class CursoAcademicoModel extends Model
{
    protected $table = 'CURSO_ACADEMICO';
    protected $primaryKey = 'id_curso';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'ca_anio_inicio',
        'ca_anio_fin',
        'ca_codigo',
        'ca_activo',
        'ca_fecha_inicio',
        'ca_fecha_fin'
    ];

    protected bool $allowEmptyInserts = false;
    protected bool $updateOnlyChanged = true;

    protected array $casts = [
        'ca_fecha_inicio' => 'date',
        'ca_fecha_fin' => 'date'
    ];
    protected array $castHandlers = [];

    // Dates
    protected $useTimestamps = false;
    protected $dateFormat = 'datetime';

    // Validation
    protected $validationRules = [
        'ca_anio_inicio' => 'required|is_natural|exact_length[4]',
        'ca_anio_fin' => 'required|is_natural|exact_length[4]',
        'ca_codigo' => 'required|max_length[20]|is_unique[CURSO_ACADEMICO.ca_codigo,id_curso,{id_curso}]',
        'ca_activo' => 'permit_empty|in_list[0,1]',
        'ca_fecha_inicio' => 'permit_empty|valid_date',
        'ca_fecha_fin' => 'permit_empty|valid_date'
    ];

    protected $validationMessages = [
        'ca_anio_inicio' => [
            'required' => 'El año de inicio es requerido',
            'exact_length' => 'El año debe tener 4 dígitos'
        ],
        'ca_anio_fin' => [
            'required' => 'El año de fin es requerido',
            'exact_length' => 'El año debe tener 4 dígitos'
        ],
        'ca_codigo' => [
            'required' => 'El código del curso es requerido',
            'is_unique' => 'Este código ya existe'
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

    public function getCursoActivo()
    {
        return $this->where('ca_activo', 1)->first();
    }

    public function getCursosPorAnio($anio)
    {
        return $this->where('ca_anio_inicio <=', $anio)
                    ->where('ca_anio_fin >=', $anio)
                    ->findAll();
    }
}