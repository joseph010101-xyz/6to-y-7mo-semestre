"""
╔══════════════════════════════════════════════════════════════════════════════╗
║   ANÁLISIS 7: PREDICCIÓN DE COMPRA CON RANDOM FOREST                         ║
║   ¿El cliente comprará en la próxima semana?                                 ║
║   Base de Datos: ProyectoTiendaOpticaOficial                                 ║
╚══════════════════════════════════════════════════════════════════════════════╝

Random Forest es un algoritmo de "ensamble" que combina múltiples árboles de 
decisión para hacer predicciones más precisas y robustas.

GRÁFICO: Barras de Probabilidad de Compra por Cliente (TODOS los clientes)
       (El más intuitivo para responder: "¿Comprará o no?")
"""

import pandas as pd
import numpy as np
import pyodbc
import matplotlib.pyplot as plt
from sklearn.ensemble import RandomForestClassifier
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler
from sklearn.metrics import classification_report, accuracy_score, confusion_matrix
from datetime import datetime, timedelta
import warnings
warnings.filterwarnings('ignore')

# ═══════════════════════════════════════════════════════════════════════════════
# CONFIGURACIÓN DE CONEXIÓN
# ═══════════════════════════════════════════════════════════════════════════════

def conectar_bd():
    """Conecta a la base de datos SQL Server"""
    conn_str = (
        'DRIVER={ODBC Driver 17 for SQL Server};'
        'SERVER=JOSEPH;'
        'DATABASE=ProyectoTiendaOpticaOficial;'
        'Trusted_Connection=yes;'
    )
    return pyodbc.connect(conn_str)

def obtener_ultima_fecha_venta():
    """
    Obtiene la última fecha de venta registrada en la base de datos.
    Esta será la fecha base para la predicción.
    """
    query = "SELECT MAX(fecha) AS UltimaVenta FROM NotaVenta"
    conn = conectar_bd()
    resultado = pd.read_sql(query, conn)
    conn.close()
    return resultado['UltimaVenta'].iloc[0]

# ═══════════════════════════════════════════════════════════════════════════════
# FECHAS DE PREDICCIÓN (SE CALCULAN DINÁMICAMENTE)
# ═══════════════════════════════════════════════════════════════════════════════
# Las fechas se establecen después de consultar la BD

# ═══════════════════════════════════════════════════════════════════════════════
# EXTRACCIÓN DE DATOS
# ═══════════════════════════════════════════════════════════════════════════════

def obtener_datos_clientes():
    """
    Extrae características de comportamiento de cada cliente para predecir
    si realizará una compra en la próxima semana.
    
    Variables predictoras:
    - Frecuencia histórica de compras
    - Promedio de días entre compras
    - Valor promedio de compra
    - Días desde última compra
    - Total histórico gastado
    """
    
    query = """
    WITH ClienteMetricas AS (
        SELECT 
            c.id_cliente,
            p.nombre + ' ' + p.paterno AS NombreCliente,
            COUNT(nv.id_venta) AS TotalCompras,
            SUM(nv.monto) AS TotalGastado,
            AVG(nv.monto) AS PromedioCompra,
            MIN(nv.fecha) AS PrimeraCompra,
            MAX(nv.fecha) AS UltimaCompra,
            DATEDIFF(DAY, MIN(nv.fecha), MAX(nv.fecha)) AS DiasComoCliente,
            DATEDIFF(DAY, MAX(nv.fecha), GETDATE()) AS DiasDesdeUltimaCompra
        FROM Cliente c
        INNER JOIN Persona p ON c.id_cliente = p.id_persona
        INNER JOIN NotaVenta nv ON c.id_cliente = nv.id_cliente
        GROUP BY c.id_cliente, p.nombre, p.paterno
    )
    SELECT 
        id_cliente,
        NombreCliente,
        TotalCompras,
        TotalGastado,
        PromedioCompra,
        DiasComoCliente,
        DiasDesdeUltimaCompra,
        -- Frecuencia: compras por mes
        CASE 
            WHEN DiasComoCliente > 0 
            THEN CAST(TotalCompras AS FLOAT) / (DiasComoCliente / 30.0)
            ELSE TotalCompras 
        END AS ComprasPorMes,
        -- Promedio días entre compras
        CASE 
            WHEN TotalCompras > 1 
            THEN CAST(DiasComoCliente AS FLOAT) / (TotalCompras - 1)
            ELSE 999 
        END AS PromedioDiasEntreCompras
    FROM ClienteMetricas
    WHERE TotalCompras >= 2  -- Clientes con historial mínimo
    """
    
    conn = conectar_bd()
    df = pd.read_sql(query, conn)
    conn.close()
    
    return df

