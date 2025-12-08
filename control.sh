#!/bin/bash

# Colores para que se vea bonito en la terminal
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

if command -v docker-compose &> /dev/null; then
    DOCKER_COMPOSE="docker-compose"
else
    DOCKER_COMPOSE="docker compose"
fi

# Función para arreglar permisos
fix_permissions() {
    echo -e "${YELLOW}🔧 Verificando carpetas y permisos...${NC}"
    
    # 1. Crear carpetas si no existen
    mkdir -p ./odoo-data ./config ./addons ./db-data

    # 2. Crear archivo de configuracion si no existe (evita error de grep)
    if [ ! -f ./config/odoo.conf ]; then
        echo "   -> Creando odoo.conf vacío..."
        touch ./config/odoo.conf
    fi

    # 3. Asignar permisos (Requiere sudo)
    echo "   -> Asignando dueños (te pedirá contraseña sudo)..."
    
    sudo chown -R 101:101 ./odoo-data ./config ./addons
    sudo chown -R 999:999 ./db-data
    
    # Permisos de escritura para asegurar que no falle
    sudo chmod -R 755 ./odoo-data ./config ./addons
    sudo chmod -R 700 ./db-data
    
    echo -e "${GREEN}✅ Permisos corregidos.${NC}"
}

# Funcion para imprimir cabecera
print_header() {
    clear
    echo -e "${BLUE}=======================================${NC}"
    echo -e "${BLUE}      GESTOR DE ODOO CON DOCKER        ${NC}"
    echo -e "${BLUE}=======================================${NC}"
}

print_header

echo "1) 🚀 Arrancar todo (Start / Up)"
echo "2) 🛑 Detener todo (Stop / Down)"
echo "3) 🏗️  Reconstruir y Arrancar (Build + Up) -> USAR SI CAMBIASTE requirements.txt"
echo "4) 🔄 Reiniciar solo servicio Odoo (Reboot rápido)"
echo "5) 📜 Ver Logs en vivo"
echo "6) 🐚 Entrar a la terminal del contenedor (Shell)"
echo "7) 🔧 Solo arreglar permisos (sin arrancar)"
echo "0) Salir"
echo ""
read -p "Selecciona una opcion [0-6]: " opcion

case $opcion in
    1)
        fix_permissions
        echo -e "${GREEN}Levantando contenedores en segundo plano...${NC}"
        docker compose up -d
        echo -e "${GREEN}¡Listo! Odoo debería estar corriendo.${NC}"
        ;;
    2)
        echo -e "${RED}Deteniendo y eliminando contenedores...${NC}"
        docker compose down
        echo -e "${RED}Sistema detenido.${NC}"
        ;;
    3)
	fix_permissions
        echo -e "${YELLOW}Reconstruyendo imagen (esto puede tardar)...${NC}"
        docker compose up --build -d
        echo -e "${GREEN}¡Reconstruccion completa y sistema arriba!${NC}"
        ;;
    4)
        echo -e "${YELLOW}Reiniciando servicio 'web' (Odoo)...${NC}"
        docker compose restart web
        
        docker compose logs -f  web
        ;;
    5)
        echo -e "${BLUE}Mostrando logs (Presiona Ctrl + C para salir)...${NC}"
        docker compose logs -f
        ;;
    6)
        echo -e "${BLUE}Entrando al contenedor como usuario root...${NC}"
        docker compose exec -u root web bash
        ;;
    7)
	fix_permissions
        ;;
    0)
        echo "Saliendo..."
        exit 0
        ;;
    *)
        echo -e "${RED}Opcion no valida.${NC}"
        ;;
esac
