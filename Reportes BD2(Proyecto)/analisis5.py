"""
═══════════════════════════════════════════════════════════════════════════════
ANÁLISIS 5: SEGMENTACIÓN DE CLIENTES CON K-MEANS
═══════════════════════════════════════════════════════════════════════════════
Algoritmo: K-Means Clustering (Aprendizaje No Supervisado)
Objetivo: Agrupar clientes por comportamiento de compra para estrategias de marketing
Gráfico: Scatter Plot de Clusters (el más usado en K-Means)
Audiencia: CEO / Gerencia Comercial / Marketing
═══════════════════════════════════════════════════════════════════════════════
"""

import pyodbc
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
from sklearn.cluster import KMeans
from sklearn.preprocessing import StandardScaler
import mplcursors
import warnings

warnings.filterwarnings('ignore')

# ══════════════════════════════════════════════════════════════════════════════
# CONEXIÓN A BASE DE DATOS
# ══════════════════════════════════════════════════════════════════════════════
def conectar_bd():
    """Conexión directa a SQL Server"""
    try:
        conn = pyodbc.connect(
            'DRIVER={ODBC Driver 17 for SQL Server};'
            'SERVER=JOSEPH;'
            'DATABASE=ProyectoTiendaOpticaOficial;'
            'Trusted_Connection=yes;'
        )
        return conn
    except Exception as e:
        print(f"❌ Error de conexión: {e}")
        return None

# ══════════════════════════════════════════════════════════════════════════════
# EXTRACCIÓN DE DATOS RFM (Recencia, Frecuencia, Monetario)
# ══════════════════════════════════════════════════════════════════════════════
def obtener_datos_clientes():
    """
    Extrae métricas RFM de cada cliente:
    - Recencia: Días desde la última compra
    - Frecuencia: Número de compras realizadas
    - Monetario: Valor total gastado
    """
    conn = conectar_bd()
    if not conn:
        return None
    
    query = """
    SELECT 
        c.id_cliente,
        p.nombre + ' ' + p.paterno AS Cliente,
        COUNT(nv.id_venta) AS Frecuencia,
        SUM(nv.monto) AS Valor_Monetario,
        AVG(nv.monto) AS Ticket_Promedio,
        DATEDIFF(DAY, MAX(nv.fecha), GETDATE()) AS Recencia,
        MIN(nv.fecha) AS Primera_Compra,
        MAX(nv.fecha) AS Ultima_Compra
    FROM Cliente c
    INNER JOIN Persona p ON c.id_cliente = p.id_persona
    INNER JOIN NotaVenta nv ON c.id_cliente = nv.id_cliente
    GROUP BY c.id_cliente, p.nombre, p.paterno
    HAVING COUNT(nv.id_venta) >= 1
    """
    
    df = pd.read_sql(query, conn)
    conn.close()
    
    return df

