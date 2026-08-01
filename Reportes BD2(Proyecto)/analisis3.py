import pandas as pd
import pyodbc
import matplotlib.pyplot as plt
import numpy as np
from sklearn.model_selection import train_test_split
from sklearn.tree import DecisionTreeClassifier, plot_tree
from sklearn.metrics import accuracy_score
import mplcursors

# =============================================
# CONFIGURACIÓN DE ESTILO
# =============================================
plt.style.use('seaborn-v0_8-whitegrid')
COLORES = {
    'exito': '#28A745',
    'fracaso': '#DC3545',
    'nodo': '#2E86AB',
    'fondo': '#F8F9FA',
    'texto': '#212529'
}

# =============================================
# 1. CONEXIÓN Y DATOS
# =============================================
try:
    conn = pyodbc.connect(
        'DRIVER={ODBC Driver 17 for SQL Server};'
        'SERVER=JOSEPH;'
        'DATABASE=ProyectoTiendaOpticaOficial;'
        'Trusted_Connection=yes;'
    )
except Exception as e:
    print(f"Error de conexión: {e}")
    exit()

query = """
SELECT 
    p.id_producto,
    p.nombre,
    p.precio_compra,
    m.nombre as Marca,
    p.id_marca,
    po.nombre as Publico,
    p.id_publico,
    ISNULL(SUM(dv.cantidad), 0) as Cantidad_Vendida
FROM ProductoLente p
LEFT JOIN DetalleVenta dv ON p.id_producto = dv.id_producto
LEFT JOIN Marca m ON p.id_marca = m.id_marca
LEFT JOIN PublicoObjetivo po ON p.id_publico = po.id_publico
GROUP BY p.id_producto, p.nombre, p.precio_compra, m.nombre, p.id_marca, po.nombre, p.id_publico
"""

df = pd.read_sql(query, conn)
conn.close()

if df.empty:
    print("No hay datos.")
    exit()

# =============================================
# 2. PREPARACIÓN Y MODELO
# =============================================
UMBRAL_EXITO = 300
df['Es_Exito'] = (df['Cantidad_Vendida'] > UMBRAL_EXITO).astype(int)

X = df[['precio_compra', 'id_marca', 'id_publico']]
y = df['Es_Exito']

X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

modelo = DecisionTreeClassifier(max_depth=3, random_state=42, min_samples_leaf=2)
modelo.fit(X_train, y_train)

df['Prediccion'] = modelo.predict(X)
accuracy = accuracy_score(y, df['Prediccion'])

df['Nodo_Hoja'] = modelo.apply(X)

# =============================================
# 3. GRÁFICA: ÁRBOL DE DECISIÓN (MEJORADA)
# =============================================
# Figura más grande para evitar superposición
fig, ax = plt.subplots(figsize=(22, 14), facecolor=COLORES['fondo'])

# Dibujar el árbol
plot_tree(
    modelo,
    feature_names=['Precio Compra', 'ID Marca', 'ID Público'],
    class_names=['FRACASO', 'ÉXITO'],
    filled=True,
    rounded=True,
    fontsize=9,
    ax=ax,
    proportion=True,
    impurity=True,
    node_ids=True
)

# ─────────────────────────────────────────────
# TRADUCIR TEXTOS DE NODOS A ESPAÑOL
# ─────────────────────────────────────────────
for texto in ax.texts:
    contenido = texto.get_text()
    # Traducir términos técnicos
    contenido = contenido.replace('node #', 'Nodo #')
    contenido = contenido.replace('gini = ', 'Impureza = ')
    contenido = contenido.replace('samples = ', 'Muestras = ')
    contenido = contenido.replace('value = ', 'Proporción = ')
    contenido = contenido.replace('class = ', 'Clase = ')
    contenido = contenido.replace('FRACASO', 'FRACASO')
    contenido = contenido.replace('ÉXITO', 'ÉXITO')
    texto.set_text(contenido)

