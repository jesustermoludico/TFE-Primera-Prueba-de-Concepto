<?php

namespace App\Models;

use CodeIgniter\Model;

class CategoriaSoftskillsModel extends Model
{
    protected $table = 'CATEGORIA_SOFTSKILLS';
    protected $primaryKey = 'id_categoria';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'sk_cat_nombre',
        'sk_cat_descripcion'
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
        'sk_cat_nombre' => 'required|max_length[200]|is_unique[CATEGORIA_SOFTSKILLS.sk_cat_nombre,id_categoria,{id_categoria}]',
        'sk_cat_descripcion' => 'permit_empty'
    ];

    protected $validationMessages = [
        'sk_cat_nombre' => [
            'required' => 'El nombre de la categoría es requerido',
            'is_unique' => 'Esta categoría ya existe'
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

    public function getCategoriasConItems()
    {
        return $this->select('CATEGORIA_SOFTSKILLS.*, COUNT(SOFTSKILLS_ITEMS.id_softskills_items) as total_items')
                    ->join('SOFTSKILLS_ITEMS', 'SOFTSKILLS_ITEMS.id_categoria = CATEGORIA_SOFTSKILLS.id_categoria', 'left')
                    ->groupBy('CATEGORIA_SOFTSKILLS.id_categoria')
                    ->findAll();
    }
}