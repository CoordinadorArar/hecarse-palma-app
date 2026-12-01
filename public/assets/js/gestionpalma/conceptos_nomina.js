const Toast = Swal.mixin({
    toast: true,
    position: 'top-end',
    showConfirmButton: false,
    timer: 3000,
    timerProgressBar: true,
    didOpen: (toast) => {
        toast.onmouseenter = Swal.stopTimer;
        toast.onmouseleave = Swal.resumeTimer;
    }
});

const URL_CONCEPTOS = BASE_URL + 'gestion-palma/nomina/conceptos/';

const $id = (id) => document.getElementById(id);

const destruirTabla = () => {
    if ($.fn.DataTable.isDataTable('#tabla_conceptos')) {
        $('#tabla_conceptos').DataTable().destroy();
    }
};

const renderizarTabla = () => {
    if ($id('cuerpo_tabla_conceptos').querySelectorAll('tr').length === 0) {
        return;
    }
    $('#tabla_conceptos').DataTable({
        paging: false,
        dom: "<'gp-dt-barra'if><'table-responsive't>",
        order: [[0, 'asc']],
        language: {
            info: '_TOTAL_ registros',
            infoEmpty: '0 registros',
            infoFiltered: '(de _MAX_)'
        }
    });
};

const actualizarEstado = (total) => {
    const vacio = Number(total) === 0;
    $id('contador_conceptos').innerHTML =
        `<i class="bi bi-journal-text me-1" aria-hidden="true"></i><strong>${total}</strong> ${Number(total) === 1 ? 'registro encontrado' : 'registros encontrados'}`;
    $id('gp_contenedor_tabla').classList.toggle('d-none', vacio);
    $id('gp_estado_vacio').classList.toggle('d-none', !vacio);
};

const listar = async () => {
    try {
        const body = new FormData();
        body.append('empresa', $id('filtro_empresa').value);
        body.append('estado', $id('filtro_estado').value);

        const response = await fetch(URL_CONCEPTOS + 'listar', { method: 'POST', body });
        const result = await response.json();

        if (!response.ok || !result.success) {
            Toast.fire({ icon: 'error', title: result.message || 'No se pudo consultar los conceptos de nómina.' });
            return;
        }

        destruirTabla();
        $id('cuerpo_tabla_conceptos').innerHTML = result.tabla || '';
        renderizarTabla();
        actualizarEstado(result.total ?? 0);
    } catch (error) {
        Toast.fire({ icon: 'error', title: 'Error de conexión.' });
    }
};

$id('filtro_empresa').addEventListener('change', listar);
$id('filtro_estado').addEventListener('change', listar);

document.addEventListener('DOMContentLoaded', () => {
    renderizarTabla();
    actualizarEstado($id('cuerpo_tabla_conceptos').querySelectorAll('tr').length === 0
        ? 0
        : $id('contador_conceptos').querySelector('strong').textContent);
});
