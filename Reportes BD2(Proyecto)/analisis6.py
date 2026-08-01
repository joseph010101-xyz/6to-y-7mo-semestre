"""
╔══════════════════════════════════════════════════════════════════════════════╗
║          ANÁLISIS 6: PREDICCIÓN DE VENTAS CON PROPHET                        ║
║          Algoritmo de Series Temporales para Forecasting                     ║
║          Base de Datos: ProyectoTiendaOpticaOficial                          ║
╚══════════════════════════════════════════════════════════════════════════════╝

Prophet es un algoritmo de Facebook/Meta diseñado específicamente para 
predicción de series temporales con:
- Tendencias (crecimiento o decrecimiento)
- Estacionalidad (patrones que se repiten)
- Efectos de días festivos

GRÁFICO: Predicción con Intervalos de Confianza (el más usado en Prophet)
"""

import pandas as pd
import pyodbc
import matplotlib.pyplot as plt
import matplotlib.dates as mdates
from datetime import datetime, timedelta
import warnings
warnings.filterwarnings('ignore')

# Intentar importar Prophet
try:
    from prophet import Prophet
    PROPHET_DISPONIBLE = True
except ImportError:
    PROPHET_DISPONIBLE = False
    print("⚠️  Prophet no está instalado. Instalando...")
    import subprocess
    import sys
    subprocess.check_call([sys.executable, "-m", "pip", "install", "prophet", "-q"])
    from prophet import Prophet
    PROPHET_DISPONIBLE = True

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
# EXTRACCIÓN DE DATOS
# ═══════════════════════════════════════════════════════════════════════════════

def obtener_ventas_diarias():
    """
    Extrae las ventas diarias para análisis de series temporales.
    Prophet requiere dos columnas: 'ds' (fecha) y 'y' (valor)
    """
    query = """
    SELECT 
        CAST(nv.fecha AS DATE) as Fecha,
        COUNT(nv.id_venta) as Num_Ventas,
        SUM(nv.monto) as Total_Ventas
    FROM NotaVenta nv
    WHERE nv.fecha IS NOT NULL
    GROUP BY CAST(nv.fecha AS DATE)
    ORDER BY Fecha
    """
    
    conn = conectar_bd()
    df = pd.read_sql(query, conn)
    conn.close()
    
    return df

def preparar_datos_prophet(df, columna_valor='Total_Ventas'):
    """
    Prepara los datos en el formato requerido por Prophet.
    Prophet necesita: ds (datetime) y y (valor a predecir)
    """
    df_prophet = pd.DataFrame()
    df_prophet['ds'] = pd.to_datetime(df['Fecha'])
    df_prophet['y'] = df[columna_valor].astype(float)
    
    # Eliminar valores nulos o negativos
    df_prophet = df_prophet.dropna()
    df_prophet = df_prophet[df_prophet['y'] >= 0]
    
    return df_prophet

# ═══════════════════════════════════════════════════════════════════════════════
# MODELO PROPHET
# ═══════════════════════════════════════════════════════════════════════════════

def entrenar_prophet(df_prophet, periodos_prediccion=30):
    """
    Entrena el modelo Prophet y genera predicciones.
    
    Parámetros:
    - df_prophet: DataFrame con columnas 'ds' y 'y'
    - periodos_prediccion: Días a predecir hacia el futuro
    """
    
    # Configurar modelo Prophet
    modelo = Prophet(
        yearly_seasonality=True,      # Estacionalidad anual
        weekly_seasonality=True,      # Estacionalidad semanal
        daily_seasonality=False,      # No diaria (muy granular)
        seasonality_mode='multiplicative',  # Mejor para ventas
        interval_width=0.95,          # Intervalo de confianza 95%
        changepoint_prior_scale=0.05  # Flexibilidad de tendencia
    )
    
    # Entrenar modelo
    modelo.fit(df_prophet)
    
    # Crear dataframe para predicciones futuras
    futuro = modelo.make_future_dataframe(periods=periodos_prediccion, freq='D')
    
    # Generar predicciones
    predicciones = modelo.predict(futuro)
    
    return modelo, predicciones

# ═══════════════════════════════════════════════════════════════════════════════
# VISUALIZACIÓN INTERACTIVA
# ═══════════════════════════════════════════════════════════════════════════════

