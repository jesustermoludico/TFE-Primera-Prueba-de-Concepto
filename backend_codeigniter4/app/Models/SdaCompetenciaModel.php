<?php

namespace App\Models;

use CodeIgniter\Model;

class SdaCompetenciaModel extends Model
{
    protected $table = 'SDA_COMPETENCIA';
    protected $primaryKey = 'id_sda_competencia';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'id_sda',
        'id_competencia'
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
        'id_competencia' => 'required|is_natural_no_zero'
    ];

    protected $validationMessages = [
        'id_sda' => [
            'required' => 'El ID de la situación de aprendizaje es requerido'
        ],
        'id_competencia' => [
            'required' => 'El ID de la competencia es requerido'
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

    public function getCompetenciasPorSda($idSda)
    {
        return $this->select('SDA_COMPETENCIA.*, COMPETENCIA_CPPS.ccps_letra, COMPETENCIA_CPPS.ccps_descripcion, SITUACION_APRENDIZAJE.sda_titulo')
                    ->join('COMPETENCIA_CPPS', 'COMPETENCIA_CPPS.id_competencia = SDA_COMPETENCIA.id_competencia')
                    ->join('SITUACION_APRENDIZAJE', 'SITUACION_APRENDIZAJE.id_sda = SDA_COMPETENCIA.id_sda')
                    ->where('SDA_COMPETENCIA.id_sda', $idSda)
                    ->findAll();
    }

    public function getSdasPorCompetencia($idCompetencia)
    {
        return $this->select('SDA_COMPETENCIA.*, SITUACION_APRENDIZAJE.sda_titulo, COMPETENCIA_CPPS.ccps_letra, COMPETENCIA_CPPS.ccps_descripcion')
                    ->join('SITUACION_APRENDIZAJE', 'SITUACION_APRENDIZAJE.id_sda = SDA_COMPETENCIA.id_sda')
                    ->join('COMPETENCIA_CPPS', 'COMPETENCIA_CPPS.id_competencia = SDA_COMPETENCIA.id_competencia')
                    ->where('SDA_COMPETENCIA.id_competencia', $idCompetencia)
                    ->findAll();
    }
}