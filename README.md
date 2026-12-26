# Diseño e Implementación de Filtro Activo Pasa-Bajos de 3.er Orden

Trabajo Práctico Integrador — **86.04 / 66.06 Análisis de Circuitos**  
Facultad de Ingeniería, Universidad de Buenos Aires (FIUBA) — Ingeniería Electrónica (Junio 2026)  
**Autor:** Nicolás Henault

---

## Resumen

En este trabajo se diseña, analiza y valida un **filtro activo pasa-bajos de tercer orden** en cascada utilizando amplificadores operacionales **TL081** (alimentación ±15 V) y componentes comerciales de las series **E24** (capacitores) y **E96** (resistores). El desarrollo incluye:

- Factorización y clasificación de singularidades (polos, ceros, $\omega_0$ y $Q$).
- Cálculo analítico de las respuestas al impulso, al escalón unitario y sinusoidal en régimen permanente.
- Síntesis en cascada (inversor generalizado + Sallen-Key + inversor de ganancia unitaria) y normalización a valores comerciales.
- Validación numérica y superposición entre el modelo teórico en **MATLAB** y la simulación circuital física en **LTSpice**.

## Funciones de Transferencia

### Modelo ideal

$$H(s) = \frac{80 \times 10^6 \,(s + 50)}{(s + 600)\,(s^2 + 8000\,s + 16 \times 10^6)}$$

- Cero real: $\omega_z = 50\ \text{rad/s}$
- Polo simple: $\omega_{p1} = 600\ \text{rad/s}$
- Polo doble (críticamente amortiguado): $\omega_0 = 4000\ \text{rad/s}$, $Q = 0{,}5$
- Ganancia en continua: $H(0) = \frac{5}{12} \approx 0{,}4167\ \text{V/V}$

### Modelo normalizado (componentes E24 / E96)

$$H_{\text{norm}}(s) = \frac{80{,}643 \times 10^6 \,(s + 50)}{(s + 606{,}06)\,(s^2 + 8032{,}12\,s + 16{,}128 \times 10^6)}$$

- Cero real: $\omega_z' = 50\ \text{rad/s}$ (error: `0,00 %`)
- Polo simple: $\omega_{p1}' \approx 606{,}06\ \text{rad/s}$ (error: `1,01 %`)
- Frecuencia natural: $\omega_0' \approx 4016{,}06\ \text{rad/s}$ (error: `0,40 %`)
- Factor de calidad: $Q = 0{,}50$ (error: `0,00 %`)
- Ganancia en continua: $A_0 \approx 0{,}4125\ \text{V/V}$ (error: `1,00 %`)

Todos los errores sistemáticos por normalización se mantienen por debajo del `1,5 %`.

## Implementación en Cascada (`TL081`, ±15 V)

| Etapa | Topología | Función | Componentes comerciales |
| --- | --- | --- | --- |
| **Etapa 1** | Inversor generalizado (RC en paralelo) | Cero en −50 rad/s y polo en −600 rad/s | `C1 = 100 nF`, `R1 = 200 kΩ`, `C2 = 20 nF`, `R2 = 82,5 kΩ` |
| **Etapa 2** | Pasa-bajos Sallen-Key | Polo doble en −4000 rad/s ($Q = 0{,}5$) | `C3 = C4 = 10 nF`, `R3 = R4 = 24,9 kΩ` |
| **Etapa 3** | Inversor de ganancia unitaria | Compensa la inversión de fase de la Etapa 1 ($H_3 = -1$) | `R5 = R6 = 10 kΩ` |

## Archivos del Repositorio

| Archivo | Descripción |
| --- | --- |
| `TP_ADC_HENAULT.pdf` | Informe completo del Trabajo Práctico Integrador |
| `AdcMatlabHenault.m` | Script MATLAB: respuestas analíticas, ideal vs. normalizada y superposición MATLAB vs. LTSpice |
| `dfs-sdv.asc` | Esquemático LTSpice del filtro completo (con `.SUBCKT TL081` embebido) |
| `bode.txt` | Respuesta en frecuencia exportada de LTSpice (frecuencia, magnitud en dB, fase en grados) |
| `escalon.txt` | Respuesta al escalón unitario exportada de LTSpice |
| `seno1hz.txt` | Respuesta a señal senoidal de 1 Hz (LTSpice) |
| `seno636hz.txt` | Respuesta a señal senoidal de 636 Hz (LTSpice) |
| `seno10k.txt` | Respuesta a señal senoidal de 10 kHz (LTSpice) |
| `cuadrada1hz.txt` | Respuesta a onda cuadrada de 1 Hz (LTSpice) |
| `cuadrada636hz.txt` | Respuesta a onda cuadrada de 636 Hz (LTSpice) |
| `cuadrada10k.txt` | Respuesta a onda cuadrada de 10 kHz (LTSpice) |

## Cómo Reproducir las Simulaciones

### LTSpice

1. Abrir `dfs-sdv.asc` directamente en LTSpice.
2. El modelo macromodelo `.SUBCKT TL081` ya está embebido en el esquemático, por lo que no se requieren librerías externas.
3. Ejecutar la simulación `.tran` (o descomentar `.ac dec 100 1 10k` para el análisis en frecuencia).

### MATLAB

1. Asegurarse de tener instalado el **Control System Toolbox** (`tf`, `bode`, `step`, `impulse`, `lsim`).
2. Establecer la raíz del repositorio como directorio de trabajo y ejecutar `AdcMatlabHenault.m`.
3. **Notas sobre el script:**
   - Para comparar otras frecuencias en las secciones senoidal y cuadrada, modificar la variable `frecuencia` (`1`, `636` o `10000`) y el nombre del archivo `.txt` pasado a `fopen(...)`.
   - En la línea 264 el script abre `'dfs-sdv.txt'` con `'HeaderLines', 1`, mientras que el archivo de Bode exportado en el repositorio se llama `bode.txt` y no tiene línea de encabezado.