def crear_grafico_prophet(df_original, predicciones, modelo, periodos_prediccion):
    """
    Crea el gráfico más usado de Prophet:
    Predicción con Intervalos de Confianza
    
    Incluye interactividad con mplcursors
    """
    
    # Importar mplcursors para interactividad
    try:
        import mplcursors
        MPLCURSORS_DISPONIBLE = True
    except ImportError:
        MPLCURSORS_DISPONIBLE = False
    
    # Configurar estilo
    plt.style.use('seaborn-v0_8-whitegrid')
    fig, ax = plt.subplots(figsize=(14, 8))
    
    # Colores profesionales
    COLOR_HISTORICO = '#2E86AB'      # Azul
    COLOR_PREDICCION = '#A23B72'     # Magenta
    COLOR_INTERVALO = '#F18F01'      # Naranja
    COLOR_TENDENCIA = '#C73E1D'      # Rojo
    
    # Separar datos históricos y predicciones
    fecha_corte = df_original['ds'].max()
    
    historico = predicciones[predicciones['ds'] <= fecha_corte]
    futuro = predicciones[predicciones['ds'] > fecha_corte]
    
    # ═══════════════════════════════════════════════════════════════════════
    # PLOT 1: Datos históricos reales
    # ═══════════════════════════════════════════════════════════════════════
    scatter_historico = ax.scatter(
        df_original['ds'], 
        df_original['y'],
        c=COLOR_HISTORICO,
        alpha=0.5,
        s=30,
        label='Ventas Reales (Histórico)',
        zorder=3
    )
    
    # ═══════════════════════════════════════════════════════════════════════
    # PLOT 2: Línea de tendencia ajustada (histórico)
    # ═══════════════════════════════════════════════════════════════════════
    ax.plot(
        historico['ds'], 
        historico['yhat'],
        color=COLOR_HISTORICO,
        linewidth=2,
        label='Tendencia Ajustada',
        zorder=4
    )
    
    # ═══════════════════════════════════════════════════════════════════════
    # PLOT 3: Predicción futura
    # ═══════════════════════════════════════════════════════════════════════
    linea_prediccion, = ax.plot(
        futuro['ds'], 
        futuro['yhat'],
        color=COLOR_PREDICCION,
        linewidth=3,
        linestyle='--',
        label=f'Predicción ({periodos_prediccion} días)',
        zorder=5
    )
    
    # ═══════════════════════════════════════════════════════════════════════
    # PLOT 4: Intervalo de confianza (95%)
    # ═══════════════════════════════════════════════════════════════════════
    ax.fill_between(
        futuro['ds'],
        futuro['yhat_lower'],
        futuro['yhat_upper'],
        color=COLOR_INTERVALO,
        alpha=0.3,
        label='Intervalo de Confianza 95%',
        zorder=2
    )
    
    # ═══════════════════════════════════════════════════════════════════════
    # PLOT 5: Línea vertical de fecha de corte
    # ═══════════════════════════════════════════════════════════════════════
    ax.axvline(
        x=fecha_corte, 
        color='gray', 
        linestyle=':', 
        linewidth=2,
        alpha=0.7
    )
    ax.text(
        fecha_corte, 
        ax.get_ylim()[1] * 0.95,
        '  Hoy',
        fontsize=10,
        color='gray',
        fontweight='bold'
    )
    
    # ═══════════════════════════════════════════════════════════════════════
    # CONFIGURACIÓN DEL GRÁFICO
    # ═══════════════════════════════════════════════════════════════════════
    
    ax.set_xlabel('Fecha', fontsize=12, fontweight='bold')
    ax.set_ylabel('Ventas (Bs)', fontsize=12, fontweight='bold')
    ax.set_title(
        '📈 PREDICCIÓN DE VENTAS CON PROPHET\n'
        'Forecasting de Series Temporales - Tienda Óptica',
        fontsize=14,
        fontweight='bold',
        pad=20
    )
    
    # Formato de fechas en eje X
    ax.xaxis.set_major_formatter(mdates.DateFormatter('%b %Y'))
    ax.xaxis.set_major_locator(mdates.MonthLocator(interval=2))
    plt.xticks(rotation=45)
    
    # Formato de números en eje Y
    ax.yaxis.set_major_formatter(plt.FuncFormatter(lambda x, p: f'Bs {x:,.0f}'))
    
    # Leyenda
    ax.legend(loc='upper left', fontsize=10, framealpha=0.9)
    
    # Grid
    ax.grid(True, alpha=0.3)
    
    # ═══════════════════════════════════════════════════════════════════════
    # INTERACTIVIDAD CON MPLCURSORS
    # ═══════════════════════════════════════════════════════════════════════
    
    if MPLCURSORS_DISPONIBLE:
        # Interactividad para puntos históricos
        cursor = mplcursors.cursor(scatter_historico, hover=True)
        
        @cursor.connect("add")
        def on_add(sel):
            idx = sel.index
            if idx < len(df_original):
                fecha = df_original['ds'].iloc[idx]
                venta = df_original['y'].iloc[idx]
                
                # Buscar predicción del modelo para esa fecha
                pred_row = predicciones[predicciones['ds'] == fecha]
                if not pred_row.empty:
                    pred_valor = pred_row['yhat'].values[0]
                    error = venta - pred_valor
                    error_pct = (error / pred_valor * 100) if pred_valor != 0 else 0
                else:
                    pred_valor = 0
                    error = 0
                    error_pct = 0
                
                sel.annotation.set_text(
                    f"📅 {fecha.strftime('%d/%m/%Y')}\n"
                    f"━━━━━━━━━━━━━━━━━━━━━━\n"
                    f"💰 Venta Real: Bs {venta:,.2f}\n"
                    f"📊 Predicción: Bs {pred_valor:,.2f}\n"
                    f"📈 Error: {error_pct:+.1f}%"
                )
                sel.annotation.get_bbox_patch().set(
                    facecolor='white',
                    edgecolor=COLOR_HISTORICO,
                    alpha=0.95
                )
    
    # ═══════════════════════════════════════════════════════════════════════
    # ANOTACIONES DE PREDICCIÓN
    # ═══════════════════════════════════════════════════════════════════════
    
    # Última predicción
    ultima_fecha = futuro['ds'].iloc[-1]
    ultima_pred = futuro['yhat'].iloc[-1]
    limite_inf = futuro['yhat_lower'].iloc[-1]
    limite_sup = futuro['yhat_upper'].iloc[-1]
    
    ax.annotate(
        f'Predicción final:\nBs {ultima_pred:,.0f}\n({limite_inf:,.0f} - {limite_sup:,.0f})',
        xy=(ultima_fecha, ultima_pred),
        xytext=(15, 30),
        textcoords='offset points',
        fontsize=9,
        color=COLOR_PREDICCION,
        fontweight='bold',
        bbox=dict(boxstyle='round,pad=0.5', facecolor='white', edgecolor=COLOR_PREDICCION, alpha=0.9),
        arrowprops=dict(arrowstyle='->', color=COLOR_PREDICCION)
    )
    
    plt.tight_layout()
    
    return fig, ax

