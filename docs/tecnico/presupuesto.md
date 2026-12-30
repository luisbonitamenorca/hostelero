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

## v3 — servicios en la pauta (22-12-2026)
Migración `20261222120000_presupuesto_pauta_servicio.sql` (APLICADA): `pre_pauta.servicio` text not null
con valores `cerrado · mediodia · noche · mediodia_noche`. `abierto` se conserva y un trigger
(`pre_pauta_sync_servicio`) los mantiene coherentes: si llega `servicio`, `abierto` se deriva; si solo
llega `abierto` (carga inicial, scripts antiguos), `servicio` se deriva (abierto → mediodia). Relleno
inicial: cerrado si no abría, `mediodia_noche` si la hora de cierre cargada es ≥ 21:00, si no `mediodia`.
En el HTML: `modoPauta` (qué pinta el clic/arrastre), `servicioDe(c,f)`, `claseServ()`; colores
`.d` mediodía (verde claro), `.d.mn` mediodía y noche (verde sólido), `.d.noche` (morado), `.d.off` cerrado.
El recálculo de ingresos sigue dependiendo solo de abierto/cerrado; el servicio es la base para ratios
o datos por servicio más adelante.
Rótulos del Diario: «Base (año base)» y «Presupuesto (ejercicio)» en vez de «Base AA» y «Total».

## v3.2 — nuevo presupuesto desde la cabecera (22-12-2026)
Botones «＋ Nuevo presupuesto» y «✎» (editar nombre / año base / mes de cierre) junto al selector de versión.
El formulario de alta pide el nombre primero (`sugerirNombreVersion()`: «Presupuesto» si el ejercicio no
tiene ninguno, «Escenario N» si ya hay) y preselecciona copiar pauta, mix y parámetros de la versión vigente.
La edición usa un modal (`modal-editar`, `guardarEdicionVersion()`) en vez de `prompt()`.
Corregido en `cargarBase()`: el filtro de fecha usaba `-31` como último día del mes de cierre y fallaba con
meses de 30 días (p. ej. mes de cierre 9 → «2026-09-31»), lo que dejaba la versión a medio cargar.

## v3.3 — Compras: % total + % interno (22-12-2026)
Decisión de Luis: el usuario define el **% total** de compras sobre ventas y el **% interno** (familias con
cuenta interna: COMIDA → 600000201 Producción, VINO → 600000101 Bodega); el **% externo** sale por diferencia.
Sin cambio de esquema: `pre_compras_pct` sigue guardando `pct_ext` y `pct_int`; el total es la suma.
`setComprasTotal(f,v)` fija ext = total − int (recorta int si supera el total); `setComprasInt(f,v)` mantiene el
total y ajusta ext (int topado al total). El cálculo de euros (`calcCompras`) y el volcado a `pre_gastos` no cambian.
No se rellenan porcentajes automáticamente: la referencia real del año base se muestra al lado como guía.

## v3.4 — ratio objetivo de compras de Producción (22-12-2026)
`RATIO_INTERNO = { PRODUCCION:{ param:'compras_pct_produccion', cuentaInterna:'600000201', cuentaCompra:'600000200' } }`.
En `calcCompras('PRODUCCION')` las compras (600000200) = Σ compras internas de comida del resto de centros × % objetivo
(parámetro de la versión `compras_pct_produccion`, por defecto 90, editable en Compras y en Versiones y ajustes).
Se suman las compras internas directamente, sin pasar por `ventasInternas()`, para evitar recursión. El resultado
entra como derivada `origen:'compras'` en Otros gastos, en `filasGastosDerivadas` y en el PyG; el guardado ya
regeneraba BODEGA y PRODUCCION cuando cambian las compras, y `setParam` añade PRODUCCION cuando cambia su %.
Bodega sigue con compras a mano en Otros gastos (añadir una entrada en RATIO_INTERNO bastaría para darle ratio).

