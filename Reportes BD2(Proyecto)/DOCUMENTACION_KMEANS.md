# 📊 SEGMENTACIÓN DE CLIENTES CON K-MEANS

## Documentación Ejecutiva para Presentación al CEO

---

## 📌 RESUMEN EJECUTIVO

Este análisis utiliza **K-Means Clustering** (Aprendizaje No Supervisado) para **agrupar automáticamente** a los clientes según su comportamiento de compra, permitiendo crear estrategias de marketing personalizadas.

| Segmento | Características | Estrategia Recomendada |
|----------|-----------------|------------------------|
| 💎 **VIP Premium** | Mayor gasto, alta frecuencia | Programa de lealtad exclusivo |
| ⭐ **Frecuente** | Compras regulares, gasto medio | Descuentos por volumen |
| 👤 **Ocasional** | Pocas compras, gasto bajo | Promociones de activación |
| 😴 **Inactivo** | Sin compras recientes | Campaña de reactivación |

---

## 🎯 ¿QUÉ ES K-MEANS?

### Explicación Simple (Para el CEO)

**K-Means** es un algoritmo que **agrupa datos similares** automáticamente, sin que le digamos previamente a qué grupo pertenece cada uno.

> **Analogía:** Imagina que tienes 1000 clientes y quieres separarlos en grupos para enviarles ofertas diferentes. K-Means es como un asistente que analiza los datos de cada cliente y dice: "Este cliente se parece más a los VIP, este otro a los ocasionales..."

### ¿Por qué "K-Means"?

- **K** = Número de grupos que queremos crear (lo definimos nosotros)
- **Means** = El algoritmo calcula el "promedio" (centroide) de cada grupo

---

## 🔄 FLUJO DEL ALGORITMO

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                        FLUJO DE K-MEANS CLUSTERING                          │
└─────────────────────────────────────────────────────────────────────────────┘

    ┌──────────────────┐
    │   BASE DE DATOS  │
    │   (SQL Server)   │
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │ EXTRACCIÓN DATOS │  ← Se obtienen métricas RFM por cliente:
    │      (RFM)       │    Recencia, Frecuencia, Monetario
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │  NORMALIZACIÓN   │  ← StandardScaler: Todas las variables
    │   (Escalado)     │    en la misma escala (media=0, std=1)
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │  MÉTODO DEL CODO │  ← Determina el número óptimo de grupos (K)
    │   (Elbow Method) │    Busca el "codo" en la curva de inercia
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │     K-MEANS      │  ← Algoritmo iterativo:
    │   (Clustering)   │    1. Coloca K centroides aleatorios
    │                  │    2. Asigna cada cliente al centroide más cercano
    │                  │    3. Recalcula centroides
    │                  │    4. Repite hasta convergencia
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │   ASIGNACIÓN DE  │  ← Cada cliente recibe una etiqueta:
    │    SEGMENTOS     │    VIP, Frecuente, Ocasional, Inactivo
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │  SCATTER PLOT    │  ← Visualización de clusters con
    │   INTERACTIVO    │    datos al pasar el mouse
    └──────────────────┘