# ═══════════════════════════════════════════════════════════════════════════════
# ANÁLISIS DE COMPONENTES
# ═══════════════════════════════════════════════════════════════════════════════

def analizar_componentes(modelo, predicciones):
    """
    Analiza los componentes del modelo Prophet:
    - Tendencia
    - Estacionalidad semanal
    - Estacionalidad anual
    """
    
    # Tendencia
    tendencia_inicio = predicciones['trend'].iloc[0]
    tendencia_fin = predicciones['trend'].iloc[-1]
    cambio_tendencia = ((tendencia_fin - tendencia_inicio) / tendencia_inicio * 100) if tendencia_inicio != 0 else 0
    
    # Estacionalidad semanal
    if 'weekly' in predicciones.columns:
        mejor_dia = predicciones.groupby(predicciones['ds'].dt.dayofweek)['weekly'].mean()
        dia_max = mejor_dia.idxmax()
        dias_semana = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo']
        mejor_dia_nombre = dias_semana[dia_max]
    else:
        mejor_dia_nombre = "N/A"
    
    # Estacionalidad anual
    if 'yearly' in predicciones.columns:
        mejor_mes = predicciones.groupby(predicciones['ds'].dt.month)['yearly'].mean()
        mes_max = mejor_mes.idxmax()
        meses = ['', 'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
                 'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre']
        mejor_mes_nombre = meses[mes_max]
    else:
        mejor_mes_nombre = "N/A"
    
    return {
        'cambio_tendencia': cambio_tendencia,
        'mejor_dia': mejor_dia_nombre,
        'mejor_mes': mejor_mes_nombre
    }

