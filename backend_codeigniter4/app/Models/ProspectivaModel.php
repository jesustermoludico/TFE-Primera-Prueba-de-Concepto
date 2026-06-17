<?php

namespace App\Models;

use CodeIgniter\Model;

class ProspectivaModel extends Model
{
    protected $table = 'PROSPECTIVA';
    protected $primaryKey = 'id_prospectiva';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'id_ciclo',
        'prospectiva_descripcion',
        'prospectiva_orden'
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
        'prospectiva_descripcion' => 'required',
        'prospectiva_orden' => 'permit_empty|is_natural'
    ];

    protected $validationMessages = [
        'id_ciclo' => [
            'required' => 'El ID del ciclo es requerido'
        ],
        'prospectiva_descripcion' => [
            'required' => 'La descripción de la prospectiva es requerida'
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

    public function getProspectivasPorCiclo($idCiclo)
    {
        return $this->select('PROSPECTIVA.*, CICLO_FORMATIVO.cf_nombre')
                    ->join('CICLO_FORMATIVO', 'CICLO_FORMATIVO.id_ciclo = PROSPECTIVA.id_ciclo')
                    ->where('PROSPECTIVA.id_ciclo', $idCiclo)
                    ->orderBy('prospectiva_orden', 'ASC')
                    ->findAll();
    }

    public function getProspectivasConCiclo()
    {
        return $this->select('PROSPECTIVA.*, CICLO_FORMATIVO.cf_nombre')
                    ->join('CICLO_FORMATIVO', 'CICLO_FORMATIVO.id_ciclo = PROSPECTIVA.id_ciclo')
                    ->orderBy('CICLO_FORMATIVO.cf_nombre', 'ASC')
                    ->orderBy('prospectiva_orden', 'ASC')
                    ->findAll();
    }
}