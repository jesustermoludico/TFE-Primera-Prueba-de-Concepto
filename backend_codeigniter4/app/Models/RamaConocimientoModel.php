<?php

namespace App\Models;

use CodeIgniter\Model;

class RamaConocimientoModel extends Model
{
    protected $table = 'RAMA_CONOCIMIENTO';
    protected $primaryKey = 'id_rama';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'rc_nombre',
        'rc_codigo'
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
        'rc_nombre' => 'required|max_length[200]|is_unique[RAMA_CONOCIMIENTO.rc_nombre,id_rama,{id_rama}]',
        'rc_codigo' => 'permit_empty|max_length[20]'
    ];

    protected $validationMessages = [
        'rc_nombre' => [
            'required' => 'El nombre de la rama de conocimiento es requerido',
            'is_unique' => 'Esta rama de conocimiento ya existe'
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
        return $this->where('rc_codigo', $codigo)->first();
    }

    public function getRamasConCiclos()
    {
        return $this->select('RAMA_CONOCIMIENTO.*, COUNT(CICLO_FORMATIVO.id_ciclo) as total_ciclos')
                    ->join('CICLO_FORMATIVO', 'CICLO_FORMATIVO.cf_id_rama = RAMA_CONOCIMIENTO.id_rama', 'left')
                    ->groupBy('RAMA_CONOCIMIENTO.id_rama')
                    ->findAll();
    }
}