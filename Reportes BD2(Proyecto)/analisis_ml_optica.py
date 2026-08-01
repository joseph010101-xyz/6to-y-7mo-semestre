"""
Sistema de Análisis ML para Óptica - VERSIÓN MEJORADA
======================================================
Mejoras principales:
- Gráficos con nombres reales (NO códigos numéricos)
- Visualizaciones más claras y profesionales
- Estadísticas descriptivas en cada gráfico
- Guardado automático de imágenes
- Mejor manejo de etiquetas y colores
"""

import pyodbc
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
from sklearn.linear_model import LinearRegression, LogisticRegression
from sklearn.tree import DecisionTreeClassifier, plot_tree
from sklearn.naive_bayes import GaussianNB
from sklearn.cluster import KMeans
from sklearn.preprocessing import LabelEncoder, StandardScaler
from sklearn.model_selection import train_test_split
from sklearn.metrics import confusion_matrix, ConfusionMatrixDisplay, accuracy_score
import warnings
import os

# Configuración Global
warnings.filterwarnings('ignore')
sns.set_theme(style="whitegrid")
plt.rcParams['figure.figsize'] = (12, 7)
plt.rcParams['font.size'] = 10

# Crear carpeta de salida
DIRECTORIO_SALIDA = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'analisis_graficos')
if not os.path.exists(DIRECTORIO_SALIDA):
    os.makedirs(DIRECTORIO_SALIDA)
    print(f"✓ Carpeta creada: {DIRECTORIO_SALIDA}\n")

def obtener_conexion():
    """Establece la conexión a la base de datos SQL Server."""
    # Importar configuración del archivo config.py
    from config import get_connection_string
    
    try:
        conn_str = get_connection_string()
        return pyodbc.connect(conn_str)
    except Exception as e:
        print(f"Error de conexión: {e}")
        return None

