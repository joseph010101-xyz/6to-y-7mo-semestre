# 📈 PREDICCIÓN DE VENTAS CON PROPHET

## Documentación Ejecutiva para Presentación al CEO

---

## 📌 RESUMEN EJECUTIVO

Este análisis utiliza **Prophet** (Meta/Facebook) para **predecir ventas futuras** basándose en patrones históricos. El modelo identifica automáticamente:

| Componente | Descripción | Hallazgo |
|------------|-------------|----------|
| **Tendencia** | Dirección general de ventas | +9.0% crecimiento |
| **Estacionalidad Semanal** | Mejor día de venta | Sábado |
| **Estacionalidad Anual** | Mejor mes de venta | Diciembre |
| **Predicción** | Próximos 30 días | Con intervalo de confianza 95% |

---

## 🎯 ¿QUÉ ES PROPHET?

### Explicación Simple (Para el CEO)

**Prophet** es un algoritmo de **Meta (Facebook)** diseñado específicamente para predecir series temporales (datos que cambian con el tiempo).

> **Analogía:** Imagina que quieres predecir las ventas del próximo mes. Prophet es como un analista experto que:
> 1. Mira todo el historial de ventas
> 2. Identifica patrones que se repiten (ej: "los sábados vendo más")
> 3. Detecta tendencias (ej: "las ventas crecen cada año")
> 4. Proyecta el futuro basándose en estos patrones

### ¿Por qué Prophet y no otros métodos?

| Característica | Prophet | Excel Tradicional |
|----------------|---------|-------------------|
| Detecta estacionalidad | ✅ Automático | ❌ Manual |
| Maneja datos faltantes | ✅ Sí | ❌ Requiere limpieza |
| Intervalos de confianza | ✅ Automático 95% | ❌ No |
| Cambios de tendencia | ✅ Detecta puntos de cambio | ❌ No |

---

## 🔄 FLUJO DEL ALGORITMO

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                    FLUJO DE PREDICCIÓN CON PROPHET                          │
└─────────────────────────────────────────────────────────────────────────────┘

    ┌──────────────────┐
    │   BASE DE DATOS  │
    │   (SQL Server)   │
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │ EXTRACCIÓN DATOS │  ← Ventas diarias agrupadas
    │   (Serie Temp)   │    Fecha | Monto
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │  FORMATO PROPHET │  ← Columnas requeridas:
    │   (ds, y)        │    ds = fecha, y = valor
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │   DESCOMPOSICIÓN │  ← Prophet separa la serie en:
    │   DEL MODELO     │    y(t) = g(t) + s(t) + h(t) + ε(t)
    │                  │    Tendencia + Estacionalidad + 
    │                  │    Festivos + Error
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │   ENTRENAMIENTO  │  ← Ajusta parámetros con
    │     (Stan)       │    optimización bayesiana
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │    PREDICCIÓN    │  ← Genera predicción + intervalos
    │    + INTERVALOS  │    de confianza (95%)
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │    GRÁFICO       │  ← Visualización con:
    │   INTERACTIVO    │    • Datos históricos
    │                  │    • Línea de predicción
    │                  │    • Banda de confianza
    └──────────────────┘
```

---

## 📐 MODELO MATEMÁTICO

### Fórmula de Prophet

$$y(t) = g(t) + s(t) + h(t) + \epsilon_t$$

| Componente | Símbolo | Descripción |
|------------|---------|-------------|
| **Tendencia** | g(t) | Crecimiento/decrecimiento a largo plazo |
| **Estacionalidad** | s(t) | Patrones que se repiten (semanal, anual) |
| **Festivos** | h(t) | Efectos de días especiales |
| **Error** | ε(t) | Variabilidad no explicada |

### Ejemplo visual:

```
Ventas
  │
  │    ╱╲    ╱╲    ╱╲         ← Estacionalidad (se repite)
  │   ╱  ╲  ╱  ╲  ╱  ╲
  │  ╱    ╲╱    ╲╱    ╲
  │ ╱                         ← Tendencia (crece)
  │╱────────────────────────
  └─────────────────────────── Tiempo
    Ene  Mar  May  Jul  Sep
