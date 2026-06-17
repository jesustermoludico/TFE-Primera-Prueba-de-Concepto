<?php

namespace App\Models;

use CodeIgniter\Model;

class CicloFormativoModel extends Model
{
    protected $table = 'CICLO_FORMATIVO';
    protected $primaryKey = 'id_ciclo';
    protected $useAutoIncrement = true;
    protected $returnType = 'array';
    protected $useSoftDeletes = false;
    protected $protectFields = true;
    protected $allowedFields = [
        'cf_nombre',
        'cf_codigo_ciclo',
        'cf_nivel',
        'cf_duracion_horas',
        'cf_creditos_ects',
        'cf_id_familia',
        'cf_id_rama',
        'cf_competencias_texto_inicial',
        'cf_prospectiva_descripcion'
    ];

    protected bool $allowEmptyInserts = false;
    protected bool $updateOnlyChanged = true;

    protected array $casts = [
        'cf_creditos_ects' => 'float'
    ];
    protected array $castHandlers = [];

    // Dates
    protected $useTimestamps = true;
    protected $dateFormat = 'datetime';
    protected $createdField = 'cf_fecha_creacion';
    protected $updatedField = 'cf_fecha_actualizacion';

    // Validation
    protected $validationRules = [
        'cf_nombre' => 'required|max_length[300]',
        'cf_codigo_ciclo' => 'permit_empty|max_length[50]',
        'cf_nivel' => 'required|in_list[Grado Básico,Grado Medio,Grado Superior]',
        'cf_duracion_horas' => 'permit_empty|is_natural',
        'cf_creditos_ects' => 'permit_empty|decimal',
        'cf_id_familia' => 'required|is_natural_no_zero',
        'cf_id_rama' => 'required|is_natural_no_zero'
    ];

    protected $validationMessages = [
        'cf_nombre' => [
            'required' => 'El nombre del ciclo formativo es requerido'
        ],
        'cf_nivel' => [
            'required' => 'El nivel del ciclo es requerido',
            'in_list' => 'El nivel debe ser: Grado Básico, Grado Medio o Grado Superior'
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

   public function getCiclosConRelacionesConModulos(): array
{
    // 1) Ciclos + familia + rama
    $ciclos = $this->select('CICLO_FORMATIVO.*, FAMILIA_PROFESIONAL.fp_nombre, RAMA_CONOCIMIENTO.rc_nombre')
        ->join('FAMILIA_PROFESIONAL', 'FAMILIA_PROFESIONAL.id_familia = CICLO_FORMATIVO.cf_id_familia')
        ->join('RAMA_CONOCIMIENTO', 'RAMA_CONOCIMIENTO.id_rama   = CICLO_FORMATIVO.cf_id_rama')
        ->orderBy('CICLO_FORMATIVO.cf_nombre', 'ASC')
        ->findAll();

    if (empty($ciclos)) {
        return [];
    }

    $idsCiclo = array_column($ciclos, 'id_ciclo');
    $db = \Config\Database::connect();

    // 2) COMPETENCIAS (COMPETENCIA_CPPS)
    $competencias = $db->table('COMPETENCIA_CPPS')
        ->select('*')
        ->whereIn('id_ciclo', $idsCiclo)
        ->orderBy('id_ciclo', 'ASC')
        ->orderBy('ccps_orden', 'ASC')
        ->get()->getResultArray();

    $ccpsPorCiclo = [];
    foreach ($competencias as $row) {
        $ccpsPorCiclo[$row['id_ciclo']][] = $row;
    }

    // 3) CUALIFICACIONES (completas e incompletas por cualificacion_tipo)
    $cualificaciones = $db->table('CUALIFICACION')
        ->select('*')
        ->whereIn('id_ciclo', $idsCiclo)
        ->orderBy('id_ciclo', 'ASC')
        ->orderBy('cualificacion_titulo_cualificacion', 'ASC')
        ->get()->getResultArray();

    $cualificacionesPorCiclo = [];
    foreach ($idsCiclo as $id) {
        $cualificacionesPorCiclo[$id] = [
            'completas'   => [],
            'incompletas' => [],
        ];
    }
    foreach ($cualificaciones as $q) {
        $tipo = strtolower(trim((string)($q['cualificacion_tipo'] ?? '')));
        if ($tipo === 'completa') {
            $cualificacionesPorCiclo[$q['id_ciclo']]['completas'][] = $q;
        } else {
            // Todo lo no marcado explícitamente como 'completa' lo tratamos como 'incompleta'
            $cualificacionesPorCiclo[$q['id_ciclo']]['incompletas'][] = $q;
        }
    }

    // 4) PROSPECTIVA
    $prospectiva = $db->table('PROSPECTIVA')
        ->select('*')
        ->whereIn('id_ciclo', $idsCiclo)
        ->orderBy('id_ciclo', 'ASC')
        ->orderBy('prospectiva_orden', 'ASC')
        ->get()->getResultArray();

    $prospectivaPorCiclo = [];
    foreach ($prospectiva as $p) {
        $prospectivaPorCiclo[$p['id_ciclo']][] = $p;
    }

    // 5) OBJETIVOS GENERALES
    $objetivos = $db->table('OBJETIVO_GENERAL')
        ->select('*')
        ->whereIn('id_ciclo', $idsCiclo)
        ->orderBy('id_ciclo', 'ASC')
        ->orderBy('og_orden', 'ASC')
        ->get()->getResultArray();

    $objetivosPorCiclo = [];
    foreach ($objetivos as $og) {
        $objetivosPorCiclo[$og['id_ciclo']][] = $og;
    }

    // 6) MÓDULOS asociados vía MODULO_CICLO
    $mods = $db->table('MODULO_CICLO mc')
        ->select('mc.id_ciclo, mc.modulo_ciclo_principal, m.*')
        ->join('MODULO m', 'm.id_modulo = mc.id_modulo')
        ->whereIn('mc.id_ciclo', $idsCiclo)
        ->orderBy('mc.id_ciclo', 'ASC')
        ->orderBy('mc.modulo_ciclo_principal', 'DESC') // principales primero
        ->orderBy('m.modulo_titulo', 'ASC')
        ->get()->getResultArray();

    $modsPorCiclo = [];
    foreach ($mods as $m) {
        $idCiclo = $m['id_ciclo'];
        $mod = $m;
        unset($mod['id_ciclo']);
        $modsPorCiclo[$idCiclo][] = $mod;
    }

    // 7) Ensamblar resultado por ciclo
    foreach ($ciclos as &$c) {
        $id = $c['id_ciclo'];
        $c['competencias_cpps']   = $ccpsPorCiclo[$id]            ?? [];
        $c['cualificaciones']     = $cualificacionesPorCiclo[$id] ?? ['completas'=>[], 'incompletas'=>[]];
        $c['prospectiva']         = $prospectivaPorCiclo[$id]     ?? [];
        $c['objetivos_generales'] = $objetivosPorCiclo[$id]       ?? [];
        $c['modulos']             = $modsPorCiclo[$id]            ?? [];
    }
    unset($c);

    return $ciclos;
}


    public function getCiclosPorFamilia($idFamilia)
    {
        return $this->where('cf_id_familia', $idFamilia)->findAll();
    }

    public function getCiclosPorNivel($nivel)
    {
        return $this->where('cf_nivel', $nivel)->findAll();
    }

    public function buscarPorCodigo($codigo)
    {
        return $this->where('cf_codigo_ciclo', $codigo)->first();
    }
}