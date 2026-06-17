<?php

namespace App\Models;

use CodeIgniter\Model;

class FamiliaProfesionalModel extends Model
{
    protected $table = 'FAMILIA_PROFESIONAL';
    protected $primaryKey = 'id_familia';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'fp_nombre',
        'fp_codigo'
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
        'fp_nombre' => 'required|max_length[200]|is_unique[FAMILIA_PROFESIONAL.fp_nombre,id_familia,{id_familia}]',
        'fp_codigo' => 'permit_empty|max_length[20]'
    ];

    protected $validationMessages = [
        'fp_nombre' => [
            'required' => 'El nombre de la familia profesional es requerido',
            'is_unique' => 'Esta familia profesional ya existe'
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

    public function buscarPorCodigo($codigo)
    {
        return $this->where('fp_codigo', $codigo)->first();
    }

    public function getFamiliasConCiclos()
    {
        return $this->select('FAMILIA_PROFESIONAL.*, COUNT(CICLO_FORMATIVO.id_ciclo) as total_ciclos')
                    ->join('CICLO_FORMATIVO', 'CICLO_FORMATIVO.cf_id_familia = FAMILIA_PROFESIONAL.id_familia', 'left')
                    ->groupBy('FAMILIA_PROFESIONAL.id_familia')
                    ->findAll();
    }
}