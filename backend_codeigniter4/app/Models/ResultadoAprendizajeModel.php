<?php

namespace App\Models;

use CodeIgniter\Model;

class ResultadoAprendizajeModel extends Model
{
    protected $table = 'RESULTADO_APRENDIZAJE';
    protected $primaryKey = 'id_ra';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'id_modulo',
        'ra_descripcion',
        'ra_orden'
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
        'id_modulo' => 'required|is_natural_no_zero',
        'ra_descripcion' => 'required',
        'ra_orden' => 'permit_empty|is_natural'
    ];

    protected $validationMessages = [
        'id_modulo' => [
            'required' => 'El ID del módulo es requerido'
        ],
        'ra_descripcion' => [
            'required' => 'La descripción del resultado de aprendizaje es requerida'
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

    public function getResultadosPorModulo($idModulo)
    {
        return $this->select('RESULTADO_APRENDIZAJE.*, MODULO.modulo_titulo')
                    ->join('MODULO', 'MODULO.id_modulo = RESULTADO_APRENDIZAJE.id_modulo')
                    ->where('RESULTADO_APRENDIZAJE.id_modulo', $idModulo)
                    ->orderBy('ra_orden', 'ASC')
                    ->findAll();
    }

    public function getResultadosConModulo()
    {
        return $this->select('RESULTADO_APRENDIZAJE.*, MODULO.modulo_titulo, CICLO_FORMATIVO.cf_nombre')
                    ->join('MODULO', 'MODULO.id_modulo = RESULTADO_APRENDIZAJE.id_modulo')
                    ->join('CICLO_FORMATIVO', 'CICLO_FORMATIVO.id_ciclo = MODULO.id_ciclo')
                    ->orderBy('CICLO_FORMATIVO.cf_nombre', 'ASC')
                    ->orderBy('MODULO.modulo_titulo', 'ASC')
                    ->orderBy('ra_orden', 'ASC')
                    ->findAll();
    }
}