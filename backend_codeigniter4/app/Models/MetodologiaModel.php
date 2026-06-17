<?php

namespace App\Models;

use CodeIgniter\Model;

class MetodologiaModel extends Model
{
    protected $table = 'METODOLOGIA';
    protected $primaryKey = 'id_metodologia';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'metodologia_titulo',
        'metodologia_descripcion',
        'metodologia_sugerencias_implementacion',
        'metodologia_consejos',
        'metodologia_categoria',
        'metodologia_activa'
    ];

    protected bool $allowEmptyInserts = false;
    protected bool $updateOnlyChanged = true;

    protected array $casts = [];
    protected array $castHandlers = [];

    // Dates
    protected $useTimestamps = true;
    protected $dateFormat = 'datetime';
    protected $createdField = 'metodologia_fecha_creacion';
    protected $updatedField = false;

    // Validation
    protected $validationRules = [
        'metodologia_titulo' => 'required|max_length[200]',
        'metodologia_descripcion' => 'required',
        'metodologia_sugerencias_implementacion' => 'permit_empty',
        'metodologia_consejos' => 'permit_empty',
        'metodologia_categoria' => 'permit_empty|max_length[100]',
        'metodologia_activa' => 'permit_empty|in_list[0,1]'
    ];

    protected $validationMessages = [
        'metodologia_titulo' => [
            'required' => 'El título de la metodología es requerido'
        ],
        'metodologia_descripcion' => [
            'required' => 'La descripción de la metodología es requerida'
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

    public function getMetodologiasActivas()
    {
        return $this->where('metodologia_activa', 1)->findAll();
    }

    public function getMetodologiasPorCategoria($categoria)
    {
        return $this->where('metodologia_categoria', $categoria)->findAll();
    }
}