## v3.7 — Resumen PyG: detalle por centro (22-12-2026)
`renderResumen` calcula `PC[c]=pygCentro(c)` una vez y agrega TODOS con `pygTodosDe(PC)` (excluye tipo
MERCADO INTERNO). En TODOS cada cuenta es desplegable (`resExpCta`) y muestra una fila por centro con valor.
El selector de centro (`#seg-res`) pasa a una fila propia con etiqueta, fuera del toolbar. v3.6 retiró la
columna «Hoja PyG» (`H=null`); `hojaPyg()` sigue existiendo para la carga inicial de gastos.

## v3.8 — Real del año base en el Resumen PyG (22-12-2026)
Tabla `pre_real_mes(ejercicio, centro, cuenta, mes, importe, origen)` (migración `20261222180000_presupuesto_real_mes.sql`,
APLICADA), signo PyG (6 y 7 positivos). Cargada para 2026 desde el Excel de Sumas y Saldos (canal → centro, Genérico →
Estructura; 1.928 filas). `renderResumen` la lee una vez por año base (`REALM`), `realResumen(c)` devuelve un centro o
TODOS sin mercado interno, y reutiliza el mecanismo `H`/`Dif` antiguo: columnas «Real <año>» y «Dif» tras el Total, y
también en el detalle por centro. Las cuentas que solo tienen real (p. ej. 600000000 en restaurantes, a 0 en 2027)
entran en la tabla para que la comparación sea completa. Provisional: cuando Contabilidad tenga el real, esta tabla
se alimentará de allí (Luis: «más adelante ya pillaremos los datos del real»).

## v3.9 — Resumen PyG global en dos vistas (22-12-2026)
En TODOS, selector «Vista»: **Mensualizado** (meses en columnas, lo de siempre) y **Por negocio**
(`renderResumenNegocio`): un centro por columna con su mercado interno, más la columna «Elim. interno» (−Σ cuentas de
tipo MERCADO INTERNO) de forma que Total = Σ centros + eliminación y coincide con la vista mensualizada. Las cuentas
7001/6001 aparecen con total 0. % por centro: resultado, compras (incluye internas) y personal sobre ventas 7000.
`setCentro` sincroniza `resCentro` cuando la pestaña activa es el Resumen: pulsar un centro en la barra superior
cambia la cuenta de resultados (antes solo lo hacía el selector propio del Resumen, y parecía que faltaban las compras internas).

## v3.10 — El % de subida del mes también escala los días manuales (23-12-2026)
`setSubida(m,v)` calcula `factor=(1+nuevo)/(1+anterior)` y multiplica por él el importe de los días **manuales** del mes
antes de recalcular (los no manuales se recalculan desde la base como siempre). Motivo: la carga desde Excel marca
cada día como manual, así que en 2027 casi todo el año es manual y el % no tenía efecto (Binifadet julio al 15 % no
subía). Datos: Binifadet julio 2027 corregido a mano ×1,15 en `pre_ingresos_dia` y `pre_ingresos` (315.155 → 362.429 €).

## v4.0 — Personal por puesto, jornada y fechas (24-12-2026)
Migración `20261223100000_presupuesto_plantilla_fechas.sql` (APLICADA): `pre_plantilla` + `puesto`, `horas_semana`
(jornada, 40 = completa), `fecha_inicio`, `cobra_horas`. El grid de horas por semana (`pre_plantilla_horas`) deja de
usarse en la UI (la tabla sigue existiendo, vacía para 2027).
**Cálculo** (`calcPersonal`, día a día): bruto/día = bruto mensual (convenio del nivel vigente en esa fecha, o
`bruto_manual`) × 12/365 × horas_semana/40 × (1 + pct_extra/100 si `cobra_horas`). Sin fecha_inicio = 1 de enero; sin
fecha_fin = 31 de diciembre y sin finiquito. **Finiquito** = finiquito_pct × bruto devengado del contrato, en el mes de
fecha_fin, solo si fecha_fin está dentro del año y antes del 31-12. **SS** = ss_pct × (salarios + finiquitos).
`temporadaDe(c)` = primer/último día con venta presupuestada; «+ Puesto» e «Importar desde Personal» la usan como
fechas por defecto (Bodega y Estructura: todo el año). `dupEmp` duplica un puesto. Resumen mensual: coste por
departamento con SS, personas y horas por mes, 640/640.1/642, % s/ventas y comparación con el real del año base
(`pre_real_mes`: 640+642 ÷ 7000) con la diferencia en puntos. `ensureReal()` comparte la carga del real con el Resumen PyG.
**Convenio**: `pre_convenio` + filas 2027-04-01 desde el Excel «SALARIOS según niveles» (hoja abril 2027–marzo 2028,
TOTAL BRUTO MENSUAL): 2.924,68 / 2.733,38 / 2.542,77 / 2.363,17 / 2.226,89 / 2.122,53. Las de 2026-04-01 se dejan como
estaban (nivel 1 = 3.000 de Bonita).
**Carga inicial 2027** (`scratchpad/personal/load_plantilla.py`): hojas PRESUPUESTO <centro> de NUMEROS BONITA 2026,
bloque derecho (nombre, categoría, nivel, bruto, horas por mes). Conversión: tramos contiguos de meses con horas →
una fila por tramo; jornada = horas más habituales del tramo; primer/último mes con menos horas → inicio/fin
proporcional dentro del mes (20 de 40 = mitad, 10 de 40 = última semana); meses intermedios distintos quedan en
`notas`; nivel según el bruto cuando coincide con el convenio, si no `bruto_manual`; cobra_horas = temporada y bruto
< 3.000. 136 filas en los 8 centros. Las 204 filas manuales de 640/642 (real 2026) se borraron: la plantilla manda.

