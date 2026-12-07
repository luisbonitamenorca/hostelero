-- PyG: ajustes manuales (07-12-2026, pedido de Luis)
-- Importes cuenta × canal × mes que NO están en ninguna fuente del PyG y que no
-- deben entrar en Ratios. Primer caso: dos facturas de nov-2026 a Bodegas
-- Binifadet SL hechas fuera de Ágora, que van a 778000000 Bodega.
-- Los leen pyg.html (PyG Socios) y pyg-pruebas.html (PyG Pruebas) al final de
-- la carga, después de las ventas y el presupuesto de Ratios, y se SUMAN a lo
-- que haya. Signo como en el PyG: ingreso positivo en 7xx, gasto positivo en 6xx
-- (un importe negativo resta).
create table if not exists public.pyg_ajustes (
  id          bigserial primary key,
  anio        int  not null,
  mes         int  not null check (mes between 1 and 12),
  cuenta      text not null,
  descripcion text,
  canal       text not null,                      -- BODEGA, ESTRUCTURA, GENERICO… (como en el PyG)
  importe     numeric(12,2) not null,
  app         text not null default 'ambos' check (app in ('ambos','socios','pruebas')),
  nota        text,
  creado_en   timestamptz not null default now()
);
comment on table public.pyg_ajustes is 'Ajustes manuales del PyG (Socios y/o Pruebas): importes que no vienen de A3, Contabilidad ni Ratios. No afectan a Ratios.';
create index if not exists pyg_ajustes_anio_idx on public.pyg_ajustes (anio);
alter table public.pyg_ajustes enable row level security;
drop policy if exists "auth all" on public.pyg_ajustes;
create policy "auth all" on public.pyg_ajustes for all to authenticated using (true) with check (true);