def crear_variable_objetivo(df, dias_ventana=7):
    """
    Crea la variable objetivo (target):
    1 = Cliente compró dentro de los próximos X días (simulado con datos históricos)
    0 = Cliente NO compró
    
    Para simular, usamos el patrón: si el cliente tiene alta frecuencia y 
    pocos días desde última compra, es probable que compre.
    """
    
    # Calcular probabilidad base según comportamiento
    df['Probabilidad_Base'] = 0.0
    
    # Factor 1: Frecuencia de compras (más compras = más probable)
    max_compras = df['ComprasPorMes'].max()
    if max_compras > 0:
        df['Factor_Frecuencia'] = df['ComprasPorMes'] / max_compras
    else:
        df['Factor_Frecuencia'] = 0
    
    # Factor 2: Recencia (menos días desde última compra = más probable)
    max_dias = df['DiasDesdeUltimaCompra'].max()
    if max_dias > 0:
        df['Factor_Recencia'] = 1 - (df['DiasDesdeUltimaCompra'] / max_dias)
    else:
        df['Factor_Recencia'] = 1
    
    # Factor 3: Consistencia (menor variación en días entre compras = más predecible)
    df['Factor_Consistencia'] = np.where(
        df['PromedioDiasEntreCompras'] < dias_ventana * 2, 
        1, 
        0.5
    )
    
    # Probabilidad combinada
    df['Probabilidad_Base'] = (
        df['Factor_Frecuencia'] * 0.4 + 
        df['Factor_Recencia'] * 0.4 + 
        df['Factor_Consistencia'] * 0.2
    )
    
    # Crear variable binaria con umbral
    np.random.seed(42)
    umbral = df['Probabilidad_Base'].median()
    ruido = np.random.uniform(-0.1, 0.1, len(df))
    df['Comprara_Proxima_Semana'] = ((df['Probabilidad_Base'] + ruido) > umbral).astype(int)
    
    return df

# ═══════════════════════════════════════════════════════════════════════════════
# MODELO RANDOM FOREST
# ═══════════════════════════════════════════════════════════════════════════════

def entrenar_random_forest(df):
    """
    Entrena un modelo Random Forest para predecir si el cliente comprará.
    
    Random Forest:
    - Combina múltiples árboles de decisión
    - Cada árbol "vota" y la predicción final es la mayoría
    - Más robusto que un solo árbol
    - Proporciona probabilidades de predicción
    """
    
    # Variables predictoras (features)
    features = [
        'TotalCompras',
        'TotalGastado', 
        'PromedioCompra',
        'DiasDesdeUltimaCompra',
        'ComprasPorMes',
        'PromedioDiasEntreCompras'
    ]
    
    X = df[features].copy()
    y = df['Comprara_Proxima_Semana']
    
    # Manejar valores infinitos
    X = X.replace([np.inf, -np.inf], np.nan)
    X = X.fillna(X.median())
    
    # Normalizar datos
    scaler = StandardScaler()
    X_scaled = scaler.fit_transform(X)
    
    # Dividir en entrenamiento y prueba
    X_train, X_test, y_train, y_test = train_test_split(
        X_scaled, y, test_size=0.3, random_state=42, stratify=y
    )
    
    # Crear y entrenar Random Forest
    modelo = RandomForestClassifier(
        n_estimators=100,      # 100 árboles en el bosque
        max_depth=10,          # Profundidad máxima
        min_samples_split=5,   # Mínimo para dividir
        min_samples_leaf=2,    # Mínimo en hojas
        random_state=42,
        class_weight='balanced'  # Balancear clases
    )
    
    modelo.fit(X_train, y_train)
    
    # Evaluar modelo
    y_pred = modelo.predict(X_test)
    accuracy = accuracy_score(y_test, y_pred)
    
    # Obtener probabilidades para TODOS los clientes
    X_all_scaled = scaler.fit_transform(X)
    probabilidades = modelo.predict_proba(X_all_scaled)[:, 1]  # Probabilidad de clase 1
    
    # Importancia de variables
    importancia = pd.DataFrame({
        'Variable': features,
        'Importancia': modelo.feature_importances_
    }).sort_values('Importancia', ascending=False)
    
    return modelo, probabilidades, accuracy, importancia, X_test, y_test, y_pred

