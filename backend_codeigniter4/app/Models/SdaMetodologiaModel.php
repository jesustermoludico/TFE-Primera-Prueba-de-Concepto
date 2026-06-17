<?php

namespace App\Models;

use CodeIgniter\Model;

class SdaMetodologiaModel extends Model
{
    protected $table = 'SDA_METODOLOGIA';
    protected $primaryKey = 'id_sda_metodologia';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'id_sda',
        'id_metodologia',
        'sda_metodologia_notas_personalizacion',
        'sda_metodologia_recursos_especificos',
        'sda_metodologia_tic_utilizadas',
        'sda_metodologia_trabajo_individual',
        'sda_metodologia_trabajo_parejas',
        'sda_metodologia_trabajo_grupo_medio',
        'sda_metodologia_trabajo_grupo_grande'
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
        'id_metodologia' => 'required|is_natural_no_zero',
        'sda_metodologia_notas_personalizacion' => 'permit_empty',
        'sda_metodologia_recursos_especificos' => 'permit_empty',
        'sda_metodologia_tic_utilizadas' => 'permit_empty',
        'sda_metodologia_trabajo_individual' => 'permit_empty|in_list[0,1]',
        'sda_metodologia_trabajo_parejas' => 'permit_empty|in_list[0,1]',
        'sda_metodologia_trabajo_grupo_medio' => 'permit_empty|in_list[0,1]',
        'sda_metodologia_trabajo_grupo_grande' => 'permit_empty|in_list[0,1]'
    ];

    protected $validationMessages = [
        'id_sda' => [
            'required' => 'El ID de la situación de aprendizaje es requerido'
        ],
        'id_metodologia' => [
            'required' => 'El ID de la metodología es requerido'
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

    public function getMetodologiasPorSda($idSda)
    {
        return $this->select('SDA_METODOLOGIA.*, METODOLOGIA.metodologia_titulo, METODOLOGIA.metodologia_descripcion, SITUACION_APRENDIZAJE.sda_titulo')
                    ->join('METODOLOGIA', 'METODOLOGIA.id_metodologia = SDA_METODOLOGIA.id_metodologia')
                    ->join('SITUACION_APRENDIZAJE', 'SITUACION_APRENDIZAJE.id_sda = SDA_METODOLOGIA.id_sda')
                    ->where('SDA_METODOLOGIA.id_sda', $idSda)
                    ->findAll();
    }

    public function getSdasPorMetodologia($idMetodologia)
    {
        return $this->select('SDA_METODOLOGIA.*, SITUACION_APRENDIZAJE.sda_titulo, METODOLOGIA.metodologia_titulo')
                    ->join('SITUACION_APRENDIZAJE', 'SITUACION_APRENDIZAJE.id_sda = SDA_METODOLOGIA.id_sda')
                    ->join('METODOLOGIA', 'METODOLOGIA.id_metodologia = SDA_METODOLOGIA.id_metodologia')
                    ->where('SDA_METODOLOGIA.id_metodologia', $idMetodologia)
                    ->findAll();
    }
}