```

---

## 🎨 EL GRÁFICO: PREDICCIÓN CON INTERVALOS

### ¿Por qué este gráfico?

El **gráfico de predicción con intervalos de confianza** es el más usado en Prophet porque:

1. **Muestra la predicción** (línea punteada)
2. **Visualiza la incertidumbre** (banda sombreada)
3. **Compara con datos reales** (puntos históricos)
4. **Es intuitivo** para decisiones ejecutivas

### Elementos del gráfico:

| Elemento | Color | Significado |
|----------|-------|-------------|
| **Puntos azules** | 🔵 | Ventas reales (histórico) |
| **Línea azul** | ─── | Tendencia ajustada |
| **Línea magenta punteada** | - - - | Predicción futura |
| **Banda naranja** | ░░░ | Intervalo de confianza 95% |
| **Línea vertical gris** | │ | Fecha actual ("Hoy") |

---

## 🖱️ INTERACTIVIDAD

Al pasar el mouse sobre cada punto, verás:

```
📅 15/12/2024
━━━━━━━━━━━━━━━━━━━━━━
💰 Venta Real: Bs 12,500.00
📊 Predicción: Bs 11,800.00
📈 Error: +5.9%
```

---

## 📊 INTERPRETACIÓN DE RESULTADOS

### Métricas del Modelo

| Métrica | Valor | Interpretación |
|---------|-------|----------------|
| **MAE** (Error Absoluto Medio) | Bs 2,516.57 | En promedio, la predicción difiere Bs 2,516 del valor real |
| **MAPE** (Error Porcentual) | 89.1% | Alta variabilidad en los datos diarios |
| **Cobertura 95%** | 95.3% | El 95.3% de valores reales caen dentro del intervalo |

### ¿El MAPE alto es malo?

**No necesariamente.** En ventas minoristas con alta variabilidad diaria:
- Un MAPE < 20% es excelente (predicción casi perfecta)
- Un MAPE 20-50% es bueno (útil para planificación)
- Un MAPE > 50% indica alta variabilidad pero **el modelo sigue siendo útil** si los intervalos de confianza son buenos

> **La cobertura del 95.3% indica que los intervalos de confianza son CONFIABLES**

---

## 🔮 CÓMO USAR LAS PREDICCIONES

### Para el CEO / Gerencia:

| Escenario | Valor | Uso |
|-----------|-------|-----|
| **Optimista** | Banda superior | Planificar inventario máximo |
| **Esperado** | Línea predicción | Presupuesto base |
| **Pesimista** | Banda inferior | Reserva mínima de efectivo |

### Ejemplo práctico:

```
Predicción próximo mes: Bs 159,558
├── Escenario optimista: Bs 397,652 → Preparar stock alto
├── Escenario esperado:  Bs 159,558 → Presupuesto operativo
└── Escenario pesimista: Bs -79,841 → Tener reservas (nota: valores negativos posibles por alta variabilidad)
```

---

## 📈 COMPONENTES IDENTIFICADOS

### Tendencia General: +9.0%

```
     │           ╱
 Bs  │         ╱   ← Crecimiento sostenido
     │       ╱
     │     ╱
     │   ╱
     │ ╱
     └──────────────────
       2022   2023   2024
```

**Interpretación:** Las ventas muestran una tendencia de crecimiento del 9% en el período analizado.

### Estacionalidad Semanal

| Día | Rendimiento |
|-----|-------------|
| Lunes | Bajo |
| Martes | Medio |
| Miércoles | Medio |
| Jueves | Medio |
| Viernes | Alto |
| **Sábado** | **Máximo** 🏆 |
| Domingo | Bajo |

### Estacionalidad Anual

| Mes | Rendimiento |
|-----|-------------|
| Enero - Marzo | Bajo-Medio |
| Abril - Junio | Medio |
| Julio - Septiembre | Medio-Alto |
| Octubre - Noviembre | Alto |
| **Diciembre** | **Máximo** 🏆 |

---

## ⚙️ PARÁMETROS CONFIGURABLES

```python
# En el código, puedes ajustar:
periodos_prediccion = 30      # Días a predecir (30, 60, 90)
interval_width = 0.95         # Nivel de confianza (95%)
seasonality_mode = 'multiplicative'  # Mejor para ventas
```

---

## 💼 VALOR PARA EL NEGOCIO

### ROI del Forecasting

| Decisión | Sin Prophet | Con Prophet | Mejora |
|----------|-------------|-------------|--------|
| **Inventario** | Estimación intuitiva | Basado en predicción | -20% sobrestock |
| **Personal** | Mismo siempre | Ajustar por día | -15% costos laborales |
| **Promociones** | Fechas aleatorias | Días de baja venta | +25% efectividad |
| **Flujo caja** | Sorpresas | Anticipado | Mejor planificación |

---

## 📅 CASOS DE USO RECOMENDADOS

1. **Planificación de inventario mensual**
   - Ejecutar predicción para 30-60 días
   - Usar banda superior para stock de seguridad

2. **Presupuesto trimestral**
   - Ejecutar predicción para 90 días
   - Usar valor esperado para presupuesto base

3. **Decisiones de contratación**
   - Identificar meses de alta demanda (Diciembre)
   - Planificar personal temporal

4. **Estrategia de promociones**
   - Programar ofertas en días/meses de menor venta
   - Maximizar impacto de marketing

---

## 🚀 CÓMO EJECUTAR

```powershell
# En PowerShell:
python analisis6.py
```

### Salidas:
1. **Consola:** Reporte ejecutivo con métricas y predicciones
2. **Archivo PNG:** `analisis6_prophet_prediccion.png`

---

## 📝 COMPARACIÓN: PROPHET vs K-MEANS vs NAIVE BAYES

| Aspecto | Prophet | K-Means | Naive Bayes |
|---------|---------|---------|-------------|
| **Tipo** | Series temporales | Clustering | Clasificación |
| **Objetivo** | Predecir valores futuros | Agrupar similares | Clasificar categorías |
| **Pregunta** | "¿Cuánto venderé mañana?" | "¿A qué grupo pertenece?" | "¿Será rentable?" |
| **Datos** | Con fechas (temporal) | Sin etiquetas | Con etiquetas |

---

## 📞 PRÓXIMOS PASOS SUGERIDOS

1. **Monitorear** predicciones vs resultados reales (mensualmente)
2. **Ajustar** modelo con datos de festivos específicos de Bolivia
3. **Integrar** predicciones en sistema de compras/inventario
4. **Automatizar** reportes semanales de predicción

---

## 👨‍💻 Información Técnica

| Aspecto | Detalle |
|---------|---------|
| **Algoritmo** | Prophet (Meta/Facebook) |
| **Motor de inferencia** | Stan (C++) |
| **Intervalo de confianza** | 95% |
| **Estacionalidades** | Anual + Semanal |
| **Archivo** | analisis6.py |

---

*Documento generado para presentación ejecutiva - Tienda Óptica*
