# 📊 ANÁLISIS DE RENTABILIDAD DE VENTAS CON NAIVE BAYES

## Documentación Ejecutiva para Presentación al CEO

---

## 📌 RESUMEN EJECUTIVO

Este análisis utiliza **Inteligencia Artificial (Naive Bayes)** para clasificar automáticamente las ventas de la tienda óptica en dos categorías:

| Clasificación | Significado | Acción Sugerida |
|---------------|-------------|-----------------|
| 🟢 **ALTA RENTABILIDAD** | Margen de ganancia ≥ 30% | Promover más estos productos |
| 🔴 **BAJA RENTABILIDAD** | Margen de ganancia < 30% | Revisar precios o proveedores |

---

## 🎯 ¿QUÉ ES NAIVE BAYES?

### Explicación Simple (Para el CEO)

**Naive Bayes** es un algoritmo de Machine Learning que **aprende de datos históricos** para **predecir resultados futuros**.

> **Analogía:** Es como un vendedor experimentado que, después de años de trabajo, puede "presentir" si una venta será rentable solo viendo el producto, el precio y la marca. El algoritmo hace lo mismo, pero con matemáticas.

### ¿Por qué "Naive" (Ingenuo)?

El algoritmo asume que cada característica (precio, marca, categoría) es **independiente** de las otras. Aunque esto no siempre es 100% real, funciona sorprendentemente bien en la práctica.

---

## 🔄 FLUJO DEL ALGORITMO

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                        FLUJO DE PREDICCIÓN NAIVE BAYES                      │
└─────────────────────────────────────────────────────────────────────────────┘

    ┌──────────────────┐
    │   BASE DE DATOS  │
    │   (SQL Server)   │
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │ EXTRACCIÓN DATOS │  ← Se obtienen ventas con: precio, marca, categoría,
    │     (Query)      │    cantidad, margen de ganancia
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │  CLASIFICACIÓN   │  ← Cada venta se etiqueta como:
    │   RENTABILIDAD   │    • ALTA (margen ≥ 30%)
    │                  │    • BAJA (margen < 30%)
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │    DIVISIÓN      │  ← 70% datos para ENTRENAR
    │   TRAIN / TEST   │    30% datos para PROBAR
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │   ENTRENAMIENTO  │  ← El modelo "aprende" patrones:
    │   NAIVE BAYES    │    "Cuando el precio es X y la marca es Y,
    │                  │     la rentabilidad suele ser ALTA/BAJA"
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │   PREDICCIÓN     │  ← Se prueban con el 30% restante
    │   (Nuevos datos) │    para verificar precisión
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │   EVALUACIÓN     │  ← Métricas: Accuracy, Precisión, Recall
    │   DEL MODELO     │    Matriz de Confusión
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │    DASHBOARD     │  ← Visualización ejecutiva para
    │   PARA EL CEO    │    toma de decisiones
    └──────────────────┘
```

---

## 📐 FÓRMULA MATEMÁTICA (Simplificada)

El Teorema de Bayes que usa el algoritmo:

$$P(Rentabilidad | Evidencia) = \frac{P(Evidencia | Rentabilidad) \times P(Rentabilidad)}{P(Evidencia)}$$

### Traducción al español:

> **"La probabilidad de que una venta sea ALTA rentabilidad, DADO que conocemos el precio, marca y categoría..."**
> 
> Es igual a:
> 
> **"Cuántas veces hemos visto esa combinación en ventas de ALTA rentabilidad, multiplicado por qué tan común es la ALTA rentabilidad, dividido entre qué tan común es esa combinación en general"**

---

## 📊 VARIABLES DEL MODELO

### Variables de Entrada (Evidencia)

| Variable | Descripción | Tipo | Ejemplo |
|----------|-------------|------|---------|
| `Precio_Unitario_Venta` | Precio al que se vendió | Numérica | Bs 450 |
| `Precio_Unitario_Compra` | Costo de adquisición | Numérica | Bs 300 |
| `Cantidad` | Unidades vendidas | Numérica | 2 |
| `Categoria` | Tipo de lente | Categórica | "Sol", "Receta" |
| `Marca` | Fabricante | Categórica | "Ray-Ban", "Oakley" |
| `Publico_Objetivo` | Segmento de mercado | Categórica | "Hombre", "Mujer" |

### Variable de Salida (Predicción)

| Variable | Valores Posibles | Criterio |
|----------|------------------|----------|
| `Rentabilidad` | ALTA / BAJA | Margen ≥ 30% = ALTA |

---

## 📈 MÉTRICAS DE EVALUACIÓN

### 1. Accuracy (Precisión General)
```
Accuracy = Predicciones Correctas / Total de Predicciones
```
**Interpretación:** Si el accuracy es 85%, significa que el modelo acierta en 85 de cada 100 ventas.

### 2. Matriz de Confusión

```
                    PREDICCIÓN DEL MODELO
                    ┌─────────┬─────────┐
                    │  ALTA   │  BAJA   │
         ┌──────────┼─────────┼─────────┤
  REAL   │   ALTA   │   VP    │   FN    │  ← Verdaderos Positivos / Falsos Negativos
         ├──────────┼─────────┼─────────┤
         │   BAJA   │   FP    │   VN    │  ← Falsos Positivos / Verdaderos Negativos
         └──────────┴─────────┴─────────┘
