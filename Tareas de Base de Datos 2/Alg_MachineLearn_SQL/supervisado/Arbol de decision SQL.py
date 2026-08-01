# Importar bibliotecas
import pandas as pd
import pyodbc
from sklearn.model_selection import train_test_split
from sklearn.tree import DecisionTreeClassifier, export_text
from sklearn.metrics import accuracy_score, confusion_matrix, classification_report
import matplotlib.pyplot as plt


#  Conexión a SQL Server

conn = pyodbc.connect(
    'DRIVER={ODBC Driver 17 for SQL Server};'
    'SERVER=DESKTOP-AN4UR5K;'
    'DATABASE=EmpleadoDB'
    'UID=sa;'
    'PWD=123;'
)

# Leer los datos desde la tabla
query = "SELECT Años_Experiencia, Nivel_Educativo, Edad, Abandono FROM Empleados"
df = pd.read_sql(query, conn)

# Cerrar la conexión
conn.close()


#  Preparar los datos

X = df[['Años_Experiencia', 'Nivel_Educativo', 'Edad']]
y = df['Abandono']

# Dividir en entrenamiento y prueba
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)


#  Crear y entrenar el modelo

modelo_arbol = DecisionTreeClassifier()
modelo_arbol.fit(X_train, y_train)

# Predicciones
predicciones = modelo_arbol.predict(X_test)


# Evaluar el modelo

accuracy = accuracy_score(y_test, predicciones)
conf_matrix = confusion_matrix(y_test, predicciones)
class_report = classification_report(y_test, predicciones)

print(f'Accuracy: {accuracy}')
print(f'Confusion Matrix:\n{conf_matrix}')
print(f'Classification Report:\n{class_report}')


#  Mostrar reglas del árbol

tree_rules = export_text(modelo_arbol, feature_names=list(X.columns))
print(f'\nÁrbol de Decisión:\n{tree_rules}')


#  Visualizar resultados

plt.scatter(X_test['Años_Experiencia'], y_test, color='black', label='Actual')
plt.scatter(X_test['Años_Experiencia'], predicciones, color='red', label='Predicción')
plt.title('Predicción de Abandono con Árbol de Decisión')
plt.xlabel('Años de Experiencia')
plt.ylabel('Abandono (0: No, 1: Sí)')
plt.legend()
plt.show()