# ═══════════════════════════════════════════════════════════════════════════════
# MÉTRICAS DE EVALUACIÓN
# ═══════════════════════════════════════════════════════════════════════════════

def calcular_metricas(df_original, predicciones):
    """
    Calcula métricas de precisión del modelo.
    """
    # Merge datos reales con predicciones
    df_eval = df_original.merge(
        predicciones[['ds', 'yhat', 'yhat_lower', 'yhat_upper']],
        on='ds',
        how='inner'
    )
    
    if len(df_eval) == 0:
        return {'MAE': 0, 'MAPE': 0, 'RMSE': 0, 'cobertura': 0}
    
    # MAE (Mean Absolute Error)
    mae = abs(df_eval['y'] - df_eval['yhat']).mean()
    
    # MAPE (Mean Absolute Percentage Error)
    mape = (abs(df_eval['y'] - df_eval['yhat']) / df_eval['y'].replace(0, 1) * 100).mean()
    
    # RMSE (Root Mean Square Error)
    rmse = ((df_eval['y'] - df_eval['yhat']) ** 2).mean() ** 0.5
    
    # Cobertura del intervalo de confianza
    dentro_intervalo = ((df_eval['y'] >= df_eval['yhat_lower']) & 
                        (df_eval['y'] <= df_eval['yhat_upper'])).sum()
    cobertura = (dentro_intervalo / len(df_eval)) * 100
    
    return {
        'MAE': mae,
        'MAPE': mape,
        'RMSE': rmse,
        'cobertura': cobertura
    }

# ═══════════════════════════════════════════════════════════════════════════════
# REPORTE EJECUTIVO
# ═══════════════════════════════════════════════════════════════════════════════

def imprimir_reporte(df_original, predicciones, metricas, componentes, periodos):
    """
    Imprime un reporte ejecutivo para el CEO.
    """
    
    # Datos históricos
    fecha_inicio = df_original['ds'].min()
    fecha_fin = df_original['ds'].max()
    total_dias = (fecha_fin - fecha_inicio).days
    venta_total = df_original['y'].sum()
    venta_promedio = df_original['y'].mean()
    
    # Predicciones
    futuro = predicciones[predicciones['ds'] > fecha_fin]
    pred_total = futuro['yhat'].sum()
    pred_promedio = futuro['yhat'].mean()
    pred_min = futuro['yhat_lower'].sum()
    pred_max = futuro['yhat_upper'].sum()
    
    print("\n" + "═" * 70)
    print("       PREDICCIÓN DE VENTAS CON PROPHET")
    print("       Análisis de Series Temporales - Tienda Óptica")
    print("═" * 70)
    
    print("\n📊 DATOS HISTÓRICOS:")
    print(f"   • Período analizado: {fecha_inicio.strftime('%d/%m/%Y')} - {fecha_fin.strftime('%d/%m/%Y')}")
    print(f"   • Total de días: {total_dias}")
    print(f"   • Venta total: Bs {venta_total:,.2f}")
    print(f"   • Venta promedio diaria: Bs {venta_promedio:,.2f}")
    
    print(f"\n🔮 PREDICCIÓN ({periodos} DÍAS):")
    print(f"   • Venta proyectada: Bs {pred_total:,.2f}")
    print(f"   • Promedio diario esperado: Bs {pred_promedio:,.2f}")
    print(f"   • Rango de confianza 95%:")
    print(f"     - Escenario pesimista: Bs {pred_min:,.2f}")
    print(f"     - Escenario optimista: Bs {pred_max:,.2f}")
    
    # Comparación
    cambio = ((pred_promedio - venta_promedio) / venta_promedio * 100) if venta_promedio != 0 else 0
    emoji = "📈" if cambio > 0 else "📉"
    print(f"\n{emoji} PROYECCIÓN VS HISTÓRICO:")
    print(f"   • Cambio esperado: {cambio:+.1f}%")
    
    print(f"\n📈 ANÁLISIS DE TENDENCIA:")
    print(f"   • Tendencia general: {componentes['cambio_tendencia']:+.1f}%")
    print(f"   • Mejor día de la semana: {componentes['mejor_dia']}")
    print(f"   • Mejor mes del año: {componentes['mejor_mes']}")
    
    print(f"\n🎯 PRECISIÓN DEL MODELO:")
    print(f"   • Error Absoluto Medio (MAE): Bs {metricas['MAE']:,.2f}")
    print(f"   • Error Porcentual (MAPE): {metricas['MAPE']:.1f}%")
    print(f"   • Cobertura del intervalo 95%: {metricas['cobertura']:.1f}%")
    
    # Interpretación
    print("\n💡 INTERPRETACIÓN:")
    if metricas['MAPE'] < 10:
        print("   ✅ Modelo con EXCELENTE precisión (MAPE < 10%)")
    elif metricas['MAPE'] < 20:
        print("   ✅ Modelo con BUENA precisión (MAPE < 20%)")
    elif metricas['MAPE'] < 30:
        print("   ⚠️  Modelo con precisión ACEPTABLE (MAPE < 30%)")
    else:
        print("   ⚠️  Modelo con precisión LIMITADA - Alta variabilidad en datos")
    
    if metricas['cobertura'] >= 90:
        print("   ✅ Intervalos de confianza CONFIABLES")
    else:
        print(f"   ⚠️  Intervalos de confianza cubren {metricas['cobertura']:.0f}% de casos")
    
    print("\n" + "═" * 70)