```

---

## 📐 VARIABLES UTILIZADAS (RFM)

### Modelo RFM (Recency, Frequency, Monetary)

| Variable | Descripción | Por qué es importante |
|----------|-------------|----------------------|
| **Recencia** | Días desde la última compra | Clientes recientes son más propensos a comprar |
| **Frecuencia** | Número total de compras | Indica lealtad y hábito de compra |
| **Monetario** | Valor total gastado | Indica capacidad de gasto y valor del cliente |

### Ejemplo de datos:

| Cliente | Recencia | Frecuencia | Monetario |
|---------|----------|------------|-----------|
| Juan Pérez | 15 días | 25 compras | Bs 45,000 |
| María López | 180 días | 3 compras | Bs 2,500 |
| Carlos Ruiz | 30 días | 12 compras | Bs 18,000 |

---

## 🎨 EL GRÁFICO: SCATTER PLOT DE CLUSTERS

### ¿Por qué este gráfico?

El **Scatter Plot** es el gráfico más usado en K-Means porque:

1. **Muestra la separación** entre grupos
2. **Visualiza los centroides** (puntos rojos con X)
3. **Permite ver outliers** (clientes atípicos)
4. **Es intuitivo** para presentaciones ejecutivas

### Elementos del gráfico:

| Elemento | Significado |
|----------|-------------|
| **Cada punto** | Un cliente |
| **Color** | Segmento asignado |
| **Tamaño del punto** | Valor monetario (más grande = más gasto) |
| **Eje X** | Frecuencia de compra |
| **Eje Y** | Valor monetario total |
| **X rojas** | Centroides (centro de cada grupo) |

---

## 🖱️ INTERACTIVIDAD

Al pasar el mouse sobre cada punto, verás:

```
👤 Juan Pérez García
━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🏷️ Segmento: VIP Premium
━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🛒 Compras realizadas: 45
💰 Total gastado: Bs 125,000.00
🎫 Ticket promedio: Bs 2,777.78
📅 Días sin comprar: 12
━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🏆 Ranking: #3 de 500 clientes
```

---

## 📊 INTERPRETACIÓN DE SEGMENTOS

### 💎 VIP Premium
- **Características:** Alta frecuencia + Alto valor monetario + Baja recencia
- **% típico:** 5-15% de clientes
- **Genera:** 40-60% de los ingresos
- **Estrategia:** Trato exclusivo, acceso anticipado, programa de puntos premium

### ⭐ Frecuente
- **Características:** Frecuencia media-alta + Valor medio + Recencia media
- **% típico:** 20-30% de clientes
- **Genera:** 25-35% de los ingresos
- **Estrategia:** Upselling, cross-selling, descuentos por volumen

### 👤 Ocasional
- **Características:** Baja frecuencia + Bajo valor + Recencia variable
- **% típico:** 30-40% de clientes
- **Genera:** 10-20% de los ingresos
- **Estrategia:** Promociones de activación, recordatorios, ofertas especiales

### 😴 Inactivo
- **Características:** Sin compras recientes + Cualquier frecuencia/valor histórico
- **% típico:** 20-30% de clientes
- **Genera:** <5% de los ingresos (actualmente)
- **Estrategia:** Campaña de reactivación, "te extrañamos", descuentos agresivos

---

## 🔢 CÓMO FUNCIONA K-MEANS (Paso a Paso)

### Paso 1: Inicialización
```
Se colocan K puntos aleatorios (centroides) en el espacio de datos.
```

### Paso 2: Asignación
```
Cada cliente se asigna al centroide más cercano.
Distancia = √[(x₁-x₂)² + (y₁-y₂)² + (z₁-z₂)²]
```

### Paso 3: Actualización
```
Cada centroide se mueve al promedio de sus clientes asignados.
Nuevo centroide = (Σxᵢ/n, Σyᵢ/n, Σzᵢ/n)
```

### Paso 4: Iteración
```
Se repiten pasos 2 y 3 hasta que los centroides no se muevan más.
```

---

## 📈 MÉTODO DEL CODO

### ¿Cómo elegir K?

El **Método del Codo** ayuda a determinar el número óptimo de clusters:

1. Se ejecuta K-Means con K=2, 3, 4, 5...
2. Se calcula la **inercia** (suma de distancias al centroide) para cada K
3. Se grafica K vs Inercia
4. Se busca el "codo" donde la inercia deja de bajar significativamente

```
Inercia
   │
   │╲
   │ ╲
   │  ╲_____ ← Codo (K óptimo)
   │       ╲____
   │            ╲___
   └──────────────────── K
     2  3  4  5  6  7
```

---

## 💼 VALOR PARA EL NEGOCIO

### ROI del Análisis de Segmentación

| Acción | Antes | Después | Mejora |
|--------|-------|---------|--------|
| Campañas de email | Envío masivo igual | Personalizado por segmento | +40% apertura |
| Retención VIP | Misma atención | Programa exclusivo | +25% retención |
| Reactivación | Sin estrategia | Campañas focalizadas | +15% recuperados |
| Costo marketing | Alto (todos iguales) | Optimizado por segmento | -30% costo |

---

## ⚙️ PARÁMETROS CONFIGURABLES

```python
# En el código, puedes ajustar:
n_clusters = 4           # Número de segmentos (típico: 3-5)
random_state = 42        # Semilla para reproducibilidad
n_init = 10              # Número de inicializaciones diferentes
```

---

## 🚀 CÓMO EJECUTAR

```powershell
# En PowerShell:
python analisis5.py
```

### Salidas:
1. **Consola:** Reporte ejecutivo con métricas por segmento
2. **Archivo PNG:** `analisis5_kmeans_clientes.png`

---

## 📝 DIFERENCIAS: SUPERVISADO vs NO SUPERVISADO

| Aspecto | Supervisado (Naive Bayes) | No Supervisado (K-Means) |
|---------|---------------------------|--------------------------|
| **Datos de entrada** | Con etiquetas (ALTA/BAJA) | Sin etiquetas |
| **Objetivo** | Predecir categoría conocida | Descubrir grupos ocultos |
| **Ejemplo** | "¿Esta venta será rentable?" | "¿A qué grupo pertenece este cliente?" |
| **Evaluación** | Accuracy, Precision, Recall | Inercia, Silhouette Score |

---

## 📞 PRÓXIMOS PASOS SUGERIDOS

1. **Validar** segmentos con el equipo comercial
2. **Crear** campañas personalizadas por segmento
3. **Monitorear** migración de clientes entre segmentos (trimestral)
4. **Automatizar** clasificación de nuevos clientes

---

## 👨‍💻 Información Técnica

| Aspecto | Detalle |
|---------|---------|
| **Algoritmo** | K-Means Clustering |
| **Librería** | scikit-learn |
| **Normalización** | StandardScaler |
| **Variables** | RFM (Recencia, Frecuencia, Monetario) |
| **Archivo** | analisis5.py |

---

*Documento generado para presentación ejecutiva - Tienda Óptica*
