"""
Módulo para manejar la conexión a SQL Server
"""
import pyodbc
import pandas as pd
from config import get_connection_string

def test_connection():
    """
    Prueba la conexión a la base de datos
    """
    try:
        conn_str = get_connection_string()
        conn = pyodbc.connect(conn_str)
        print("✓ Conexión exitosa a SQL Server")
        print(f"✓ Base de datos: {conn.getinfo(pyodbc.SQL_DATABASE_NAME)}")
        print(f"✓ Servidor: {conn.getinfo(pyodbc.SQL_SERVER_NAME)}")
        conn.close()
        return True
    except Exception as e:
        print(f"✗ Error de conexión: {e}")
        return False

def execute_query(query):
    """
    Ejecuta una consulta SQL y retorna los resultados como DataFrame
    
    Args:
        query (str): Consulta SQL a ejecutar
        
    Returns:
        pandas.DataFrame: Resultados de la consulta
    """
    try:
        conn_str = get_connection_string()
        conn = pyodbc.connect(conn_str)
        df = pd.read_sql(query, conn)
        conn.close()
        return df
    except Exception as e:
        print(f"Error al ejecutar consulta: {e}")
        return None

def get_table_list():
    """
    Obtiene la lista de todas las tablas en la base de datos
    """
    query = """
    SELECT 
        TABLE_SCHEMA,
        TABLE_NAME,
        TABLE_TYPE
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_TYPE = 'BASE TABLE'
    ORDER BY TABLE_SCHEMA, TABLE_NAME
    """
    return execute_query(query)

def get_table_info(table_name, schema='dbo'):
    """
    Obtiene información sobre las columnas de una tabla
    
    Args:
        table_name (str): Nombre de la tabla
        schema (str): Esquema de la tabla (default: 'dbo')
    """
    query = f"""
    SELECT 
        COLUMN_NAME,
        DATA_TYPE,
        CHARACTER_MAXIMUM_LENGTH,
        IS_NULLABLE
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = '{table_name}'
    AND TABLE_SCHEMA = '{schema}'
    ORDER BY ORDINAL_POSITION
    """
    return execute_query(query)

if __name__ == "__main__":
    print("=== Probando conexión a SQL Server ===\n")
    test_connection()
    
    print("\n=== Listando tablas disponibles ===\n")
    tables = get_table_list()
    if tables is not None:
        print(tables)