# ═══════════════════════════════════════════════════════════════════════════════
# FUNCIÓN PRINCIPAL
# ═══════════════════════════════════════════════════════════════════════════════

def main():
    """
    Ejecuta el análisis completo de Prophet.
    """
    print("🚀 Iniciando Análisis de Predicción con Prophet...")
    
    # 1. Obtener datos
    print("\n📥 Extrayendo datos de ventas...")
    df_ventas = obtener_ventas_diarias()
    print(f"   ✅ {len(df_ventas)} registros diarios obtenidos")
    
    # 2. Preparar datos para Prophet
    print("\n🔄 Preparando datos para Prophet...")
    df_prophet = preparar_datos_prophet(df_ventas, 'Total_Ventas')
    print(f"   ✅ {len(df_prophet)} días válidos para análisis")
    
    # Verificar suficientes datos
    if len(df_prophet) < 30:
        print("\n⚠️  ADVERTENCIA: Pocos datos históricos.")
        print("   Prophet funciona mejor con al menos 30 días de datos.")
        print("   Continuando con datos disponibles...")
    
    # 3. Entrenar modelo Prophet
    print("\n🧠 Entrenando modelo Prophet...")
    DIAS_PREDICCION = 30  # Predecir 30 días
    modelo, predicciones = entrenar_prophet(df_prophet, DIAS_PREDICCION)
    print(f"   ✅ Modelo entrenado - Predicción: {DIAS_PREDICCION} días")
    
    # 4. Calcular métricas
    print("\n📊 Calculando métricas de precisión...")
    metricas = calcular_metricas(df_prophet, predicciones)
    print(f"   ✅ MAPE: {metricas['MAPE']:.1f}%")
    
    # 5. Analizar componentes
    print("\n🔍 Analizando componentes del modelo...")
    componentes = analizar_componentes(modelo, predicciones)
    print(f"   ✅ Tendencia: {componentes['cambio_tendencia']:+.1f}%")
    
    # 6. Generar reporte
    imprimir_reporte(df_prophet, predicciones, metricas, componentes, DIAS_PREDICCION)
    
    # 7. Crear visualización
    print("\n📊 Generando visualización interactiva...")
    fig, ax = crear_grafico_prophet(df_prophet, predicciones, modelo, DIAS_PREDICCION)
    
    # 8. Guardar gráfico
    nombre_archivo = 'analisis6_prophet_prediccion.png'
    fig.savefig(nombre_archivo, dpi=300, bbox_inches='tight', 
                facecolor='white', edgecolor='none')
    print(f"\n✅ Gráfico guardado: {nombre_archivo}")
    
    # 9. Mostrar gráfico
    plt.show()
    
    print("\n✅ Análisis completado exitosamente.")
    
    return modelo, predicciones, df_prophet

# ═══════════════════════════════════════════════════════════════════════════════
# EJECUCIÓN
# ═══════════════════════════════════════════════════════════════════════════════

if __name__ == "__main__":
    modelo, predicciones, datos = main()
