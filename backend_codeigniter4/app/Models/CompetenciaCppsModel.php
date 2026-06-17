<?php

namespace App\Models;

use CodeIgniter\Model;

class CompetenciaCppsModel extends Model
{
    protected $table = 'COMPETENCIA_CPPS';
    protected $primaryKey = 'id_competencia';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'id_ciclo',
        'ccps_letra',
        'ccps_descripcion',
        'ccps_orden'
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
        'ccps_letra' => 'required|max_length[5]',
        'ccps_descripcion' => 'required',
        'ccps_orden' => 'permit_empty|is_natural'
    ];

    protected $validationMessages = [
        'id_ciclo' => [
            'required' => 'El ID del ciclo es requerido'
        ],
        'ccps_letra' => [
            'required' => 'La letra de la competencia es requerida'
        ],
        'ccps_descripcion' => [
            'required' => 'La descripción de la competencia es requerida'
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

    public function getCompetenciasPorCiclo($idCiclo)
    {
        return $this->select('COMPETENCIA_CPPS.*, CICLO_FORMATIVO.cf_nombre')
                    ->join('CICLO_FORMATIVO', 'CICLO_FORMATIVO.id_ciclo = COMPETENCIA_CPPS.id_ciclo')
                    ->where('COMPETENCIA_CPPS.id_ciclo', $idCiclo)
                    ->orderBy('ccps_orden', 'ASC')
                    ->findAll();
    }

    public function getCompetenciasConCiclo()
    {
        return $this->select('COMPETENCIA_CPPS.*, CICLO_FORMATIVO.cf_nombre')
                    ->join('CICLO_FORMATIVO', 'CICLO_FORMATIVO.id_ciclo = COMPETENCIA_CPPS.id_ciclo')
                    ->orderBy('CICLO_FORMATIVO.cf_nombre', 'ASC')
                    ->orderBy('ccps_orden', 'ASC')
                    ->findAll();
    }
}