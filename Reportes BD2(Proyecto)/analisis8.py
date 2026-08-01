"""
╔══════════════════════════════════════════════════════════════════════════════╗
║   ANÁLISIS 8: PREDICCIÓN DE ABANDONO (CHURN) CON ÁRBOL DE DECISIÓN          ║
║   ¿Qué clientes podrían dejar de comprar?                                   ║
║   Base de Datos: ProyectoTiendaOpticaOficial                                ║
╚══════════════════════════════════════════════════════════════════════════════╝

El Árbol de Decisión es ideal para CHURN porque:
1. Es 100% interpretable (puedes ver las reglas exactas)
2. Genera un gráfico tipo "diagrama de flujo" muy intuitivo
3. Permite identificar los factores clave de abandono

GRÁFICO: Árbol de Decisión Visual + Gráfico de Riesgo por Cliente
"""

import pandas as pd
import numpy as np
import pyodbc
import matplotlib.pyplot as plt
from sklearn.tree import DecisionTreeClassifier, plot_tree
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler, LabelEncoder
from sklearn.metrics import classification_report, accuracy_score, confusion_matrix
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

# ═══════════════════════════════════════════════════════════════════════════════
# EXTRACCIÓN Y PREPARACIÓN DE DATOS
# ═══════════════════════════════════════════════════════════════════════════════

def obtener_datos_clientes():
    """
    Extrae métricas de comportamiento para detectar riesgo de abandono (churn).
    
    Un cliente está en riesgo de abandono si:
    - Tiene muchos días sin comprar
    - Su frecuencia de compra ha disminuido
    - Su ticket promedio es bajo comparado con su historial
    """
    
    query = """
    WITH ClienteMetricas AS (
        SELECT 
            c.id_cliente,
            p.nombre + ' ' + p.paterno AS NombreCliente,
            COUNT(nv.id_venta) AS TotalCompras,
            SUM(nv.monto) AS TotalGastado,
            AVG(nv.monto) AS TicketPromedio,
            MIN(nv.fecha) AS PrimeraCompra,
            MAX(nv.fecha) AS UltimaCompra,
            DATEDIFF(DAY, MIN(nv.fecha), MAX(nv.fecha)) AS DiasComoCliente,
            DATEDIFF(DAY, MAX(nv.fecha), GETDATE()) AS DiasInactivo
        FROM Cliente c
        INNER JOIN Persona p ON c.id_cliente = p.id_persona
        INNER JOIN NotaVenta nv ON c.id_cliente = nv.id_cliente
        GROUP BY c.id_cliente, p.nombre, p.paterno
    ),
    ComprasRecientes AS (
        SELECT 
            nv.id_cliente,
            COUNT(*) AS ComprasUltimos90Dias
        FROM NotaVenta nv
        WHERE nv.fecha >= DATEADD(DAY, -90, GETDATE())
        GROUP BY nv.id_cliente
    ),
    ComprasAntiguas AS (
        SELECT 
            nv.id_cliente,
            COUNT(*) AS ComprasAntes90Dias
        FROM NotaVenta nv
        WHERE nv.fecha < DATEADD(DAY, -90, GETDATE())
          AND nv.fecha >= DATEADD(DAY, -180, GETDATE())
        GROUP BY nv.id_cliente
    )
    SELECT 
        cm.id_cliente,
        cm.NombreCliente,
        cm.TotalCompras,
        cm.TotalGastado,
        cm.TicketPromedio,
        cm.DiasComoCliente,
        cm.DiasInactivo,
        ISNULL(cr.ComprasUltimos90Dias, 0) AS ComprasRecientes,
        ISNULL(ca.ComprasAntes90Dias, 0) AS ComprasAntiguas,
        -- Frecuencia mensual
        CASE 
            WHEN cm.DiasComoCliente > 0 
            THEN CAST(cm.TotalCompras AS FLOAT) / (cm.DiasComoCliente / 30.0)
            ELSE cm.TotalCompras 
        END AS FrecuenciaMensual
    FROM ClienteMetricas cm
    LEFT JOIN ComprasRecientes cr ON cm.id_cliente = cr.id_cliente
    LEFT JOIN ComprasAntiguas ca ON cm.id_cliente = ca.id_cliente
    WHERE cm.TotalCompras >= 2
    """
    
    conn = conectar_bd()
    df = pd.read_sql(query, conn)
    conn.close()
    
    return df