# ==============================================================================
# ANÁLISIS 1: EFICIENCIA DE VENTAS (Regresión Lineal) - MEJORADO
# ==============================================================================
def analisis_1_eficiencia_ventas():
    print("\n" + "="*80)
    print("ANÁLISIS 1: EFICIENCIA DE VENTAS - ROI POR EMPLEADO")
    print("="*80)
    
    conn = obtener_conexion()
    if not conn: return

    query = """
    SELECT 
        p.nombre + ' ' + p.paterno as NombreCompleto,
        c.nombre as Cargo,
        e.salario as SalarioMensual,
        ISNULL(SUM(nv.monto), 0) as TotalVendido,
        COUNT(nv.id_venta) as NumeroVentas
    FROM Empleado e
    INNER JOIN Persona p ON e.id_empleado = p.id_persona
    INNER JOIN Cargo c ON e.id_cargo = c.id_cargo
    LEFT JOIN NotaVenta nv ON e.id_empleado = nv.id_empleado
    GROUP BY p.nombre, p.paterno, c.nombre, e.salario
    """
    
    df = pd.read_sql(query, conn)
    conn.close()

    if df.empty:
        print("❌ No hay datos suficientes para el Análisis 1.")
        return

    # Filtrar solo empleados con ventas para análisis más limpio
    df_con_ventas = df[df['TotalVendido'] > 0].copy()
    
    if len(df_con_ventas) < 2:
        print("❌ Se necesitan al menos 2 empleados con ventas.")
        return

    # Calcular ROI (Retorno sobre inversión)
    df_con_ventas['ROI'] = (df_con_ventas['TotalVendido'] / df_con_ventas['SalarioMensual']).round(2)

    # Modelado
    X = df_con_ventas[['SalarioMensual']]
    y = df_con_ventas['TotalVendido']
    
    model = LinearRegression()
    model.fit(X, y)
    
    # Predicción
    df_con_ventas['VentasEsperadas'] = model.predict(X)
    df_con_ventas['DiferenciaROI'] = df_con_ventas['TotalVendido'] - df_con_ventas['VentasEsperadas']
    
    # Métricas
    r2 = model.score(X, y)
    pendiente = model.coef_[0]
    
    print(f"\n📊 MÉTRICAS DEL MODELO:")
    print(f"   R² Score: {r2:.4f} (Calidad del ajuste)")
    print(f"   Pendiente: {pendiente:.2f} Bs (Ventas por cada Bs 1 de salario)")
    print(f"   ROI Promedio: {df_con_ventas['ROI'].mean():.2f}x")
    
    # Identificar mejores y peores
    mejor_roi = df_con_ventas.nlargest(1, 'ROI').iloc[0]
    peor_roi = df_con_ventas.nsmallest(1, 'ROI').iloc[0]
    
    print(f"\n🌟 MEJOR ROI: {mejor_roi['NombreCompleto']} ({mejor_roi['Cargo']})")
    print(f"   Salario: Bs {mejor_roi['SalarioMensual']:,.2f} → Ventas: Bs {mejor_roi['TotalVendido']:,.2f}")
    print(f"   ROI: {mejor_roi['ROI']:.2f}x")
    
    print(f"\n⚠  MENOR ROI: {peor_roi['NombreCompleto']} ({peor_roi['Cargo']})")
    print(f"   Salario: Bs {peor_roi['SalarioMensual']:,.2f} → Ventas: Bs {peor_roi['TotalVendido']:,.2f}")
    print(f"   ROI: {peor_roi['ROI']:.2f}x")

    # VISUALIZACIÓN MEJORADA
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(16, 7))
    
    # Gráfico 1: Scatter con línea de tendencia
    scatter = ax1.scatter(df_con_ventas['SalarioMensual'], 
                         df_con_ventas['TotalVendido'], 
                         s=200, 
                         c=df_con_ventas['ROI'],
                         cmap='RdYlGn',
                         edgecolors='black',
                         linewidth=2,
                         alpha=0.8)
    
    # Línea de tendencia
    ax1.plot(df_con_ventas['SalarioMensual'], 
            df_con_ventas['VentasEsperadas'], 
            color='red', 
            linewidth=3, 
            linestyle='--',
            label=f'Tendencia Esperada (R²={r2:.3f})')
    
    # Etiquetas
    for idx, row in df_con_ventas.iterrows():
        ax1.annotate(f"{row['NombreCompleto'].split()[0]}\nROI: {row['ROI']:.1f}x",
                    (row['SalarioMensual'], row['TotalVendido']),
                    xytext=(5, 5), textcoords='offset points',
                    fontsize=8, ha='left')
    
    ax1.set_xlabel('💰 Inversión Salarial Mensual (Bs)', fontsize=12, fontweight='bold')
    ax1.set_ylabel('📈 Retorno en Ventas Totales (Bs)', fontsize=12, fontweight='bold')
    ax1.set_title(f'ROI por Empleado: Inversión vs Retorno\nPendiente: Bs {pendiente:.2f} de ventas por cada Bs 1 de salario', 
                 fontsize=14, fontweight='bold', pad=15)
    ax1.legend(loc='upper left', fontsize=10)
    ax1.grid(True, alpha=0.3)
    
    # Colorbar
    cbar = plt.colorbar(scatter, ax=ax1)
    cbar.set_label('ROI (Multiplicador)', rotation=270, labelpad=20, fontweight='bold')
    
    # Gráfico 2: Ranking de ROI
    df_sorted = df_con_ventas.sort_values('ROI', ascending=True)
    colores_roi = ['red' if x < df_con_ventas['ROI'].mean() else 'green' 
                   for x in df_sorted['ROI']]
    
    ax2.barh(range(len(df_sorted)), 
            df_sorted['ROI'], 
            color=colores_roi,
            edgecolor='black',
            linewidth=1.5)
    
    ax2.set_yticks(range(len(df_sorted)))
    ax2.set_yticklabels([f"{nombre}\n({cargo})" 
                         for nombre, cargo in zip(df_sorted['NombreCompleto'], 
                                                 df_sorted['Cargo'])],
                        fontsize=9)
    
    # Línea del ROI promedio
    roi_promedio = df_con_ventas['ROI'].mean()
    ax2.axvline(roi_promedio, color='blue', linestyle='--', linewidth=2, 
               label=f'ROI Promedio: {roi_promedio:.2f}x')
    
    ax2.set_xlabel('ROI (Multiplicador de Inversión)', fontsize=12, fontweight='bold')
    ax2.set_title('Ranking de Empleados por ROI\n🟢 Arriba del promedio | 🔴 Debajo del promedio', 
                 fontsize=14, fontweight='bold', pad=15)
    ax2.legend(fontsize=10)
    ax2.grid(True, alpha=0.3, axis='x')
    
    # Añadir valores en las barras
    for i, (idx, row) in enumerate(df_sorted.iterrows()):
        ax2.text(row['ROI'] + 0.1, i, f"{row['ROI']:.2f}x", 
                va='center', fontweight='bold', fontsize=9)
    
    plt.tight_layout()
    ruta = os.path.join(DIRECTORIO_SALIDA, '1_eficiencia_ventas_roi.png')
    plt.savefig(ruta, dpi=300, bbox_inches='tight')
    print(f"\n✅ Gráfico guardado: {ruta}")
    plt.close()