# Traducir "True" y "False" en las flechas
for child in ax.get_children():
    if hasattr(child, 'get_text'):
        texto = child.get_text()
        if texto == 'True':
            child.set_text('Sí')
        elif texto == 'False':
            child.set_text('No')

# ─────────────────────────────────────────────
# TÍTULO PRINCIPAL (con más espacio arriba)
# ─────────────────────────────────────────────
fig.suptitle(
    'ÁRBOL DE DECISIÓN: Predicción de Éxito de Productos',
    fontsize=20, fontweight='bold', color=COLORES['texto'], y=0.95
)

# Subtítulo
subtitulo = (
    f'Criterio de Éxito: Ventas > {UMBRAL_EXITO} unidades  |  '
    f'Precisión del Modelo: {accuracy:.1%}  |  '
    f'Productos Analizados: {len(df)}  |  '
    f'Profundidad: {modelo.get_depth()} niveles'
)
ax.text(0.5, 1.08, subtitulo, transform=ax.transAxes, fontsize=12,
        ha='center', color=COLORES['texto'], style='italic')

# ─────────────────────────────────────────────
# CAJA DE RESUMEN DEL MODELO (Izquierda - más abajo)
# ─────────────────────────────────────────────
exitosos = (df['Es_Exito'] == 1).sum()
fracasos = (df['Es_Exito'] == 0).sum()
pred_correctas = (df['Es_Exito'] == df['Prediccion']).sum()

# Obtener reglas principales
tree = modelo.tree_
feature_names_reglas = ['Precio Compra', 'ID Marca', 'ID Público']

def obtener_reglas_importantes():
    reglas = []
    for node_id in range(tree.node_count):
        if tree.feature[node_id] != -2:
            feature = feature_names_reglas[tree.feature[node_id]]
            threshold = tree.threshold[node_id]
            reglas.append(f"• Si {feature} ≤ {threshold:.1f}")
    return reglas[:3]

reglas = obtener_reglas_importantes()

info_texto = (
    f"━━━ RESUMEN DEL MODELO ━━━\n\n"
    f"📊 Datos Reales:\n"
    f"   • Productos exitosos: {exitosos}\n"
    f"   • Productos fracaso: {fracasos}\n\n"
    f"🎯 Rendimiento:\n"
    f"   • Correctas: {pred_correctas}/{len(df)}\n"
    f"   • Precisión: {accuracy:.1%}\n\n"
    f"🌳 Reglas Principales:\n"
    f"   {reglas[0] if len(reglas) > 0 else ''}\n"
    f"   {reglas[1] if len(reglas) > 1 else ''}"
)

ax.text(0.01, 0.75, info_texto, transform=ax.transAxes, fontsize=9,
        verticalalignment='top', fontfamily='monospace',
        bbox=dict(boxstyle='round,pad=0.5', facecolor='white',
                  edgecolor=COLORES['nodo'], alpha=0.95, linewidth=2))

# ─────────────────────────────────────────────
# CAJA DE HALLAZGOS CLAVE (Derecha - más abajo)
# ─────────────────────────────────────────────
producto_mas_vendido = df.loc[df['Cantidad_Vendida'].idxmax()]
producto_menos_vendido = df.loc[df['Cantidad_Vendida'].idxmin()]
promedio_ventas_exito = df[df['Es_Exito'] == 1]['Cantidad_Vendida'].mean() if exitosos > 0 else 0
promedio_ventas_fracaso = df[df['Es_Exito'] == 0]['Cantidad_Vendida'].mean() if fracasos > 0 else 0
precio_promedio_exito = df[df['Es_Exito'] == 1]['precio_compra'].mean() if exitosos > 0 else 0
precio_promedio_fracaso = df[df['Es_Exito'] == 0]['precio_compra'].mean() if fracasos > 0 else 0

