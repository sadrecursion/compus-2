// Memoria de la práctica 2. Compilar con: typst compile report.typ
// No requiere imágenes, fuentes externas ni paquetes de Typst.

#let azul = rgb("#18344b")
#let suave = rgb("#edf2f5")
#let gris = rgb("#536574")
#let borde = rgb("#c9d4db")

#set document(
  title: "Práctica 2 — Introducción a la microprogramación",
  author: ("Alejandro Hita Garrido", "Hugo Vidal Martínez"),
)
#set page(
  paper: "a4",
  margin: (x: 17mm, top: 17mm, bottom: 20mm),
  footer: context {
    line(length: 100%, stroke: 0.6pt + borde)
    v(3pt)
    set text(size: 8pt, fill: gris)
    [Estructura de Computadores / Práctica 2 #h(1fr) #counter(page).display("1") / #counter(page).final().first()]
  },
)
#set text(font: "Libertinus Serif", lang: "es", size: 11pt, fill: rgb("#18232b"))
#set par(justify: false, leading: 0.58em)
#show heading.where(level: 1): it => block(above: 13pt, below: 9pt, text(size: 18pt, weight: "bold", fill: azul, it.body))
#show heading.where(level: 2): it => block(above: 11pt, below: 6pt, text(size: 13pt, weight: "bold", fill: azul, it.body))

#let etiqueta(body) = text(size: 9pt, weight: "bold", fill: gris, tracking: 1.1pt, body)
#let pasos(..items) = items.pos().enumerate().map(((i, item)) => [#(i + 1). #item])
#let senales(..items) = pasos(..items.pos().map(x => text(font: "DejaVu Sans Mono", size: 8.6pt, x)))
#let anchos = (17%, 27%, 34%, 22%)
// Cada ciclo ocupa la misma altura en RT y en señales, aunque una celda
// necesite más líneas que la otra.
#let columna-ciclos(pares, indice) = context {
  let rt-width = 176mm * 0.27 - 12pt
  let control-width = 176mm * 0.34 - 12pt
  stack(
    spacing: 5pt,
    ..pares.map(par => {
      let alto = calc.max(
        measure(par.at(0), width: rt-width).height,
        measure(par.at(1), width: control-width).height,
      )
      block(width: 100%, height: alto, par.at(indice))
    }),
  )
}
#let instruccion(nombre, rt, control, decision) = (
  text(weight: "bold", fill: azul, nombre),
  columna-ciclos(rt.zip(control), 0),
  columna-ciclos(rt.zip(control), 1),
  decision,
)
#let tabla-instrucciones(..filas) = {
  set text(size: 10.2pt)
  set par(leading: 0.45em)
  table(
    columns: anchos,
    align: left + top,
    inset: (x: 6pt, y: 7pt),
    stroke: (x: none, y: 0.5pt + borde),
    fill: (_, y) => if y == 0 { azul } else if calc.odd(y) { suave } else { white },
    table.header(
      ..("Instrucción", "Transferencia por ciclo (RT)", "Señales de control por ciclo", "Decisión de diseño").map(s => text(fill: white, weight: "bold", s)),
    ),
    ..filas.pos().flatten(),
  )
}
#let nota(titulo, cuerpo) = block(
  width: 100%,
  fill: suave,
  inset: 10pt,
  radius: 3pt,
  [#text(weight: "bold", fill: azul, titulo) \ #cuerpo],
)

// Portada
#etiqueta[UNIVERSIDAD CARLOS III DE MADRID]
#v(24mm)
#text(size: 35pt, fill: azul, weight: "bold")[Práctica 2]
#v(4pt)
#text(size: 23pt, fill: azul)[Introducción a la microprogramación]
#v(9pt)
#text(size: 15pt)[Estructura de Computadores]

Grado en Ingeniería Informática · 2.º curso · 2026/2027

#v(16mm)
#line(length: 100%, stroke: 1.2pt + azul)
#table(
  columns: (1fr, 36mm, 23mm),
  align: (left, left, right),
  inset: (x: 0pt, y: 10pt),
  stroke: (x: none, y: 0.5pt + borde),
  [*Alejandro Hita Garrido*], [NIA 100581162], [Grupo 80],
  [*Hugo Vidal Martínez*], [NIA 100582295], [Grupo 80],
)
#v(15mm)
#outline(title: [Índice], depth: 2, indent: auto)

#pagebreak()

= Ejercicio 1. Diseño y microprogramación
== Registros y aritmética

Cada paso numerado representa un ciclo de ejecución posterior al fetch común de cuatro ciclos. Rd, Rs, Ra y Rb representan registros del banco. Las señales se expresan como en el checkpoint.

