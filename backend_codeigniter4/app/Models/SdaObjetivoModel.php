<?php

namespace App\Models;

use CodeIgniter\Model;

class SdaObjetivoModel extends Model
{
    protected $table = 'SDA_OBJETIVO';
    protected $primaryKey = 'id_sda_objetivo';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'id_sda',
        'id_objetivo_general'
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
        'id_objetivo_general' => 'required|is_natural_no_zero'
    ];

    protected $validationMessages = [
        'id_sda' => [
            'required' => 'El ID de la situación de aprendizaje es requerido'
        ],
        'id_objetivo_general' => [
            'required' => 'El ID del objetivo general es requerido'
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

    public function getObjetivosPorSda($idSda)
    {
        return $this->select('SDA_OBJETIVO.*, OBJETIVO_GENERAL.og_descripcion, SITUACION_APRENDIZAJE.sda_titulo')
                    ->join('OBJETIVO_GENERAL', 'OBJETIVO_GENERAL.id_objetivo_general = SDA_OBJETIVO.id_objetivo_general')
                    ->join('SITUACION_APRENDIZAJE', 'SITUACION_APRENDIZAJE.id_sda = SDA_OBJETIVO.id_sda')
                    ->where('SDA_OBJETIVO.id_sda', $idSda)
                    ->findAll();
    }

    public function getSdasPorObjetivo($idObjetivo)
    {
        return $this->select('SDA_OBJETIVO.*, SITUACION_APRENDIZAJE.sda_titulo, OBJETIVO_GENERAL.og_descripcion')
                    ->join('SITUACION_APRENDIZAJE', 'SITUACION_APRENDIZAJE.id_sda = SDA_OBJETIVO.id_sda')
                    ->join('OBJETIVO_GENERAL', 'OBJETIVO_GENERAL.id_objetivo_general = SDA_OBJETIVO.id_objetivo_general')
                    ->where('SDA_OBJETIVO.id_objetivo_general', $idObjetivo)
                    ->findAll();
    }
}