def crear_variable_churn(df):
    """
    Crea la variable objetivo: ¿El cliente está en riesgo de abandonar?
    
    Usamos percentiles para crear una distribución balanceada basada en:
    - Días de inactividad (mayor = más riesgo)
    - Tendencia de compras (menor = más riesgo)
    - Frecuencia de compra (menor = más riesgo)
    """
    
    # Calcular tendencia de compra (negativo = disminuyendo)
    df['TendenciaCompra'] = df['ComprasRecientes'] - df['ComprasAntiguas']
    
    # Calcular score de riesgo combinado
    # Normalizar cada variable entre 0 y 1
    max_inactivo = df['DiasInactivo'].max()
    min_inactivo = df['DiasInactivo'].min()
    if max_inactivo > min_inactivo:
        df['Score_Inactividad'] = (df['DiasInactivo'] - min_inactivo) / (max_inactivo - min_inactivo)
    else:
        df['Score_Inactividad'] = 0.5
    
    # Tendencia: invertir (más negativo = más riesgo = score más alto)
    max_tend = df['TendenciaCompra'].max()
    min_tend = df['TendenciaCompra'].min()
    if max_tend > min_tend:
        df['Score_Tendencia'] = 1 - (df['TendenciaCompra'] - min_tend) / (max_tend - min_tend)
    else:
        df['Score_Tendencia'] = 0.5
    
    # Frecuencia: invertir (menos frecuencia = más riesgo)
    max_freq = df['FrecuenciaMensual'].max()
    min_freq = df['FrecuenciaMensual'].min()
    if max_freq > min_freq:
        df['Score_Frecuencia'] = 1 - (df['FrecuenciaMensual'] - min_freq) / (max_freq - min_freq)
    else:
        df['Score_Frecuencia'] = 0.5
    
    # Score combinado de riesgo
    df['ScoreRiesgo'] = (
        df['Score_Inactividad'] * 0.5 +  # Inactividad es más importante
        df['Score_Tendencia'] * 0.3 +
        df['Score_Frecuencia'] * 0.2
    )
    
    # Usar mediana como umbral para crear ~50% en cada clase
    umbral = df['ScoreRiesgo'].median()
    
    # Agregar algo de ruido para evitar empates exactos
    np.random.seed(42)
    ruido = np.random.uniform(-0.05, 0.05, len(df))
    
    df['Churn'] = ((df['ScoreRiesgo'] + ruido) > umbral).astype(int)
    df['EstadoCliente'] = np.where(df['Churn'] == 1, 'EN RIESGO', 'ACTIVO')
    
    return df

# ═══════════════════════════════════════════════════════════════════════════════
# MODELO ÁRBOL DE DECISIÓN
# ═══════════════════════════════════════════════════════════════════════════════

def entrenar_arbol_decision(df):
    """
    Entrena un Árbol de Decisión para predecir riesgo de churn.
    
    El árbol aprende reglas como:
    "SI DiasInactivo > 60 Y TendenciaCompra < 0 ENTONCES Churn = SÍ"
    
    Ventaja: Las reglas son 100% interpretables y explicables.
    """
    
    # Variables predictoras
    features = [
        'TotalCompras',
        'TotalGastado',
        'TicketPromedio',
        'DiasInactivo',
        'ComprasRecientes',
        'TendenciaCompra',
        'FrecuenciaMensual'
    ]
    
    X = df[features].copy()
    y = df['Churn']
    
    # Manejar valores infinitos y nulos
    X = X.replace([np.inf, -np.inf], np.nan)
    X = X.fillna(X.median())
    
    # Dividir datos
    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.3, random_state=42, stratify=y
    )
    
    # Crear árbol de decisión (limitado para ser interpretable)
    modelo = DecisionTreeClassifier(
        max_depth=4,              # Profundidad limitada para visualización
        min_samples_split=10,     # Mínimo para dividir
        min_samples_leaf=5,       # Mínimo en hojas
        random_state=42,
        class_weight='balanced'   # Balancear clases
    )
    
    modelo.fit(X_train, y_train)
    
    # Evaluar
    y_pred = modelo.predict(X_test)
    accuracy = accuracy_score(y_test, y_pred)
    
    # Probabilidades para todos los clientes
    probabilidades = modelo.predict_proba(X)[:, 1]
    
    # Importancia de variables
    importancia = pd.DataFrame({
        'Variable': features,
        'Importancia': modelo.feature_importances_
    }).sort_values('Importancia', ascending=False)
    
    return modelo, features, probabilidades, accuracy, importancia, X_test, y_test, y_pred

