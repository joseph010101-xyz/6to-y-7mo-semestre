"""
═══════════════════════════════════════════════════════════════════════════════
ANÁLISIS 4: PREDICCIÓN DE RENTABILIDAD DE VENTAS CON NAIVE BAYES
═══════════════════════════════════════════════════════════════════════════════
Algoritmo: Gaussian Naive Bayes (Aprendizaje Supervisado)
Objetivo: Clasificar ventas como ALTA o BAJA rentabilidad para toma de decisiones
Audiencia: CEO / Gerencia General
═══════════════════════════════════════════════════════════════════════════════
"""

import pyodbc
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
from sklearn.naive_bayes import GaussianNB
from sklearn.model_selection import train_test_split
from sklearn.metrics import accuracy_score, confusion_matrix, classification_report
from sklearn.preprocessing import LabelEncoder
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
# EXTRACCIÓN Y PREPARACIÓN DE DATOS
# ══════════════════════════════════════════════════════════════════════════════
def obtener_datos_ventas():
    """
    Extrae datos de ventas con información de rentabilidad.
    Calcula el margen de ganancia por cada venta.
    """
    conn = conectar_bd()
    if not conn:
        return None
    
    query = """
    SELECT 
        nv.id_venta,
        nv.fecha,
        nv.monto AS Monto_Venta,
        c.nombre AS Categoria,
        m.nombre AS Marca,
        po.nombre AS Publico_Objetivo,
        dv.cantidad AS Cantidad,
        dv.precio_venta AS Precio_Unitario_Venta,
        pl.precio_compra AS Precio_Unitario_Compra,
        (dv.precio_venta - pl.precio_compra) * dv.cantidad AS Ganancia_Bruta,
        CASE 
            WHEN pl.precio_compra > 0 
            THEN ((dv.precio_venta - pl.precio_compra) / pl.precio_compra) * 100 
            ELSE 0 
        END AS Margen_Porcentaje,
        p.nombre + ' ' + p.paterno AS Vendedor,
        cli.nombre + ' ' + cli.paterno AS Cliente
    FROM NotaVenta nv
    INNER JOIN DetalleVenta dv ON nv.id_venta = dv.id_venta
    INNER JOIN ProductoLente pl ON dv.id_producto = pl.id_producto
    INNER JOIN Categoria c ON pl.id_categoria = c.id_categoria
    INNER JOIN Marca m ON pl.id_marca = m.id_marca
    INNER JOIN PublicoObjetivo po ON pl.id_publico = po.id_publico
    INNER JOIN Empleado e ON nv.id_empleado = e.id_empleado
    INNER JOIN Persona p ON e.id_empleado = p.id_persona
    INNER JOIN Cliente cl ON nv.id_cliente = cl.id_cliente
    INNER JOIN Persona cli ON cl.id_cliente = cli.id_persona
    """
    
    df = pd.read_sql(query, conn)
    conn.close()
    
    return df

# ══════════════════════════════════════════════════════════════════════════════
# CLASIFICACIÓN DE RENTABILIDAD
# ══════════════════════════════════════════════════════════════════════════════
def clasificar_rentabilidad(df):
    """
    Clasifica las ventas en ALTA o BAJA rentabilidad.
    
    Criterio de decisión (configurable por el CEO):
    - ALTA RENTABILIDAD: Margen >= mediana (ganancia significativa)
    - BAJA RENTABILIDAD: Margen < mediana (ganancia mínima o pérdida)
    """
    # Usar la mediana para garantizar distribución balanceada
    UMBRAL_RENTABILIDAD = df['Margen_Porcentaje'].median()
    
    df['Rentabilidad'] = df['Margen_Porcentaje'].apply(
        lambda x: 'ALTA' if x >= UMBRAL_RENTABILIDAD else 'BAJA'
    )
    
    return df, UMBRAL_RENTABILIDAD

