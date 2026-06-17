<?php

namespace App\Models;

use CodeIgniter\Model;

class AlumnoModuloModel extends Model
{
    protected $table = 'ALUMNO_MODULO';
    protected $primaryKey = 'id_alumno_modulo';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'id_alumno',
        'id_modulo',
        'id_curso'
    ];

    protected bool $allowEmptyInserts = false;
    protected bool $updateOnlyChanged = true;

    protected array $casts = [];
    protected array $castHandlers = [];

    // Dates
    protected $useTimestamps = true;
    protected $dateFormat = 'datetime';
    protected $createdField = 'alumno_modulo_fecha_matricula';
    protected $updatedField = false;

    // Validation
    protected $validationRules = [
        'id_alumno' => 'required|is_natural_no_zero',
        'id_modulo' => 'required|is_natural_no_zero',
        'id_curso' => 'required|is_natural_no_zero'
    ];

    protected $validationMessages = [
        'id_alumno' => [
            'required' => 'El ID del alumno es requerido'
        ],
        'id_modulo' => [
            'required' => 'El ID del módulo es requerido'
        ],
        'id_curso' => [
            'required' => 'El ID del curso académico es requerido'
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

    public function getMatriculasPorAlumno($idAlumno)
    {
        return $this->select('ALUMNO_MODULO.*, ALUMNO.alumno_nombre, ALUMNO.alumno_apellidos, MODULO.modulo_titulo, CURSO_ACADEMICO.ca_codigo')
                    ->join('ALUMNO', 'ALUMNO.id_alumno = ALUMNO_MODULO.id_alumno')
                    ->join('MODULO', 'MODULO.id_modulo = ALUMNO_MODULO.id_modulo')
                    ->join('CURSO_ACADEMICO', 'CURSO_ACADEMICO.id_curso = ALUMNO_MODULO.id_curso')
                    ->where('ALUMNO_MODULO.id_alumno', $idAlumno)
                    ->findAll();
    }

    public function getMatriculasPorModulo($idModulo)
    {
        return $this->select('ALUMNO_MODULO.*, ALUMNO.alumno_nombre, ALUMNO.alumno_apellidos, MODULO.modulo_titulo, CURSO_ACADEMICO.ca_codigo')
                    ->join('ALUMNO', 'ALUMNO.id_alumno = ALUMNO_MODULO.id_alumno')
                    ->join('MODULO', 'MODULO.id_modulo = ALUMNO_MODULO.id_modulo')
                    ->join('CURSO_ACADEMICO', 'CURSO_ACADEMICO.id_curso = ALUMNO_MODULO.id_curso')
                    ->where('ALUMNO_MODULO.id_modulo', $idModulo)
                    ->findAll();
    }

    public function getMatriculasPorCurso($idCurso)
    {
        return $this->select('ALUMNO_MODULO.*, ALUMNO.alumno_nombre, ALUMNO.alumno_apellidos, MODULO.modulo_titulo, CURSO_ACADEMICO.ca_codigo')
                    ->join('ALUMNO', 'ALUMNO.id_alumno = ALUMNO_MODULO.id_alumno')
                    ->join('MODULO', 'MODULO.id_modulo = ALUMNO_MODULO.id_modulo')
                    ->join('CURSO_ACADEMICO', 'CURSO_ACADEMICO.id_curso = ALUMNO_MODULO.id_curso')
                    ->where('ALUMNO_MODULO.id_curso', $idCurso)
                    ->findAll();
    }
}