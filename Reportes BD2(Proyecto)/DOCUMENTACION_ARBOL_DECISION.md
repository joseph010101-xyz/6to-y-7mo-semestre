# ⚠️ PREDICCIÓN DE ABANDONO (CHURN) CON ÁRBOL DE DECISIÓN

## Documentación Ejecutiva para Presentación al CEO

---

## 📌 RESUMEN EJECUTIVO

Este análisis utiliza **Árbol de Decisión** para identificar **qué clientes están en riesgo de dejar de comprar**, permitiendo intervenciones proactivas de retención.

| Nivel de Riesgo | Clientes | % Total | Valor en Riesgo | Acción |
|-----------------|----------|---------|-----------------|--------|
| 🚨 **CRÍTICO** (≥70%) | 157 | 34.9% | Bs 3,301,437 | Llamada urgente |
| ⚠️ **MEDIO** (40-70%) | 98 | 21.8% | Bs 1,993,871 | Oferta retención |
| ✅ **BAJO** (<40%) | 195 | 43.3% | - | Monitoreo normal |

**💰 Valor Total en Riesgo: Bs 5,295,308**

---

## 🎯 ¿QUÉ ES UN ÁRBOL DE DECISIÓN?

### Explicación Simple (Para el CEO)

Un **Árbol de Decisión** es como un **diagrama de flujo** que hace preguntas simples para llegar a una conclusión.

> **Analogía:** Imagina que quieres saber si un cliente abandonará. El árbol pregunta:
> 1. "¿Tiene más de 342 días sin comprar?" → Si SÍ, probablemente abandonará
> 2. "¿Ha comprado menos de 35 veces?" → Si SÍ, mayor riesgo
> 3. Y así sucesivamente...

### ¿Por qué Árbol de Decisión para Churn?

| Ventaja | Descripción |
|---------|-------------|
| **100% Interpretable** | Puedes ver EXACTAMENTE por qué cada cliente es riesgo |
| **Reglas claras** | "Si X > Y entonces RIESGO" |
| **Accionable** | Sabes qué factores cambiar para retener al cliente |
| **Visual** | El gráfico de árbol es intuitivo |

---

## 🔄 FLUJO DEL ALGORITMO

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                 FLUJO DEL ÁRBOL DE DECISIÓN PARA CHURN                      │
└─────────────────────────────────────────────────────────────────────────────┘

    ┌──────────────────┐
    │   BASE DE DATOS  │
    │   (SQL Server)   │
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │ EXTRACCIÓN DATOS │  ← Por cada cliente:
    │                  │    • Días sin comprar
    │                  │    • Total de compras
    │                  │    • Tendencia (subiendo/bajando)
    │                  │    • Frecuencia mensual
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │  IDENTIFICAR     │  ← Clientes que ya abandonaron
    │  CHURN HISTÓRICO │    (patrón de comportamiento)
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │   CONSTRUIR      │  ← El árbol encuentra las
    │     ÁRBOL        │    mejores "preguntas" para
    │                  │    separar ACTIVOS de EN RIESGO
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │   APLICAR        │  ← Cada cliente "baja" por
    │   REGLAS         │    el árbol hasta llegar
    │                  │    a una clasificación
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │  PROBABILIDAD    │  ← % de riesgo para cada
    │   DE CHURN       │    cliente
    └────────┬─────────┘
             │
             ▼
    ┌──────────────────┐
    │   GRÁFICOS:      │  ← 1. Árbol visual
    │   • Árbol        │    2. Barras de riesgo
    │   • Barras       │
    └──────────────────┘
```

---

## 🌳 EL GRÁFICO: ÁRBOL DE DECISIÓN VISUAL

### ¿Cómo leer el árbol?

```
                    ┌─────────────────────┐
                    │  Días Inactivo      │  ← PREGUNTA RAÍZ
                    │     ≤ 342.5?        │
                    └──────────┬──────────┘
                               │
              ┌────────────────┴────────────────┐
              │                                 │
         [SÍ ≤342]                        [NO >342]
              │                                 │
              ▼                                 ▼
    ┌─────────────────┐              ┌─────────────────┐
    │ Total Compras   │              │    EN RIESGO    │  ← Cliente inactivo
    │    ≤ 34.5?      │              │   🔴 100%       │    por mucho tiempo
    └────────┬────────┘              └─────────────────┘
             │
    ┌────────┴────────┐
    │                 │
