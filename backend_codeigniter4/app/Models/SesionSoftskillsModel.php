<?php

namespace App\Models;

use CodeIgniter\Model;

class SesionSoftskillsModel extends Model
{
    protected $table = 'SESION_SOFTSKILLS';
    protected $primaryKey = 'id_sesion_softskills';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'id_sesion',
        'id_softskills_items'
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
        'id_sesion' => 'required|is_natural_no_zero',
        'id_softskills_items' => 'required|is_natural_no_zero'
    ];

    protected $validationMessages = [
        'id_sesion' => [
            'required' => 'El ID de la sesión es requerido'
        ],
        'id_softskills_items' => [
            'required' => 'El ID del item de softskills es requerido'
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

    public function getSoftskillsPorSesion($idSesion)
    {
        return $this->select('SESION_SOFTSKILLS.*, SOFTSKILLS_ITEMS.sk_item_titulo, SOFTSKILLS_ITEMS.sk_item_descripcion, CATEGORIA_SOFTSKILLS.sk_cat_nombre, SESION.sesion_titulo')
                    ->join('SOFTSKILLS_ITEMS', 'SOFTSKILLS_ITEMS.id_softskills_items = SESION_SOFTSKILLS.id_softskills_items')
                    ->join('CATEGORIA_SOFTSKILLS', 'CATEGORIA_SOFTSKILLS.id_categoria = SOFTSKILLS_ITEMS.id_categoria')
                    ->join('SESION', 'SESION.id_sesion = SESION_SOFTSKILLS.id_sesion')
                    ->where('SESION_SOFTSKILLS.id_sesion', $idSesion)
                    ->findAll();
    }

    public function getSesionesPorSoftskill($idSoftskillItem)
    {
        return $this->select('SESION_SOFTSKILLS.*, SESION.sesion_titulo, SOFTSKILLS_ITEMS.sk_item_titulo')
                    ->join('SESION', 'SESION.id_sesion = SESION_SOFTSKILLS.id_sesion')
                    ->join('SOFTSKILLS_ITEMS', 'SOFTSKILLS_ITEMS.id_softskills_items = SESION_SOFTSKILLS.id_softskills_items')
                    ->where('SESION_SOFTSKILLS.id_softskills_items', $idSoftskillItem)
                    ->findAll();
    }
}