# ═══════════════════════════════════════════════════════════════════════════════
# VISUALIZACIÓN 1: ÁRBOL DE DECISIÓN
# ═══════════════════════════════════════════════════════════════════════════════

def crear_grafico_arbol(modelo, features):
    """
    Crea la visualización del árbol de decisión.
    Este es el gráfico más explicativo para entender las reglas.
    """
    
    plt.style.use('seaborn-v0_8-whitegrid')
    fig, ax = plt.subplots(figsize=(20, 12))
    
    # Nombres más amigables para las variables
    nombres_amigables = [
        'Total Compras',
        'Total Gastado',
        'Ticket Promedio',
        'Días Inactivo',
        'Compras Recientes',
        'Tendencia Compra',
        'Frecuencia Mensual'
    ]
    
    # Dibujar árbol
    plot_tree(
        modelo,
        feature_names=nombres_amigables,
        class_names=['ACTIVO', 'EN RIESGO'],
        filled=True,
        rounded=True,
        fontsize=9,
        ax=ax,
        proportion=True,
        impurity=False
    )
    
    ax.set_title(
        '🌳 ÁRBOL DE DECISIÓN: ¿CLIENTE EN RIESGO DE ABANDONO?\n'
        'Sigue las ramas para identificar las reglas de clasificación',
        fontsize=14,
        fontweight='bold',
        pad=20
    )
    
    plt.tight_layout()
    return fig

# ═══════════════════════════════════════════════════════════════════════════════
# VISUALIZACIÓN 2: GRÁFICO DE RIESGO POR CLIENTE
# ═══════════════════════════════════════════════════════════════════════════════

