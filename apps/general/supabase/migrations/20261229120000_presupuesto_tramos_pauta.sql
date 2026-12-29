-- Pautas de apertura por tramos (29-12-2026): fuente única de la que se generan los días de pre_pauta
create table if not exists pre_tramos (
  id uuid primary key default gen_random_uuid(),
  version_id uuid not null references pre_versiones(id) on delete cascade,
  centro text not null,
  desde date not null,
  hasta date not null,
  dias int[] not null default '{1,2,3,4,5,6,7}',   -- 1 = lunes … 7 = domingo
  hora_apertura time,
  hora_cierre time,
  cocina1_desde time, cocina1_hasta time,
  cocina2_desde time, cocina2_hasta time,
  cerrado boolean not null default false,            -- tramo de cierre (fiesta, descanso): manda sobre los demás
  nota text,
  orden int not null default 0
);
create index if not exists pre_tramos_version_centro on pre_tramos(version_id, centro);
alter table pre_tramos enable row level security;
drop policy if exists "auth all" on pre_tramos;
create policy "auth all" on pre_tramos for all to authenticated using (true) with check (true);
comment on table pre_tramos is 'Pautas de apertura por tramos: fechas, días de la semana, horario de local y cocina. Generan los días de pre_pauta y sirven de fuente para Reservas, RRHH y Agentes.';