# Obtener la característica más importante
importancias = modelo.feature_importances_
nombres_caracteristicas = ['Precio', 'Marca', 'Público']
idx_max = importancias.argmax()
caracteristica_principal = nombres_caracteristicas[idx_max]

leyenda_texto = (
    f"━━━ HALLAZGOS CLAVE ━━━\n\n"
    f"🏆 Producto estrella:\n"
    f"   {producto_mas_vendido['nombre'][:22]}\n"
    f"   ({producto_mas_vendido['Cantidad_Vendida']:,.0f} ventas)\n\n"
    f"⚠ Menos ventas:\n"
    f"   {producto_menos_vendido['nombre'][:22]}\n"
    f"   ({producto_menos_vendido['Cantidad_Vendida']:,.0f} ventas)\n\n"
    f"━━━ PATRONES ━━━\n\n"
    f"📊 Factor clave:\n"
    f"   → {caracteristica_principal} ({importancias[idx_max]:.0%})\n\n"
    f"💰 Precio promedio:\n"
    f"   • Exitosos: Bs {precio_promedio_exito:,.0f}\n"
    f"   • Fracasos: Bs {precio_promedio_fracaso:,.0f}\n\n"
    f"📦 Ventas promedio:\n"
    f"   • Exitosos: {promedio_ventas_exito:,.0f} u.\n"
    f"   • Fracasos: {promedio_ventas_fracaso:,.0f} u."
)

ax.text(0.99, 0.75, leyenda_texto, transform=ax.transAxes, fontsize=9,
        verticalalignment='top', horizontalalignment='right', fontfamily='monospace',
        bbox=dict(boxstyle='round,pad=0.5', facecolor='white',
                  edgecolor=COLORES['nodo'], alpha=0.95, linewidth=2))

# ─────────────────────────────────────────────
# TABLA DE PRODUCTOS POR HOJA (Inferior izquierda)
# ─────────────────────────────────────────────
hojas_info = df.groupby('Nodo_Hoja').agg({
    'nombre': 'count',
    'Cantidad_Vendida': 'mean',
    'Es_Exito': 'mean',
    'precio_compra': 'mean'
}).round(1)

tabla_texto = "━━━ PRODUCTOS POR NODO ━━━\n\n"
tabla_texto += f"{'Nodo':<6}{'Cant.':<6}{'Vtas':<8}{'Éxito':<8}\n"
tabla_texto += "─" * 28 + "\n"

for nodo, row in hojas_info.iterrows():
    tabla_texto += f"{nodo:<6}{int(row['nombre']):<6}{row['Cantidad_Vendida']:<8.0f}{row['Es_Exito']*100:<6.0f}%\n"

ax.text(0.01, 0.25, tabla_texto, transform=ax.transAxes, fontsize=8,
        verticalalignment='top', fontfamily='monospace',
        bbox=dict(boxstyle='round,pad=0.5', facecolor='white',
                  edgecolor=COLORES['texto'], alpha=0.95, linewidth=1))

# ─────────────────────────────────────────────
# LEYENDA DE COLORES DE NODOS (Inferior derecha)
# ─────────────────────────────────────────────
leyenda_nodos = (
    "━━━ COLORES DEL ÁRBOL ━━━\n\n"
    "🟧 Naranja → Mayoría FRACASO\n"
    "🟦 Azul → Mayoría ÉXITO\n"
    "⬜ Claro → Clase mixta"
)

ax.text(0.99, 0.18, leyenda_nodos, transform=ax.transAxes, fontsize=8,
        verticalalignment='top', horizontalalignment='right', fontfamily='monospace',
        bbox=dict(boxstyle='round,pad=0.5', facecolor='white',
                  edgecolor=COLORES['texto'], alpha=0.95, linewidth=1))