# ==============================================================================
# ANÁLISIS 2: RETENCIÓN DE TALENTO (Regresión Logística) - MEJORADO
# ==============================================================================
def analisis_2_retencion_talento():
    print("\n" + "="*80)
    print("ANÁLISIS 2: RETENCIÓN DE TALENTO - RIESGO DE FUGA")
    print("="*80)
    
    conn = obtener_conexion()
    if not conn: return

    query = """
    SELECT 
        p.nombre + ' ' + p.paterno as NombreCompleto,
        c.nombre as Cargo,
        DATEDIFF(YEAR, e.fecha_ingreso, GETDATE()) as AntiguedadAnios,
        e.salario as Salario,
        e.estado as Estado,
        e.fecha_ingreso as FechaIngreso
    FROM Empleado e
    INNER JOIN Persona p ON e.id_empleado = p.id_persona
    INNER JOIN Cargo c ON e.id_cargo = c.id_cargo
    """
    
    df = pd.read_sql(query, conn)
    conn.close()

    if df.empty or len(df['Estado'].unique()) < 2:
        print("❌ Datos insuficientes o sin variedad de estados.")
        return

    # Clasificar estado
    df['EstadoTexto'] = df['Estado'].map({1: 'Activo', 0: 'Inactivo'})
    
    activos = df[df['Estado'] == 1]
    inactivos = df[df['Estado'] == 0]
    
    print(f"\n📊 RESUMEN DE TALENTO:")
    print(f"   Total empleados: {len(df)}")
    print(f"   ✅ Activos: {len(activos)} ({len(activos)/len(df)*100:.1f}%)")
    print(f"   ❌ Inactivos: {len(inactivos)} ({len(inactivos)/len(df)*100:.1f}%)")
    print(f"   📅 Antigüedad promedio (activos): {activos['AntiguedadAnios'].mean():.1f} años")
    print(f"   💰 Salario promedio (activos): Bs {activos['Salario'].mean():,.2f}")

    # Modelado con múltiples features
    X = df[['AntiguedadAnios', 'Salario']]
    y = df['Estado']

    model = LogisticRegression(max_iter=1000)
    model.fit(X, y)

    # Predicciones de probabilidad
    df['ProbabilidadRetencion'] = model.predict_proba(X)[:, 1]
    df['Prediccion'] = model.predict(X)
    
    accuracy = accuracy_score(y, df['Prediccion'])
    print(f"   🎯 Precisión del modelo: {accuracy:.2%}")

    # VISUALIZACIÓN MEJORADA
    fig = plt.figure(figsize=(16, 7))
    gs = fig.add_gridspec(2, 2, hspace=0.3, wspace=0.3)
    
    # Gráfico 1: Mapa de decisión 2D
    ax1 = fig.add_subplot(gs[:, 0])
    
    # Crear malla para mapa de decisión
    x_min, x_max = X['AntiguedadAnios'].min() - 1, X['AntiguedadAnios'].max() + 1
    y_min, y_max = X['Salario'].min() - 500, X['Salario'].max() + 500
    xx, yy = np.meshgrid(np.linspace(x_min, x_max, 200),
                         np.linspace(y_min, y_max, 200))
    
    Z = model.predict_proba(np.c_[xx.ravel(), yy.ravel()])[:, 1]
    Z = Z.reshape(xx.shape)
    
    contour = ax1.contourf(xx, yy, Z, levels=20, cmap='RdYlGn', alpha=0.6)
    
    # Plotear empleados
    ax1.scatter(activos['AntiguedadAnios'], activos['Salario'],
               s=150, c='green', edgecolors='black', linewidth=2,
               marker='o', label=f'✅ Activos (n={len(activos)})', alpha=0.9)
    
    ax1.scatter(inactivos['AntiguedadAnios'], inactivos['Salario'],
               s=150, c='red', edgecolors='black', linewidth=2,
               marker='X', label=f'❌ Inactivos (n={len(inactivos)})', alpha=0.9)
    
    # Línea de decisión (probabilidad = 0.5)
    ax1.contour(xx, yy, Z, levels=[0.5], colors='black', linewidths=3, linestyles='--')
    
    ax1.set_xlabel('📅 Antigüedad (Años)', fontsize=12, fontweight='bold')
    ax1.set_ylabel('💰 Salario Mensual (Bs)', fontsize=12, fontweight='bold')
    ax1.set_title(f'Mapa de Riesgo de Retención\n🟢 Zona segura | 🔴 Zona de riesgo | Accuracy: {accuracy:.1%}', 
                 fontsize=14, fontweight='bold', pad=15)
    ax1.legend(loc='best', fontsize=10)
    ax1.grid(True, alpha=0.3)
    
    # Colorbar
    cbar = plt.colorbar(contour, ax=ax1)
    cbar.set_label('Probabilidad de Retención', rotation=270, labelpad=20, fontweight='bold')
    
    # Gráfico 2: Distribución de antigüedad
    ax2 = fig.add_subplot(gs[0, 1])
    
    ax2.hist([activos['AntiguedadAnios'], inactivos['AntiguedadAnios']], 
            bins=10, label=['Activos', 'Inactivos'], 
            color=['green', 'red'], alpha=0.7, edgecolor='black')
    
    ax2.set_xlabel('Antigüedad (Años)', fontsize=11, fontweight='bold')
    ax2.set_ylabel('Cantidad de Empleados', fontsize=11, fontweight='bold')
    ax2.set_title('Distribución de Antigüedad por Estado', fontsize=12, fontweight='bold')
    ax2.legend()
    ax2.grid(True, alpha=0.3, axis='y')
    
    # Gráfico 3: Distribución de salarios
    ax3 = fig.add_subplot(gs[1, 1])
    
    ax3.hist([activos['Salario'], inactivos['Salario']], 
            bins=10, label=['Activos', 'Inactivos'], 
            color=['green', 'red'], alpha=0.7, edgecolor='black')
    
    ax3.set_xlabel('Salario (Bs)', fontsize=11, fontweight='bold')
    ax3.set_ylabel('Cantidad de Empleados', fontsize=11, fontweight='bold')
    ax3.set_title('Distribución de Salarios por Estado', fontsize=12, fontweight='bold')
    ax3.legend()
    ax3.grid(True, alpha=0.3, axis='y')
    
    plt.suptitle('ANÁLISIS DE RETENCIÓN DE TALENTO', fontsize=16, fontweight='bold', y=0.98)
    
    ruta = os.path.join(DIRECTORIO_SALIDA, '2_retencion_talento.png')
    plt.savefig(ruta, dpi=300, bbox_inches='tight')
    print(f"\n✅ Gráfico guardado: {ruta}")
    plt.close()