#tabla-instrucciones(
  instruccion([clr Rd],
    pasos([Rd ← Rd − Rd]),
    senales("MC=1, SELA=10101, SELB=10101, SELC=10101, SELCOP=01011, T6, LC, A0, B"),
    [La resta de dos valores iguales produce cero. La ALU no escribe SR.]),
  instruccion([stop],
    pasos([SP, PC, SR ← SP − SP]),
    senales("MR, MC, SELA=1110, SELB=1110, SELC=1110, SELCOP=01011, T6, C2, C7, LC, A0, B"),
    [El bus distribuye el mismo cero a SP, PC y SR en un ciclo. El valor cero del PC finaliza el programa.]),
  instruccion([mov32 Rd, Rs],
    pasos([Rd ← Rs]),
    senales("SELA=10000, SELC=10101, T9, LC, A0, B"),
    [La salida A del banco conduce el dato al bus interno. La copia cabe en un ciclo.]),
  instruccion([add32 Rd, Ra, Rb],
    pasos([Rd ← Ra + Rb \ SR ← flags(Ra + Rb)]),
    senales("MC, SELA=10000, SELB=1011, SELC=10101, SELCOP=01010, SELP=11, T6, LC, M7, C7, A0, B"),
    [El banco entrega ambos operandos a la ALU. Se escriben el resultado y los indicadores en paralelo.]),
  instruccion([sub32 Rd, Ra, Rb],
    pasos([Rd ← Ra − Rb \ SR ← flags(Ra − Rb)]),
    senales("MC, SELA=10000, SELB=1011, SELC=10101, SELCOP=01011, SELP=11, T6, LC, M7, C7, A0, B"),
    [El puerto A recibe el minuendo y el B el sustraendo. El mismo ciclo registra el resultado y sus indicadores.]),
  instruccion([addi16 Rd, Rs, S16],
    pasos([RT2 ← extS(S16)], [Rd ← Rs + RT2 \ SR ← flags(Rs + RT2)]),
    senales("SE, SIZE=10000, T3, C5", "MC, SELA=10000, SELC=10101, MB=01, SELCOP=01010, SELP=11, T6, LC, M7, C7, A0, B"),
    [La extensión conserva el signo de S16. RT2 guarda el operando para el ciclo de suma.]),
)

#text(size: 9pt, fill: gris)[flags(v) designa la actualización de los indicadores C, V, N y Z generados por la ALU. Los operandos con signo usan complemento a dos. extS y extU representan, respectivamente, extensión de signo y extensión con ceros.]

#pagebreak()
== Memoria, saltos e inmediatos

M8 y M32 designan accesos de un byte y de una palabra de 32 bits. MAR mantiene la dirección y MBR el dato. Las asignaciones que comparten un paso se producen en el mismo ciclo.

#tabla-instrucciones(
  instruccion([mov8m (Rd), Rs],
    pasos([MBR ← Rs], [MAR ← Rd], [M8\[MAR\] ← MBR\[7:0\]]),
    senales("SELA=10000, T9, C1", "SELA=10101, T9, C0", "TA, TD, W, BW=00, A0, B"),
    [BW=00 selecciona un byte. Separar las cargas de MBR y MAR permite que ambos operandos usen el bus interno.]),
  instruccion([mov8r Rd, (Rs)],
    pasos([MAR ← Rs], [MBR ← extU(M8\[MAR\])], [Rd ← MBR]),
    senales("SELA=10000, T9, C0", "TA, R, BW=00, M1, C1", "SELC=10101, T1, LC, A0, B"),
    [La lectura selecciona el byte según la dirección. El registro destino recibe un valor de 0 a 255.]),
  instruccion([brz Rd, U20],
    pasos([RT1 ← SR], [SR ← flags(Rd OR Rd)], [Si Z = 0, ir al paso 5.], [PC ← extU(U20)], [SR ← RT1]),
    senales("T8, C4", "MC, SelA=10101, SelB=10101, SelCop=0010, SelP=11, M7, C7", "C=0110, B, MADDR=brz_restore", "Size=10100, Offset=00000, T3, C2", "T4, C7, A0, B"),
    [El secuenciador prueba Z en SR. Se guarda el SR completo en RT1 y se restaura por ambos caminos. El salto tomado ocupa cinco ciclos de ejecución y el otro, cuatro.]),
  instruccion([addi32 Rd, Rs, S32],
    pasos([MAR ← PC], [MBR ← M32\[MAR\] \ PC ← PC + 4], [RT2 ← MBR], [Rd ← Rs + RT2 \ SR ← flags(Rs + RT2)]),
    senales("T2, C0", "TA, R, BW=11, M1, C1, M2, C2", "T1, C5", "SelA=10000, SelC=10101, MB=01, MC, SelCop=1010, T6, LC, SelP=11, M7, C7, A0, B"),
    [El inmediato ocupa la segunda palabra de la instrucción. Su lectura coincide con el avance del PC, que queda en la siguiente instrucción.]),
)

