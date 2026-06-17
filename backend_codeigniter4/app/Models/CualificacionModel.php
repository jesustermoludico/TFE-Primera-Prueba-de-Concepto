<?php

namespace App\Models;

use CodeIgniter\Model;

class CualificacionModel extends Model
{
    protected $table = 'CUALIFICACION';
    protected $primaryKey = 'id_cualificacion';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'id_ciclo',
        'cualificacion_tipo',
        'cualificacion_titulo_cualificacion',
        'cualificacion_codigo',
        'cualificacion_titulo_asociado'
    ];

    protected bool $allowEmptyInserts = false;
    protected bool $updateOnlyChanged = true;

    protected array $casts = [];
    protected array $castHandlers = [];

    // Dates
    protected $useTimestamps = false;
    protected $dateFormat = 'datetime';

    // Validation
    protected $validationRules = [
        'id_ciclo' => 'required|is_natural_no_zero',
        'cualificacion_tipo' => 'permit_empty|in_list[completa,incompleta]',
        'cualificacion_titulo_cualificacion' => 'required|max_length[300]',
        'cualificacion_codigo' => 'permit_empty|max_length[50]',
        'cualificacion_titulo_asociado' => 'permit_empty|max_length[300]'
    ];

    protected $validationMessages = [
        'id_ciclo' => [
            'required' => 'El ID del ciclo es requerido'
        ],
        'cualificacion_titulo_cualificacion' => [
            'required' => 'El título de la cualificación es requerido'
        ],
        'cualificacion_tipo' => [
            'in_list' => 'El tipo debe ser completa o incompleta'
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

    public function getCualificacionesPorCiclo($idCiclo)
    {
        return $this->select('CUALIFICACION.*, CICLO_FORMATIVO.cf_nombre')
                    ->join('CICLO_FORMATIVO', 'CICLO_FORMATIVO.id_ciclo = CUALIFICACION.id_ciclo')
                    ->where('CUALIFICACION.id_ciclo', $idCiclo)
                    ->findAll();
    }

    public function getCualificacionesPorTipo($tipo)
    {
        return $this->where('cualificacion_tipo', $tipo)->findAll();
    }

    public function getCualificacionesConCiclo()
    {
        return $this->select('CUALIFICACION.*, CICLO_FORMATIVO.cf_nombre')
                    ->join('CICLO_FORMATIVO', 'CICLO_FORMATIVO.id_ciclo = CUALIFICACION.id_ciclo')
                    ->orderBy('CICLO_FORMATIVO.cf_nombre', 'ASC')
                    ->findAll();
    }
}