<?php

namespace App\Models;

use CodeIgniter\Model;

class CentroEducativoModel extends Model
{
    protected $table = 'CENTRO_EDUCATIVO';
    protected $primaryKey = 'id_centro';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'ce_nombre',
        'ce_codigo_centro',
        'ce_direccion',
        'ce_ciudad',
        'ce_provincia',
        'ce_codigo_postal',
        'ce_telefono',
        'ce_email',
        'ce_activo'
    ];

    protected bool $allowEmptyInserts = false;
    protected bool $updateOnlyChanged = true;

    protected array $casts = [];
    protected array $castHandlers = [];

    // Dates
    protected $useTimestamps = true;
    protected $dateFormat = 'datetime';
    protected $createdField = 'ce_fecha_creacion';
    protected $updatedField = 'ce_fecha_actualizacion';

    // Validation
    protected $validationRules = [
        'ce_nombre' => 'required|max_length[300]',
        'ce_codigo_centro' => 'permit_empty|max_length[50]',
        'ce_direccion' => 'permit_empty',
        'ce_ciudad' => 'permit_empty|max_length[100]',
        'ce_provincia' => 'permit_empty|max_length[100]',
        'ce_codigo_postal' => 'permit_empty|max_length[10]',
        'ce_telefono' => 'permit_empty|max_length[20]',
        'ce_email' => 'permit_empty|valid_email|max_length[150]',
        'ce_activo' => 'permit_empty|in_list[0,1]'
    ];

    protected $validationMessages = [
        'ce_nombre' => [
            'required' => 'El nombre del centro es requerido',
            'max_length' => 'El nombre no puede exceder 300 caracteres'
        ],
        'ce_email' => [
            'valid_email' => 'Debe proporcionar un email válido'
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

    public function getCentrosActivos()
    {
        return $this->where('ce_activo', 1)->findAll();
    }

    public function buscarPorCodigo($codigo)
    {
        return $this->where('ce_codigo_centro', $codigo)->first();
    }
}