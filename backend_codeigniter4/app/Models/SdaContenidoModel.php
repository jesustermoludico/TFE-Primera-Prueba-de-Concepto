<?php

namespace App\Models;

use CodeIgniter\Model;

class SdaContenidoModel extends Model
{
    protected $table = 'SDA_CONTENIDO';
    protected $primaryKey = 'id_sda_contenido';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'id_sda',
        'id_bloque',
        'id_elemento'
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
        'id_bloque' => 'required|is_natural_no_zero',
        'id_elemento' => 'required|is_natural_no_zero'
    ];

    protected $validationMessages = [
        'id_sda' => [
            'required' => 'El ID de la situación de aprendizaje es requerido'
        ],
        'id_bloque' => [
            'required' => 'El ID del bloque es requerido'
        ],
        'id_elemento' => [
            'required' => 'El ID del elemento es requerido'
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

    public function getContenidosPorSda($idSda)
    {
        return $this->select('SDA_CONTENIDO.*, BLOQUE_CONTENIDOS.contenido_titulo, ELEMENTO_BLOQUE.elemento_contenidos_descripcion, SITUACION_APRENDIZAJE.sda_titulo')
                    ->join('BLOQUE_CONTENIDOS', 'BLOQUE_CONTENIDOS.id_bloque = SDA_CONTENIDO.id_bloque')
                    ->join('ELEMENTO_BLOQUE', 'ELEMENTO_BLOQUE.id_elemento = SDA_CONTENIDO.id_elemento')
                    ->join('SITUACION_APRENDIZAJE', 'SITUACION_APRENDIZAJE.id_sda = SDA_CONTENIDO.id_sda')
                    ->where('SDA_CONTENIDO.id_sda', $idSda)
                    ->findAll();
    }

    public function getSdasPorContenido($idElemento)
    {
        return $this->select('SDA_CONTENIDO.*, SITUACION_APRENDIZAJE.sda_titulo, ELEMENTO_BLOQUE.elemento_contenidos_descripcion')
                    ->join('SITUACION_APRENDIZAJE', 'SITUACION_APRENDIZAJE.id_sda = SDA_CONTENIDO.id_sda')
                    ->join('ELEMENTO_BLOQUE', 'ELEMENTO_BLOQUE.id_elemento = SDA_CONTENIDO.id_elemento')
                    ->where('SDA_CONTENIDO.id_elemento', $idElemento)
                    ->findAll();
    }
}