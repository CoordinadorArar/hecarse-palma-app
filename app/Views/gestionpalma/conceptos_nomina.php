<?php echo $this->extend('template/layout'); ?>

<?php echo $this->section('css'); ?>
<link rel="stylesheet" href="<?= asset_url('public/assets/css/gestionpalma.css') ?>">
<?php echo $this->endSection(); ?>

<?php echo $this->section('contenido'); ?>

<main id="main" class="main">

    <div class="pagetitle">
        <h1>Conceptos de nómina</h1>
        <nav>
            <ol class="breadcrumb">
                <li class="breadcrumb-item"><a href="<?= esc(base_url('losetas'), 'attr') ?>">Menú principal</a></li>
                <li class="breadcrumb-item"><a href="<?= esc(base_url('gestion-palma/onboarding/' . $id_loseta), 'attr') ?>">Gestión Palma</a></li>
                <li class="breadcrumb-item active">Conceptos de nómina</li>
            </ol>
        </nav>
    </div>

    <section class="section">

        <div class="card mb-3 gp-filtros">
            <div class="card-body py-3 px-4">
                <div class="row g-2 align-items-end">

                    <div class="col-md-5 col-lg-4">
                        <label class="form-label mb-1 small fw-semibold text-muted" for="filtro_empresa">Empresa</label>
                        <div class="input-group">
                            <span class="input-group-text bg-light"><i class="bi bi-building" aria-hidden="true"></i></span>
                            <select class="form-select" id="filtro_empresa">
                                <?php foreach ($empresas as $empresa): ?>
                                    <option value="<?= esc($empresa['id'], 'attr') ?>" <?= (int) $empresa['id'] === (int) $empresa_sel ? 'selected' : '' ?>><?= esc($empresa['razonSocial']) ?></option>
                                <?php endforeach; ?>
                            </select>
                        </div>
                    </div>

                    <div class="col-md-3">
                        <label class="form-label mb-1 small fw-semibold text-muted" for="filtro_estado">Estado</label>
                        <select class="form-select" id="filtro_estado">
                            <option value="" selected>Todos</option>
                            <option value="1">Activos</option>
                            <option value="0">Inactivos</option>
                        </select>
                    </div>

                    <div class="col-12 col-lg ms-lg-auto">
                        <div class="gp-nota d-flex align-items-center" id="nota_siesa"><i class="bi bi-cloud-arrow-down me-2" aria-hidden="true"></i>Conceptos copiados de Siesa. Solo consulta: se administran en Siesa.</div>
                    </div>

                </div>
            </div>
        </div>

        <div class="card">
            <div class="card-header bg-white d-flex flex-wrap justify-content-between align-items-center gap-2 py-3">
                <span id="contador_conceptos" class="gp-contador" aria-live="polite">
                    <i class="bi bi-journal-text me-1" aria-hidden="true"></i><strong><?= esc($total_conceptos ?? 0) ?></strong> <?= (int) ($total_conceptos ?? 0) === 1 ? 'registro encontrado' : 'registros encontrados' ?>
                </span>
            </div>
            <div class="card-body p-0">

                <div id="gp_contenedor_tabla">
                    <table id="tabla_conceptos" class="table table-striped table-hover align-middle mb-0 gp-tabla" style="width:100%">
                        <thead class="gp-thead">
                            <tr>
                                <th class="text-center" style="width:100px">Código</th>
                                <th>Descripción</th>
                                <th class="text-center" style="width:130px">Naturaleza</th>
                                <th class="text-center" style="width:110px" title="Labores que usan el concepto">Labores</th>
                                <th class="text-center" style="width:110px">Estado</th>
                                <th class="text-center" style="width:120px">Fecha registro</th>
                            </tr>
                        </thead>
                        <tbody id="cuerpo_tabla_conceptos">
                            <?= $tabla_conceptos ?? '' ?>
                        </tbody>
                    </table>
                </div>

                <div id="gp_estado_vacio" class="gp-estado-vacio text-center py-5 d-none">
                    <div class="gp-medallon d-inline-flex align-items-center justify-content-center rounded-circle mb-3">
                        <i class="bi bi-journal-text" aria-hidden="true"></i>
                    </div>
                    <h6>No se encontraron conceptos de nómina</h6>
                    <p class="text-muted mb-0">Ajuste los filtros de empresa o estado.</p>
                </div>

            </div>
        </div>

    </section>

</main>

<?php echo $this->endSection(); ?>

<?php echo $this->section('scripts'); ?>
<script> const BASE_URL = "<?= base_url() ?>"; </script>
<script src="<?= asset_url('public/assets/js/gestionpalma/conceptos_nomina.js') ?>"></script>
<script src="<?= asset_url('public/assets/js/tutoriales/modulos/gestionpalma/conceptos_nomina.js') ?>"></script>
<?php echo $this->endSection(); ?>