# ══════════════════════════════════════════════════════════════════════════════
# MODELO K-MEANS
# ══════════════════════════════════════════════════════════════════════════════
def aplicar_kmeans(df, n_clusters=4):
    """
    Aplica K-Means para segmentar clientes.
    
    Variables usadas:
    - Frecuencia: Número de compras
    - Valor_Monetario: Total gastado
    - Recencia: Días desde última compra (invertido para que menor sea mejor)
    """
    
    # Seleccionar variables para clustering
    X = df[['Frecuencia', 'Valor_Monetario', 'Recencia']].copy()
    
    # Normalizar datos (muy importante para K-Means)
    scaler = StandardScaler()
    X_scaled = scaler.fit_transform(X)
    
    # Método del Codo para determinar K óptimo
    inertias = []
    K_range = range(2, min(10, len(df)))
    for k in K_range:
        kmeans_temp = KMeans(n_clusters=k, random_state=42, n_init=10)
        kmeans_temp.fit(X_scaled)
        inertias.append(kmeans_temp.inertia_)
    
    # Aplicar K-Means con el número de clusters especificado
    kmeans = KMeans(n_clusters=n_clusters, random_state=42, n_init=10)
    df['Cluster'] = kmeans.fit_predict(X_scaled)
    
    # Obtener centroides en escala original
    centroides_scaled = kmeans.cluster_centers_
    centroides = scaler.inverse_transform(centroides_scaled)
    
    # Asignar nombres a los segmentos basados en características
    cluster_stats = df.groupby('Cluster').agg({
        'Valor_Monetario': 'mean',
        'Frecuencia': 'mean',
        'Recencia': 'mean'
    }).reset_index()
    
    # Ordenar por valor monetario para asignar nombres
    cluster_stats = cluster_stats.sort_values('Valor_Monetario', ascending=False)
    
    nombres_segmentos = ['VIP Premium', 'Frecuente', 'Ocasional', 'Inactivo']
    if n_clusters <= len(nombres_segmentos):
        cluster_mapping = {
            int(cluster_stats.iloc[i]['Cluster']): nombres_segmentos[i] 
            for i in range(n_clusters)
        }
    else:
        cluster_mapping = {i: f'Segmento {i+1}' for i in range(n_clusters)}
    
    df['Segmento'] = df['Cluster'].map(cluster_mapping)
    
    return {
        'df': df,
        'kmeans': kmeans,
        'scaler': scaler,
        'centroides': centroides,
        'inertias': inertias,
        'K_range': K_range,
        'n_clusters': n_clusters,
        'cluster_mapping': cluster_mapping
    }

