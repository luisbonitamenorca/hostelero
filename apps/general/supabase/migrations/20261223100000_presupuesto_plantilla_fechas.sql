-- Plantilla por puesto con jornada y fechas (sustituye al grid de horas por semana en la pestaña Personal).
-- Coste diario = bruto mensual (convenio por nivel o manual) × 12/365 × horas_semana/jornada completa × (1 + % horas si cobra_horas).
alter table pre_plantilla
  add column if not exists puesto        text,
  add column if not exists horas_semana  numeric(5,2) not null default 40,
  add column if not exists fecha_inicio  date,
  add column if not exists cobra_horas   boolean not null default true;
comment on column pre_plantilla.horas_semana is 'Jornada semanal contratada (40 completa, 20 media…)';
comment on column pre_plantilla.fecha_inicio is 'Primer día de contrato previsto (null = 1 de enero)';
comment on column pre_plantilla.fecha_fin    is 'Último día previsto (null = todo el año, sin finiquito)';
comment on column pre_plantilla.cobra_horas  is 'Si cobra horas extra: se aplica pct_extra sobre el bruto';