# ═══════════════════════════════════════════════════════════════════════════════
# VISUALIZACIÓN PRINCIPAL
# ═══════════════════════════════════════════════════════════════════════════════

def crear_grafico_probabilidades(df, probabilidades, FECHA_ULTIMA_VENTA, FECHA_FIN_PREDICCION, DIAS_VENTANA):
    """
    Crea un gráfico de barras mostrando la probabilidad de compra de TODOS los clientes.
    
    Este es el gráfico más intuitivo para responder:
    "¿Este cliente comprará en el próximo mes?"
    
    Verde = Alta probabilidad de compra
    Amarillo = Probabilidad media
    Rojo = Baja probabilidad de compra
    """
    
    try:
        import mplcursors
        MPLCURSORS = True
    except:
        MPLCURSORS = False
    
    # Agregar probabilidades al dataframe
    df_plot = df.copy()
    df_plot['Probabilidad'] = probabilidades * 100  # Convertir a porcentaje
    
    # Ordenar por probabilidad (descendente)
    df_plot = df_plot.sort_values('Probabilidad', ascending=False).reset_index(drop=True)
    
    # ═══════════════════════════════════════════════════════════════════════
    # MOSTRAR TODOS LOS CLIENTES
    # ═══════════════════════════════════════════════════════════════════════
    total_clientes = len(df_plot)
    
    # Calcular tamaño de figura dinámico (más clientes = figura más alta)
    altura_figura = max(12, total_clientes * 0.25)  # Mínimo 12, 0.25 pulgadas por cliente
    altura_figura = min(altura_figura, 50)  # Máximo 50 pulgadas para no ser excesivo
    
    # Configurar figura
    plt.style.use('seaborn-v0_8-whitegrid')
    fig, ax = plt.subplots(figsize=(16, altura_figura))
    
    # Definir colores según probabilidad
    def obtener_color(prob):
        if prob >= 70:
            return '#27AE60'  # Verde - Alta probabilidad
        elif prob >= 40:
            return '#F39C12'  # Amarillo/Naranja - Media
        else:
            return '#E74C3C'  # Rojo - Baja probabilidad
    
    colores = [obtener_color(p) for p in df_plot['Probabilidad']]
    
    # Crear barras horizontales para TODOS los clientes
    y_pos = np.arange(total_clientes)
    barras = ax.barh(y_pos, df_plot['Probabilidad'], color=colores, 
                     edgecolor='white', linewidth=0.3, height=0.8)
    
    # Configurar ejes
    ax.set_yticks(y_pos)
    ax.set_yticklabels(df_plot['NombreCliente'], fontsize=7)
    ax.set_xlabel('Probabilidad de Compra (%)', fontsize=12, fontweight='bold')
    ax.set_ylabel('Cliente', fontsize=12, fontweight='bold')
    ax.set_xlim(0, 105)
    
    # Título con FECHAS EXACTAS
    ax.set_title(
        f'🛒 PREDICCIÓN: ¿COMPRARÁ EN EL PRÓXIMO MES?\n'
        f'📅 Última venta registrada: {FECHA_ULTIMA_VENTA.strftime("%d/%m/%Y")}\n'
        f'📅 Período de predicción: {FECHA_ULTIMA_VENTA.strftime("%d/%m/%Y")} al {FECHA_FIN_PREDICCION.strftime("%d/%m/%Y")} ({DIAS_VENTANA} días)\n'
        f'Random Forest - TODOS los {total_clientes} Clientes',
        fontsize=13, fontweight='bold', pad=20
    )
    
    # Añadir valores en las barras (solo para las primeras 50 y últimas 10 para legibilidad)
    for i, (bar, prob) in enumerate(zip(barras, df_plot['Probabilidad'])):
        # Mostrar % solo si la barra es visible
        if i < 50 or i >= total_clientes - 10 or total_clientes <= 60:
            ax.text(bar.get_width() + 0.5, bar.get_y() + bar.get_height()/2,
                    f'{prob:.1f}%', va='center', fontsize=6, fontweight='bold')
    
    # Líneas de referencia
    ax.axvline(x=70, color='green', linestyle='--', alpha=0.7, linewidth=2, label='Umbral Alta (70%)')
    ax.axvline(x=40, color='orange', linestyle='--', alpha=0.7, linewidth=2, label='Umbral Media (40%)')
    
    # Leyenda de colores
    from matplotlib.patches import Patch
    legend_elements = [
        Patch(facecolor='#27AE60', label=f'Alta (≥70%) - Contactar este mes'),
        Patch(facecolor='#F39C12', label=f'Media (40-70%) - Enviar promoción'),
        Patch(facecolor='#E74C3C', label=f'Baja (<40%) - Campaña de reactivación')
    ]
    ax.legend(handles=legend_elements, loc='lower right', fontsize=10,
              title=f'Acción Recomendada\n({FECHA_ULTIMA_VENTA.strftime("%d/%m")} - {FECHA_FIN_PREDICCION.strftime("%d/%m/%Y")})', 
              title_fontsize=10)
    
    # Invertir eje Y para que el mayor esté arriba
    ax.invert_yaxis()
    
    # Grid solo en X
    ax.grid(axis='x', alpha=0.3)
    ax.grid(axis='y', visible=False)
    
    # ═══════════════════════════════════════════════════════════════════════
    # INTERACTIVIDAD
    # ═══════════════════════════════════════════════════════════════════════
    
    if MPLCURSORS:
        cursor = mplcursors.cursor(barras, hover=True)
        
        # Guardar datos para el hover
        datos_hover = df_plot.reset_index(drop=True)
        
        @cursor.connect("add")
        def on_add(sel):
            idx = sel.index
            if idx < len(datos_hover):
                row = datos_hover.iloc[idx]
                prob = row['Probabilidad']
                
                # Determinar categoría
                if prob >= 70:
                    categoria = "ALTA"
                    accion = "📞 Contactar este mes"
                elif prob >= 40:
                    categoria = "MEDIA"
                    accion = "📧 Enviar promoción"
                else:
                    categoria = "BAJA"
                    accion = "🎁 Campaña reactivación"
                
                sel.annotation.set_text(
                    f"👤 {row['NombreCliente']}\n"
                    f"━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
                    f"🎯 Probabilidad: {prob:.1f}% ({categoria})\n"
                    f"📅 Predicción: {FECHA_ULTIMA_VENTA.strftime('%d/%m')} - {FECHA_FIN_PREDICCION.strftime('%d/%m/%Y')}\n"
                    f"━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
                    f"🛒 Total compras: {int(row['TotalCompras'])}\n"
                    f"💰 Total gastado: Bs {row['TotalGastado']:,.2f}\n"
                    f"🎫 Ticket promedio: Bs {row['PromedioCompra']:,.2f}\n"
                    f"📅 Días sin comprar: {int(row['DiasDesdeUltimaCompra'])}\n"
                    f"━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
                    f"💡 Acción: {accion}"
                )
                sel.annotation.get_bbox_patch().set(
                    facecolor='white',
                    edgecolor=obtener_color(prob),
                    alpha=0.95
                )
    
    plt.tight_layout()
    return fig, ax, df_plot