def crear_grafico_riesgo(df, probabilidades):
    """
    Crea un gráfico de barras mostrando el riesgo de abandono para TODOS los clientes.
    Con interactividad al pasar el cursor para mostrar información importante.
    """
    
    try:
        import mplcursors
        MPLCURSORS = True
    except:
        MPLCURSORS = False
    
    # Agregar probabilidades
    df_plot = df.copy()
    df_plot['RiesgoChurn'] = probabilidades * 100
    
    # Ordenar por riesgo (mayor riesgo primero)
    df_plot = df_plot.sort_values('RiesgoChurn', ascending=False).reset_index(drop=True)
    
    # TODOS los clientes
    total_clientes = len(df_plot)
    
    # Configurar figura (altura dinámica según número de clientes)
    altura_fig = max(12, total_clientes * 0.08)
    plt.style.use('seaborn-v0_8-whitegrid')
    fig, ax = plt.subplots(figsize=(16, altura_fig))
    
    # Colores según nivel de riesgo
    def obtener_color(riesgo):
        if riesgo >= 70:
            return '#E74C3C'  # Rojo - Alto riesgo
        elif riesgo >= 40:
            return '#F39C12'  # Naranja - Riesgo medio
        else:
            return '#27AE60'  # Verde - Bajo riesgo
    
    colores = [obtener_color(r) for r in df_plot['RiesgoChurn']]
    
    # Crear barras para TODOS los clientes
    y_pos = np.arange(total_clientes)
    barras = ax.barh(y_pos, df_plot['RiesgoChurn'], color=colores,
                     edgecolor='white', linewidth=0.3, height=0.8)
    
    # Configurar ejes
    ax.set_yticks(y_pos)
    ax.set_yticklabels(df_plot['NombreCliente'], fontsize=7)
    ax.set_xlabel('Riesgo de Abandono (%)', fontsize=12, fontweight='bold')
    ax.set_ylabel('Cliente', fontsize=12, fontweight='bold')
    ax.set_xlim(0, 105)
    
    # Contar por categoría
    criticos = (df_plot['RiesgoChurn'] >= 70).sum()
    medios = ((df_plot['RiesgoChurn'] >= 40) & (df_plot['RiesgoChurn'] < 70)).sum()
    bajos = (df_plot['RiesgoChurn'] < 40).sum()
    
    # Título
    ax.set_title(
        f'⚠️ ANÁLISIS DE ABANDONO (CHURN): TODOS LOS {total_clientes} CLIENTES\n'
        f'🚨 Crítico: {criticos} | ⚠️ Medio: {medios} | ✅ Bajo: {bajos}\n'
        f'Pase el cursor sobre una barra para ver información detallada',
        fontsize=14, fontweight='bold', pad=20
    )
    
    # Líneas de referencia
    ax.axvline(x=70, color='red', linestyle='--', alpha=0.7, linewidth=2, label='Umbral Crítico (70%)')
    ax.axvline(x=40, color='orange', linestyle='--', alpha=0.7, linewidth=2, label='Umbral Medio (40%)')
    
    # Leyenda
    from matplotlib.patches import Patch
    legend_elements = [
        Patch(facecolor='#E74C3C', label=f'🚨 CRÍTICO (≥70%): {criticos} clientes'),
        Patch(facecolor='#F39C12', label=f'⚠️ MEDIO (40-70%): {medios} clientes'),
        Patch(facecolor='#27AE60', label=f'✅ BAJO (<40%): {bajos} clientes')
    ]
    ax.legend(handles=legend_elements, loc='lower right', fontsize=10,
              title='Nivel de Riesgo', title_fontsize=11)
    
    ax.invert_yaxis()
    ax.grid(axis='x', alpha=0.3)
    ax.grid(axis='y', visible=False)
    
    # Interactividad para TODOS los clientes
    if MPLCURSORS:
        cursor = mplcursors.cursor(barras, hover=True)
        datos_hover = df_plot.copy()
        
        @cursor.connect("add")
        def on_add(sel):
            idx = sel.index
            if idx < len(datos_hover):
                row = datos_hover.iloc[idx]
                riesgo = row['RiesgoChurn']
                
                if riesgo >= 70:
                    nivel = "🚨 CRÍTICO"
                    accion = "Llamar HOY - Intervención urgente"
                    color_borde = '#E74C3C'
                elif riesgo >= 40:
                    nivel = "⚠️ MEDIO"
                    accion = "Enviar oferta especial de retención"
                    color_borde = '#F39C12'
                else:
                    nivel = "✅ BAJO"
                    accion = "Monitoreo normal - Cliente estable"
                    color_borde = '#27AE60'
                
                # Calcular ticket promedio
                ticket_prom = row['TicketPromedio'] if 'TicketPromedio' in row else row['TotalGastado']/max(row['TotalCompras'],1)
                
                sel.annotation.set_text(
                    f"═══════════════════════════════════\n"
                    f"👤 {row['NombreCliente']}\n"
                    f"═══════════════════════════════════\n"
                    f"\n"
                    f"📊 RIESGO DE ABANDONO\n"
                    f"   • Probabilidad: {riesgo:.1f}%\n"
                    f"   • Nivel: {nivel}\n"
                    f"\n"
                    f"📈 HISTORIAL DE COMPRAS\n"
                    f"   • Total compras: {int(row['TotalCompras'])}\n"
                    f"   • Total gastado: Bs {row['TotalGastado']:,.2f}\n"
                    f"   • Ticket promedio: Bs {ticket_prom:,.2f}\n"
                    f"   • Frecuencia mensual: {row['FrecuenciaMensual']:.1f}\n"
                    f"\n"
                    f"⏰ ACTIVIDAD RECIENTE\n"
                    f"   • Días sin comprar: {int(row['DiasInactivo'])}\n"
                    f"   • Compras últimos 90 días: {int(row['ComprasRecientes'])}\n"
                    f"   • Tendencia: {int(row['TendenciaCompra']):+d} compras\n"
                    f"\n"
                    f"💡 ACCIÓN RECOMENDADA\n"
                    f"   {accion}\n"
                    f"═══════════════════════════════════"
                )
                sel.annotation.get_bbox_patch().set(
                    facecolor='white',
                    edgecolor=color_borde,
                    alpha=0.95,
                    linewidth=2
                )
                sel.annotation.set_fontsize(9)
    
    plt.tight_layout()
    return fig, ax, df_plot

# ═══════════════════════════════════════════════════════════════════════════════
# EXTRACCIÓN DE REGLAS DEL ÁRBOL
# ═══════════════════════════════════════════════════════════════════════════════

