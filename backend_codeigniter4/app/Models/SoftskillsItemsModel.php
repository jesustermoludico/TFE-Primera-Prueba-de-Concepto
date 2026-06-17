<?php

namespace App\Models;

use CodeIgniter\Model;

class SoftskillsItemsModel extends Model
{
    protected $table = 'SOFTSKILLS_ITEMS';
    protected $primaryKey = 'id_softskills_items';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'id_categoria',
        'sk_item_titulo',
        'sk_item_descripcion'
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
        'id_categoria' => 'required|is_natural_no_zero',
        'sk_item_titulo' => 'required|max_length[300]',
        'sk_item_descripcion' => 'required'
    ];

    protected $validationMessages = [
        'id_categoria' => [
            'required' => 'El ID de la categoría es requerido'
        ],
        'sk_item_titulo' => [
            'required' => 'El título del item es requerido'
        ],
        'sk_item_descripcion' => [
            'required' => 'La descripción del item es requerida'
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

    public function getItemsPorCategoria($idCategoria)
    {
        return $this->select('SOFTSKILLS_ITEMS.*, CATEGORIA_SOFTSKILLS.sk_cat_nombre')
                    ->join('CATEGORIA_SOFTSKILLS', 'CATEGORIA_SOFTSKILLS.id_categoria = SOFTSKILLS_ITEMS.id_categoria')
                    ->where('SOFTSKILLS_ITEMS.id_categoria', $idCategoria)
                    ->findAll();
    }

    public function getItemsConCategoria()
    {
        return $this->select('SOFTSKILLS_ITEMS.*, CATEGORIA_SOFTSKILLS.sk_cat_nombre')
                    ->join('CATEGORIA_SOFTSKILLS', 'CATEGORIA_SOFTSKILLS.id_categoria = SOFTSKILLS_ITEMS.id_categoria')
                    ->orderBy('CATEGORIA_SOFTSKILLS.sk_cat_nombre', 'ASC')
                    ->findAll();
    }
}