## v4.1 — Resumen de ingresos: por centro y por meses al inicio (28-12-2026)
`renderResumenIngresos` pinta primero «Resumen por centro» (total del año de cada centro: días y ventas base, días y
presupuesto, diferencia, % y peso sobre el total), después «Resumen por meses · todos los centros» y al final el
detalle mensual de cada centro (antes el total iba al final).

## v4.2 — Otros gastos sin compras, con Real y Total a la izquierda (28-12-2026)
`renderGastos`: se ocultan los grupos 6000 y 6001 (compras, abonos y rappels incluidos) salvo en los centros de
`SIN_COMPRAS_PCT` (Bodega, Producción, Estructura), donde las compras se editan a mano. Columnas: Cuenta · Real <año
base> (pre_real_mes, vía `ensureReal`) · Total <ejercicio> · Coef · Base AA · meses. Las métricas y el pie («Otros gastos
netos») suman solo los grupos que no son 6000/6001/6400/6420; nueva métrica «Real <año base>» con % vs real.

## v4.3 — Otros gastos: sin personal ni mercado interno; total solo cuentas 6 (28-12-2026)
`renderGastos` oculta también los grupos 6400/6420 y las cuentas de tipo MERCADO INTERNO. El total «Otros gastos»
(métricas y pie) suma solo cuentas 6 fuera de 6000/6001/6400/6420; los otros ingresos 7 se muestran pero no se restan
(Luis: restarlos metía los ingresos internos y desvirtuaba el análisis).

## v4.4 — Personal: fechas de inicio/fin editables a mano (28-12-2026)
Los `input type=date` disparan `change` por cada tramo tecleado y `setEmp` redibujaba la tabla a mitad, con lo que
se perdía el foco y el año se quedaba en «0020». Ahora `setFechaEmp` actualiza el modelo solo con fechas completas
(año ≥ 2000) sin redibujar, y la tabla se repinta al salir del campo (`blur`). Vaciar el campo borra la fecha.

## v4.5 — Personal: pestaña «Personas por departamento» (28-12-2026)
Sub-pestaña `per-personas` con dos cuadros (centro actual y todos los centros): `personasDe(c)` recorre la plantilla y,
por departamento y mes, cuenta los puestos con algún día trabajado (n) y los equivalentes a jornada completa
(fte = días trabajados / días del mes × jornada/40). `tablaPersonas` pinta «n (fte)», máximo anual y media FTE.

