# Importar bibliotecas
import pandas as pd
import pyodbc
import sys
import os
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score, confusion_matrix, classification_report
import matplotlib.pyplot as plt

# Agregar carpeta padre al path para importar config
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from config import get_connection_string


# Conexión a SQL Server

conn = pyodbc.connect(get_connection_string())

# Leer los datos desde la tabla (incluyendo nombre y cargo)
query = """
SELECT 
    p.nombre + ' ' + p.paterno AS Nombre,
    c.nombre AS Cargo,
    DATEDIFF(YEAR, e.fecha_ingreso, GETDATE()) AS Anios_Experiencia,
    e.id_cargo AS Nivel_Cargo,
    e.salario AS Salario,
    CASE WHEN e.estado = 0 THEN 1 ELSE 0 END AS Abandono
FROM Empleado e
INNER JOIN Persona p ON e.id_empleado = p.id_persona
INNER JOIN Cargo c ON e.id_cargo = c.id_cargo
"""
df = pd.read_sql(query, conn)

# Cerrar la conexión
conn.close()


# Preparar los datos

X = df[['Anios_Experiencia', 'Nivel_Cargo', 'Salario']]
y = df['Abandono']

# Dividir en conjunto de entrenamiento y prueba (guardando índices para nombres)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.8, random_state=42)

# Obtener nombres y cargos de los empleados en el conjunto de prueba
df_test = df.loc[X_test.index]


# Crear y entrenar modelo

modelo_logistico = LogisticRegression()
modelo_logistico.fit(X_train, y_train)

# Predicciones
predicciones = modelo_logistico.predict(X_test)

# Evaluar el modelo

accuracy = accuracy_score(y_test, predicciones)
conf_matrix = confusion_matrix(y_test, predicciones)
class_report = classification_report(y_test, predicciones)

print(f'Accuracy: {accuracy}')
print(f'Confusion Matrix:\n{conf_matrix}')
print(f'Classification Report:\n{class_report}')

# Mostrar detalle de cada empleado evaluado
print("\n" + "="*60)
print("DETALLE DE PREDICCIONES POR EMPLEADO")
print("="*60)
for i, (idx, row) in enumerate(df_test.iterrows()):
    real = y_test.loc[idx]
    pred = predicciones[i]
    estado_real = "Abandonó" if real == 1 else "Activo"
    estado_pred = "Abandonará" if pred == 1 else "Se quedará"
    acierto = "✓" if real == pred else "✗"
    print(f"{acierto} {row['Nombre']} ({row['Cargo']}) - {row['Anios_Experiencia']} años exp.")
    print(f"   Real: {estado_real} | Predicción: {estado_pred}")


# Visualizar resultados

fig, ax = plt.subplots(figsize=(12, 7))

# Separar puntos ligeramente para que no se superpongan
offset = 0.05

# Graficar cada empleado
for i, (idx, row) in enumerate(df_test.iterrows()):
    real = y_test.loc[idx]
    pred = predicciones[i]
    x_val = row['Anios_Experiencia']
    
    # Punto actual (real)
    ax.scatter(x_val - offset, real, color='black', s=150, zorder=5)
    # Punto predicción
    ax.scatter(x_val + offset, pred, color='red', s=150, marker='x', zorder=5)
    
    # Etiqueta con nombre y cargo
    etiqueta = f"{row['Nombre']}\n({row['Cargo']})"
    ax.annotate(etiqueta, (x_val, real + 0.08), fontsize=8, ha='center', 
                bbox=dict(boxstyle='round,pad=0.3', facecolor='lightyellow', alpha=0.7))

# Leyenda personalizada
ax.scatter([], [], color='black', s=150, label='Estado Real')
ax.scatter([], [], color='red', s=150, marker='x', label='Predicción del Modelo')

ax.set_title('Predicción de Abandono con Regresión Logística', fontsize=14, fontweight='bold')
ax.set_xlabel('Años de Experiencia', fontsize=11)
ax.set_ylabel('Abandono (0: No, 1: Sí)', fontsize=11)
ax.set_yticks([0, 1])
ax.set_yticklabels(['No Abandona', 'Abandona'])
ax.legend(loc='upper right')
ax.grid(True, alpha=0.3)

plt.tight_layout()
plt.show()