# ══════════════════════════════════════════════════════════════════════════════
# MODELO NAIVE BAYES
# ══════════════════════════════════════════════════════════════════════════════
def entrenar_modelo_naive_bayes(df):
    """
    Entrena el modelo Naive Bayes para predecir rentabilidad.
    Usa balanceo de clases para evitar sesgo hacia la clase mayoritaria.
    """
    from sklearn.utils import resample
    
    # Codificar variables categóricas
    le_categoria = LabelEncoder()
    le_marca = LabelEncoder()
    le_publico = LabelEncoder()
    
    df['Categoria_Cod'] = le_categoria.fit_transform(df['Categoria'])
    df['Marca_Cod'] = le_marca.fit_transform(df['Marca'])
    df['Publico_Cod'] = le_publico.fit_transform(df['Publico_Objetivo'])
    
    # ══════════════════════════════════════════════════════════════════════════
    # BALANCEO DE CLASES (Undersampling de la clase mayoritaria)
    # ══════════════════════════════════════════════════════════════════════════
    df_alta = df[df['Rentabilidad'] == 'ALTA']
    df_baja = df[df['Rentabilidad'] == 'BAJA']
    
    print(f"   📊 Antes del balanceo: ALTA={len(df_alta)}, BAJA={len(df_baja)}")
    
    # Reducir la clase mayoritaria al tamaño de la minoritaria
    if len(df_alta) > len(df_baja):
        df_alta_balanceado = resample(df_alta, 
                                       replace=False, 
                                       n_samples=len(df_baja), 
                                       random_state=42)
        df_balanceado = pd.concat([df_alta_balanceado, df_baja])
    else:
        df_baja_balanceado = resample(df_baja, 
                                       replace=False, 
                                       n_samples=len(df_alta), 
                                       random_state=42)
        df_balanceado = pd.concat([df_alta, df_baja_balanceado])
    
    print(f"   ⚖️ Después del balanceo: {len(df_balanceado)} registros (50%-50%)")
    
    # Variables de entrada (X)
    X = df_balanceado[[
        'Precio_Unitario_Venta',
        'Precio_Unitario_Compra', 
        'Cantidad',
        'Categoria_Cod',
        'Marca_Cod',
        'Publico_Cod'
    ]]
    
    # Variable de salida (y)
    y = df_balanceado['Rentabilidad']
    
    # División: 70% entrenamiento, 30% prueba
    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.3, random_state=42, stratify=y  # stratify mantiene proporción
    )
    
    # Crear y entrenar el modelo Gaussian Naive Bayes
    modelo = GaussianNB()
    modelo.fit(X_train, y_train)
    
    # Predicciones
    y_pred = modelo.predict(X_test)
    
    # Probabilidades de cada clase
    y_proba = modelo.predict_proba(X_test)
    
    # Métricas de evaluación
    accuracy = accuracy_score(y_test, y_pred)
    matriz_confusion = confusion_matrix(y_test, y_pred)
    reporte = classification_report(y_test, y_pred, output_dict=True)
    
    # Crear DataFrame de prueba con los resultados
    df_test = X_test.copy()
    df_test['Rentabilidad'] = y_test.values
    df_test['Prediccion'] = y_pred
    
    # Manejar probabilidades según las clases disponibles
    if len(modelo.classes_) == 2:
        idx_alta = np.where(modelo.classes_ == 'ALTA')[0][0]
        idx_baja = np.where(modelo.classes_ == 'BAJA')[0][0]
        df_test['Prob_ALTA'] = y_proba[:, idx_alta]
        df_test['Prob_BAJA'] = y_proba[:, idx_baja]
    else:
        df_test['Prob_ALTA'] = 1.0 if modelo.classes_[0] == 'ALTA' else 0.0
        df_test['Prob_BAJA'] = 1.0 if modelo.classes_[0] == 'BAJA' else 0.0
    
    return {
        'modelo': modelo,
        'accuracy': accuracy,
        'matriz_confusion': matriz_confusion,
        'reporte': reporte,
        'clases': modelo.classes_,
        'df_test': df_test,
        'encoders': {
            'categoria': le_categoria,
            'marca': le_marca,
            'publico': le_publico
        }
    }

