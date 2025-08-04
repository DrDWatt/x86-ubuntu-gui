#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🐳 Docker Setup Management${NC}"
echo -e "${BLUE}=========================${NC}"

show_menu() {
    echo -e "\n${YELLOW}Available Commands:${NC}"
    echo "1. Start local Docker registry"
    echo "2. Stop local Docker registry"
    echo "3. Pull and push images to local registry"
    echo "4. Start all services stack"
    echo "5. Stop all services stack"
    echo "6. Show registry status"
    echo "7. List images in local registry"
    echo "8. Show service URLs"
    echo "9. Clean up everything"
    echo "0. Exit"
    echo ""
}

start_registry() {
    echo -e "${BLUE}🏗️  Starting local Docker registry...${NC}"
    docker-compose -f docker-registry.yml up -d
    echo -e "${GREEN}✅ Registry started!${NC}"
    echo -e "  • Registry: http://localhost:5001"
    echo -e "  • Registry UI: http://localhost:8080"
}

stop_registry() {
    echo -e "${BLUE}🛑 Stopping local Docker registry...${NC}"
    docker-compose -f docker-registry.yml down
    echo -e "${GREEN}✅ Registry stopped!${NC}"
}

pull_images() {
    echo -e "${BLUE}📥 Pulling and pushing images...${NC}"
    ./pull-images-simple.sh
}

start_services() {
    echo -e "${BLUE}🚀 Starting services stack...${NC}"
    docker-compose -f services-stack.yml up -d
    echo -e "${GREEN}✅ Services started!${NC}"
    show_service_urls
}

stop_services() {
    echo -e "${BLUE}🛑 Stopping services stack...${NC}"
    docker-compose -f services-stack.yml down
    echo -e "${GREEN}✅ Services stopped!${NC}"
}

show_registry_status() {
    echo -e "${BLUE}📊 Registry Status:${NC}"
    docker-compose -f docker-registry.yml ps
}

list_registry_images() {
    echo -e "${BLUE}📋 Images in local registry:${NC}"
    curl -s http://localhost:5001/v2/_catalog | jq -r '.repositories[]' 2>/dev/null || \
    curl -s http://localhost:5001/v2/_catalog
}

show_service_urls() {
    echo -e "\n${BLUE}🌐 Service URLs:${NC}"
    echo -e "  • Registry UI:     http://localhost:8080"
    echo -e "  • Kafka:           localhost:9092"
    echo -e "  • MongoDB:         localhost:27017"
    echo -e "  • Neo4j Browser:   http://localhost:7474"
    echo -e "  • Nexus:           http://localhost:8081"
    echo -e "  • Nginx:           http://localhost:8090"
    echo -e "  • Apollo Gateway:  http://localhost:4000"
    echo -e "\n${YELLOW}Default Credentials:${NC}"
    echo -e "  • MongoDB: admin/password123"
    echo -e "  • Neo4j: neo4j/password123"
    echo -e "  • Nexus: admin/admin123"
}

cleanup_all() {
    echo -e "${RED}🧹 Cleaning up everything...${NC}"
    docker-compose -f services-stack.yml down -v
    docker-compose -f docker-registry.yml down -v
    echo -e "${GREEN}✅ Cleanup complete!${NC}"
}

# Main menu loop
while true; do
    show_menu
    read -p "Enter your choice (0-9): " choice
    
    case $choice in
        1) start_registry ;;
        2) stop_registry ;;
        3) pull_images ;;
        4) start_services ;;
        5) stop_services ;;
        6) show_registry_status ;;
        7) list_registry_images ;;
        8) show_service_urls ;;
        9) cleanup_all ;;
        0) echo -e "${GREEN}👋 Goodbye!${NC}"; exit 0 ;;
        *) echo -e "${RED}❌ Invalid choice. Please try again.${NC}" ;;
    esac
    
    echo -e "\n${BLUE}Press Enter to continue...${NC}"
    read
done