# ==============================================================================
# ANÁLISIS 3: REGLAS DE STOCK (Árbol de Decisión) - MEJORADO
# ==============================================================================
def analisis_3_reglas_stock():
    print("\n" + "="*80)
    print("ANÁLISIS 3: REGLAS DE INVENTARIO - CLASIFICACIÓN DE PRODUCTOS")
    print("="*80)
    
    conn = obtener_conexion()
    if not conn: return

    query = """
    SELECT 
        pl.nombre as Producto,
        pl.precio_compra as Precio,
        m.nombre as Marca,
        c.nombre as Categoria,
        ISNULL(SUM(pa.stock), 0) as StockTotal
    FROM ProductoLente pl
    JOIN Marca m ON pl.id_marca = m.id_marca
    JOIN Categoria c ON pl.id_categoria = c.id_categoria
    LEFT JOIN ProductoAlmacen pa ON pl.id_producto = pa.id_producto
    GROUP BY pl.nombre, pl.precio_compra, m.nombre, c.nombre
    """
    
    df = pd.read_sql(query, conn)
    conn.close()

    if df.empty: 
        print("❌ No hay datos de productos.")
        return

    # Crear clasificación de precio
    precio_promedio = df['Precio'].mean()
    df['ClasePrecio'] = df['Precio'].apply(
        lambda x: 'Gama Alta' if x > precio_promedio else 'Económico'
    )
    
    print(f"\n📊 ANÁLISIS DE INVENTARIO:")
    print(f"   Total productos: {len(df)}")
    print(f"   💎 Gama Alta: {len(df[df['ClasePrecio']=='Gama Alta'])} productos (>Bs {precio_promedio:.2f})")
    print(f"   💵 Económico: {len(df[df['ClasePrecio']=='Económico'])} productos (≤Bs {precio_promedio:.2f})")
    print(f"   📦 Stock total: {df['StockTotal'].sum():.0f} unidades")

    # Preprocesamiento
    le_marca = LabelEncoder()
    le_cat = LabelEncoder()
    df['Marca_Code'] = le_marca.fit_transform(df['Marca'])
    df['Categoria_Code'] = le_cat.fit_transform(df['Categoria'])

    X = df[['Precio', 'Marca_Code', 'Categoria_Code']]
    y = df['ClasePrecio']

    # Modelo
    clf = DecisionTreeClassifier(max_depth=4, min_samples_split=5, random_state=42)
    clf.fit(X, y)
    
    accuracy = clf.score(X, y)
    print(f"   🎯 Precisión del árbol: {accuracy:.2%}")

    # VISUALIZACIÓN MEJORADA
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(20, 8))
    
    # Gráfico 1: Árbol de decisión con nombres reales
    plot_tree(clf, 
              feature_names=['Precio (Bs)', 'Marca', 'Categoría'],  
              class_names=['Económico', 'Gama Alta'],
              filled=True, 
              rounded=True, 
              fontsize=10,
              ax=ax1,
              proportion=True)
    
    ax1.set_title(f'Árbol de Decisión: Reglas de Clasificación de Productos\n'
                 f'Corte de precio: Bs {precio_promedio:.2f} | Accuracy: {accuracy:.1%}', 
                 fontsize=14, fontweight='bold', pad=20)
    
    # Gráfico 2: Scatter de productos por precio y marca
    marcas_unicas = df['Marca'].unique()
    colores = plt.cm.tab10(np.linspace(0, 1, len(marcas_unicas)))
    
    for i, marca in enumerate(marcas_unicas):
        df_marca = df[df['Marca'] == marca]
        ax2.scatter(df_marca['Precio'], 
                   df_marca['StockTotal'],
                   s=150,
                   c=[colores[i]],
                   label=marca,
                   alpha=0.7,
                   edgecolors='black',
                   linewidth=1.5)
    
    # Línea divisoria de precio
    ax2.axvline(precio_promedio, color='red', linestyle='--', linewidth=3, 
               label=f'Línea de corte: Bs {precio_promedio:.2f}')
    
    # Zonas de clasificación
    ax2.axvspan(df['Precio'].min(), precio_promedio, alpha=0.2, color='blue', 
               label='Zona Económica')
    ax2.axvspan(precio_promedio, df['Precio'].max(), alpha=0.2, color='gold', 
               label='Zona Gama Alta')
    
    ax2.set_xlabel('💰 Precio de Compra (Bs)', fontsize=12, fontweight='bold')
    ax2.set_ylabel('📦 Stock Total (Unidades)', fontsize=12, fontweight='bold')
    ax2.set_title('Distribución de Productos por Precio y Stock\nCada color representa una marca', 
                 fontsize=14, fontweight='bold', pad=15)
    ax2.legend(loc='best', fontsize=9, ncol=2)
    ax2.grid(True, alpha=0.3)
    
    plt.tight_layout()
    ruta = os.path.join(DIRECTORIO_SALIDA, '3_reglas_inventario.png')
    plt.savefig(ruta, dpi=300, bbox_inches='tight')
    print(f"\n✅ Gráfico guardado: {ruta}")
    plt.close()

