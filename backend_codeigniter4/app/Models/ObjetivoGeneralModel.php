<?php

namespace App\Models;

use CodeIgniter\Model;

class ObjetivoGeneralModel extends Model
{
    protected $table = 'OBJETIVO_GENERAL';
    protected $primaryKey = 'id_objetivo_general';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'id_ciclo',
        'og_descripcion',
        'og_orden'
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
        'og_descripcion' => 'required',
        'og_orden' => 'permit_empty|is_natural'
    ];

    protected $validationMessages = [
        'id_ciclo' => [
            'required' => 'El ID del ciclo es requerido'
        ],
        'og_descripcion' => [
            'required' => 'La descripción del objetivo general es requerida'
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

    public function getObjetivosPorCiclo($idCiclo)
    {
        return $this->select('OBJETIVO_GENERAL.*, CICLO_FORMATIVO.cf_nombre')
                    ->join('CICLO_FORMATIVO', 'CICLO_FORMATIVO.id_ciclo = OBJETIVO_GENERAL.id_ciclo')
                    ->where('OBJETIVO_GENERAL.id_ciclo', $idCiclo)
                    ->orderBy('og_orden', 'ASC')
                    ->findAll();
    }

    public function getObjetivosConCiclo()
    {
        return $this->select('OBJETIVO_GENERAL.*, CICLO_FORMATIVO.cf_nombre')
                    ->join('CICLO_FORMATIVO', 'CICLO_FORMATIVO.id_ciclo = OBJETIVO_GENERAL.id_ciclo')
                    ->orderBy('CICLO_FORMATIVO.cf_nombre', 'ASC')
                    ->orderBy('og_orden', 'ASC')
                    ->findAll();
    }
}