# ══════════════════════════════════════════════════════════════════════════════
# VISUALIZACIÓN PARA CEO - MATRIZ DE CONFUSIÓN
# ══════════════════════════════════════════════════════════════════════════════
def crear_dashboard_ceo(df, resultados, umbral):
    """
    Crea la Matriz de Confusión estándar con interactividad.
    Al pasar el mouse muestra el significado de cada celda.
    """
    import mplcursors
    
    fig, ax = plt.subplots(figsize=(10, 8))
    
    cm = resultados['matriz_confusion']
    clases = resultados['clases']
    accuracy = resultados['accuracy']
    total = cm.sum()
    
    # Crear la matriz con imshow para poder usar mplcursors
    im = ax.imshow(cm, interpolation='nearest', cmap='Blues')
    
    # Barra de color
    cbar = fig.colorbar(im, ax=ax, fraction=0.046, pad=0.04)
    cbar.ax.set_ylabel('Cantidad de Ventas', rotation=-90, va="bottom", fontsize=11)
    
    # Configurar ejes
    ax.set_xticks([0, 1])
    ax.set_yticks([0, 1])
    ax.set_xticklabels(clases, fontsize=12, fontweight='bold')
    ax.set_yticklabels(clases, fontsize=12, fontweight='bold')
    
    # Etiquetas
    ax.set_xlabel('Predicción', fontsize=13, fontweight='bold', labelpad=10)
    ax.set_ylabel('Valor Real', fontsize=13, fontweight='bold', labelpad=10)
    
    # Valores dentro de las celdas
    for i in range(2):
        for j in range(2):
            valor = cm[i, j]
            color_texto = 'white' if valor > cm.max() / 2 else 'black'
            ax.text(j, i, f'{valor:,}', ha='center', va='center', 
                   color=color_texto, fontsize=18, fontweight='bold')
    
    # Título
    ax.set_title(
        f'Matriz de Confusión - Naive Bayes\n'
        f'Accuracy: {accuracy:.1%} | Umbral de Rentabilidad: {umbral:.1f}%',
        fontsize=14, fontweight='bold', pad=15
    )
    
    # ══════════════════════════════════════════════════════════════════════════
    # INTERACTIVIDAD CON MPLCURSORS
    # ══════════════════════════════════════════════════════════════════════════
    
    # Definir qué significa cada celda
    def obtener_info_celda(i, j):
        """Retorna la información detallada de cada celda de la matriz"""
        valor = cm[i, j]
        porcentaje = (valor / total) * 100
        
        # Determinar el tipo de resultado
        if clases[0] == 'ALTA':
            if i == 0 and j == 0:  # ALTA real, ALTA predicho
                tipo = "VERDADERO POSITIVO (VP)"
                significado = "Ventas de ALTA rentabilidad correctamente identificadas"
                icono = "✅"
                impacto = "EXCELENTE: El modelo acertó en detectar alta rentabilidad"
            elif i == 0 and j == 1:  # ALTA real, BAJA predicho
                tipo = "FALSO NEGATIVO (FN)"
                significado = "Ventas ALTA rentabilidad clasificadas erróneamente como BAJA"
                icono = "⚠️"
                impacto = "RIESGO: Oportunidades de ganancia NO detectadas"
            elif i == 1 and j == 0:  # BAJA real, ALTA predicho
                tipo = "FALSO POSITIVO (FP)"
                significado = "Ventas BAJA rentabilidad clasificadas erróneamente como ALTA"
                icono = "⚠️"
                impacto = "RIESGO: Falsas expectativas de ganancia"
            else:  # BAJA real, BAJA predicho
                tipo = "VERDADERO NEGATIVO (VN)"
                significado = "Ventas de BAJA rentabilidad correctamente identificadas"
                icono = "✅"
                impacto = "EXCELENTE: El modelo acertó en detectar baja rentabilidad"
        else:  # Si BAJA es la primera clase
            if i == 0 and j == 0:
                tipo = "VERDADERO NEGATIVO (VN)"
                significado = "Ventas de BAJA rentabilidad correctamente identificadas"
                icono = "✅"
                impacto = "EXCELENTE: El modelo acertó en detectar baja rentabilidad"
            elif i == 0 and j == 1:
                tipo = "FALSO POSITIVO (FP)"
                significado = "Ventas BAJA rentabilidad clasificadas erróneamente como ALTA"
                icono = "⚠️"
                impacto = "RIESGO: Falsas expectativas de ganancia"
            elif i == 1 and j == 0:
                tipo = "FALSO NEGATIVO (FN)"
                significado = "Ventas ALTA rentabilidad clasificadas erróneamente como BAJA"
                icono = "⚠️"
                impacto = "RIESGO: Oportunidades de ganancia NO detectadas"
            else:
                tipo = "VERDADERO POSITIVO (VP)"
                significado = "Ventas de ALTA rentabilidad correctamente identificadas"
                icono = "✅"
                impacto = "EXCELENTE: El modelo acertó en detectar alta rentabilidad"
        
        return {
            'tipo': tipo,
            'significado': significado,
            'icono': icono,
            'impacto': impacto,
            'valor': valor,
            'porcentaje': porcentaje,
            'real': clases[i],
            'predicho': clases[j]
        }
    
    # Configurar cursor interactivo
    cursor = mplcursors.cursor(im, hover=True)
    
    @cursor.connect("add")
    def on_add(sel):
        # Obtener coordenadas de la celda
        j = int(round(sel.target[0]))  # columna (predicción)
        i = int(round(sel.target[1]))  # fila (real)
        
        # Asegurar que estamos dentro de los límites
        i = max(0, min(1, i))
        j = max(0, min(1, j))
        
        info = obtener_info_celda(i, j)
        
        texto = (
            f"{info['icono']} {info['tipo']}\n"
            f"━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
            f"Valor Real: {info['real']}\n"
            f"Predicción: {info['predicho']}\n"
            f"━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
            f"Cantidad: {info['valor']:,} ventas\n"
            f"Porcentaje: {info['porcentaje']:.1f}% del total\n"
            f"━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
            f"{info['significado']}\n"
            f"━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
            f"💡 {info['impacto']}"
        )
        
        sel.annotation.set_text(texto)
        sel.annotation.get_bbox_patch().set(
            fc="white", 
            alpha=0.95, 
            edgecolor='navy',
            linewidth=2
        )
        sel.annotation.set_fontsize(10)
    
    # Añadir nota explicativa abajo
    nota = (
        f"📊 CRITERIO: Rentabilidad ALTA = Margen de ganancia ≥ {umbral:.1f}% | "
        f"Rentabilidad BAJA = Margen < {umbral:.1f}%\n"
        f"💡 Pase el mouse sobre cada celda para ver el significado detallado"
    )
    fig.text(0.5, 0.02, nota, ha='center', va='bottom', fontsize=9,
            style='italic', color='gray')
    
    plt.tight_layout(rect=[0, 0.06, 1, 1])
    plt.savefig('analisis4_matriz_confusion.png', dpi=300, bbox_inches='tight',
               facecolor='white')
    print("\n✅ Gráfico guardado: analisis4_matriz_confusion.png")
    plt.show()