# ==============================================================================
# ANÁLISIS 4: POSICIONAMIENTO DE MERCADO (Naive Bayes) - MEJORADO
# ==============================================================================
def analisis_4_posicionamiento():
    print("\n" + "="*80)
    print("ANÁLISIS 4: POSICIONAMIENTO DE PRODUCTOS - ENFOQUE DE MERCADO")
    print("="*80)
    
    conn = obtener_conexion()
    if not conn: return

    query = """
    SELECT 
        pl.nombre as Producto,
        pl.precio_compra as Precio,
        m.nombre as Marca,
        po.nombre as PublicoObjetivo,
        c.nombre as Categoria
    FROM ProductoLente pl
    JOIN Marca m ON pl.id_marca = m.id_marca
    JOIN PublicoObjetivo po ON pl.id_publico = po.id_publico
    JOIN Categoria c ON pl.id_categoria = c.id_categoria
    """
    
    df = pd.read_sql(query, conn)
    conn.close()

    if df.empty or df['PublicoObjetivo'].nunique() < 2: 
        print("❌ Datos insuficientes o sin variedad de público objetivo.")
        return

    print(f"\n📊 ANÁLISIS DE POSICIONAMIENTO:")
    print(f"   Total productos: {len(df)}")
    print(f"   Segmentos de público: {df['PublicoObjetivo'].nunique()}")
    
    # Distribución por público
    for publico in df['PublicoObjetivo'].unique():
        cant = len(df[df['PublicoObjetivo'] == publico])
        precio_prom = df[df['PublicoObjetivo'] == publico]['Precio'].mean()
        print(f"   • {publico}: {cant} productos (Precio prom: Bs {precio_prom:.2f})")

    # Preprocesamiento
    le_marca = LabelEncoder()
    le_cat = LabelEncoder()
    df['Marca_Code'] = le_marca.fit_transform(df['Marca'])
    df['Categoria_Code'] = le_cat.fit_transform(df['Categoria'])
    
    # Features y Target
    X = df[['Precio', 'Marca_Code', 'Categoria_Code']]
    y = df['PublicoObjetivo']

    # Split para evaluación
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.3, random_state=42)

    # Modelo Naive Bayes
    gnb = GaussianNB()
    gnb.fit(X_train, y_train)
    y_pred = gnb.predict(X_test)
    
    accuracy = accuracy_score(y_test, y_pred)
    print(f"   🎯 Precisión del modelo: {accuracy:.2%}")

    # VISUALIZACIÓN MEJORADA
    fig = plt.figure(figsize=(16, 7))
    gs = fig.add_gridspec(1, 2, wspace=0.3)
    
    # Gráfico 1: Matriz de confusión mejorada
    ax1 = fig.add_subplot(gs[0, 0])
    
    cm = confusion_matrix(y_test, y_pred, labels=gnb.classes_)
    disp = ConfusionMatrixDisplay(confusion_matrix=cm, display_labels=gnb.classes_)
    disp.plot(cmap='Blues', ax=ax1, colorbar=True, values_format='d')
    
    ax1.set_title(f'Matriz de Confusión: Precisión de Enfoque de Público\n'
                 f'Accuracy: {accuracy:.1%} | Casos de prueba: {len(y_test)}', 
                 fontsize=14, fontweight='bold', pad=15)
    ax1.grid(False)
    
    # Añadir porcentajes
    for i in range(len(cm)):
        for j in range(len(cm)):
            if cm[i, j] > 0 and cm[i].sum() > 0:
                porcentaje = cm[i, j] / cm[i].sum() * 100
                ax1.text(j, i + 0.3, f'({porcentaje:.1f}%)', 
                        ha='center', va='center', fontsize=9, color='red')
    
    # Gráfico 2: Distribución de productos por público y precio
    ax2 = fig.add_subplot(gs[0, 1])
    
    publicos_unicos = df['PublicoObjetivo'].unique()
    colores_pub = plt.cm.Set3(np.linspace(0, 1, len(publicos_unicos)))
    
    for i, publico in enumerate(publicos_unicos):
        df_pub = df[df['PublicoObjetivo'] == publico]
        ax2.scatter(df_pub['Precio'], 
                   range(len(df_pub)),
                   s=150,
                   c=[colores_pub[i]],
                   label=f'{publico} (n={len(df_pub)})',
                   alpha=0.7,
                   edgecolors='black',
                   linewidth=1.5)
    
    # Líneas de precio promedio por público
    for i, publico in enumerate(publicos_unicos):
        precio_prom = df[df['PublicoObjetivo'] == publico]['Precio'].mean()
        ax2.axvline(precio_prom, color=colores_pub[i], linestyle='--', 
                   linewidth=2, alpha=0.5)
        ax2.text(precio_prom, -5, f'{precio_prom:.0f}', 
                ha='center', fontweight='bold', fontsize=9)
    
    ax2.set_xlabel('💰 Precio de Compra (Bs)', fontsize=12, fontweight='bold')
    ax2.set_ylabel('Productos (Índice)', fontsize=12, fontweight='bold')
    ax2.set_title('Distribución de Precios por Segmento de Público\n'
                 'Líneas punteadas = Precio promedio por segmento', 
                 fontsize=14, fontweight='bold', pad=15)
    ax2.legend(loc='best', fontsize=10)
    ax2.grid(True, alpha=0.3, axis='x')
    
    plt.suptitle('ANÁLISIS DE POSICIONAMIENTO DE MERCADO', fontsize=16, fontweight='bold', y=0.98)
    
    ruta = os.path.join(DIRECTORIO_SALIDA, '4_posicionamiento_mercado.png')
    plt.savefig(ruta, dpi=300, bbox_inches='tight')
    print(f"\n✅ Gráfico guardado: {ruta}")
    plt.close()