#pagebreak()
== Llamada y retorno

SP es el registro físico 14, con los nombres SP y x14 de la tabla de registros del enunciado. El PC contiene la dirección posterior a la instrucción call cuando empieza su microprograma.

#tabla-instrucciones(
  instruccion([call S20],
    pasos([MAR, SP ← SP − 4], [MBR, RT2 ← PC], [M32\[MAR\] ← MBR \ RT1 ← extS(S20)], [RT3 ← RT1 × 4], [RT1 ← RT3], [PC ← RT1 + RT2]),
    senales("MR, MC, SelA=01110, SelC=01110, MB=10, SelCop=1011, T6, LC, C0", "T2, C1, C5", "TA, TD, W, BW=11, SE, Size=10100, Offset=00000, T3, C4", "MA, MB=10, SelCop=1100, MC, C6", "T7, C4", "MA, MB=01, SelCop=1010, MC, T6, C2, A0, B"),
    [La pila crece hacia direcciones menores. El primer ciclo reutiliza el resultado de la resta para SP y MAR. El tercero combina la escritura externa con la extensión interna del desplazamiento.]),
  instruccion([return],
    pasos([MAR, RT1 ← SP], [MBR ← M32\[MAR\]], [PC ← MBR], [SP ← RT1 + 4]),
    senales("SelA=01110, MR, T9, C0, C4", "TA, R, BW=11, M1, C1", "T1, C2", "MA, MB=10, SelCop=1010, MC, T6, SelC=01110, MR, LC, A0, B"),
    [RT1 conserva el SP anterior. Así, la dirección apilada se lee antes de liberar la palabra. La suma para SP deja intacto SR.]),
)

#nota([Dirección de retorno], [
  En este programa, call está en 0x8038. El fetch deja PC en 0x803C, que se apila como dirección de retorno. El desplazamiento 4 representa cuatro palabras y lleva a show_token en 0x804C. return recupera 0x803C y el programa continúa en mov32 R1, R5.
])

#pagebreak()
== Localización de un carácter

La instrucción avanza hasta el primer byte igual a U8 o hasta el terminador NUL. Rd queda en la dirección del byte que detuvo el recorrido y R0 contiene su valor. En locc y skpc se usa un puntero distinto de R0 para que dirección y byte puedan conservarse simultáneamente.

#tabla-instrucciones(
  instruccion([locc Rd, U8],
    pasos([RT2 ← extU(U8)], [MAR ← Rd], [MBR ← extU(M8\[MAR\])], [R0, RT1 ← MBR], [SR ← flags(R0 OR R0)], [Si Z = 1, ir al paso 10.], [SR ← flags(RT1 XOR RT2)], [Si Z = 1, ir al paso 10.], [Rd ← Rd + 1. \ Ir al paso 2.], [Volver a fetch.]),
    senales("Size=01000, Offset=00000, T3, C5", "SelA=10101, T9, C0", "TA, R, BW=00, M1, C1", "MR, SelC=00000, T1, LC, C4", "MC, MR, SelA=00000, SelB=00000, SelCop=0010, SelP=11, M7, C7", "C=0110, MADDR=locc_done", "MC, MA, MB=01, SelCop=0100, SelP=11, M7, C7", "C=0110, MADDR=locc_done", "SelA=10101, SelC=10101, MC, MB=11, SelCop=1010, T6, LC, C=0000, B, MADDR=locc_loop", "A0, B"),
    [La lectura deja el byte en R0 y una copia en RT1. U8 se carga una sola vez. Si el byte es NUL se termina inmediatamente. Si es distinto de NUL, XOR produce cero al encontrar U8.]),
)

#nota([Condición de salida], [
  Para los bytes «A B» seguidos de NUL, locc aplicado desde la A con U8 = 32 incrementa el puntero una vez y entrega R0 = 32. Si no encuentra el carácter, entrega R0 = 0 en la dirección del terminador.
])

#pagebreak()
== Recorrido de caracteres consecutivos

La instrucción avanza mientras el byte coincida con U8 y sea distinto de NUL. Termina con Rd apuntando al primer byte que debe conservarse y con ese byte en R0.

