-- Personal 2: presupuesto de personal como % sobre ventas, mes a mes y por centro (28-12-2026)
create table if not exists pre_personal2 (
  version_id uuid not null references pre_versiones(id) on delete cascade,
  centro text not null,
  mes smallint not null check (mes between 1 and 12),
  pct numeric(7,3),          -- % objetivo sobre las ventas previstas del mes; null = mismo % que el año base
  importe numeric(12,2),     -- importe fijo del mes (meses sin ventas previstas: Estructura, cierres…); null = coste real del año base
  actualizado_en timestamptz default now(),
  primary key (version_id, centro, mes)
);
comment on table pre_personal2 is 'Presupuesto de personal v2: % objetivo sobre ventas por centro y mes (o importe fijo en meses sin ventas). El reparto semanal se calcula en la app por días abiertos de la pauta.';
alter table pre_personal2 enable row level security;
drop policy if exists "auth all" on pre_personal2;
create policy "auth all" on pre_personal2 for all to authenticated using (true) with check (true);