# ==============================================================================
# ANÁLISIS 5: FIDELIZACIÓN DE CLIENTES (K-Means) - MEJORADO
# ==============================================================================
def analisis_5_fidelizacion():
    print("\n" + "="*80)
    print("ANÁLISIS 5: SEGMENTACIÓN DE CLIENTES - FIDELIZACIÓN (RFM)")
    print("="*80)
    
    conn = obtener_conexion()
    if not conn: return

    query = """
    SELECT 
        p.nombre + ' ' + p.paterno as Cliente,
        COUNT(nv.id_venta) as FrecuenciaCompra,
        AVG(nv.monto) as TicketPromedio,
        SUM(nv.monto) as ValorTotal,
        DATEDIFF(DAY, MAX(nv.fecha), GETDATE()) as DiasUltimaCompra
    FROM Cliente c
    INNER JOIN Persona p ON c.id_cliente = p.id_persona
    INNER JOIN NotaVenta nv ON c.id_cliente = nv.id_cliente
    GROUP BY p.nombre, p.paterno
    """
    
    df = pd.read_sql(query, conn)
    conn.close()

    if df.empty or len(df) < 3:
        print("❌ Datos insuficientes para Clustering (Mínimo 3 clientes).")
        return

    print(f"\n📊 RESUMEN DE CLIENTES:")
    print(f"   Total clientes activos: {len(df)}")
    print(f"   💰 Valor total generado: Bs {df['ValorTotal'].sum():,.2f}")
    print(f"   📊 Ticket promedio general: Bs {df['TicketPromedio'].mean():,.2f}")
    print(f"   🔄 Frecuencia promedio: {df['FrecuenciaCompra'].mean():.1f} compras")

    # Preprocesamiento (Escalar es vital para K-Means)
    X = df[['FrecuenciaCompra', 'TicketPromedio', 'ValorTotal']]
    scaler = StandardScaler()
    X_scaled = scaler.fit_transform(X)

    # Determinar número óptimo de clusters (método del codo)
    inertias = []
    K_range = range(2, min(8, len(df)))
    for k in K_range:
        kmeans_temp = KMeans(n_clusters=k, random_state=42, n_init=10)
        kmeans_temp.fit(X_scaled)
        inertias.append(kmeans_temp.inertia_)

    # Modelo con 3 clusters
    n_clusters = 3
    kmeans = KMeans(n_clusters=n_clusters, random_state=42, n_init=10)
    df['Cluster'] = kmeans.fit_predict(X_scaled)

    # Mapear clusters a nombres de negocio
    cluster_stats = df.groupby('Cluster').agg({
        'ValorTotal': 'mean',
        'FrecuenciaCompra': 'mean',
        'TicketPromedio': 'mean'
    }).reset_index()
    
    cluster_stats = cluster_stats.sort_values('ValorTotal', ascending=False)
    
    if len(cluster_stats) >= 3:
        cluster_mapping = {
            cluster_stats.iloc[0]['Cluster']: 'VIP/Premium',
            cluster_stats.iloc[1]['Cluster']: 'Estándar/Regular',
            cluster_stats.iloc[2]['Cluster']: 'Ocasional/Bajo'
        }
    else:
        cluster_mapping = {i: f'Segmento {i+1}' for i in range(len(cluster_stats))}
    
    df['Segmento'] = df['Cluster'].map(cluster_mapping)

    # Estadísticas por segmento
    print(f"\n🎯 SEGMENTACIÓN RESULTANTE:")
    for segmento in df['Segmento'].unique():
        seg_df = df[df['Segmento'] == segmento]
        print(f"\n   📌 {segmento}:")
        print(f"      Clientes: {len(seg_df)} ({len(seg_df)/len(df)*100:.1f}%)")
        print(f"      Frecuencia prom: {seg_df['FrecuenciaCompra'].mean():.1f} compras")
        print(f"      Ticket promedio: Bs {seg_df['TicketPromedio'].mean():,.2f}")
        print(f"      Valor total: Bs {seg_df['ValorTotal'].sum():,.2f}")

    # VISUALIZACIÓN MEJORADA
    fig = plt.figure(figsize=(18, 10))
    gs = fig.add_gridspec(2, 3, hspace=0.3, wspace=0.3)
    
    # Gráfico 1: Método del codo
    ax1 = fig.add_subplot(gs[0, 0])
    ax1.plot(K_range, inertias, 'bo-', linewidth=2, markersize=10)
    ax1.axvline(x=n_clusters, color='r', linestyle='--', linewidth=2, 
               label=f'K seleccionado = {n_clusters}')
    ax1.set_xlabel('Número de Clusters (K)', fontsize=11, fontweight='bold')
    ax1.set_ylabel('Inercia', fontsize=11, fontweight='bold')
    ax1.set_title('Método del Codo\n(Determinación de K óptimo)', 
                 fontsize=12, fontweight='bold', pad=10)
    ax1.legend()
    ax1.grid(True, alpha=0.3)
    
    # Gráfico 2: Scatter principal (Frecuencia vs Ticket)
    ax2 = fig.add_subplot(gs[0, 1:])
    
    colores_seg = {'VIP/Premium': 'gold', 'Estándar/Regular': 'skyblue', 
                   'Ocasional/Bajo': 'lightcoral'}
    
    for segmento in df['Segmento'].unique():
        seg_df = df[df['Segmento'] == segmento]
        color = colores_seg.get(segmento, 'gray')
        ax2.scatter(seg_df['FrecuenciaCompra'], 
                   seg_df['TicketPromedio'],
                   s=seg_df['ValorTotal']/10,  # Tamaño proporcional al valor
                   c=color,
                   alpha=0.7,
                   edgecolors='black',
                   linewidth=2,
                   label=f'{segmento} (n={len(seg_df)})')
    
    # Centroides
    centroides = scaler.inverse_transform(kmeans.cluster_centers_)
    ax2.scatter(centroides[:, 0], centroides[:, 1],
               s=500, c='red', marker='X',
               edgecolors='black', linewidth=3,
               label='Centroides', zorder=10)
    
    ax2.set_xlabel('🔄 Frecuencia de Compra (# Transacciones)', fontsize=12, fontweight='bold')
    ax2.set_ylabel('💰 Ticket Promedio (Bs)', fontsize=12, fontweight='bold')
    ax2.set_title('Segmentación de Clientes: Frecuencia vs Valor\n'
                 'Tamaño de burbuja = Valor total generado', 
                 fontsize=14, fontweight='bold', pad=15)
    ax2.legend(loc='best', fontsize=10)
    ax2.grid(True, alpha=0.3)
    
    # Gráfico 3: Distribución de segmentos (Pie)
    ax3 = fig.add_subplot(gs[1, 0])
    
    segmento_counts = df['Segmento'].value_counts()
    colores_pie = [colores_seg.get(seg, 'gray') for seg in segmento_counts.index]
    
    wedges, texts, autotexts = ax3.pie(segmento_counts.values, 
                                        labels=segmento_counts.index,
                                        autopct='%1.1f%%',
                                        colors=colores_pie,
                                        startangle=90,
                                        explode=[0.1 if 'VIP' in seg else 0 for seg in segmento_counts.index],
                                        shadow=True,
                                        textprops={'fontweight': 'bold'})
    
    ax3.set_title('Distribución de Clientes\npor Segmento', fontsize=12, fontweight='bold', pad=10)
    
    # Gráfico 4: Valor generado por segmento (Barras)
    ax4 = fig.add_subplot(gs[1, 1])
    
    valor_por_seg = df.groupby('Segmento')['ValorTotal'].sum().sort_values(ascending=False)
    colores_bar = [colores_seg.get(seg, 'gray') for seg in valor_por_seg.index]
    
    bars = ax4.bar(range(len(valor_por_seg)), valor_por_seg.values,
                   color=colores_bar, edgecolor='black', linewidth=2)
    
    ax4.set_xticks(range(len(valor_por_seg)))
    ax4.set_xticklabels(valor_por_seg.index, rotation=15, ha='right')
    ax4.set_ylabel('Valor Total Generado (Bs)', fontsize=11, fontweight='bold')
    ax4.set_title('Valor Total por Segmento\n(Contribución al negocio)', 
                 fontsize=12, fontweight='bold', pad=10)
    ax4.grid(True, alpha=0.3, axis='y')
    
    # Añadir valores en las barras
    for i, (bar, val) in enumerate(zip(bars, valor_por_seg.values)):
        height = bar.get_height()
        porcentaje = val / valor_por_seg.sum() * 100
        ax4.text(bar.get_x() + bar.get_width()/2., height,
                f'Bs {val:,.0f}\n({porcentaje:.1f}%)',
                ha='center', va='bottom', fontweight='bold', fontsize=9)
    
    # Gráfico 5: Comparación de métricas por segmento
    ax5 = fig.add_subplot(gs[1, 2])
    
    seg_stats = df.groupby('Segmento').agg({
        'FrecuenciaCompra': 'mean',
        'TicketPromedio': 'mean',
        'ValorTotal': 'mean'
    })
    
    # Normalizar para comparación visual
    seg_stats_norm = (seg_stats - seg_stats.min()) / (seg_stats.max() - seg_stats.min())
    
    x = np.arange(len(seg_stats_norm.columns))
    width = 0.25
    
    for i, (segmento, row) in enumerate(seg_stats_norm.iterrows()):
        color = colores_seg.get(segmento, 'gray')
        ax5.bar(x + i*width, row.values, width, 
               label=segmento, color=color, edgecolor='black', linewidth=1.5)
    
    ax5.set_xticks(x + width)
    ax5.set_xticklabels(['Frecuencia', 'Ticket Prom', 'Valor Total'], 
                       rotation=15, ha='right', fontsize=9)
    ax5.set_ylabel('Valor Normalizado (0-1)', fontsize=11, fontweight='bold')
    ax5.set_title('Comparación de Métricas\n(Valores normalizados)', 
                 fontsize=12, fontweight='bold', pad=10)
    ax5.legend(fontsize=9)
    ax5.grid(True, alpha=0.3, axis='y')
    
    plt.suptitle('ANÁLISIS COMPLETO DE SEGMENTACIÓN DE CLIENTES (RFM)', 
                fontsize=16, fontweight='bold', y=0.98)
    
    ruta = os.path.join(DIRECTORIO_SALIDA, '5_segmentacion_clientes_rfm.png')
    plt.savefig(ruta, dpi=300, bbox_inches='tight')
    print(f"\n✅ Gráfico guardado: {ruta}")
    plt.close()