## v5.0 — Personal 2: % sobre ventas, como Compras (28-12-2026)
Nueva pestaña `sec-personal2` (la pestaña Personal con la plantilla por puestos se mantiene). Fuente del año base: tabla
`nominas` de Ratios (coste_total = coste empresa con finiquitos y SS), leída en vivo por `ensureNominas()` → `NOM`
(por centro: coste, finiquitos, SS, personas distintas y reparto por departamento, el depto sin el prefijo del centro).
- `per2Centro(c)`: por mes, % base = coste/ventas base (si ventas > 1.000 €), % objetivo (pre_personal2.pct; por
  defecto el del año base o el anual del centro) × ventas previstas; en meses sin ventas previstas, o en centros
  «por importe fijo» (`personal2_fijo_<CENTRO>` en pre_parametros; por defecto Bodega, Producción y Estructura),
  importe = pre_personal2.importe o el coste real del año base.
- `per2Semanas(c)`: semanas lunes–domingo (`semanasAnio`, etiqueta ISO); el importe del mes se reparte entre sus
  días abiertos de la pauta (días cerrados 0); en meses fijos, entre todos los días del mes.
- `personalPyG(c)`: lo que va a 640000000/640000001/642000000 y pre_nominas. Con `personal2_pyg=1` sale de
  Personal 2 repartido con las cuotas de finiquitos/SS/departamentos del año base; si no, de `calcPersonal` (plantilla).
  Interruptor «Alimentar el PyG con Personal 2», apagado por defecto. Antes de renderGastos/renderResumen/guardar se
  cargan las nóminas si está activado.
- Tabla `pre_personal2` (migración 20261228120000, aplicada). Se guarda con dirty 'per2' (borrar + insertar) y se
  copia al crear versiones.

## v5.1 — Personal con tres métodos por centro (28-12-2026)
La pestaña Personal 2 desaparece: todo está en Personal. `metodoDe(c)` lee `personal_metodo_<CENTRO>` en pre_parametros
(1 puestos, 2 % o importe, 3 cargos por periodo; por defecto 2 en `CENTROS_FIJOS` = Bodega, Producción, Estructura y
Tienda, que además van «por importe fijo», y 1 en el resto). `personalMetodo(c)` devuelve salarios/finiquitos/SS/depto
del método elegido y es lo que usan Otros gastos, Resumen PyG, guardar (640000000/640000001/642000000 y pre_nominas)
y el Excel. Sub-pestañas: Puestos · % o importe · Cargos por periodo · Resumen mensual (comparativa de los tres
métodos + real, y detalle del elegido) · Reparto semanal · Personas por departamento · Todos los centros.
- Método 2: `pre_personal2` guarda `pct` o `importe` (el último tocado; el otro se deriva de las ventas previstas).
- Método 3: tablas `pre_periodos` (desde/hasta por centro), `pre_cargos` (puesto tipo: depto, nivel o brutos manuales,
  jornada, horas extra) y `pre_cargos_periodo` (cantidad). `calcCargos(c)`: cantidad × bruto/día × días del periodo;
  finiquito cuando baja la cantidad entre periodos o al acabar el último (fq % del bruto acumulado proporcional a la
  bajada), en el mes en que acaba el periodo. `periodosDesdePauta()` crea un periodo por mes de apertura.
  Migración 20261228150000 (aplicada).
- Cambio de convenio: `cambioConvenio()` = primera vigente_desde del convenio dentro del ejercicio (2027-04-01);
  `subidaConvenio()` = mediana de la subida de los niveles (3,5 %; sobreescribible con `personal_subida_manual_pct`).
  Los brutos manuales (plantilla y cargos) tienen dos columnas, hasta y desde el cambio: `bruto_manual_2` o, si está
  vacío, `bruto_manual × (1+subida)`. Los niveles cambian solos de tabla.

## v5.2 — Departamento TIENDA (28-12-2026)
`pre_departamentos` incluye TIENDA (orden 9); `DEPTOS` también. `deptoDefecto(c)` da el departamento por defecto al
crear puestos o cargos (Tienda → TIENDA). La plantilla de Tienda se pasó de RECEPCION/SALA a TIENDA y pre_nominas se
reagrupó.

## v5.3 — Contrato fijo / fijo discontinuo (28-12-2026)
Columna `fijo` en pre_plantilla y pre_cargos (migración 20261228170000, aplicada; rellenada a true en los puestos que
cubren todo el ejercicio). Método 1: finiquito solo si `!fijo` y la fecha de fin cae dentro del año (ahora también el
31-12). Método 3: los cargos fijos no generan finiquito al bajar la cantidad. Columna «Contrato» (Fijo / Fijo disc.)
en ambas tablas; los puestos y cargos nuevos nacen fijos cuando van todo el año o en un centro fijo.