# ─────────────────────────────────────────────
# PUNTOS INTERACTIVOS DE PRODUCTOS (Abajo)
# ─────────────────────────────────────────────
ax_productos = fig.add_axes([0.25, 0.02, 0.5, 0.08], facecolor=COLORES['fondo'])
ax_productos.set_xlim(0, len(df) + 1)
ax_productos.set_ylim(0, 1)
ax_productos.axis('off')
ax_productos.set_title('📦 Pasa el cursor sobre los puntos para ver detalles', 
                       fontsize=9, style='italic', pad=3)

colores_puntos = [COLORES['exito'] if e == 1 else COLORES['fracaso'] for e in df['Es_Exito']]

scatter = ax_productos.scatter(
    range(1, len(df) + 1),
    [0.5] * len(df),
    c=colores_puntos,
    s=180,
    alpha=0.8,
    edgecolors='white',
    linewidths=2,
    zorder=3
)

# Marcar predicciones incorrectas
for i, (real, pred) in enumerate(zip(df['Es_Exito'], df['Prediccion'])):
    if real != pred:
        ax_productos.scatter(i + 1, 0.5, marker='x', c='black', s=80, linewidths=2, zorder=4)

# ─────────────────────────────────────────────
# CURSOR INTERACTIVO
# ─────────────────────────────────────────────
cursor = mplcursors.cursor(scatter, hover=True)

@cursor.connect("add")
def mostrar_info(sel):
    idx = sel.index
    
    nombre = df.iloc[idx]['nombre']
    marca = df.iloc[idx]['Marca']
    publico = df.iloc[idx]['Publico']
    precio = df.iloc[idx]['precio_compra']
    ventas = df.iloc[idx]['Cantidad_Vendida']
    nodo = df.iloc[idx]['Nodo_Hoja']
    
    real = "ÉXITO ✓" if df.iloc[idx]['Es_Exito'] == 1 else "FRACASO ✗"
    pred = "ÉXITO" if df.iloc[idx]['Prediccion'] == 1 else "FRACASO"
    
    correcto = df.iloc[idx]['Es_Exito'] == df.iloc[idx]['Prediccion']
    resultado = "✓ Correcto" if correcto else "✗ Incorrecto"
    
    sel.annotation.set_text(
        f"┌{'─'*32}┐\n"
        f"│ {nombre[:30]:<30} │\n"
        f"├{'─'*32}┤\n"
        f"│ Marca: {marca:<23} │\n"
        f"│ Público: {publico:<21} │\n"
        f"│ Precio: Bs {precio:,.0f}{' '*(18-len(f'{precio:,.0f}'))} │\n"
        f"│ Ventas: {ventas:,} unid.{' '*(14-len(f'{ventas:,}'))} │\n"
        f"├{'─'*32}┤\n"
        f"│ Real: {real:<24} │\n"
        f"│ Predicción: {pred:<18} │\n"
        f"│ {resultado:<30} │\n"
        f"└{'─'*32}┘"
    )
    
    color_borde = COLORES['exito'] if correcto else COLORES['fracaso']
    
    sel.annotation.set_fontfamily('monospace')
    sel.annotation.set_fontsize(9)
    sel.annotation.get_bbox_patch().set(
        facecolor='white',
        alpha=0.98,
        edgecolor=color_borde,
        linewidth=2.5
    )

# Ajustar márgenes
plt.subplots_adjust(top=0.90, bottom=0.12, left=0.08, right=0.92)

plt.show()

# =============================================
# RESUMEN EN CONSOLA
# =============================================
print("\n" + "="*55)
print("   ÁRBOL DE DECISIÓN - PREDICCIÓN DE ÉXITO")
print("="*55)
print(f"\n🎯 Precisión: {accuracy:.1%}")
print(f"📦 Total productos: {len(df)}")
print(f"   ├─ Exitosos: {exitosos}")
print(f"   └─ Fracasos: {fracasos}")
print(f"\n🏆 Estrella: {producto_mas_vendido['nombre']}")
print(f"📊 Factor clave: {caracteristica_principal} ({importancias[idx_max]:.0%})")
print("="*55)