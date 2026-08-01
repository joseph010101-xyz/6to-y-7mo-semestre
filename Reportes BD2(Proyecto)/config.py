"""
Configuración de conexión a SQL Server
"""
import os
from dotenv import load_dotenv

# Cargar variables de entorno
load_dotenv()

# Configuración de la base de datos
DB_CONFIG = {
    'server': os.getenv('DB_SERVER', 'joseph'),
    'database': os.getenv('DB_DATABASE', 'ProyectaTiendaOpticaOficial'),
    'driver': os.getenv('DB_DRIVER', 'ODBC Driver 17 for SQL Server'),
    'user': os.getenv('DB_USER'),
    'password': os.getenv('DB_PASSWORD'),
    'trusted_connection': os.getenv('DB_TRUSTED_CONNECTION', 'no')
}

def get_connection_string():
    """
    Retorna el string de conexión para SQL Server
    """
    # Usar SQL Server Authentication si hay usuario y contraseña
    if DB_CONFIG['user'] and DB_CONFIG['password']:
        return (
            f"DRIVER={{{DB_CONFIG['driver']}}};"
            f"SERVER={DB_CONFIG['server']};"
            f"DATABASE={DB_CONFIG['database']};"
            f"UID={DB_CONFIG['user']};"
            f"PWD={DB_CONFIG['password']};"
        )
    # De lo contrario, usar Windows Authentication
    else:
        return (
            f"DRIVER={{{DB_CONFIG['driver']}}};"
            f"SERVER={DB_CONFIG['server']};"
            f"DATABASE={DB_CONFIG['database']};"
            f"Trusted_Connection={DB_CONFIG['trusted_connection']};"
        )
