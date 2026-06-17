<?php

namespace App\Models;

use CodeIgniter\Model;

class ElementoBloqueModel extends Model
{
    protected $table = 'ELEMENTO_BLOQUE';
    protected $primaryKey = 'id_elemento';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'id_bloque',
        'elemento_contenidos_descripcion',
        'elemento_contenidos_orden'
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
        'id_bloque' => 'required|is_natural_no_zero',
        'elemento_contenidos_descripcion' => 'required',
        'elemento_contenidos_orden' => 'permit_empty|is_natural'
    ];

    protected $validationMessages = [
        'id_bloque' => [
            'required' => 'El ID del bloque es requerido'
        ],
        'elemento_contenidos_descripcion' => [
            'required' => 'La descripción del elemento es requerida'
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

    public function getElementosPorBloque($idBloque)
    {
        return $this->select('ELEMENTO_BLOQUE.*, BLOQUE_CONTENIDOS.contenido_titulo')
                    ->join('BLOQUE_CONTENIDOS', 'BLOQUE_CONTENIDOS.id_bloque = ELEMENTO_BLOQUE.id_bloque')
                    ->where('ELEMENTO_BLOQUE.id_bloque', $idBloque)
                    ->orderBy('elemento_contenidos_orden', 'ASC')
                    ->findAll();
    }

    public function getElementosPorModulo($idModulo)
    {
        return $this->select('ELEMENTO_BLOQUE.*, BLOQUE_CONTENIDOS.contenido_titulo, MODULO.modulo_titulo')
                    ->join('BLOQUE_CONTENIDOS', 'BLOQUE_CONTENIDOS.id_bloque = ELEMENTO_BLOQUE.id_bloque')
                    ->join('MODULO', 'MODULO.id_modulo = BLOQUE_CONTENIDOS.id_modulo')
                    ->where('MODULO.id_modulo', $idModulo)
                    ->orderBy('BLOQUE_CONTENIDOS.contenido_orden', 'ASC')
                    ->orderBy('elemento_contenidos_orden', 'ASC')
                    ->findAll();
    }

    public function getElementosConRelaciones()
    {
        return $this->select('ELEMENTO_BLOQUE.*, BLOQUE_CONTENIDOS.contenido_titulo, MODULO.modulo_titulo, CICLO_FORMATIVO.cf_nombre')
                    ->join('BLOQUE_CONTENIDOS', 'BLOQUE_CONTENIDOS.id_bloque = ELEMENTO_BLOQUE.id_bloque')
                    ->join('MODULO', 'MODULO.id_modulo = BLOQUE_CONTENIDOS.id_modulo')
                    ->join('CICLO_FORMATIVO', 'CICLO_FORMATIVO.id_ciclo = MODULO.id_ciclo')
                    ->orderBy('CICLO_FORMATIVO.cf_nombre', 'ASC')
                    ->orderBy('MODULO.modulo_titulo', 'ASC')
                    ->orderBy('BLOQUE_CONTENIDOS.contenido_orden', 'ASC')
                    ->orderBy('elemento_contenidos_orden', 'ASC')
                    ->findAll();
    }
}