# ══════════════════════════════════════════════════════════════════════════════
# VISUALIZACIÓN INTERACTIVA - SCATTER PLOT DE CLUSTERS
# ══════════════════════════════════════════════════════════════════════════════
def crear_grafico_clusters(resultados):
    """
    Crea el Scatter Plot de Clusters - el gráfico más usado en K-Means.
    Interactivo: al pasar el mouse muestra información del cliente.
    """
    
    df = resultados['df']
    centroides = resultados['centroides']
    n_clusters = resultados['n_clusters']
    
    fig, ax = plt.subplots(figsize=(14, 10))
    
    # Colores para cada segmento
    colores = {
        'VIP Premium': '#FFD700',      # Dorado
        'Frecuente': '#4169E1',         # Azul real
        'Ocasional': '#32CD32',         # Verde lima
        'Inactivo': '#DC143C',          # Rojo carmesí
        'Segmento 1': '#FFD700',
        'Segmento 2': '#4169E1',
        'Segmento 3': '#32CD32',
        'Segmento 4': '#DC143C'
    }
    
    # Crear scatter para cada segmento
    scatter_plots = []
    segmentos_orden = df['Segmento'].unique()
    
    for segmento in segmentos_orden:
        seg_df = df[df['Segmento'] == segmento].reset_index(drop=True)
        color = colores.get(segmento, 'gray')
        
        # Tamaño proporcional al valor monetario
        sizes = np.clip(seg_df['Valor_Monetario'] / df['Valor_Monetario'].max() * 300 + 50, 50, 500)
        
        scatter = ax.scatter(
            seg_df['Frecuencia'], 
            seg_df['Valor_Monetario'],
            s=sizes,
            c=color,
            alpha=0.7,
            edgecolors='black',
            linewidth=1.5,
            label=f'{segmento} ({len(seg_df)} clientes)'
        )
        scatter_plots.append((scatter, seg_df, segmento, color))
    
    # Dibujar centroides
    scatter_centroides = ax.scatter(
        centroides[:, 0],  # Frecuencia
        centroides[:, 1],  # Valor Monetario
        s=400,
        c='red',
        marker='X',
        edgecolors='black',
        linewidth=3,
        label='Centroides',
        zorder=10
    )
    
    # Etiquetas de centroides
    for i, (x, y) in enumerate(zip(centroides[:, 0], centroides[:, 1])):
        ax.annotate(f'C{i+1}', (x, y), textcoords="offset points", 
                   xytext=(0, 15), ha='center', fontsize=10, fontweight='bold',
                   color='red')
    
    # Configuración del gráfico
    ax.set_xlabel('Frecuencia de Compra (# Transacciones)', fontsize=13, fontweight='bold')
    ax.set_ylabel('Valor Monetario Total (Bs)', fontsize=13, fontweight='bold')
    ax.set_title(
        'SEGMENTACIÓN DE CLIENTES - K-MEANS CLUSTERING\n'
        'Cada punto es un cliente | Tamaño = Valor monetario | Color = Segmento',
        fontsize=14, fontweight='bold', pad=20
    )
    
    ax.legend(loc='upper right', fontsize=10, framealpha=0.9)
    ax.grid(True, alpha=0.3, linestyle='--')
    
    # Formato de ejes
    ax.yaxis.set_major_formatter(plt.FuncFormatter(lambda x, p: f'Bs {x:,.0f}'))
    
    # ══════════════════════════════════════════════════════════════════════════
    # INTERACTIVIDAD CON MPLCURSORS
    # ══════════════════════════════════════════════════════════════════════════
    
    # Crear cursor para todos los scatter plots
    all_scatters = [sp[0] for sp in scatter_plots]
    cursor = mplcursors.cursor(all_scatters, hover=True)
    
    @cursor.connect("add")
    def on_add(sel):
        # Encontrar qué scatter plot fue seleccionado
        for scatter, seg_df, segmento, color in scatter_plots:
            if sel.artist == scatter:
                idx = sel.index
                if idx < len(seg_df):
                    cliente_data = seg_df.iloc[idx]
                    
                    # Calcular ranking del cliente
                    ranking_valor = df['Valor_Monetario'].rank(ascending=False)
                    cliente_original = df[df['Cliente'] == cliente_data['Cliente']]
                    if len(cliente_original) > 0:
                        pos_ranking = int(ranking_valor[cliente_original.index[0]])
                    else:
                        pos_ranking = "N/A"
                    
                    texto = (
                        f"👤 {cliente_data['Cliente']}\n"
                        f"━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
                        f"🏷️ Segmento: {segmento}\n"
                        f"━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
                        f"🛒 Compras realizadas: {int(cliente_data['Frecuencia'])}\n"
                        f"💰 Total gastado: Bs {cliente_data['Valor_Monetario']:,.2f}\n"
                        f"🎫 Ticket promedio: Bs {cliente_data['Ticket_Promedio']:,.2f}\n"
                        f"📅 Días sin comprar: {int(cliente_data['Recencia'])}\n"
                        f"━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
                        f"🏆 Ranking: #{pos_ranking} de {len(df)} clientes"
                    )
                    
                    sel.annotation.set_text(texto)
                    sel.annotation.get_bbox_patch().set(
                        fc="white", 
                        alpha=0.95, 
                        edgecolor=color,
                        linewidth=2
                    )
                    sel.annotation.set_fontsize(10)
                break
    
    # Nota inferior
    nota = (
        "💡 K-Means agrupa clientes por similitud en: Frecuencia + Valor Monetario + Recencia\n"
        "🖱️ Pase el mouse sobre cada punto para ver los datos del cliente"
    )
    fig.text(0.5, 0.02, nota, ha='center', va='bottom', fontsize=10,
            style='italic', color='gray')
    
    plt.tight_layout(rect=[0, 0.05, 1, 1])
    plt.savefig('analisis5_kmeans_clientes.png', dpi=300, bbox_inches='tight',
               facecolor='white')
    print("\n✅ Gráfico guardado: analisis5_kmeans_clientes.png")
    plt.show()

