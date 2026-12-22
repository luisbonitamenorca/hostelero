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
«Total 2027» es la suma de los doce meses de este presupuesto. «Ppto 2026 (hoja PyG)» es el presupuesto del
año base tal como está en la hoja PRESUPUESTO del archivo del módulo PyG, solo como referencia, y «Dif» es la
diferencia entre ambos. Los meses van a continuación.