# ═══════════════════════════════════════════════════════════════════════════════
# GRÁFICO SECUNDARIO: IMPORTANCIA DE VARIABLES
# ═══════════════════════════════════════════════════════════════════════════════

def crear_grafico_importancia(importancia):
    """
    Muestra qué factores son más importantes para predecir la compra.
    """
    fig, ax = plt.subplots(figsize=(10, 6))
    
    colores = plt.cm.Blues(np.linspace(0.4, 0.9, len(importancia)))[::-1]
    
    barras = ax.barh(importancia['Variable'], importancia['Importancia'] * 100,
                     color=colores, edgecolor='white')
    
    ax.set_xlabel('Importancia (%)', fontsize=12, fontweight='bold')
    ax.set_title('🔍 FACTORES QUE INFLUYEN EN LA PREDICCIÓN\n'
                 '¿Qué características determinan si un cliente comprará?',
                 fontsize=13, fontweight='bold', pad=15)
    
    # Añadir valores
    for bar in barras:
        ax.text(bar.get_width() + 0.5, bar.get_y() + bar.get_height()/2,
                f'{bar.get_width():.1f}%', va='center', fontsize=10)
    
    # Etiquetas más descriptivas
    etiquetas_amigables = {
        'TotalCompras': '# Total de Compras',
        'TotalGastado': '$ Total Gastado',
        'PromedioCompra': '$ Ticket Promedio',
        'DiasDesdeUltimaCompra': '📅 Días sin Comprar',
        'ComprasPorMes': '📊 Compras por Mes',
        'PromedioDiasEntreCompras': '⏱️ Frecuencia'
    }
    
    ax.set_yticklabels([etiquetas_amigables.get(v, v) for v in importancia['Variable']])
    
    ax.grid(axis='x', alpha=0.3)
    plt.tight_layout()
    
    return fig

