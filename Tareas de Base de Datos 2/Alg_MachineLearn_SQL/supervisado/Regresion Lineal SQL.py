# Importar las bibliotecas necesarias
import pandas as pd
import matplotlib.pyplot as plt
import pyodbc
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LinearRegression
from sklearn.metrics import mean_squared_error

# Conexión a SQL Server (ajusta los valores a tu servidor)
conexion = pyodbc.connect(
    'DRIVER={ODBC Driver 17 for SQL Server};'
    'SERVER=EDWIN-PC;'
    'DATABASE=EmpleadoDB;'
    'UID=sa;'
    'PWD=123;'
)

# Leer los datos desde la tabla Empleado
query = "SELECT Años_Experiencia, Nivel_Educativo, Edad, Salario FROM Empleados"
df = pd.read_sql(query, conexion)

# Cerrar la conexión
conexion.close()

# Dividir los datos en variables independientes (X) y variable dependiente (y)
X = df[['Años_Experiencia', 'Nivel_Educativo', 'Edad']]
y = df['Salario']

# Dividir en conjunto de entrenamiento y prueba
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

# Crear y entrenar el modelo
modelo = LinearRegression()
modelo.fit(X_train, y_train)

# Realizar predicciones
predicciones = modelo.predict(X_test)

# Calcular el error cuadrático medio
mse = mean_squared_error(y_test, predicciones)
print(f'Mean Squared Error: {mse:.2f}')

# Visualizar las predicciones frente a los valores reales (solo respecto a Años_Experiencia)
plt.scatter(X_test['Años_Experiencia'], y_test, color='black', label='Actual')
plt.scatter(X_test['Años_Experiencia'], predicciones, color='red', label='Predicción')
plt.title('Predicción de Salarios con Regresión Lineal')
plt.xlabel('Años de Experiencia')
plt.ylabel('Salario')
plt.legend()
plt.show()

