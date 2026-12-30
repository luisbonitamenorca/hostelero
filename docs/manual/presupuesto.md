# Presupuesto — manual de uso

## Pestaña Ingresos → Resumen (base vs presupuesto)
Es la misma lectura que la hoja «Resumen» del Excel de presupuesto: para cada centro, mes a mes,
cuántos días estuvo abierto el año base y cuánto vendió, frente a los días de apertura y el
presupuesto del año nuevo, con la diferencia en euros y en porcentaje. Al final, la suma de todos
los centros.

- Arriba, cinco cifras: presupuesto total, base total, diferencia, días abiertos del presupuesto y
  días abiertos del año base.
- Los días del año base son los que vendieron más de 300 € (así no cuentan los eventos privados
  fuera de temporada). En Bodega cuenta cualquier día con venta.
- Los días del presupuesto salen de la pauta de apertura. Si cambias la pauta o un importe en Diario
  y guardas, el resumen se actualiza al volver a entrar.
- La base de los meses posteriores al «mes de cierre» de la versión no es real, es el presupuesto del
  año base (lo dice el texto bajo la cifra «Base»).

## Versión 2027
Está cargada con los importes revisados el 22-12-2026. Todos los días están en «manual»: el botón
Recalcular no los cambia. Para que un día vuelva a la regla automática, pulsa su chip «manual ✕».

## Pauta de apertura: servicios
Cada clic en un día pasa al estado siguiente: cerrado → mediodía → mediodía y noche → solo noche → cerrado.
Si arrastras, pinta los demás días con el estado al que acabas de llegar. Para rangos y «todo el año»,
eliges el estado en «Abrir con» y los botones «Abrir rango» y «Abrir todo el año» lo aplican.

Colores: rojo cerrado, verde claro mediodía (un servicio), verde oscuro mediodía y noche (dos servicios),
morado solo noche. El texto junto a las herramientas dice cuántos días hay de cada tipo.

En el Diario, los días con dos servicios llevan la marca «2 serv.» y los de solo noche la marca «noche».
Por ahora el importe del día no cambia por el servicio; servirá para los ratios por servicio.

## Crear otro presupuesto o renombrarlo
Arriba, junto al selector de versión, «＋ Nuevo presupuesto» abre el formulario: pones el nombre (por
ejemplo «Escenario prudente»), el ejercicio y de qué presupuesto copiar la pauta, el mix y los parámetros.
Puede haber varios presupuestos del mismo año; el marcado con ★ es el vigente, el que leerán Ratios y PyG.
El lápiz «✎» cambia el nombre, el año base o el mes de cierre del presupuesto que tienes abierto.

## Compras
Para cada familia escribes el **% total de compras** sobre ventas y, en comida y vino, el **% interno** (lo que se
compra a Producción o a Bodega). El % externo, el de proveedores, se calcula solo como diferencia. Al lado ves el
ratio real del año base como referencia, pero el módulo no lo copia: los porcentajes los pones tú. Los euros por
mes y cuenta se calculan abajo y, al guardar, pasan al Resumen PyG.

### Producción
Producción no tiene familias: sus ventas son lo que el resto de centros presupuestan como compras internas de
comida, y sus compras a proveedores se fijan con un **% objetivo sobre esas ventas internas** (normalmente 90 %).
El porcentaje se cambia en la propia pestaña Compras de Producción o en Versiones y ajustes. Cada vez que toquéis
las compras internas de comida en un centro, las ventas y compras de Producción se actualizan solas.

## Resumen PyG: columnas
«Total 2027» es la suma de los doce meses de este presupuesto y va la primera; después, los meses. La antigua
columna «Hoja PyG» (presupuesto del año base en el Excel del PyG) se retiró el 22-12-2026 a petición de Luis.

