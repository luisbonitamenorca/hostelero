-- Compras · proveedores que NO entran por albarán (18-11-2026)
--
-- Problema: la conciliación de albaranes (y el filtro «mercancía» del Cuadre)
-- tomaban como proveedores de albarán a TODOS los que tienen cuenta de gasto
-- 600000000. Algunos compran mercancía pero no llevan albarán (compras de uva
-- a Dalt Turó o a Serveis i Desenvolupament Insular, una factura al año): su
-- factura cita un «albarán» y aparecían en la conciliación como «Falta»
-- (43.536 € que nunca van a entrar). La cuenta de gasto es correcta y no se
-- toca: hace falta una marca aparte en la ficha del proveedor.

alter table public.compras_proveedor
  add column if not exists sin_albaranes boolean not null default false;

comment on column public.compras_proveedor.sin_albaranes is
  'true = el proveedor no entra por albarán aunque su cuenta de gasto sea de mercancía (600000000): sus facturas quedan fuera de la conciliación de albaranes y del filtro «mercancía» del Cuadre.';

-- Los dos que motivaron el cambio (por NIF, para que la migración sea reproducible).
update public.compras_proveedor
   set sin_albaranes = true
 where regexp_replace(coalesce(nif,''), '[^0-9A-Za-z]', '', 'g') in ('B07696396', 'B57832925');

-- Vista del Cuadre: «mercancía» = cuenta 600000000 y NO marcado como sin albaranes.
-- Misma definición que antes salvo esa condición.
create or replace view public.compras_cuadre as
with alb_c as (
  select d.proveedor_id,
         coalesce(pp.nombre, d.proveedor, '(sin proveedor)') as proveedor,
         (pp.cuenta_contable = '600000000' and not coalesce(pp.sin_albaranes, false)) as mercancia,
         to_char(d.fecha, 'YYYY-MM') as mes,
         coalesce(nullif(trim(d.canal), ''), '(sin centro)') as centro,
         sum(coalesce(d.base, 0)) as base
    from public.compras_doc d
    left join public.compras_proveedor pp on pp.id = d.proveedor_id
   where d.tipo = 'albaran'
     and coalesce(d.estado_detalle, '') <> 'DUPLICADO'
     and d.fecha >= date_trunc('year', current_date)::date
   group by 1, 2, 3, 4, 5
), alb as (
  select proveedor_id, proveedor, bool_or(mercancia) as mercancia, mes,
         sum(base) as base_alb,
         jsonb_object_agg(centro, base) as por_centro
    from alb_c
   group by proveedor_id, proveedor, mes
), fac as (
  select d.proveedor_id,
         coalesce(pp.nombre, d.proveedor, '(sin proveedor)') as proveedor,
         (pp.cuenta_contable = '600000000' and not coalesce(pp.sin_albaranes, false)) as mercancia,
         to_char(d.fecha, 'YYYY-MM') as mes,
         sum(coalesce(d.base, 0)) as base_fac
    from public.compras_doc d
    left join public.compras_proveedor pp on pp.id = d.proveedor_id
   where d.tipo = 'factura'
     and coalesce(d.estado_detalle, '') <> 'DUPLICADO'
     and d.fecha >= date_trunc('year', current_date)::date
   group by 1, 2, 3, 4
)
select coalesce(a.proveedor_id, f.proveedor_id) as proveedor_id,
       coalesce(a.proveedor, f.proveedor)       as proveedor,
       coalesce(a.mercancia, f.mercancia, false) as mercancia,
       coalesce(a.mes, f.mes)                   as mes,
       round(coalesce(a.base_alb, 0), 2)        as base_albaranes,
       round(coalesce(f.base_fac, 0), 2)        as base_facturas,
       round(coalesce(f.base_fac, 0) - coalesce(a.base_alb, 0), 2) as diferencia,
       coalesce(a.por_centro, '{}'::jsonb)      as por_centro
  from alb a
  full join fac f on f.proveedor_id is not distinct from a.proveedor_id and f.mes = a.mes;
