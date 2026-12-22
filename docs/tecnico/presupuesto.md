# Presupuesto — notas técnicas

Módulo de un solo HTML: `apps/general/datos/presupuesto.html`, servido por `app/presupuesto/route.ts`
con la sesión del usuario (tablas `pre_*`, RLS authenticated). Migración base:
`supabase/migrations/20260915040825_presupuesto_v1.sql`.

## Modelo (resumen)
- `pre_versiones`: una por ejercicio (`vigente` = la que leerán Ratios/PyG). Campos `base_ejercicio` y
  `mes_cierre_base`: la base del año anterior es el real de Ratios (`v_ingresos_real_dia`) hasta ese mes
  y el presupuesto del año base el resto.
- Drivers de ingresos: `pre_pauta` (días abiertos, horario y nota), `pre_subida_mes` (% por centro×mes),
  `pre_mix_familia` (% anual por familia; `pct_ref` = mix real del año base), `pre_ingresos_dia`
  (total diario; `manual=true` no lo pisa el recálculo). Salida: `pre_ingresos` (diario centro×familia;
  `mes` es columna generada, no se inserta).
- Regla de recálculo: mismo día de la semana del año base (fecha −364) × (1 + % mes), 0 si la pauta
  dice cerrado.

## Versión 2027 (22-12-2026)
Cargada por script (no desde la UI) a partir de `Presupuesto_Ingresos_2027_v2.xlsx`: todos los días
con importe van en `manual=true`, la pauta lleva el horario en `nota` y Tirant tiene `pre_subida_mes`
mayo = 10 %. Los días cerrados de Tienda conservan la venta online como importe manual, por eso en
Diario aparecen como «cerrado» con importe.

## v2 — pestaña «Resumen (base vs presupuesto)» (Ingresos)
`renderResumenIngresos()` + `resumenCentro(c)`: por centro y mes, días abiertos y ventas del año base
(`BASE.dia`) frente al presupuesto (`D.dia` + `D.pauta`), con un bloque final de suma de centros.
- Días base = días con venta > `UMBRAL_ABIERTO` (300 €; en Bodega cualquier importe).
- Días presupuesto = días con `abierto` en la pauta; si el centro no tiene pauta, días con importe.
- El % no se muestra si la base del mes es menor de 1 € (evita porcentajes absurdos).
- Se calcula en cliente con lo ya cargado: no hay consultas nuevas.
