-- Personal con tres métodos por centro (28-12-2026): bruto manual desde abril, periodos y cargos (método 3)
alter table pre_plantilla add column if not exists bruto_manual_2 numeric(10,2);
comment on column pre_plantilla.bruto_manual_2 is 'Bruto manual desde la fecha de cambio de convenio del ejercicio (abril); null = bruto_manual × subida del convenio';
create table if not exists pre_periodos (
  id uuid primary key default gen_random_uuid(),
  version_id uuid not null references pre_versiones(id) on delete cascade,
  centro text not null, desde date not null, hasta date not null, orden int default 0
);
comment on table pre_periodos is 'Personal método 3: periodos (desde/hasta) por centro en los que se fija la cantidad de cada cargo';
create table if not exists pre_cargos (
  id uuid primary key default gen_random_uuid(),
  version_id uuid not null references pre_versiones(id) on delete cascade,
  centro text not null, departamento text not null, puesto text,
  nivel smallint, bruto_manual numeric(10,2), bruto_manual_2 numeric(10,2),
  horas_semana numeric(5,2) default 40, cobra_horas boolean default true, pct_extra numeric(5,2) default 10, orden int default 0
);
comment on table pre_cargos is 'Personal método 3: cargos (puesto tipo) por centro; la cantidad por periodo va en pre_cargos_periodo';
create table if not exists pre_cargos_periodo (
  cargo_id uuid references pre_cargos(id) on delete cascade,
  periodo_id uuid references pre_periodos(id) on delete cascade,
  cantidad numeric(6,2) not null default 0,
  primary key (cargo_id, periodo_id)
);
alter table pre_periodos enable row level security; alter table pre_cargos enable row level security; alter table pre_cargos_periodo enable row level security;
drop policy if exists "auth all" on pre_periodos; create policy "auth all" on pre_periodos for all to authenticated using (true) with check (true);
drop policy if exists "auth all" on pre_cargos; create policy "auth all" on pre_cargos for all to authenticated using (true) with check (true);
drop policy if exists "auth all" on pre_cargos_periodo; create policy "auth all" on pre_cargos_periodo for all to authenticated using (true) with check (true);