# ══════════════════════════════════════════════════════════════════════════════
# REPORTE EN CONSOLA PARA CEO
# ══════════════════════════════════════════════════════════════════════════════
def imprimir_reporte_ceo(df, resultados, umbral):
    """Imprime un reporte ejecutivo en consola"""
    
    print("\n" + "═"*70)
    print("       REPORTE DE RENTABILIDAD DE VENTAS - NAIVE BAYES")
    print("       Análisis Predictivo para Toma de Decisiones")
    print("═"*70)
    
    print(f"\n📊 DATOS ANALIZADOS:")
    print(f"   • Total de ventas procesadas: {len(df)}")
    print(f"   • Umbral de rentabilidad definido: {umbral}%")
    print(f"   • Período de datos: {df['fecha'].min()} a {df['fecha'].max()}")
    
    print(f"\n💰 DISTRIBUCIÓN DE RENTABILIDAD:")
    for rent, count in df['Rentabilidad'].value_counts().items():
        porcentaje = count / len(df) * 100
        emoji = "✅" if rent == "ALTA" else "⚠️"
        print(f"   {emoji} {rent}: {count} ventas ({porcentaje:.1f}%)")
    
    print(f"\n🤖 RENDIMIENTO DEL MODELO NAIVE BAYES:")
    print(f"   • Precisión General (Accuracy): {resultados['accuracy']:.1%}")
    print(f"   • Ventas correctamente clasificadas: {int(resultados['accuracy'] * len(resultados['df_test']))}/{len(resultados['df_test'])}")
    
    print(f"\n📈 MÉTRICAS POR CLASE:")
    reporte = resultados['reporte']
    for clase in ['ALTA', 'BAJA']:
        if clase in reporte:
            print(f"   {clase} Rentabilidad:")
            print(f"      - Precisión: {reporte[clase]['precision']:.1%}")
            print(f"      - Recall: {reporte[clase]['recall']:.1%}")
            print(f"      - F1-Score: {reporte[clase]['f1-score']:.1%}")
    
    print(f"\n💡 INSIGHTS PARA EL CEO:")
    
    # Análisis por categoría
    mejor_cat = df.groupby('Categoria')['Margen_Porcentaje'].mean().idxmax()
    peor_cat = df.groupby('Categoria')['Margen_Porcentaje'].mean().idxmin()
    print(f"   • Categoría más rentable: {mejor_cat}")
    print(f"   • Categoría menos rentable: {peor_cat}")
    
    # Análisis por marca
    mejor_marca = df.groupby('Marca')['Margen_Porcentaje'].mean().idxmax()
    print(f"   • Marca con mejor margen: {mejor_marca}")
    
    # Recomendación
    if resultados['accuracy'] >= 0.8:
        confianza = "ALTA"
    elif resultados['accuracy'] >= 0.6:
        confianza = "MEDIA"
    else:
        confianza = "BAJA"
    
    print(f"\n🎯 RECOMENDACIÓN:")
    print(f"   Confianza del modelo: {confianza}")
    if confianza == "ALTA":
        print("   ✅ El modelo es confiable para predecir rentabilidad.")
        print("   ✅ Se recomienda usar para decisiones de inventario.")
    elif confianza == "MEDIA":
        print("   ⚠️ El modelo tiene precisión aceptable.")
        print("   ⚠️ Usar como apoyo, no como única referencia.")
    else:
        print("   ❌ Se requieren más datos para mejorar predicciones.")
    
    print("\n" + "═"*70)