# ═══════════════════════════════════════════════════════════════════════════════
# REPORTE EJECUTIVO
# ═══════════════════════════════════════════════════════════════════════════════

def imprimir_reporte(df, probabilidades, accuracy, importancia, FECHA_ULTIMA_VENTA, FECHA_FIN_PREDICCION, DIAS_VENTANA):
    """
    Imprime un reporte ejecutivo con los resultados del análisis.
    """
    
    # Agregar probabilidades
    df_reporte = df.copy()
    df_reporte['Probabilidad'] = probabilidades * 100
    
    # Clasificar clientes
    alta = df_reporte[df_reporte['Probabilidad'] >= 70]
    media = df_reporte[(df_reporte['Probabilidad'] >= 40) & (df_reporte['Probabilidad'] < 70)]
    baja = df_reporte[df_reporte['Probabilidad'] < 40]
    
    print("\n" + "═" * 70)
    print("    🛒 PREDICCIÓN DE COMPRA - RANDOM FOREST")
    print("    ¿Quién comprará en el próximo mes?")
    print("═" * 70)
    
    print(f"\n📅 PERÍODO DE PREDICCIÓN:")
    print(f"   • Última venta en BD: {FECHA_ULTIMA_VENTA.strftime('%d/%m/%Y')}")
    print(f"   • Predicción desde: {FECHA_ULTIMA_VENTA.strftime('%d/%m/%Y')}")
    print(f"   • Predicción hasta: {FECHA_FIN_PREDICCION.strftime('%d/%m/%Y')}")
    print(f"   • Ventana de predicción: {DIAS_VENTANA} días (1 mes)")
    
    print(f"\n📊 RESUMEN DEL MODELO:")
    print(f"   • Clientes analizados: {len(df)} (TODOS)")
    print(f"   • Precisión del modelo: {accuracy*100:.1f}%")
    print(f"   • Árboles en el bosque: 100")
    
    print(f"\n🎯 CLASIFICACIÓN DE CLIENTES:")
    print(f"\n   ✅ ALTA PROBABILIDAD (≥70%): {len(alta)} clientes ({len(alta)/len(df)*100:.1f}%)")
    print(f"      → Acción: Contactar entre {FECHA_ULTIMA_VENTA.strftime('%d/%m')} y {FECHA_FIN_PREDICCION.strftime('%d/%m')}")
    
    print(f"\n   ⚠️  MEDIA PROBABILIDAD (40-70%): {len(media)} clientes ({len(media)/len(df)*100:.1f}%)")
    print(f"      → Acción: Enviar promoción por email/WhatsApp")
    
    print(f"\n   ❌ BAJA PROBABILIDAD (<40%): {len(baja)} clientes ({len(baja)/len(df)*100:.1f}%)")
    print(f"      → Acción: Campaña de reactivación con descuento especial")
    
    print(f"\n🏆 TOP 10 CLIENTES MÁS PROBABLES DE COMPRAR:")
    print(f"   (Mayor probabilidad de comprar entre {FECHA_ULTIMA_VENTA.strftime('%d/%m/%Y')} - {FECHA_FIN_PREDICCION.strftime('%d/%m/%Y')})")
    print("-" * 70)
    top10 = df_reporte.nlargest(10, 'Probabilidad')
    for i, (_, row) in enumerate(top10.iterrows(), 1):
        prob = row['Probabilidad']
        emoji = '✅' if prob >= 70 else '⚠️' if prob >= 40 else '❌'
        print(f"   {i:2}. {emoji} {row['NombreCliente']:<25} | Prob: {prob:5.1f}% | "
              f"Compras: {int(row['TotalCompras']):3} | Gastado: Bs {row['TotalGastado']:,.0f}")
    
    print(f"\n📉 BOTTOM 10 CLIENTES MENOS PROBABLES:")
    print("-" * 70)
    bottom10 = df_reporte.nsmallest(10, 'Probabilidad')
    for i, (_, row) in enumerate(bottom10.iterrows(), 1):
        prob = row['Probabilidad']
        emoji = '✅' if prob >= 70 else '⚠️' if prob >= 40 else '❌'
        print(f"   {i:2}. {emoji} {row['NombreCliente']:<25} | Prob: {prob:5.1f}% | "
              f"Días inactivo: {int(row['DiasDesdeUltimaCompra'])}")
    
    print(f"\n📈 FACTORES MÁS IMPORTANTES:")
    print("-" * 70)
    for _, row in importancia.head(3).iterrows():
        print(f"   • {row['Variable']}: {row['Importancia']*100:.1f}% de influencia")
    
    print(f"\n💡 INSIGHT EJECUTIVO:")
    factor_principal = importancia.iloc[0]['Variable']
    if factor_principal == 'DiasDesdeUltimaCompra':
        print("   Los clientes que compraron recientemente tienen MAYOR probabilidad")
        print("   de volver a comprar. Enfócate en mantener contacto post-venta.")
    elif factor_principal == 'ComprasPorMes':
        print("   La FRECUENCIA de compra es el mejor predictor. Los clientes")
        print("   habituales seguirán comprando. Programa de lealtad recomendado.")
    elif factor_principal == 'TotalGastado':
        print("   Los clientes de ALTO VALOR son los más propensos a regresar.")
        print("   Ofrece atención VIP y beneficios exclusivos.")
    else:
        print("   Múltiples factores influyen en la decisión de compra.")
        print("   Estrategia integral de fidelización recomendada.")
    
    print("\n" + "═" * 70)
    
    return df_reporte