## v5.4 — Guardar con método 2: departamentos normalizados (28-12-2026)
`pre_nominas.departamento` tiene FK a pre_departamentos y los departamentos de la tabla `nominas` de Ratios vienen
como «BINIFADET COCINA», «PRODUCCION»… `deptoNormal(depto, centro)` los traduce (PRODUCCION → COCINA; si no hay
coincidencia, `deptoDefecto`) al leer las nóminas, y `filasGastosDerivadas` agrupa por departamento válido antes de
escribir pre_nominas.

## v5.5 — Método 3: pie visible y resumen por mes (29-12-2026)
El pie de `tbl-cargos` usaba una celda `colspan=9` que, al ser la primera columna sticky, tapaba los periodos de la
izquierda al desplazar la tabla: ahora la celda fija es estrecha («Personas» / «Bruto») y el resto es un relleno.
`renderCargosMes(K)` pinta `tbl-cargos-mes` bajo la tabla: personas (máx. del mes), horas/semana, salarios,
finiquitos, SS, coste, ventas previstas, % personal/ventas, objetivo del método 2 en € y %, diferencia (rojo = por
encima) y real del año base en € y %. El ratio se omite en meses con ventas ≤ 1.000 €.

## v5.6 — Selector como embudo (29-12-2026)
Botones de `#seg-metodo` en orden Paso 1 · % o importe (M2) → Paso 2 · Cargos por periodo (M3) → Paso 3 · Puestos
(M1), con `data-met` para marcar el activo (ya no por índice). `SUBS_PER` y las pestañas siguen el mismo orden;
los números internos de método (1/2/3) y `personal_metodo_<CENTRO>` no cambian.

## v6.0 — Dos modos: Por porcentajes y Detallado (29-12-2026)
Se fusionan el método 1 (puestos) y el 3 (cargos por periodo) en el modo **Detallado**: `renderPlantilla` pinta una
columna por periodo de `pre_periodos` (cabecera con fechas editables y «quitar») y una casilla por puesto y periodo.
La casilla está marcada si el periodo solapa [fecha_inicio, fecha_fin] del puesto (`rangoEmp`). `togglePeriodoEmp`:
marcar amplía las fechas al periodo; desmarcar el primero/último las recorta al siguiente/anterior marcado; desmarcar
uno intermedio parte la fila en dos tramos (nueva fila `_nuevo`); desmarcar el único deja la fila sin días.
`brutoPeriodo(p,q)` da el bruto del puesto en el periodo (pie de tabla). Si el centro no tiene periodos, se crean
solos desde la pauta (`periodosDesdePauta(true)`, o uno por mes sin pauta) y se guardan con el siguiente Guardar
(clave dirty `periodos`). `renderPlantillaMes` = resumen por mes (personas, horas, salarios, finiquitos, SS, coste,
ventas, %, objetivo del modo Por porcentajes, diferencia, real base). El modo **Por porcentajes** es el antiguo
método 2. `metodoDe` devuelve 1 o 2 (un 3 guardado se trata como 1); `MODO_NOMBRE` para los textos. Se retiran
`calcCargos`, el CRUD de cargos y la carga/guardado de `pre_cargos` y `pre_cargos_periodo` (las tablas siguen en la
base, vacías; se pueden borrar en una migración posterior). Las etiquetas M1/M2/M3 desaparecen.