```

| Celda | Significado | Impacto en el Negocio |
|-------|-------------|----------------------|
| **VP** (Verde) | Predijo ALTA y ERA ALTA | ✅ Excelente |
| **VN** (Verde) | Predijo BAJA y ERA BAJA | ✅ Excelente |
| **FP** (Rojo) | Predijo ALTA pero ERA BAJA | ⚠️ Sobrestimación |
| **FN** (Rojo) | Predijo BAJA pero ERA ALTA | ⚠️ Oportunidad perdida |

### 3. Precision vs Recall

| Métrica | Fórmula | Pregunta que responde |
|---------|---------|----------------------|
| **Precisión** | VP / (VP + FP) | "De las que predije ALTA, ¿cuántas realmente lo eran?" |
| **Recall** | VP / (VP + FN) | "De las que ERAN ALTA, ¿cuántas identifiqué?" |
| **F1-Score** | 2 × (Prec × Rec) / (Prec + Rec) | Balance entre Precisión y Recall |

---

## 🎯 INTERPRETACIÓN PARA TOMA DE DECISIONES

### Si el modelo predice **ALTA RENTABILIDAD**:

| Probabilidad | Nivel de Confianza | Recomendación |
|--------------|-------------------|---------------|
| > 80% | 🟢 Alta | Promover activamente este producto |
| 60-80% | 🟡 Media | Mantener, monitorear comportamiento |
| < 60% | 🔴 Baja | El modelo tiene dudas, investigar más |

### Si el modelo predice **BAJA RENTABILIDAD**:

| Acción Sugerida | Responsable |
|-----------------|-------------|
| Revisar precio de venta | Gerente Comercial |
| Negociar con proveedor | Compras |
| Considerar descontinuar | Dirección |

---

## 🔍 EJEMPLO PRÁCTICO

### Escenario:
Una venta de lentes Ray-Ban, categoría "Sol", público "Unisex":
- Precio de compra: Bs 350
- Precio de venta: Bs 520
- Cantidad: 1

### Cálculo del Margen:
```
Margen = ((520 - 350) / 350) × 100 = 48.6%
```

### Clasificación Real: **ALTA** (48.6% ≥ 30%)

### Predicción del Modelo:
El modelo calcula:
- P(ALTA | Ray-Ban, Sol, Bs 520) = 0.78 (78%)
- P(BAJA | Ray-Ban, Sol, Bs 520) = 0.22 (22%)

**Predicción: ALTA** ✅ (Coincide con la realidad)

---

## 📊 DASHBOARD GENERADO

El script genera un dashboard con 8 visualizaciones:

1. **Gráfico de Pastel** - Distribución ALTA vs BAJA rentabilidad
2. **Matriz de Confusión** - Aciertos y errores del modelo
3. **Barras de Métricas** - Precisión, Recall, F1 por clase
4. **Scatter Plot** - Precio vs Margen con clasificación
5. **Histograma** - Distribución de probabilidades
6. **Barras por Categoría** - Rentabilidad por tipo de producto
7. **Barras por Marca** - Rentabilidad por fabricante
8. **Resumen Ejecutivo** - Números clave

---

## ⚙️ PARÁMETROS CONFIGURABLES

```python
# En el código, puedes ajustar:
UMBRAL_RENTABILIDAD = 30  # Cambiar el % mínimo para "ALTA"
test_size = 0.3           # Porcentaje de datos para prueba (30%)
random_state = 42         # Semilla para reproducibilidad
```

---

## 🚀 CÓMO EJECUTAR

```powershell
# En PowerShell:
python analisis4.py
```

### Salidas:
1. **Consola:** Reporte ejecutivo con métricas
2. **Archivo PNG:** `analisis4_rentabilidad_naive_bayes.png`

---

## 📝 LIMITACIONES DEL MODELO

| Limitación | Impacto | Mitigación |
|------------|---------|------------|
| Asume independencia entre variables | Puede subestimar correlaciones | Usar modelos complementarios |
| Requiere datos suficientes | Pocas ventas = menos precisión | Acumular más histórico |
| No captura estacionalidad | No considera temporadas | Agregar variable de mes/temporada |
| Sensible a datos atípicos | Outliers afectan probabilidades | Limpiar datos antes |

---

## 📞 PRÓXIMOS PASOS SUGERIDOS

1. **Validar** las predicciones con el equipo de ventas
2. **Ajustar** el umbral de rentabilidad según política de la empresa
3. **Automatizar** la ejecución semanal/mensual
4. **Integrar** con sistema de alertas para productos de baja rentabilidad

---

## 👨‍💻 Información Técnica

| Aspecto | Detalle |
|---------|---------|
| **Algoritmo** | Gaussian Naive Bayes |
| **Librería** | scikit-learn |
| **Lenguaje** | Python 3.14 |
| **Base de Datos** | SQL Server (ProyectoTiendaOpticaOficial) |
| **Archivo** | analisis4.py |

---

*Documento generado para presentación ejecutiva - Tienda Óptica*