[SÍ ≤34]         [NO >34]
    │                 │
    ▼                 ▼
┌────────┐      ┌────────┐
│EN RIESGO│     │ ACTIVO │  ← Cliente frecuente
│  ⚠️    │      │   ✅   │    = bajo riesgo
└────────┘      └────────┘
```

### Elementos del gráfico de árbol:

| Elemento | Significado |
|----------|-------------|
| **Nodo raíz** (arriba) | Primera pregunta más importante |
| **Ramas** | Respuestas (≤ o >) |
| **Nodos internos** | Preguntas adicionales |
| **Hojas** (abajo) | Clasificación final |
| **Color naranja/rojo** | EN RIESGO |
| **Color azul/verde** | ACTIVO |

---

## 📋 REGLAS DE DECISIÓN DESCUBIERTAS

### Regla 1: Cliente Inactivo + Baja Frecuencia
```
SI Días Inactivo > 342 días
   → EN RIESGO (100% confianza)
```

### Regla 2: Pocas Compras + Ticket Alto
```
SI Total Compras ≤ 34 
   Y Frecuencia Mensual ≤ 0.8
   Y Ticket Promedio > Bs 697
   → EN RIESGO (93% confianza)
```

### Regla 3: Cliente Nuevo sin Repetición
```
SI Total Compras ≤ 23
   → EN RIESGO (probable compra única)
