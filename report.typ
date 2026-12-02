#show <no-outline>: set heading(outlined: false)
#show raw: set text(font: "Fira Code")

#set table.cell(breakable: false)

#align(center + horizon)[
  = Estructura de Computadores <no-outline>
  == Práctica 2 <no-outline>

  #v(2em)

  #table(
    columns: (auto, auto, auto, auto, auto),
    stroke: none,
    align: left,
    [Alejandro Hita Garrido], [100581162], [grupo 80], [curso 2], [ing. inf.],
    [Hugo Vidal Martínez], [100582295], [grupo 80], [curso 2], [ing. inf.],
  )

  #v(20%)

  #outline(
    title: [Contenido],
  )
]

#pagebreak()
= Ejercicio 1
#v(1cm)
#pad(x: -2cm)[
#table(
  columns: 4,
  stroke: 0.5pt + luma(150),
  align: left,
  table.header(
    [*Instrucción*], [*RT*], [*Señales de control*], [*Notas*]
  ),

  [`clr R1`],
  [`1  RF[R1] <- RF[R1] - RF[R1]`],
  [
    ```
    1  MC, SELA=10101, SELB=10101,
       SELC=10101, SELCOP=01011,
       T6, LC, A0, B
    ```
  ],
  [
    Restamos el registro consigo mismo para obtener el 0.
  ],

  [`stop`],
  [
    ```
    1  RF[SP] <- RF[SP] - RF[SP],
       PC <- RF[SP],
       SR <- RF[SP]
    ```
  ],
  [
    ```
    1  MR, MC, SELA=1110,
       SELB=1110, SELC=1110,
       SELCOP=01011,
       T6, C2, C7, LC,
       A0, B
    ```
  ],
  [],

  [`mov32 R1, R2`],
  [`1  RF[R1] <- RF[R2]`],
  [
    ```
    1  SELA=10000, SELC=10101,
       T9, LC, A0, B
    ```
  ], [],

  [`add32 R1, R2, R3`],
  [`1  RF[R1] <- RF[R2] + RF[R3]`],
  [
    ```
    1  MC, SELA=10000, SELB=1011,
       SELC=10101, SELCOP=01010, SELP=11,
       T6, LC, M7, C7, A0, B
    ```
  ], [],

  [`sub32 R1, R2, R3`],
  [`1  RF[R1] <- RF[R2] - RF[R3]`],
  [
    ```
    1  MC, SELA=10000, SELB=1011,
       SELC=10101, SELCOP=01011,
       SELP=11, T6, LC, M7, C7, A0, B
    ```
  ], [],

  [`addi16 R1, R2, S16`],
  [
    ```
    1  RT2 <- S16
    2  RF[R1] <- RF[R2] + RT2
    ```
  ],
  [
    ```
    1  SE, SIZE=10000, T3, C5
    2  MC, SELA=10000, SELC=10101,
       MB=01, SELCOP=01010, SELP=11,
       T6, LC, M7, C7, A0, B
    ```
  ], [],

  [`mov8m (R1), R2`],
  [
    ```
    1  MBR <- RF[R2]
    2  MAR <- RF[R1]
    3  MEM[MAR] <- MBR[7..0]
    ```
  ],
  [
    ```
    1  SELA=10000, T9, C1
    2  SELA=10101, T9, C0
    3  TA, TD, W, A0, B
    ```
  ], [],

  [`mov8r R1, (R2)`],
  [
    ```
    1  MAR <- RF[R2]
    2  MBR <- MEM[MAR][7..0]
    3  RF[R1] <- MBR
    ```
  ],
  [
    ```
    1  SELA=10000, T9, C0
    2  Ta, R, BW=00, M1, C1
    3  SELC=10101, T1, LC, A0, B
    ```
  ], [],

  [`brz R1, U20`],
  [
    ```
    1  Z <- RF[R1] or RF[R1]
    3  Z: PC <- U20
    ```
  ],
  [
    ```
    1  MC, SELA=10101, SELB=10101,
       SELCOP=0010, SELP=11, M7, C7
    2  C=0110, MADDR=brz_if
    3  A0, B
    4  SIZE=10100, OFFSET=00000,
       T3, C2, A0, B
    ```
  ], [],

  [`addi32 R1, R2, S32`],
  [
    ```
    1  MAR <- PC
    2  MBR <- MEM[MAR],
       PC <- PC + 4
    3  RT2 <- S32
    4  RF[R1] <- RF[R2] + RT2
    ```
  ],
  [
    ```
    1  T2, C0
    2  TA, R, BW=11, M1, C1, M2, C2
    3  T1, C5
    4  MB=01, MC, SELA=10000, SELC=10101,
       SELCOP=1010, T6, LC,
       SELP=11, M7, C7, A0,B
    ```
  ], [],

  [`call S20`],
  [
    ```
    1  RF[SP] <- RF[SP] - 4
    2  MAR <- RF[SP]
    3  MBR <- PC,
       RT2 <- PC
    4  MEM[MAR] <- MBR
    5  RT1 <- S20
    6  RT1 <- RT1 * 4
    7  PC <- RT1 + RT2
    ```
  ],
  [
    ```
    1  MR, MC, MB=10, SelA=01110,
       SelC=01110, SelCop=1011, T6, LC
    2  SelA=01110, MR, T9, C0
    3  T2, C1, C5
    4  TA, BW=11, TD, W
    5  SIZE=10100, OFFSET=00000, SE, T3, C4
    6  MA, MB=10, SELCOP=1100, MC, T6, C4
    7  MA, MB=01, MC, SELCOP=1010,
       T6, C2, A0, B
    ```
  ], [],

  [`return`],
  [
    ```
    1  MAR <- RF[SP]
       RT1 <- RF[SP]
    2  MBR <- MEM[MAR]
    3  PC <- MBR
    4  RF[SP] <- RT1 + 4
    ```
  ],
  [
    ```
    1  MR, SELA=01110, T9, C0, C4
    2  TA, R, BW=11, M1, C1
    3  T1, C2
    4  MA, MB=10, MR, MC, SELC=01110,
       SELCOP=1010, T6, LC, A0, B
    ```
  ], [],

  [`locc R1, U8`],
  [
    ```
    1 (loop) MAR <- RF[R1]
    2        MBR <- MEM[MAR]
    3        R0 <- MBR,
             RT1 <- MBR
    4        RT2 <- U8
    5        SR[Z] <- RT1 != RT2
    6        Z: RT2 <- RT1
    7        SR[Z] <- RF[R0] != 0
    8        Z: RF[R1] <- RF[R1] + 1,
             MADDR <- loop
    ```
  ],
  [
    ```
    1  SelA=10101, T9, C0
    2  Ta, R, BW=00, M1, C1
    3  SelC=00000, MR, T1, LC, C4
    4  Size=01000, Offset=00000, T3, C5
    5  SelCop=0100, MC, MA, MB=01, SelP=11,
       M7, C7
    6  C=0110, B, MADDR=locc_condicion_cero
    7  A0, B
    8  T4, C5
    9  SelCop=0010, MC, MA, MB=01, SelP=11,
       M7, C7
    10 C=0110, B, MADDR=locc_suma_rd
    11 A0, B
    12 SelA=10101, SelC=10101, SelCop=1010,
       MC, MB=11, T6, LC, C=0000,
       B=1, MADDR=locc_while
    ```
  ], [],

  [`skpc R1, U8`],
  [
    ```
    1 (loop) MAR <- RF[R1]
    2        MBR <- MEM[MAR]
    3        R0 <- MBR,
             RT1 <- MBR
    4        RT2 <- U8
    5        SR[Z] <- RT1 == RT2
    6        Z: RT2 <- RT1
    7        SR[Z] <- RF[R0] != 0
    8        Z: RF[R1] <- RF[R1] + 1,
             MADDR <- loop
    ```
  ],
  [
    ```
    1  SelA=10101, T9, C0
    2  Ta, R, BW=00, M1, C1
    3  SelC=00000, MR, T1, LC, C4
    4  Size=01000, Offset=00000, T3, C5
    5  SelCop=0100, MC, MA, MB=01, SelP=11,
       M7, C7
    6  C=0110, MADDR=skpc_condicion_cero
    7  A0, B
    8  T4, C5
    9  SelCop=0010, MC, MA, MB=01, SelP=11,
       M7, C7
    10 C=0110, B, MADDR=skpc_suma_rd
    11 A0, B
    12 SelA=10101, SelC=10101, SelCop=1010,
       MC, MB=11, T6, LC, C=0000, B=1, MADDR=skpc_while
    ```
  ], [],
)
]
