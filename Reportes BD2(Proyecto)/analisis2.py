import pandas as pd
import matplotlib.pyplot as plt
import pyodbc
import numpy as np
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score
import mplcursors

# =============================================
# CONFIGURACIÓN DE ESTILO
# =============================================
plt.style.use('seaborn-v0_8-whitegrid')
COLORES = {
    'curva': '#2E86AB',
    'activo': '#28A745',
    'inactivo': '#DC3545',
    'umbral': '#6C757D',
    'fondo_activo': '#D4EDDA',
    'fondo_inactivo': '#F8D7DA'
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
    p.nombre + ' ' + p.paterno as NombreCompleto,
    c.nombre as Cargo,
    DATEDIFF(YEAR, e.fecha_ingreso, GETDATE()) as Años_Experiencia, 
    e.nivel_educativo as Nivel_Educativo, 
    e.edad as Edad,
    e.salario as Salario,
    e.estado as Estado
FROM Empleado e
JOIN Persona p ON e.id_empleado = p.id_persona
JOIN Cargo c ON e.id_cargo = c.id_cargo
"""

df = pd.read_sql(query, conn)
conn.close()

if df.empty:
    print("No hay datos.")
    exit()

# =============================================
# 2. MODELO DE REGRESIÓN LOGÍSTICA
# =============================================
X = df[['Años_Experiencia', 'Nivel_Educativo', 'Edad', 'Salario']]
y = df['Estado']

X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

modelo = LogisticRegression(max_iter=1000)
modelo.fit(X_train, y_train)

# Obtener probabilidades y predicciones
probabilidades = modelo.predict_proba(X)[:, 1]
predicciones = modelo.predict(X)
accuracy = accuracy_score(y, predicciones)

# Calcular el score lineal (z = β₀ + β₁x₁ + β₂x₂ + ...)
# Esto nos da la posición en el eje X de la sigmoide
z_scores = modelo.decision_function(X)

# =============================================
# 3. GRÁFICA: CURVA SIGMOIDE CON DATOS
# =============================================
fig, ax = plt.subplots(figsize=(14, 8), facecolor='#FAFAFA')

# ─────────────────────────────────────────────
# A. CURVA SIGMOIDE TEÓRICA
# ─────────────────────────────────────────────
z_range = np.linspace(min(z_scores) - 2, max(z_scores) + 2, 300)
sigmoide = 1 / (1 + np.exp(-z_range))

ax.plot(z_range, sigmoide, color=COLORES['curva'], linewidth=3.5, 
        label='Función Sigmoide: P(y=1) = 1/(1+e⁻ᶻ)', zorder=2)

# Área bajo la curva
ax.fill_between(z_range, sigmoide, alpha=0.15, color=COLORES['curva'])

# ─────────────────────────────────────────────
# B. ZONAS DE CLASIFICACIÓN
# ─────────────────────────────────────────────
ax.axhline(y=0.5, color=COLORES['umbral'], linestyle='--', linewidth=2, 
           label='Umbral de decisión (0.5)', zorder=1)

# Fondo de zonas
ax.fill_between(z_range, 0.5, 1.05, alpha=0.08, color=COLORES['activo'])
ax.fill_between(z_range, -0.05, 0.5, alpha=0.08, color=COLORES['inactivo'])

# Etiquetas de zonas
ax.text(max(z_range) - 0.5, 0.92, 'ZONA ACTIVO', fontsize=11, 
        color=COLORES['activo'], fontweight='bold', ha='right',
        bbox=dict(boxstyle='round,pad=0.3', facecolor='white', alpha=0.8))
ax.text(max(z_range) - 0.5, 0.08, 'ZONA INACTIVO', fontsize=11, 
        color=COLORES['inactivo'], fontweight='bold', ha='right',
        bbox=dict(boxstyle='round,pad=0.3', facecolor='white', alpha=0.8))

# ─────────────────────────────────────────────
# C. PUNTOS DE DATOS (empleados)
# ─────────────────────────────────────────────
# Añadir jitter vertical para visualización
np.random.seed(42)
jitter = np.random.uniform(-0.03, 0.03, size=len(df))

# Separar por estado real y si la predicción fue correcta
for i in range(len(df)):
    estado_real = y.iloc[i]
    pred = predicciones[i]
    correcto = estado_real == pred
    
    if estado_real == 1:
        color = COLORES['activo']
        marker = 'o'
    else:
        color = COLORES['inactivo']
        marker = 's'
    
    # Borde diferente si predicción incorrecta
    edge_color = 'white' if correcto else 'black'
    edge_width = 1.5 if correcto else 3

    ax.scatter(z_scores[i], probabilidades[i] + jitter[i], 
               c=color, marker=marker, s=150, alpha=0.8,
               edgecolors=edge_color, linewidths=edge_width, zorder=3)

# ─────────────────────────────────────────────
# D. CONFIGURACIÓN DE EJES Y TÍTULO
# ─────────────────────────────────────────────
ax.set_xlabel('Puntuación Lineal (z = β₀ + β₁·Experiencia + β₂·Educación + β₃·Edad + β₄·Salario)', 
              fontsize=11, fontweight='bold', labelpad=10)
ax.set_ylabel('Probabilidad de estar Activo P(y=1)', 
              fontsize=11, fontweight='bold', labelpad=10)

ax.set_title('REGRESIÓN LOGÍSTICA: Predicción de Retención de Personal\n', 
             fontsize=16, fontweight='bold', color='#212529')

ax.set_ylim(-0.05, 1.05)
ax.set_xlim(min(z_range), max(z_range))

# Etiquetas del eje Y más claras
ax.set_yticks([0, 0.25, 0.5, 0.75, 1.0])
ax.set_yticklabels(['0%\n(Inactivo)', '25%', '50%\n(Umbral)', '75%', '100%\n(Activo)'])

# ─────────────────────────────────────────────
# E. LEYENDA
# ─────────────────────────────────────────────
from matplotlib.lines import Line2D

leyenda_elementos = [
    Line2D([0], [0], color=COLORES['curva'], linewidth=3, label='Curva Sigmoide'),
    Line2D([0], [0], color=COLORES['umbral'], linestyle='--', linewidth=2, label='Umbral (0.5)'),
    Line2D([0], [0], marker='o', color='w', markerfacecolor=COLORES['activo'], 
           markersize=12, label=f'Empleado Activo (n={(y==1).sum()})'),
    Line2D([0], [0], marker='s', color='w', markerfacecolor=COLORES['inactivo'], 
           markersize=12, label=f'Empleado Inactivo (n={(y==0).sum()})'),
    Line2D([0], [0], marker='o', color='w', markerfacecolor='gray', 
           markeredgecolor='black', markeredgewidth=2, markersize=12, 
           label='Predicción incorrecta')
]

ax.legend(handles=leyenda_elementos, loc='upper left', fontsize=10, 
          framealpha=0.95, fancybox=True, shadow=True)

# ─────────────────────────────────────────────
# F. CAJA DE INFORMACIÓN DEL MODELO
# ─────────────────────────────────────────────



# ─────────────────────────────────────────────
# G. INTERACTIVIDAD CON CURSOR
# ─────────────────────────────────────────────
# Crear scatter único para interactividad
scatter_interactivo = ax.scatter(z_scores, probabilidades + jitter, 
                                  s=150, alpha=0, zorder=4)  # Invisible pero interactivo

cursor = mplcursors.cursor(scatter_interactivo, hover=False)

@cursor.connect("add")
def mostrar_info(sel):
    idx = sel.index
    
    nombre = df.iloc[idx]['NombreCompleto']
    cargo = df.iloc[idx]['Cargo']
    exp = df.iloc[idx]['Años_Experiencia']
    edu = df.iloc[idx]['Nivel_Educativo']
    edad = df.iloc[idx]['Edad']
    salario = df.iloc[idx]['Salario']
    
    estado_real = "ACTIVO ✓" if y.iloc[idx] == 1 else "INACTIVO ✗"
    prediccion = "ACTIVO" if predicciones[idx] == 1 else "INACTIVO"
    prob = probabilidades[idx]
    z = z_scores[idx]
    
    correcto = y.iloc[idx] == predicciones[idx]
    resultado = "✓ Correcto" if correcto else "✗ Error"
    
    sel.annotation.set_text(
        f"┌{'─'*32}┐\n"
        f"│ {nombre[:30]:<30} │\n"
        f"├{'─'*32}┤\n"
        f"│ Cargo: {cargo:<23} │\n"
        f"│ Experiencia: {exp} años{' '*(14-len(str(exp)))} │\n"
        f"│ Nivel Educativo: {edu:<13} │\n"
        f"│ Edad: {edad} años{' '*(18-len(str(edad)))} │\n"
        f"│ Salario: Bs {salario:,.0f}{' '*(13-len(f'{salario:,.0f}'))} │\n"
        f"├{'─'*32}┤\n"
        f"│ Estado Real: {estado_real:<17} │\n"
        f"│ Predicción:  {prediccion:<17} │\n"
        f"│ Probabilidad: {prob:.1%}{' '*(15-len(f'{prob:.1%}'))} │\n"
        f"│ Score (z): {z:.2f}{' '*(18-len(f'{z:.2f}'))} │\n"
        f"├{'─'*32}┤\n"
        f"│ Resultado: {resultado:<19} │\n"
        f"└{'─'*32}┘"
    )
    
    # Color del borde según resultado
    color_borde = COLORES['activo'] if correcto else COLORES['inactivo']
    
    sel.annotation.set_fontfamily('monospace')
    sel.annotation.set_fontsize(9)
    sel.annotation.get_bbox_patch().set(
        facecolor='white', 
        alpha=0.98,
        edgecolor=color_borde,
        linewidth=2.5
    )

plt.tight_layout()
plt.show()

# =============================================
# RESUMEN EN CONSOLA
# =============================================
print("\n" + "="*50)
print("   REGRESIÓN LOGÍSTICA - RETENCIÓN DE PERSONAL")
print("="*50)
print(f"\n📊 Precisión del modelo: {accuracy:.1%}")
print(f"👥 Total empleados: {len(df)}")
print(f"   ├─ Activos: {(y==1).sum()}")
print(f"   └─ Inactivos: {(y==0).sum()}")
print(f"\n📈 Ecuación del modelo:")
print(f"   z = {modelo.intercept_[0]:.3f}", end="")
print(f" + {modelo.coef_[0][0]:.3f}·Exp", end="")
print(f" + {modelo.coef_[0][1]:.3f}·Edu", end="")
print(f" + {modelo.coef_[0][2]:.3f}·Edad", end="")
print(f" + {modelo.coef_[0][3]:.6f}·Salario")
print(f"\n   P(Activo) = 1 / (1 + e^(-z))")
print("="*50)
