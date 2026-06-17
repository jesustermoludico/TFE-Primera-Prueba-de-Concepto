<?php

namespace App\Models;

use CodeIgniter\Model;

class GrupoAlumnoModel extends Model
{
    protected $table = 'GRUPO_ALUMNO';
    protected $primaryKey = 'id_grupo_alumno';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'id_grupo',
        'id_alumno'
    ];

    protected bool $allowEmptyInserts = false;
    protected bool $updateOnlyChanged = true;

    protected array $casts = [];
    protected array $castHandlers = [];

    // Dates
    protected $useTimestamps = true;
    protected $dateFormat = 'datetime';
    protected $createdField = 'grupo_alumno_fecha_incorporacion';
    protected $updatedField = false;

    // Validation
    protected $validationRules = [
        'id_grupo' => 'required|is_natural_no_zero',
        'id_alumno' => 'required|is_natural_no_zero'
    ];

    protected $validationMessages = [
        'id_grupo' => [
            'required' => 'El ID del grupo es requerido'
        ],
        'id_alumno' => [
            'required' => 'El ID del alumno es requerido'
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

    public function getAlumnosPorGrupo($idGrupo)
    {
        return $this->select('GRUPO_ALUMNO.*, ALUMNO.alumno_nombre, ALUMNO.alumno_apellidos, ALUMNO.alumno_email_corporativo, GRUPO.grupo_nombre')
                    ->join('ALUMNO', 'ALUMNO.id_alumno = GRUPO_ALUMNO.id_alumno')
                    ->join('GRUPO', 'GRUPO.id_grupo = GRUPO_ALUMNO.id_grupo')
                    ->where('GRUPO_ALUMNO.id_grupo', $idGrupo)
                    ->findAll();
    }

    public function getGruposPorAlumno($idAlumno)
    {
        return $this->select('GRUPO_ALUMNO.*, ALUMNO.alumno_nombre, ALUMNO.alumno_apellidos, GRUPO.grupo_nombre, MODULO.modulo_titulo')
                    ->join('ALUMNO', 'ALUMNO.id_alumno = GRUPO_ALUMNO.id_alumno')
                    ->join('GRUPO', 'GRUPO.id_grupo = GRUPO_ALUMNO.id_grupo')
                    ->join('MODULO_DOCENTE', 'MODULO_DOCENTE.id_modulo_docente = GRUPO.id_modulo_docente')
                    ->join('MODULO', 'MODULO.id_modulo = MODULO_DOCENTE.id_modulo')
                    ->where('GRUPO_ALUMNO.id_alumno', $idAlumno)
                    ->findAll();
    }
}