#tabla-instrucciones(
  instruccion([skpc Rd, U8],
    pasos([RT2 ← extU(U8)], [MAR ← Rd], [MBR ← extU(M8\[MAR\])], [R0, RT1 ← MBR], [SR ← flags(R0 OR R0)], [Si Z = 1, ir al paso 10.], [SR ← flags(RT1 XOR RT2)], [Si Z = 0, ir al paso 10.], [Rd ← Rd + 1. \ Ir al paso 2.], [Volver a fetch.]),
    senales("Size=01000, Offset=00000, T3, C5", "SelA=10101, T9, C0", "TA, R, BW=00, M1, C1", "MR, SelC=00000, T1, LC, C4", "MC, MR, SelA=00000, SelB=00000, SelCop=0010, SelP=11, M7, C7", "C=0110, MADDR=skpc_done", "MC, MA, MB=01, SelCop=0100, SelP=11, M7, C7", "C=0110, B, MADDR=skpc_done", "SelA=10101, SelC=10101, MC, MB=11, SelCop=1010, T6, LC, C=0000, B, MADDR=skpc_loop", "A0, B"),
    [La prueba de NUL protege también el caso U8 = 0. Si el byte es distinto de NUL, XOR produce un valor distinto de cero cuando se alcanza el primer carácter que se debe conservar.]),
)

#nota([Condición de salida], [
  Para dos espacios seguidos de B, skpc con U8 = 32 incrementa el puntero dos veces y entrega R0 = 66. Ante un NUL inicial, la primera lectura termina la instrucción sin incrementar el puntero.
])

#pagebreak()
= Ejercicio 2. Demostración y rendimiento

La entrada contiene 19 palabras, 105 caracteres distintos del espacio y 19 espacios. WepSIM mostró las 19 líneas, desde «Lorem» hasta «ali-qua», y conservó la puntuación de «amet,» y «elit,».

== Recorrido del programa

`main` conserva en R4 el inicio de la palabra. `locc R1, 32` localiza el espacio o el terminador. La diferencia entre ambos punteros da la longitud en R2. `show_token` envía cada byte y un salto de línea al puerto 0x1000. `skpc R1, 32` salta los espacios que preceden a la palabra siguiente. R6 mantiene el cero utilizado para los saltos incondicionales.

#text(weight: "bold", fill: azul)[Tabla 3. Comparación del programa completo]
#table(
  columns: (1fr, 22%, 22%, 22%),
  align: (left, right, right, right),
  inset: 8pt,
  stroke: (x: none, y: 0.5pt + borde),
  fill: (_, y) => if y == 0 { azul } else if calc.odd(y) { suave } else { white },
  table.header(..("Magnitud", "RISC-V", "VAX-11", "Cambio (%)").map(s => text(fill: white, weight: "bold", s))),
  [Instrucciones ejecutadas], [1.849], [942], [−49,05 %],
  [Ciclos de reloj], [19.381], [7.838], [−59,56 %],
  [Ciclos por instrucción], [10,48], [8,32], [−20,61 %],
)

#text(size: 9pt, fill: gris)[RISC-V procede de la Tabla 3 del enunciado. La medición de VAX-11 se realizó en WepSIM 2.5.2 desde main hasta stop con la cadena suministrada, incluidos los ciclos de fetch. Al finalizar, PC, SR y SP valían cero. CPI = ciclos / instrucciones. Cambio (%) = 100 × (VAX-11 / RISC-V − 1). Para el cambio del CPI se toma 10,48 como referencia.]

== Ventajas, límites y mejoras

locc y skpc realizan varias lecturas bajo un solo opcode. El procesador evita volver a buscar y decodificar las instrucciones de comparación, avance y salto que emplean los bucles RISC-V. La contrapartida es que su latencia depende de los bytes recorridos y que R0 queda ocupado por el byte final. En RISC-V el programador puede cambiar el predicado o usar otro registro sin modificar el microcódigo.

Para reducir más ciclos se podría cargar MAR con la nueva dirección al incrementar el puntero y volver directamente a la lectura. Otro cambio sería restaurar SR durante la decisión de brz, después de comprobar en el simulador el orden del muestreo de Z.

= Conclusiones y problemas encontrados

Para este recorrido de cadenas, las instrucciones especializadas justifican su coste. Se ejecutan 907 instrucciones menos y se ahorran 11.543 ciclos. La elección depende de la carga de trabajo. Para corregir el salto condicional se conservó SR en RT1. Para que las instrucciones de cadena pudiesen devolver el byte en R0, los saltos incondicionales pasaron a usar R6.

*Pruebas adicionales.* Se comprobaron los cuatro desplazamientos de byte dentro de una palabra, la extensión sin signo, la conservación de SR en ambos caminos de brz, desplazamientos relativos positivos y negativos de call, retorno y parada. Las búsquedas se probaron con coincidencia inicial, ausencia de coincidencia, NUL y U8 = 0.

*Dedicación.* El tiempo total dedicado a la práctica fue de aproximadamente 15 horas, incluyendo diseño, microprogramación, pruebas en WepSIM y elaboración de la memoria.
