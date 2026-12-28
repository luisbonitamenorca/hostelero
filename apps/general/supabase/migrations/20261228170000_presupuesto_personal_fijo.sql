-- Contrato fijo / fijo discontinuo en puestos y cargos (28-12-2026): solo los no fijos llevan finiquito
alter table pre_plantilla add column if not exists fijo boolean not null default false;
alter table pre_cargos add column if not exists fijo boolean not null default false;
comment on column pre_plantilla.fijo is 'true = contrato fijo (sin finiquito); false = fijo discontinuo / temporal (finiquito al terminar)';
comment on column pre_cargos.fijo is 'true = cargos fijos (sin finiquito al bajar la cantidad)';
update pre_plantilla p set fijo = true from pre_versiones v where v.id=p.version_id and (p.fecha_fin is null or p.fecha_fin >= make_date(v.ejercicio,12,31)) and (p.fecha_inicio is null or p.fecha_inicio <= make_date(v.ejercicio,1,1));
