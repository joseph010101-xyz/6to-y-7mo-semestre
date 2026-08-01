# Importar bibliotecas
import pandas as pd
import pyodbc
import matplotlib.pyplot as plt
from sklearn.cluster import KMeans
from sklearn.preprocessing import StandardScaler


# Conexión a SQL Server

conn = pyodbc.connect(
    'DRIVER={ODBC Driver 17 for SQL Server};'
    'SERVER=EDWIN-PC;'
    'DATABASE=Empleado;'
    'UID=sa;'
    'PWD=123;'
)

# Leer los datos desde la tabla
query = "SELECT Años_Experiencia, Nivel_Educativo, Edad FROM Empleados"
df = pd.read_sql(query, conn)

# Cerrar la conexión
conn.close()


#  Estandarizar los datos

scaler = StandardScaler()
X_scaled = scaler.fit_transform(df)


#  Aplicar K-means

kmeans = KMeans(n_clusters=3, random_state=42)
df['Cluster'] = kmeans.fit_predict(X_scaled)


#  Visualizar los resultados

fig, axs = plt.subplots(1, 3, figsize=(15, 5))

# Años_Experiencia vs Nivel_Educativo
axs[0].scatter(df['Años_Experiencia'], df['Nivel_Educativo'], c=df['Cluster'], cmap='viridis', edgecolor='k', s=50)
axs[0].set_title('Años_Experiencia vs. Nivel_Educativo')
axs[0].set_xlabel('Años_Experiencia')
axs[0].set_ylabel('Nivel_Educativo')

# Años_Experiencia vs Edad
axs[1].scatter(df['Años_Experiencia'], df['Edad'], c=df['Cluster'], cmap='viridis', edgecolor='k', s=50)
axs[1].set_title('Años_Experiencia vs. Edad')
axs[1].set_xlabel('Años_Experiencia')
axs[1].set_ylabel('Edad')

# Nivel_Educativo vs Edad
axs[2].scatter(df['Nivel_Educativo'], df['Edad'], c=df['Cluster'], cmap='viridis', edgecolor='k', s=50)
axs[2].set_title('Nivel_Educativo vs. Edad')
axs[2].set_xlabel('Nivel_Educativo')
axs[2].set_ylabel('Edad')

plt.tight_layout()
plt.show()
