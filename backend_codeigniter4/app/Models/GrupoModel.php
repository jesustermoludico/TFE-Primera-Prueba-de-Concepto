<?php

namespace App\Models;

use CodeIgniter\Model;

class GrupoModel extends Model
{
    protected $table = 'GRUPO';
    protected $primaryKey = 'id_grupo';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'id_modulo_docente',
        'id_curso',
        'grupo_nombre',
        'grupo_descripcion'
    ];

    protected bool $allowEmptyInserts = false;
    protected bool $updateOnlyChanged = true;

    protected array $casts = [];
    protected array $castHandlers = [];

    // Dates
    protected $useTimestamps = true;
    protected $dateFormat = 'datetime';
    protected $createdField = 'fecha_creacion';
    protected $updatedField = false;

    // Validation
    protected $validationRules = [
        'id_modulo_docente' => 'required|is_natural_no_zero',
        'id_curso' => 'required|is_natural_no_zero',
        'grupo_nombre' => 'required|max_length[200]',
        'grupo_descripcion' => 'permit_empty'
    ];

    protected $validationMessages = [
        'id_modulo_docente' => [
            'required' => 'El ID del módulo-docente es requerido'
        ],
        'id_curso' => [
            'required' => 'El ID del curso académico es requerido'
        ],
        'grupo_nombre' => [
            'required' => 'El nombre del grupo es requerido'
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

    public function getGruposPorDocente($idDocente)
    {
        return $this->select('GRUPO.*, MODULO.modulo_titulo, DOCENTE.docente_nombre, DOCENTE.docente_apellidos, CURSO_ACADEMICO.ca_codigo')
                    ->join('MODULO_DOCENTE', 'MODULO_DOCENTE.id_modulo_docente = GRUPO.id_modulo_docente')
                    ->join('DOCENTE', 'DOCENTE.id_docente = MODULO_DOCENTE.id_docente')
                    ->join('MODULO', 'MODULO.id_modulo = MODULO_DOCENTE.id_modulo')
                    ->join('CURSO_ACADEMICO', 'CURSO_ACADEMICO.id_curso = GRUPO.id_curso')
                    ->where('MODULO_DOCENTE.id_docente', $idDocente)
                    ->findAll();
    }

    public function getGruposPorModulo($idModulo)
    {
        return $this->select('GRUPO.*, MODULO.modulo_titulo, DOCENTE.docente_nombre, DOCENTE.docente_apellidos, CURSO_ACADEMICO.ca_codigo')
                    ->join('MODULO_DOCENTE', 'MODULO_DOCENTE.id_modulo_docente = GRUPO.id_modulo_docente')
                    ->join('DOCENTE', 'DOCENTE.id_docente = MODULO_DOCENTE.id_docente')
                    ->join('MODULO', 'MODULO.id_modulo = MODULO_DOCENTE.id_modulo')
                    ->join('CURSO_ACADEMICO', 'CURSO_ACADEMICO.id_curso = GRUPO.id_curso')
                    ->where('MODULO_DOCENTE.id_modulo', $idModulo)
                    ->findAll();
    }

    public function getGruposPorCurso($idCurso)
    {
        return $this->select('GRUPO.*, MODULO.modulo_titulo, DOCENTE.docente_nombre, DOCENTE.docente_apellidos, CURSO_ACADEMICO.ca_codigo')
                    ->join('MODULO_DOCENTE', 'MODULO_DOCENTE.id_modulo_docente = GRUPO.id_modulo_docente')
                    ->join('DOCENTE', 'DOCENTE.id_docente = MODULO_DOCENTE.id_docente')
                    ->join('MODULO', 'MODULO.id_modulo = MODULO_DOCENTE.id_modulo')
                    ->join('CURSO_ACADEMICO', 'CURSO_ACADEMICO.id_curso = GRUPO.id_curso')
                    ->where('GRUPO.id_curso', $idCurso)
                    ->findAll();
    }
}