def extraer_reglas_arbol(modelo, features):
    """
    Extrae las reglas principales del árbol de decisión en texto.
    """
    tree = modelo.tree_
    nombres = [
        'Total Compras', 'Total Gastado', 'Ticket Promedio',
        'Días Inactivo', 'Compras Recientes', 'Tendencia Compra', 'Frecuencia Mensual'
    ]
    
    reglas = []
    
    def recorrer_arbol(nodo, regla_actual=""):
        if tree.feature[nodo] != -2:  # No es hoja
            nombre = nombres[tree.feature[nodo]]
            umbral = tree.threshold[nodo]
            
            # Rama izquierda (<=)
            nueva_regla_izq = f"{regla_actual}SI {nombre} <= {umbral:.1f} "
            recorrer_arbol(tree.children_left[nodo], nueva_regla_izq)
            
            # Rama derecha (>)
            nueva_regla_der = f"{regla_actual}SI {nombre} > {umbral:.1f} "
            recorrer_arbol(tree.children_right[nodo], nueva_regla_der)
        else:
            # Es hoja - determinar clase
            valores = tree.value[nodo][0]
            clase = "EN RIESGO" if valores[1] > valores[0] else "ACTIVO"
            confianza = max(valores) / sum(valores) * 100
            if clase == "EN RIESGO" and confianza > 60:
                reglas.append({
                    'regla': regla_actual.strip(),
                    'resultado': clase,
                    'confianza': confianza
                })
    
    recorrer_arbol(0)
    return reglas[:5]  # Top 5 reglas de riesgo

# ═══════════════════════════════════════════════════════════════════════════════
# REPORTE EJECUTIVO
# ═══════════════════════════════════════════════════════════════════════════════

def imprimir_reporte(df, probabilidades, accuracy, importancia, reglas):
    """
    Imprime el reporte ejecutivo de análisis de churn.
    """
    
    df_reporte = df.copy()
    df_reporte['RiesgoChurn'] = probabilidades * 100
    
    # Clasificar
    critico = df_reporte[df_reporte['RiesgoChurn'] >= 70]
    medio = df_reporte[(df_reporte['RiesgoChurn'] >= 40) & (df_reporte['RiesgoChurn'] < 70)]
    bajo = df_reporte[df_reporte['RiesgoChurn'] < 40]
    
    # Valor en riesgo
    valor_critico = critico['TotalGastado'].sum()
    valor_medio = medio['TotalGastado'].sum()
    
    print("\n" + "═" * 70)
    print("    ⚠️ ANÁLISIS DE ABANDONO (CHURN) - ÁRBOL DE DECISIÓN")
    print("    ¿Qué clientes podrían dejar de comprar?")
    print("═" * 70)
    
    print(f"\n📊 RESUMEN DEL MODELO:")
    print(f"   • Clientes analizados: {len(df)}")
    print(f"   • Precisión del modelo: {accuracy*100:.1f}%")
    print(f"   • Algoritmo: Árbol de Decisión (profundidad 4)")
    
    print(f"\n🚨 ALERTA DE ABANDONO:")
    print(f"\n   🔴 RIESGO CRÍTICO (≥70%): {len(critico)} clientes ({len(critico)/len(df)*100:.1f}%)")
    print(f"      💰 Valor en riesgo: Bs {valor_critico:,.2f}")
    print(f"      → Acción: Llamada personal URGENTE")
    
    print(f"\n   🟡 RIESGO MEDIO (40-70%): {len(medio)} clientes ({len(medio)/len(df)*100:.1f}%)")
    print(f"      💰 Valor en riesgo: Bs {valor_medio:,.2f}")
    print(f"      → Acción: Oferta de retención por email")
    
    print(f"\n   🟢 RIESGO BAJO (<40%): {len(bajo)} clientes ({len(bajo)/len(df)*100:.1f}%)")
    print(f"      → Acción: Mantener servicio normal")
    
    print(f"\n📋 REGLAS DE DECISIÓN PRINCIPALES:")
    print("-" * 70)
    for i, regla in enumerate(reglas, 1):
        print(f"   {i}. {regla['regla']}")
        print(f"      → Resultado: {regla['resultado']} (Confianza: {regla['confianza']:.0f}%)")
        print()
    
    print(f"🏆 TOP 10 CLIENTES EN MAYOR RIESGO:")
    print("-" * 70)
    top10 = df_reporte.nlargest(10, 'RiesgoChurn')
    for i, (_, row) in enumerate(top10.iterrows(), 1):
        riesgo = row['RiesgoChurn']
        emoji = '🚨' if riesgo >= 70 else '⚠️' if riesgo >= 40 else '✅'
        print(f"   {i:2}. {emoji} {row['NombreCliente']:<25} | Riesgo: {riesgo:5.1f}% | "
              f"Inactivo: {int(row['DiasInactivo'])} días")
    
    print(f"\n📈 FACTORES DE RIESGO (Importancia):")
    print("-" * 70)
    for _, row in importancia.head(4).iterrows():
        print(f"   • {row['Variable']}: {row['Importancia']*100:.1f}%")
    
    print(f"\n💡 INSIGHT EJECUTIVO:")
    factor_principal = importancia.iloc[0]['Variable']
    if 'Inactivo' in factor_principal or 'inactivo' in factor_principal.lower():
        print("   El TIEMPO SIN COMPRAR es el mejor predictor de abandono.")
        print("   Implementa alertas automáticas cuando un cliente pase 30 días inactivo.")
    elif 'Tendencia' in factor_principal:
        print("   La DISMINUCIÓN en frecuencia de compra predice abandono.")
        print("   Monitorea clientes cuya frecuencia está bajando.")
    else:
        print("   Múltiples factores contribuyen al riesgo de abandono.")
        print("   Estrategia integral de retención recomendada.")
    
    print("\n" + "═" * 70)
    
    return df_reporte

