import pandas as pd
import matplotlib.pyplot as plt
import pyodbc
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LinearRegression
from sklearn.metrics import mean_squared_error
import mplcursors
import numpy as np

# 1. Conexión
try:
    conexion = pyodbc.connect(
        'DRIVER={ODBC Driver 17 for SQL Server};'
        'SERVER=JOSEPH;'
        'DATABASE=ProyectoTiendaOpticaOficial;'
        'Trusted_Connection=yes;'
    )
except Exception as e:
    print(f"Error de conexión: {e}")
    exit()

# 2. Leer datos (AHORA USAMOS TUS NUEVAS COLUMNAS REALES)
# Ya no usamos id_cargo como sustituto, usamos 'nivel_educativo' y 'edad' reales.
query = """
SELECT 
    p.nombre + ' ' + p.paterno as NombreCompleto,
    c.nombre as Cargo,
    DATEDIFF(YEAR, e.fecha_ingreso, GETDATE()) as Años_Experiencia, 
    e.nivel_educativo as Nivel_Educativo, 
    e.edad as Edad,
    e.salario as Salario 
FROM Empleado e
JOIN Persona p ON e.id_empleado = p.id_persona
JOIN Cargo c ON e.id_cargo = c.id_cargo
"""

df = pd.read_sql(query, conexion)
conexion.close()

if df.empty:
    print("La tabla está vacía.")
else:
    # 3. Definir Variables (Exactamente como tu docente)
    # X = Las 3 variables que determinan el sueldo
    X = df[['Años_Experiencia', 'Nivel_Educativo', 'Edad']]
    y = df['Salario']

    # 4. Entrenar
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)
    modelo = LinearRegression()
    modelo.fit(X_train, y_train)

    # Predecir para TODOS
    df['Prediccion_IA'] = modelo.predict(X)
    
    # Calcular error (opcional, para ver precisión)
    mse = mean_squared_error(y_test, modelo.predict(X_test))
    print(f"Margen de Error (MSE): {mse:.2f}")

    # --- VISUALIZACIÓN ---
    # Usamos Jittering (ruido visual) para que los puntos no se encimen
    ruido = np.random.uniform(-0.1, 0.1, size=len(df))
    df['Exp_Visual'] = df['Años_Experiencia'] + ruido

    plt.figure(figsize=(12, 7))

    # Puntos Reales (Negros)
    scatter_real = plt.scatter(
        df['Exp_Visual'], df['Salario'], 
        color='black', s=100, marker='o', label='Sueldo Real', alpha=0.7
    )
    
    # Puntos Predicción (Rojos)
    scatter_pred = plt.scatter(
        df['Exp_Visual'], df['Prediccion_IA'], 
        color='red', s=100, marker='o', label='Sueldo Ideal (IA)'
    )

    plt.title('Predicción Salarial Multivariable (Experiencia + Nivel Educativo + Edad)')
    plt.xlabel('Años de Experiencia')
    plt.ylabel('Salario (Bs)')
    plt.legend()
    plt.grid(True, linestyle='--', alpha=0.5)

    # Cursor Interactivo
    cursor = mplcursors.cursor([scatter_real, scatter_pred], hover=True)

    @cursor.connect("add")
    def on_add(sel):
        index = sel.index
        # Datos extraídos del DataFrame
        nombre = df.iloc[index]['NombreCompleto']
        cargo = df.iloc[index]['Cargo']
        edu = df.iloc[index]['Nivel_Educativo']
        edad = df.iloc[index]['Edad']
        exp = df.iloc[index]['Años_Experiencia']
        salario_real = df.iloc[index]['Salario']
        salario_ideal = df.iloc[index]['Prediccion_IA']
        
        tipo = "REALIDAD" if sel.artist == scatter_real else "PREDICCIÓN IA"
        color_texto = "black" if sel.artist == scatter_real else "red"
        monto = salario_real if sel.artist == scatter_real else salario_ideal

        sel.annotation.set_text(
            f"{tipo}\n"
            f"{nombre} ({cargo})\n"
            f"Edad: {edad} años | Edu: Nivel {edu}\n"
            f"Exp: {exp} años\n"
            f"Sueldo: {monto:.0f} Bs"
        )
        sel.annotation.get_bbox_patch().set(fc="white", alpha=0.95, edgecolor=color_texto)
        sel.annotation.set_color(color_texto)

    plt.show()