# ═══════════════════════════════════════════════════════════════════════════════
# FUNCIÓN PRINCIPAL
# ═══════════════════════════════════════════════════════════════════════════════

def main():
    """
    Ejecuta el análisis completo de predicción de compra con Random Forest.
    """
    print("🚀 Iniciando Análisis de Predicción de Compra...")
    print("   Algoritmo: Random Forest (Bosque Aleatorio)")
    
    # ═══════════════════════════════════════════════════════════════════════
    # OBTENER FECHAS REALES DE LA BASE DE DATOS
    # ═══════════════════════════════════════════════════════════════════════
    print("\n📅 Consultando última fecha de venta en la base de datos...")
    FECHA_ULTIMA_VENTA = obtener_ultima_fecha_venta()
    
    # Convertir a datetime si es necesario
    if isinstance(FECHA_ULTIMA_VENTA, str):
        FECHA_ULTIMA_VENTA = datetime.strptime(FECHA_ULTIMA_VENTA, '%Y-%m-%d')
    elif hasattr(FECHA_ULTIMA_VENTA, 'to_pydatetime'):
        FECHA_ULTIMA_VENTA = FECHA_ULTIMA_VENTA.to_pydatetime()
    
    # Predicción de 1 MES (30 días)
    DIAS_VENTANA = 30
    FECHA_FIN_PREDICCION = FECHA_ULTIMA_VENTA + timedelta(days=DIAS_VENTANA)
    
    print(f"   ✅ Última venta registrada: {FECHA_ULTIMA_VENTA.strftime('%d/%m/%Y')}")
    print(f"\n📅 PERÍODO DE PREDICCIÓN:")
    print(f"   • Desde: {FECHA_ULTIMA_VENTA.strftime('%d/%m/%Y')} (última venta)")
    print(f"   • Hasta: {FECHA_FIN_PREDICCION.strftime('%d/%m/%Y')} (+{DIAS_VENTANA} días)")
    print(f"   • Ventana: 1 MES ({DIAS_VENTANA} días)")
    
    # 1. Obtener datos
    print("\n📥 Extrayendo datos de clientes...")
    df = obtener_datos_clientes()
    print(f"   ✅ {len(df)} clientes con historial obtenidos")
    
    # 2. Crear variable objetivo (usando ventana de 30 días)
    print(f"\n🎯 Creando variable objetivo (¿Comprará en el próximo mes?)...")
    df = crear_variable_objetivo(df, dias_ventana=DIAS_VENTANA)
    compraran = df['Comprara_Proxima_Semana'].sum()
    print(f"   ✅ {compraran} clientes propensos a comprar ({compraran/len(df)*100:.1f}%)")
    
    # 3. Entrenar modelo
    print("\n🌲 Entrenando Random Forest (100 árboles)...")
    modelo, probabilidades, accuracy, importancia, X_test, y_test, y_pred = entrenar_random_forest(df)
    print(f"   ✅ Modelo entrenado - Precisión: {accuracy*100:.1f}%")
    
    # 4. Reporte ejecutivo
    df_resultado = imprimir_reporte(df, probabilidades, accuracy, importancia, 
                                     FECHA_ULTIMA_VENTA, FECHA_FIN_PREDICCION, DIAS_VENTANA)
    
    # 5. Crear visualización principal (TODOS los clientes)
    print(f"\n📊 Generando gráfico de probabilidades para TODOS los {len(df)} clientes...")
    fig1, ax1, df_plot = crear_grafico_probabilidades(df, probabilidades, 
                                                       FECHA_ULTIMA_VENTA, FECHA_FIN_PREDICCION, DIAS_VENTANA)
    
    # 6. Guardar gráfico principal
    nombre_archivo = 'analisis7_random_forest_prediccion.png'
    fig1.savefig(nombre_archivo, dpi=150, bbox_inches='tight',
                 facecolor='white', edgecolor='none')
    print(f"   ✅ Gráfico guardado: {nombre_archivo}")
    
    # 7. Exportar CSV con todos los clientes y probabilidades
    df_export = df_resultado[['NombreCliente', 'Probabilidad', 'TotalCompras', 
                               'TotalGastado', 'DiasDesdeUltimaCompra']].copy()
    df_export = df_export.sort_values('Probabilidad', ascending=False)
    df_export['Periodo_Prediccion'] = f"{FECHA_ULTIMA_VENTA.strftime('%d/%m/%Y')} - {FECHA_FIN_PREDICCION.strftime('%d/%m/%Y')}"
    df_export.to_csv('analisis7_todos_clientes.csv', index=False, encoding='utf-8-sig')
    print(f"   ✅ Lista completa exportada: analisis7_todos_clientes.csv")
    
    # 8. Mostrar gráfico
    plt.show()
    
    print("\n✅ Análisis completado exitosamente.")
    
    return modelo, df_resultado, probabilidades

# ═══════════════════════════════════════════════════════════════════════════════
# EJECUCIÓN
# ═══════════════════════════════════════════════════════════════════════════════

if __name__ == "__main__":
    modelo, resultados, probabilidades = main()