# ==============================================================================
# EJECUCIÓN PRINCIPAL
# ==============================================================================
if __name__ == "__main__":
    print("\n" + "="*80)
    print(" 🎯 SISTEMA DE ANÁLISIS ML PARA ÓPTICA - VERSIÓN MEJORADA")
    print("="*80)
    print("\nIniciando consultoría de datos...")
    
    try:
        analisis_1_eficiencia_ventas()
        analisis_2_retencion_talento()
        analisis_3_reglas_stock()
        analisis_4_posicionamiento()
        analisis_5_fidelizacion()
        
        print("\n" + "="*80)
        print("✅ TODOS LOS ANÁLISIS COMPLETADOS CON ÉXITO")
        print("="*80)
        print(f"\n📁 Archivos guardados en: {DIRECTORIO_SALIDA}")
        print("\nArchivos generados:")
        print("   1. 1_eficiencia_ventas_roi.png")
        print("   2. 2_retencion_talento.png")
        print("   3. 3_reglas_inventario.png")
        print("   4. 4_posicionamiento_mercado.png")
        print("   5. 5_segmentacion_clientes_rfm.png")
        print("\n" + "="*80)
        
    except Exception as e:
        print(f"\n❌ Ocurrió un error inesperado: {e}")
        import traceback
        traceback.print_exc()
