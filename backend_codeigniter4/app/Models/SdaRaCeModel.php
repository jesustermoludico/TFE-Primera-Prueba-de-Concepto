<?php

namespace App\Models;

use CodeIgniter\Model;

class SdaRaCeModel extends Model
{
    protected $table = 'SDA_RA_CE';
    protected $primaryKey = 'id_sda_ra_ce';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'id_sda',
        'id_ce'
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
        'id_sda' => 'required|is_natural_no_zero',
        'id_ce' => 'required|is_natural_no_zero'
    ];

    protected $validationMessages = [
        'id_sda' => [
            'required' => 'El ID de la situación de aprendizaje es requerido'
        ],
        'id_ce' => [
            'required' => 'El ID del criterio de evaluación es requerido'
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

    public function getCriteriosPorSda($idSda)
    {
        return $this->select('SDA_RA_CE.*, CRITERIO_EVALUACION.ce_descripcion, RESULTADO_APRENDIZAJE.ra_descripcion, SITUACION_APRENDIZAJE.sda_titulo')
                    ->join('CRITERIO_EVALUACION', 'CRITERIO_EVALUACION.id_ce = SDA_RA_CE.id_ce')
                    ->join('RESULTADO_APRENDIZAJE', 'RESULTADO_APRENDIZAJE.id_ra = CRITERIO_EVALUACION.id_ra')
                    ->join('SITUACION_APRENDIZAJE', 'SITUACION_APRENDIZAJE.id_sda = SDA_RA_CE.id_sda')
                    ->where('SDA_RA_CE.id_sda', $idSda)
                    ->findAll();
    }

    public function getSdasPorCriterio($idCe)
    {
        return $this->select('SDA_RA_CE.*, CRITERIO_EVALUACION.ce_descripcion, SITUACION_APRENDIZAJE.sda_titulo')
                    ->join('CRITERIO_EVALUACION', 'CRITERIO_EVALUACION.id_ce = SDA_RA_CE.id_ce')
                    ->join('SITUACION_APRENDIZAJE', 'SITUACION_APRENDIZAJE.id_sda = SDA_RA_CE.id_sda')
                    ->where('SDA_RA_CE.id_ce', $idCe)
                    ->findAll();
    }
}