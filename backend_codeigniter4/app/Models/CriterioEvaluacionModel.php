<?php

namespace App\Models;

use CodeIgniter\Model;

class CriterioEvaluacionModel extends Model
{
    protected $table = 'CRITERIO_EVALUACION';
    protected $primaryKey = 'id_ce';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'id_ra',
        'ce_descripcion',
        'ce_orden'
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
        'id_ra' => 'required|is_natural_no_zero',
        'ce_descripcion' => 'required',
        'ce_orden' => 'permit_empty|is_natural'
    ];

    protected $validationMessages = [
        'id_ra' => [
            'required' => 'El ID del resultado de aprendizaje es requerido'
        ],
        'ce_descripcion' => [
            'required' => 'La descripción del criterio de evaluación es requerida'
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

    public function getCriteriosPorRA($idRa)
    {
        return $this->select('CRITERIO_EVALUACION.*, RESULTADO_APRENDIZAJE.ra_descripcion')
                    ->join('RESULTADO_APRENDIZAJE', 'RESULTADO_APRENDIZAJE.id_ra = CRITERIO_EVALUACION.id_ra')
                    ->where('CRITERIO_EVALUACION.id_ra', $idRa)
                    ->orderBy('ce_orden', 'ASC')
                    ->findAll();
    }

    public function getCriteriosPorModulo($idModulo)
    {
        return $this->select('CRITERIO_EVALUACION.*, RESULTADO_APRENDIZAJE.ra_descripcion, MODULO.modulo_titulo')
                    ->join('RESULTADO_APRENDIZAJE', 'RESULTADO_APRENDIZAJE.id_ra = CRITERIO_EVALUACION.id_ra')
                    ->join('MODULO', 'MODULO.id_modulo = RESULTADO_APRENDIZAJE.id_modulo')
                    ->where('MODULO.id_modulo', $idModulo)
                    ->orderBy('RESULTADO_APRENDIZAJE.ra_orden', 'ASC')
                    ->orderBy('ce_orden', 'ASC')
                    ->findAll();
    }

    public function getCriteriosConRelaciones()
    {
        return $this->select('CRITERIO_EVALUACION.*, RESULTADO_APRENDIZAJE.ra_descripcion, MODULO.modulo_titulo, CICLO_FORMATIVO.cf_nombre')
                    ->join('RESULTADO_APRENDIZAJE', 'RESULTADO_APRENDIZAJE.id_ra = CRITERIO_EVALUACION.id_ra')
                    ->join('MODULO', 'MODULO.id_modulo = RESULTADO_APRENDIZAJE.id_modulo')
                    ->join('CICLO_FORMATIVO', 'CICLO_FORMATIVO.id_ciclo = MODULO.id_ciclo')
                    ->orderBy('CICLO_FORMATIVO.cf_nombre', 'ASC')
                    ->orderBy('MODULO.modulo_titulo', 'ASC')
                    ->orderBy('RESULTADO_APRENDIZAJE.ra_orden', 'ASC')
                    ->orderBy('ce_orden', 'ASC')
                    ->findAll();
    }
}