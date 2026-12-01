<?php

namespace App\Models;

use CodeIgniter\Model;

class ConceptosNominaModel extends Model
{
    protected $table      = 'nConcepto';
    protected $returnType = 'array';

    public function getEmpresas(): array
    {
        return $this->db->table('gEmpresa')
            ->select('id, razonSocial')
            ->where('activo', 1)
            ->orderBy('id', 'ASC')
            ->get()->getResultArray();
    }

    public function listar(int $empresa, string $estado = ''): array
    {
        $sql = 'SELECT c.empresa, RTRIM(c.codigo) AS codigo, c.descripcion, c.abreviatura, c.signo, c.activo, c.fechaRegistro,'
            . ' (SELECT COUNT(*) FROM aNovedad n WHERE n.empresa = c.empresa AND RTRIM(n.concepto) = RTRIM(c.codigo)) AS usos'
            . ' FROM nConcepto c WHERE c.empresa = ?';
        $binds = [$empresa];

        if ($estado === '1' || $estado === '0') {
            $sql    .= ' AND c.activo = ?';
            $binds[] = (int) $estado;
        }

        return $this->db->query($sql . ' ORDER BY c.codigo ASC', $binds)->getResultArray();
    }
}