# ══════════════════════════════════════════════════════════════════════════════
# REPORTE EJECUTIVO EN CONSOLA
# ══════════════════════════════════════════════════════════════════════════════
def imprimir_reporte(df, resultados):
    """Imprime reporte ejecutivo para el CEO"""
    
    print("\n" + "═"*70)
    print("       SEGMENTACIÓN DE CLIENTES - K-MEANS CLUSTERING")
    print("       Análisis No Supervisado para Estrategias de Marketing")
    print("═"*70)
    
    print(f"\n📊 RESUMEN GENERAL:")
    print(f"   • Total de clientes analizados: {len(df)}")
    print(f"   • Número de segmentos creados: {resultados['n_clusters']}")
    print(f"   • Variables usadas: Frecuencia, Valor Monetario, Recencia")
    
    print(f"\n💰 MÉTRICAS GLOBALES:")
    print(f"   • Valor total generado: Bs {df['Valor_Monetario'].sum():,.2f}")
    print(f"   • Ticket promedio: Bs {df['Ticket_Promedio'].mean():,.2f}")
    print(f"   • Frecuencia promedio: {df['Frecuencia'].mean():.1f} compras/cliente")
    
    print(f"\n🎯 DETALLE POR SEGMENTO:")
    print("-"*70)
    
    for segmento in df['Segmento'].unique():
        seg_df = df[df['Segmento'] == segmento]
        porcentaje_clientes = len(seg_df) / len(df) * 100
        porcentaje_valor = seg_df['Valor_Monetario'].sum() / df['Valor_Monetario'].sum() * 100
        
        print(f"\n   {segmento}")
        print(f"   {'─'*50}")
        print(f"   👥 Clientes: {len(seg_df)} ({porcentaje_clientes:.1f}% del total)")
        print(f"   💵 Valor generado: Bs {seg_df['Valor_Monetario'].sum():,.2f} ({porcentaje_valor:.1f}%)")
        print(f"   🛒 Frecuencia promedio: {seg_df['Frecuencia'].mean():.1f} compras")
        print(f"   🎫 Ticket promedio: Bs {seg_df['Ticket_Promedio'].mean():,.2f}")
        print(f"   📅 Recencia promedio: {seg_df['Recencia'].mean():.0f} días")
        
        # Recomendación por segmento
        if 'VIP' in segmento:
            print(f"   💡 Estrategia: Programa de lealtad exclusivo, acceso anticipado")
        elif 'Frecuente' in segmento:
            print(f"   💡 Estrategia: Descuentos por volumen, upselling")
        elif 'Ocasional' in segmento:
            print(f"   💡 Estrategia: Promociones para aumentar frecuencia")
        elif 'Inactivo' in segmento:
            print(f"   💡 Estrategia: Campaña de reactivación, ofertas especiales")
    
    # Top 5 clientes VIP
    print(f"\n🏆 TOP 5 CLIENTES POR VALOR:")
    print("-"*70)
    top5 = df.nlargest(5, 'Valor_Monetario')[['Cliente', 'Segmento', 'Frecuencia', 'Valor_Monetario']]
    for i, (_, row) in enumerate(top5.iterrows(), 1):
        print(f"   {i}. {row['Cliente']}")
        print(f"      {row['Segmento']} | {int(row['Frecuencia'])} compras | Bs {row['Valor_Monetario']:,.2f}")
    
    print("\n" + "═"*70)

# ══════════════════════════════════════════════════════════════════════════════
# FUNCIÓN PRINCIPAL
# ══════════════════════════════════════════════════════════════════════════════
def main():
    print("\n🚀 Iniciando Análisis de Segmentación con K-Means...")
    
    # 1. Obtener datos
    print("\n📥 Extrayendo datos de clientes...")
    df = obtener_datos_clientes()
    
    if df is None or df.empty:
        print("❌ No se pudieron obtener datos. Verifique la conexión.")
        return
    
    print(f"   ✅ {len(df)} clientes obtenidos")
    
    # 2. Aplicar K-Means
    print("\n🧠 Aplicando algoritmo K-Means...")
    n_clusters = min(4, len(df) - 1)  # Máximo 4 clusters o menos si hay pocos clientes
    resultados = aplicar_kmeans(df, n_clusters=n_clusters)
    print(f"   ✅ {n_clusters} segmentos creados")
    
    # 3. Generar reportes
    print("\n📊 Generando visualización interactiva...")
    imprimir_reporte(resultados['df'], resultados)
    crear_grafico_clusters(resultados)
    
    print("\n✅ Análisis completado exitosamente.")

# ══════════════════════════════════════════════════════════════════════════════
# EJECUCIÓN
# ══════════════════════════════════════════════════════════════════════════════
if __name__ == "__main__":
    main()