## Resumen PyG: por centro y detalle
Encima de las cifras eliges «Cuenta de resultados de: TODOS» o un centro. En TODOS se suma el grupo sin el
mercado interno, porque las compras y ventas internas se anulan entre sí; en un centro concreto sí aparecen sus
compras internas (600000101 y 600000201) y, en Bodega y Producción, sus ventas internas (700000101 y 700000201).
En TODOS, dentro de cada grupo puedes abrir una cuenta y ver el reparto por centro.

Junto al Total hay «Real 2026» y «Dif»: el real contable del año base (hoy, el Excel de Sumas y Saldos) y la
diferencia entre el presupuesto y ese real. En la vista por centro y en el detalle por centro también aparece.

En TODOS puedes elegir la vista «Mensualizado» (meses) o «Por negocio» (un centro por columna, con sus compras y
ventas internas; la columna «Elim. interno» las anula para que la suma cuadre con el Total). Pulsar un centro en la
barra superior también cambia la cuenta de resultados que ves.

Al cambiar el % de subida de un mes, los días marcados como manuales también suben o bajan en la misma proporción
(mantienen su forma); los demás se recalculan desde la base.

### Personal (v4.0)
Una fila por puesto: departamento, puesto, nombre (opcional), nivel del convenio o bruto manual, jornada (horas/semana),
fecha de inicio y fin, si cobra horas y el %. El módulo calcula el coste por día, los días, el bruto del año, el
finiquito (si el contrato acaba dentro del año) y la Seguridad Social. «+ Puesto» crea una fila con las fechas de la
temporada del centro; ⧉ duplica una fila. En «Resumen mensual» ves el coste por departamento, personas y horas, las
tres cuentas y el ratio sobre ventas de cada mes comparado con el real del año anterior.

En «Resumen ingresos» verás arriba el cuadro por centro (total del año y peso de cada uno) y el cuadro por meses de
todos los centros; debajo, el detalle mensual de cada centro.

En «Otros gastos» ya no aparecen las compras (se gestionan en su pestaña; en Bodega, Producción y Estructura sí, porque
se ponen a mano). A la izquierda de cada cuenta ves el real del año anterior y el total previsto; los totales de
arriba suman solo los otros gastos, sin compras ni personal.

Los salarios tampoco aparecen ya en «Otros gastos» (están en Personal) y el total suma solo las cuentas de gasto; los
otros ingresos se ven pero no se restan.

En Personal hay una tercera pestaña, «Personas por departamento»: cuántos puestos hay cada mes en cada departamento,
con los equivalentes a jornada completa entre paréntesis, para el centro elegido y para todos los centros juntos.

## Personal 2 (ya integrado en Personal, ver más abajo)
Presupuesta el personal como las compras: para cada centro y mes ves el % que el personal supuso sobre las ventas el
año pasado (nóminas reales de Ratios) y fijas el % objetivo de este año, que se aplica a los ingresos previstos. En los
meses sin ventas, y en Bodega, Producción y Estructura (marcados «por importe fijo»), pones un importe. «Reparto
semanal» distribuye el mes entre los días abiertos de la pauta y «Todos los centros» suma por mes y por semana. La
columna «Plantilla» compara con lo que suma la pestaña Personal, donde los responsables de centro detallan persona a
persona. El PyG sigue tomando el personal de la plantilla salvo que marques «Alimentar el PyG con Personal 2» y guardes.

## Personal: tres métodos por centro
Arriba de la pestaña Personal eliges, para cada centro, cómo se calcula su presupuesto de personal; el elegido es el
que va al PyG. **1 · Puestos**: lista persona a persona con nivel, jornada y fechas. **2 · % o importe**: el % de
personal sobre ventas de cada mes del año pasado y el objetivo de este año, como % o como importe (al cambiar uno se
recalcula el otro); Bodega, Producción, Estructura y Tienda van por importe. **3 · Cargos por periodo**: como el Excel,
cargos tipo en filas y periodos en columnas, con la cantidad de personas en cada celda; el periodo se define con sus
fechas y «Periodos según pauta» propone uno por mes de apertura. «Resumen mensual» muestra los tres métodos a la vez
frente al real, para comparar antes de elegir. El 1 de abril cambia el convenio: los niveles pasan a la tabla nueva y
los brutos manuales suben lo mismo (3,5 %) salvo que escribas otro importe en la columna «Bruto desde abr».