## v6.1 — Pestaña Pautas por tramos (29-12-2026)
Nueva sección `sec-pautas`, primera del menú. Tabla `pre_tramos` (migración 20261229120000, aplicada): por versión y
centro, desde/hasta, `dias int[]` (1 lunes … 7 domingo), horario de local (`hora_apertura/cierre`), cocina
(`cocina1_*`, `cocina2_*`), `cerrado` (tramo de cierre que manda sobre los demás), nota y orden. `D.tramos[centro]`;
dirty `tramos`; se copian con la versión desplazados 364 días. `servicioTramo(t)`: apertura ≥ 18:00 → noche; cierre
≥ 20:00 → mediodía y noche; si no, mediodía. `simularPauta(c)` da el día a día según tramos y `difPauta(c)` lo
compara con el calendario actual (días distintos en la cabecera de cada centro). `generarPauta(c)` escribe
`D.pauta[c]` (servicio, abierto, horas) para todo el año, marca `pauta` y recalcula ingresos del centro;
`generarPautaTodos()`. `deducirTramos(c)` agrupa semanas L-D con el mismo patrón (días, servicio, horas) y une las
semanas truncadas a la vecina para crear tramos desde el calendario actual. Cargados los tramos del documento
«PAUTAS 2027.docx» (Binifadet, Tamarindos, Bar, Tirant) y deducidos los de Tienda; Bodega sin tramos (su calendario
es irregular). Los días NO se han regenerado: lo decide Luis con «Generar días».

## v6.2 — PDF de pautas (29-12-2026)
`pdfPautas(centro?)` abre una ventana con una hoja imprimible (A4, estilos propios, sin librerías) y lanza
`window.print()` para guardar como PDF. Texto en lenguaje claro: `diasTexto` (rangos cíclicos «de miércoles a lunes»,
«todos los días», listas), `cocinaTexto` (uno o dos servicios, «hasta las»), fechas largas; los tramos con las mismas
fechas se agrupan bajo un encabezado («Del 5 de mayo al 4 de julio: martes a jueves… / viernes a domingo…»); los
tramos de cierre van en una línea «Cerrado». Botón «⬇ PDF para equipos» en la barra de Pautas (todos los centros con
tramos) y «⬇ PDF» por centro. El cierre `</script>` dentro de la plantilla va escapado (`<\/script>`).

## v6.2.1 — Página rota en producción (29-12-2026)
`servirHtmlModulo` (lib/html-modulo.ts) inyectaba el vigilante de versión en el PRIMER `</body>` del fichero; la
plantilla del PDF llevaba un `</body>` literal dentro del script y el `</script>` del vigilante cortaba el script
principal (en local no pasa porque el servidor de pruebas no inyecta nada). Arreglo doble: la plantilla escapa
`<\/body><\/html>` y el servidor inyecta en el ÚLTIMO `</body>`. Regla: dentro del script del módulo nunca escribir
`</script>`, `</body>` ni `</html>` sin escapar.

## Bodega: ventas 2027 = reales 2026 (29-12-2026)
Al generar el calendario L–V de Bodega desde su tramo, recalcularCentro reabrió días y sumó base −364 a filas no
manuales mientras las manuales ya traían esas ventas (total 872.829 €). Se dejaron los 365 días de 2027 con el
importe real de 2026 del MISMO día del calendario (enero–octubre real; noviembre–diciembre del presupuesto 2026, como
hace la base), marcados manual=true donde hay importe (126 días) para que la pauta no los ponga a 0. Total 628.769 €,
mes a mes igual a 2026. pre_ingresos regenerado por familias.

## v6.4 — Venta online (29-12-2026)
`pre_tramos.canal` ('local' | 'online', migración 20261229150000, aplicada). Los tramos online no abren días
(`tramosDe` los excluye; `tramosOnline(c)` los da): fila verde propia en Pautas con fechas y texto, botón «+ Online»,
línea «Venta online: abierta todo el año…» en el PDF. Parámetro `online_<CENTRO>` = 1 (`vendeOnline(c)`, casilla en
Ingresos › Pauta): `recalcularCentro` no pone a 0 los días cerrados por pauta sino base × (1+subida), y el diario los
etiqueta «solo online». Tienda: tramo online y parámetro cargados; recálculo con online 448.142 € (manual actual
447.863), sin online perdería 42.500 €.

## v6.5 — EBITDA y ratios en el Resumen PyG (29-12-2026)
`fueraEbitda(cta)` = cuentas 68 (amortización), 66/76 (financieros) y 630 (impuesto sobre beneficios). EBITDA =
resultado + gastos fuera − ingresos fuera, en métricas y como fila destacada tras RESULTADO (con % s/ventas y real del
año base), en la vista mensual y en «Por negocio». Las filas de ratio compras y personal pasan a filas destacadas
(RATIO COMPRAS / RATIO PERSONAL), totales y por mes o por centro.