# ══════════════════════════════════════════════════════════════════════════════
# FUNCIÓN PRINCIPAL
# ══════════════════════════════════════════════════════════════════════════════
def main():
    print("\n🚀 Iniciando Análisis de Rentabilidad con Naive Bayes...")
    
    # 1. Obtener datos
    print("\n📥 Extrayendo datos de ventas...")
    df = obtener_datos_ventas()
    
    if df is None or df.empty:
        print("❌ No se pudieron obtener datos. Verifique la conexión.")
        return
    
    print(f"   ✅ {len(df)} registros de ventas obtenidos")
    
    # 2. Clasificar rentabilidad
    print("\n🏷️ Clasificando ventas por rentabilidad...")
    df, umbral = clasificar_rentabilidad(df)
    
    # 3. Entrenar modelo
    print("\n🧠 Entrenando modelo Naive Bayes...")
    resultados = entrenar_modelo_naive_bayes(df)
    print(f"   ✅ Modelo entrenado con precisión: {resultados['accuracy']:.1%}")
    
    # 4. Generar reportes
    print("\n📊 Generando dashboard ejecutivo...")
    imprimir_reporte_ceo(df, resultados, umbral)
    crear_dashboard_ceo(df, resultados, umbral)
    
    print("\n✅ Análisis completado exitosamente.")

# ══════════════════════════════════════════════════════════════════════════════
# EJECUCIÓN
# ══════════════════════════════════════════════════════════════════════════════
if __name__ == "__main__":
    main()
