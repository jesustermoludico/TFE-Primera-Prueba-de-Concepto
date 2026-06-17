<?php

namespace App\Models;

use CodeIgniter\Model;

class AlumnoModel extends Model
{
    protected $table = 'ALUMNO';
    protected $primaryKey = 'id_alumno';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'id_centro',
        'alumno_nombre',
        'alumno_apellidos',
        'alumno_email_corporativo',
        'alumno_telefono',
        'alumno_fecha_nacimiento',
        'alumno_activo',
        'alumno_verificado',
        'alumno_es_alumno_real'
    ];

    protected bool $allowEmptyInserts = false;
    protected bool $updateOnlyChanged = true;

    protected array $casts = [
        'alumno_fecha_nacimiento' => 'date'
    ];
    protected array $castHandlers = [];

    // Dates
    protected $useTimestamps = true;
    protected $dateFormat = 'datetime';
    protected $createdField = 'alumno_fecha_creacion';
    protected $updatedField = 'alumno_fecha_actualizacion';

    // Validation
    protected $validationRules = [
        'id_centro' => 'required|is_natural_no_zero',
        'alumno_nombre' => 'required|max_length[100]',
        'alumno_apellidos' => 'required|max_length[200]',
        'alumno_email_corporativo' => 'required|valid_email|max_length[150]',
        'alumno_telefono' => 'permit_empty|max_length[20]',
        'alumno_fecha_nacimiento' => 'permit_empty|valid_date',
        'alumno_activo' => 'permit_empty|in_list[0,1]',
        'alumno_verificado' => 'permit_empty|in_list[0,1]',
        'alumno_es_alumno_real' => 'permit_empty|in_list[0,1]'
    ];

    protected $validationMessages = [
        'alumno_nombre' => [
            'required' => 'El nombre del alumno es requerido'
        ],
        'alumno_apellidos' => [
            'required' => 'Los apellidos del alumno son requeridos'
        ],
        'alumno_email_corporativo' => [
            'required' => 'El email corporativo es requerido',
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

    public function getAlumnosPorCentro($idCentro)
    {
        return $this->select('ALUMNO.*, CENTRO_EDUCATIVO.ce_nombre')
                    ->join('CENTRO_EDUCATIVO', 'CENTRO_EDUCATIVO.id_centro = ALUMNO.id_centro')
                    ->where('ALUMNO.id_centro', $idCentro)
                    ->where('ALUMNO.alumno_activo', 1)
                    ->findAll();
    }

    public function buscarPorEmail($email)
    {
        return $this->where('alumno_email_corporativo', $email)->first();
    }

    public function getAlumnosVerificados()
    {
        return $this->where('alumno_verificado', 1)
                    ->where('alumno_activo', 1)
                    ->findAll();
    }
}