## v5.6 — Previsión de tesorería en el Resumen PyG (30-12-2026)
Tarjeta `card-res-teso` bajo la cuenta de resultados, solo en TODOS · Mensualizado, espejo exacto de la que tiene la
pestaña Presupuesto de PyG Socios: saldo disponible al inicio de mes, + ingresos, − gastos sin amortizaciones (68) ni
intereses (66), − cuotas bancarias, saldo final (encadenado al mes siguiente). `renderResTesoreria(P,tIng,tGas)` se
llama al final de `renderResumen()`. Cuotas: `cuotasBancosPool(ejercicio)` lee la hoja POOL BANCARIO de `datos.xlsx`
(`leerDatosXlsx()`), tabla CUOTAS, columna «CUOTAS <ejercicio>», solo préstamos bancarios (fuera el participativo y los
de la misma entidad), repartidas a partes iguales en 12 meses; se cachea en `POOLCUOTAS`. El saldo de 1 de enero se
edita en la tarjeta y se guarda en `localStorage` con la misma clave que el PyG (`pyg_teso_saldo_<año>`), así ambas
pantallas enseñan lo mismo en el mismo navegador; valor por defecto `TESO_SALDO_INICIAL`.

## v5.7 — Real del año base: personal desde nóminas (30-12-2026)
`ensureReal()` carga `pre_real_mes` y, acto seguido, **sustituye** las cuentas 640000000 / 640000001 / 642000000 de cada
centro por las nóminas de Ratios del año base (`ensureNominas()` → `NOM`): salarios = coste − finiquitos − SS,
finiquitos y SS tal cual. Marca `REALM.personalDeNominas=true`. Motivo: el real de contabilidad cargado el 22-12 desde
Sumas y Saldos estaba incompleto (sin diciembre; sin enero en seis centros; Tienda solo marzo-octubre) y repartía los
salarios entre centros de otra forma, así que el Resumen PyG enseñaba un 2027 «por encima» del real cuando el método
fijo copia exactamente las nóminas 2026. Con el cambio, Personal y Resumen PyG comparan contra la misma fuente. El
resto de cuentas del real sigue saliendo de `pre_real_mes`; cuando A3 tenga el año cerrado, recargar esa tabla.

## v5.8 — Método 2: % anual con curva del año base (30-12-2026)
Problema: manteniendo el % mes a mes, un mes de poca venta (Tamarindos en marzo) disparaba el coste (de 11 k€ a 55 k€).
Nuevo modo por defecto para los centros no fijos, `personal2_anual_<CENTRO>` en pre_parametros (ausente o 1 = anual; 0 =
mes a mes, el modo anterior). En `per2Centro(c)`: coste total = ventas previstas del año × % objetivo
(`personal2_pct_<CENTRO>`; por defecto el % real del año base **con la subida de convenio incluida**), repartido entre
los meses con la curva de nóminas del año base corregida al alza desde el mes del cambio de convenio
(`cambioConvenio()`, `subidaConvenio()`; p. ej. ×1,035 de abril a diciembre). Sin nóminas en el año base, curva de
ventas previstas. Un importe mensual escrito a mano (pre_personal2.importe) se respeta y el resto del total se reparte
entre los demás meses con la misma curva (`out.anual` lleva pctObj, pctReal, pctRealSub, subida, mesCambio, total,
manualT). En la pantalla (`per2-cabecera`): selector «% anual con curva AAAA» / «% mes a mes» y, en anual, el % objetivo
editable (doble clic = volver al real con subida); la columna «% objetivo» pasa a ser informativa. Sin migración.

## v5.9 — Importe fijo con subida de convenio (30-12-2026)
En `per2Centro(c)` el coste del año base corregido (`costeSub`, ×(1+subida) desde el mes de `cambioConvenio()`) se calcula
antes de las ramas y se expone en `out.subida`. Los meses/centros **fijos** toman por defecto `costeSub[m]` en vez del
coste real tal cual (los importes manuales se respetan; doble clic vuelve al real con subida). La cabecera del método 2
(`per2-cabecera`) muestra en los centros fijos una nota con el total real y el total con subida.

