-- Canal del tramo (29-12-2026): local abre días; online es informativo (tienda online abierta todo el año)
alter table pre_tramos add column if not exists canal text not null default 'local';
comment on column pre_tramos.canal is 'local = apertura del establecimiento (genera días abiertos); online = venta online, informativo (no abre días)';
-- Parámetro online_<CENTRO> = 1: al recalcular ingresos, los días cerrados por pauta conservan la base (venta online)
