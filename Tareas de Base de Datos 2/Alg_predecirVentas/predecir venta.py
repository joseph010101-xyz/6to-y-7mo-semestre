import pandas as pd
import matplotlib.pyplot as plt
import pyodbc
from prophet import Prophet

conexion = pyodbc.connect(
    'DRIVER={ODBC Driver 17 for SQL Server};'
    'SERVER=localhost;'
    'DATABASE=Ventas;'
    'Trusted_Connection=yes;'
)

# 2. Leer los datos desde la tabla ventas
query = "SELECT Fecha, Monto FROM ventas"
df = pd.read_sql(query, conexion)

# 3. Cerrar conexión
conexion.close()

# 4. Prophet necesita columnas llamadas 'ds' (fecha) y 'y' (valor a predecir)
df = df.rename(columns={'Fecha': 'ds', 'Monto': 'y'})

# 5. Crear y entrenar el modelo de predicción
modelo = Prophet()
modelo.fit(df)

# 6. Crear un dataframe con fechas futuras (12 meses en este caso)
futuro = modelo.make_future_dataframe(periods=12, freq='MS')

# 7. Obtener predicciones
resultado = modelo.predict(futuro)

# 8. Mostrar las predicciones futuras
predicciones = resultado[['ds', 'yhat']].tail(12)
print("\nPredicción de ventas para los próximos 12 meses:\n")
print(predicciones)

# 9. Graficar resultados (históricos + futuros)
modelo.plot(resultado)
plt.title('Predicción de Ventas por Mes')
plt.xlabel('Fecha')
plt.ylabel('Monto de Ventas')
plt.tight_layout()
plt.show()