```

---

## 📈 FACTORES DE RIESGO (Importancia)

```
Días Inactivo      ████████████████████████████████████████████ 50.6%
Total Compras      ████████████████████████████████             39.9%
Frecuencia Mensual █████                                         7.2%
Ticket Promedio    ██                                            2.3%
```

### Interpretación:

| Factor | Importancia | Significado |
|--------|-------------|-------------|
| **Días Inactivo** | 50.6% | El tiempo sin comprar es el #1 predictor |
| **Total Compras** | 39.9% | Clientes con pocas compras son más riesgosos |
| **Frecuencia** | 7.2% | La regularidad importa |
| **Ticket** | 2.3% | El monto importa poco para predecir abandono |

---

## 🎨 GRÁFICO SECUNDARIO: BARRAS DE RIESGO

El segundo gráfico muestra los **25 clientes con mayor riesgo** en formato de barras horizontales:

| Elemento | Significado |
|----------|-------------|
| **Barra roja** | Riesgo crítico (≥70%) |
| **Barra naranja** | Riesgo medio (40-70%) |
| **Barra verde** | Riesgo bajo (<40%) |
| **Emoji 🚨** | Intervención urgente |
| **% en barra** | Probabilidad exacta de abandono |

---

## 🖱️ INTERACTIVIDAD

Al pasar el mouse sobre cada barra del gráfico de riesgo:

```
👤 Laura Rivera
━━━━━━━━━━━━━━━━━━━━━━━━━━━
⚠️ Riesgo: 100.0% (CRÍTICO)
━━━━━━━━━━━━━━━━━━━━━━━━━━━
📅 Días sin comprar: 385
🛒 Compras totales: 28
📉 Tendencia: -5 compras
💰 Gastado: Bs 18,500.00
━━━━━━━━━━━━━━━━━━━━━━━━━━━
💡 Acción: 🚨 Llamar HOY
```

---

## 💼 VALOR PARA EL NEGOCIO

### El Costo del Abandono

```
┌────────────────────────────────────────────────────────────┐
│  157 clientes en riesgo crítico × Bs 21,027 promedio      │
│  = Bs 3,301,437 en riesgo de perderse                     │
│                                                            │
│  Costo de retener: ~10% del valor del cliente             │
│  = Bs 330,144 inversión en retención                      │
│                                                            │
│  Si retenemos 50% → Salvamos Bs 1,650,718                 │
│  ROI: 400% sobre inversión en retención                   │
└────────────────────────────────────────────────────────────┘
```

### Plan de Acción por Nivel

| Riesgo | Clientes | Acción | Timeline |
|--------|----------|--------|----------|
| 🚨 **Crítico** | 157 | Llamada personal + oferta especial | Esta semana |
| ⚠️ **Medio** | 98 | Email personalizado + descuento | Próximos 15 días |
| ✅ **Bajo** | 195 | Comunicación regular | Mensual |

---

## 📊 COMPARACIÓN CON OTROS ALGORITMOS

| Algoritmo | Usado en | Ventaja | Desventaja |
|-----------|----------|---------|------------|
| **Árbol de Decisión** (este) | analisis8.py | 100% interpretable | Puede ser simplista |
| Random Forest | analisis7.py | Más preciso | "Caja negra" |
| Regresión Logística | analisis2.py | Coeficientes claros | Solo relaciones lineales |
| Naive Bayes | analisis4.py | Rápido, simple | Asume independencia |

### ¿Por qué Árbol de Decisión para Churn?

**Porque necesitas EXPLICAR al equipo comercial por qué un cliente está en riesgo.**

Con Random Forest: "El modelo dice 78% de riesgo" (no sabes por qué)

Con Árbol: "Tiene 385 días sin comprar y solo 28 compras totales, por eso está en riesgo" (accionable)

---

## ⚙️ PARÁMETROS DEL MODELO

```python
# Configuración del Árbol de Decisión
max_depth = 4              # Profundidad máxima (para ser interpretable)
min_samples_split = 10     # Mínimo de muestras para dividir
min_samples_leaf = 5       # Mínimo en hojas finales
class_weight = 'balanced'  # Balancear clases
random_state = 42          # Reproducibilidad
```

---

## 📈 MÉTRICAS DEL MODELO

| Métrica | Valor | Significado |
|---------|-------|-------------|
| **Precisión** | 80.0% | 8 de cada 10 predicciones correctas |
| **Profundidad** | 4 niveles | Árbol interpretable |
| **Reglas extraídas** | 5 principales | Patrones claros de abandono |

---

## 🚀 CÓMO EJECUTAR

```powershell
# En PowerShell:
python analisis8.py
```

### Salidas:
1. **Consola:** Reporte con reglas y top 10 en riesgo
2. **`analisis8_arbol_decision.png`** - Árbol visual
3. **`analisis8_riesgo_abandono.png`** - Barras de riesgo por cliente

---

## 📞 ACCIONES INMEDIATAS

### HOY:
1. Revisar lista de los 10 clientes con 100% riesgo
2. Asignar a ejecutivos para llamadas

### ESTA SEMANA:
1. Contactar los 157 clientes críticos
2. Preparar oferta de "regreso" (descuento + beneficio)

### ESTE MES:
1. Implementar alerta automática: "Cliente inactivo >30 días"
2. Crear programa de fidelización preventivo
3. Monitorear migración de clientes entre niveles de riesgo

---

## 💡 REGLA DE ORO DESCUBIERTA

```
┌────────────────────────────────────────────────────────────┐
│                                                            │
│   "Si un cliente pasa más de 342 días sin comprar,        │
│    tiene 100% de probabilidad de abandonar."               │
│                                                            │
│   → ACCIÓN: Contactar a TODO cliente que llegue            │
│     a 60 días de inactividad (antes de que sea tarde)      │
│                                                            │
└────────────────────────────────────────────────────────────┘
```

---

## 👨‍💻 Información Técnica

| Aspecto | Detalle |
|---------|---------|
| **Algoritmo** | Decision Tree Classifier |
| **Librería** | scikit-learn |
| **Visualización árbol** | plot_tree() |
| **División datos** | 70% entreno / 30% prueba |
| **Archivo** | analisis8.py |

---

*Documento generado para presentación ejecutiva - Tienda Óptica*