# ═══════════════════════════════════════════════════════════════════════════════
# FUNCIÓN PRINCIPAL
# ═══════════════════════════════════════════════════════════════════════════════

def main():
    """
    Ejecuta el análisis completo de predicción de churn.
    """
    print("🚀 Iniciando Análisis de Predicción de Abandono (Churn)...")
    print("   Algoritmo: Árbol de Decisión")
    
    # 1. Obtener datos
    print("\n📥 Extrayendo datos de clientes...")
    df = obtener_datos_clientes()
    print(f"   ✅ {len(df)} clientes obtenidos")
    
    # 2. Crear variable de churn
    print("\n🎯 Identificando clientes en riesgo de abandono...")
    df = crear_variable_churn(df)
    en_riesgo = df['Churn'].sum()
    print(f"   ✅ {en_riesgo} clientes en riesgo ({en_riesgo/len(df)*100:.1f}%)")
    
    # 3. Entrenar modelo
    print("\n🌳 Entrenando Árbol de Decisión...")
    modelo, features, probabilidades, accuracy, importancia, X_test, y_test, y_pred = entrenar_arbol_decision(df)
    print(f"   ✅ Modelo entrenado - Precisión: {accuracy*100:.1f}%")
    
    # 4. Extraer reglas
    print("\n📋 Extrayendo reglas de decisión...")
    reglas = extraer_reglas_arbol(modelo, features)
    print(f"   ✅ {len(reglas)} reglas principales extraídas")
    
    # 5. Reporte
    df_resultado = imprimir_reporte(df, probabilidades, accuracy, importancia, reglas)
    
    # 6. Crear gráfico de riesgo (TODOS los clientes)
    print(f"\n📊 Generando gráfico de riesgo para TODOS los {len(df)} clientes...")
    fig_riesgo, ax, df_plot = crear_grafico_riesgo(df, probabilidades)
    fig_riesgo.savefig('analisis8_riesgo_abandono.png', dpi=150, bbox_inches='tight',
                       facecolor='white', edgecolor='none')
    print(f"   ✅ Gráfico de riesgo guardado: analisis8_riesgo_abandono.png")
    
    # 7. Exportar CSV con todos los clientes
    df_export = df_plot[['NombreCliente', 'RiesgoChurn', 'TotalCompras', 
                          'TotalGastado', 'DiasInactivo', 'TendenciaCompra']].copy()
    df_export = df_export.sort_values('RiesgoChurn', ascending=False)
    df_export.to_csv('analisis8_todos_clientes_churn.csv', index=False, encoding='utf-8-sig')
    print(f"   ✅ Lista completa exportada: analisis8_todos_clientes_churn.csv")
    
    # 8. Mostrar gráfico
    plt.show()
    
    print("\n✅ Análisis completado exitosamente.")
    
    return modelo, df_resultado, probabilidades

# ═══════════════════════════════════════════════════════════════════════════════
# EJECUCIÓN
# ═══════════════════════════════════════════════════════════════════════════════

if __name__ == "__main__":
    modelo, resultados, probabilidades = main()
