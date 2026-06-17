<?php

namespace App\Models;

use CodeIgniter\Model;

class BloqueContenidosModel extends Model
{
    protected $table = 'BLOQUE_CONTENIDOS';
    protected $primaryKey = 'id_bloque';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'id_modulo',
        'contenido_titulo',
        'contenido_orden'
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
        'id_modulo' => 'required|is_natural_no_zero',
        'contenido_titulo' => 'required|max_length[300]',
        'contenido_orden' => 'permit_empty|is_natural'
    ];

    protected $validationMessages = [
        'id_modulo' => [
            'required' => 'El ID del módulo es requerido'
        ],
        'contenido_titulo' => [
            'required' => 'El título del bloque de contenidos es requerido'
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

    public function getBloquesPorModulo($idModulo)
    {
        return $this->select('BLOQUE_CONTENIDOS.*, MODULO.modulo_titulo')
                    ->join('MODULO', 'MODULO.id_modulo = BLOQUE_CONTENIDOS.id_modulo')
                    ->where('BLOQUE_CONTENIDOS.id_modulo', $idModulo)
                    ->orderBy('contenido_orden', 'ASC')
                    ->findAll();
    }

    public function getBloquesConModulo()
    {
        return $this->select('BLOQUE_CONTENIDOS.*, MODULO.modulo_titulo, CICLO_FORMATIVO.cf_nombre')
                    ->join('MODULO', 'MODULO.id_modulo = BLOQUE_CONTENIDOS.id_modulo')
                    ->join('CICLO_FORMATIVO', 'CICLO_FORMATIVO.id_ciclo = MODULO.id_ciclo')
                    ->orderBy('CICLO_FORMATIVO.cf_nombre', 'ASC')
                    ->orderBy('MODULO.modulo_titulo', 'ASC')
                    ->orderBy('contenido_orden', 'ASC')
                    ->findAll();
    }
}