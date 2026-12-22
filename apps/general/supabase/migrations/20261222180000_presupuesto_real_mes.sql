-- Real contable por ejercicio/centro/cuenta/mes para comparar en el Resumen PyG del módulo Presupuesto.
-- Provisional: hoy se carga desde el Excel de Sumas y Saldos; más adelante se alimentará del real de Contabilidad.
create table if not exists pre_real_mes (
  ejercicio   int  not null,
  centro      text not null,
  cuenta      text not null,
  mes         int  not null check (mes between 1 and 12),
  importe     numeric(14,2) not null,   -- signo PyG: 6 positivo, 7 positivo (invertido respecto al saldo contable)
  origen      text not null default 'sumas_saldos',
  actualizado_en timestamptz not null default now(),
  primary key (ejercicio, centro, cuenta, mes)
);
alter table pre_real_mes enable row level security;
drop policy if exists "auth all" on pre_real_mes;
create policy "auth all" on pre_real_mes for all to authenticated using (true) with check (true);