Cada puesto y cada cargo tiene un «Contrato»: **Fijo** (sin finiquito) o **Fijo disc.** (finiquito al terminar). Los
que van todo el año están marcados como fijos.

**Dos modos por centro.** «Por porcentajes»: fijas el % de personal sobre ventas (o el importe) de cada mes, como en
Compras. «Detallado»: una fila por persona o puesto y una casilla por periodo según la pauta de apertura; marcar o
desmarcar casillas fija las fechas de inicio y fin (editables a mano), y si desmarcas un periodo intermedio la fila se
parte en dos tramos. Los periodos se crean solos desde la pauta la primera vez y se pueden retocar en la cabecera.
Circuito recomendado: primero Por porcentajes para fijar el objetivo, después Detallado para repartirlo persona a
persona; bajo la tabla hay un resumen por mes que compara el coste con ese objetivo y con el real del año anterior.
El selector de modo decide cuál va al PyG.

**Pautas (primera pestaña).** Cada centro tiene tramos de apertura: fechas desde/hasta, días de la semana, horario del
local y de la cocina. Un tramo «cierre» (fiesta, descanso) cierra esos días aunque otro tramo los abra. La cabecera
de cada centro dice cuántos días abiertos salen de los tramos y en cuántos días difiere del calendario actual.
«Generar días» pasa los tramos al calendario del centro y recalcula sus ingresos; después, los días sueltos
(festivos, cierres puntuales) se retocan en Ingresos › Pauta. «Deducir del calendario» crea tramos a partir del
calendario que ya tengas.
«⬇ PDF para equipos» (o «⬇ PDF» en un centro) abre una hoja con las pautas escritas en claro, lista para guardar como
PDF desde el diálogo de impresión y enviarla a los equipos o a un prescriptor.
**Venta online.** En Pautas, «+ Online» añade a un centro una línea de venta online (fechas y texto para el PDF) que
no abre días en el calendario. En Ingresos › Pauta, la casilla «vende online» hace que los días cerrados del local
conserven la venta (la online) al recalcular, y en el diario aparecen como «solo online».
**EBITDA y ratios.** El Resumen PyG cierra con RESULTADO, EBITDA (resultado antes de amortizaciones, intereses e
impuesto sobre beneficios), y los ratios de compras y de personal sobre ventas, por mes en la vista mensual y por
centro en «Por negocio». Los mismos datos aparecen arriba en las tarjetas.

## Previsión de tesorería (Resumen PyG)
Debajo de la cuenta de resultados, en TODOS · Mensualizado, sale la misma previsión de tesorería que en la pestaña
Presupuesto del PyG Socios: saldo disponible al empezar el mes, + ingresos, − gastos (sin amortizaciones ni intereses),
− cuotas de bancos (las del Pool Bonita del año, a partes iguales cada mes) y saldo final, que pasa al mes siguiente.
El saldo de 1 de enero se puede cambiar para simular; el navegador lo recuerda y lo comparte con el PyG.

## Personal por porcentajes: % anual con curva
En los centros que van «por porcentajes», el reparto por defecto es **% anual con curva**: fijas un solo % de personal
sobre las ventas previstas del año (por defecto, el real del año anterior ya con la subida de convenio de abril) y el
módulo reparte ese coste entre los meses con el peso que tuvo cada mes en las nóminas del año anterior. Así un mes de
poca venta no se dispara. Si escribes el importe de un mes, se respeta y el resto se reparte entre los demás. El modo
«% mes a mes» sigue disponible en el selector.
En los centros «por importe fijo», el importe por defecto de cada mes es el coste real del año anterior con la subida
de convenio aplicada desde abril.

