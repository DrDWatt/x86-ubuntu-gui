#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Local registry URL
REGISTRY_URL="localhost:5001"

echo -e "${BLUE}🐳 Docker Image Management Script${NC}"
echo -e "${BLUE}=================================${NC}"

# Function to pull and push image to local registry
pull_and_push() {
    local image=$1
    local tag=${2:-latest}
    local full_image="${image}:${tag}"
    local local_image="${REGISTRY_URL}/${image}:${tag}"
    
    echo -e "\n${YELLOW}📥 Processing: ${full_image}${NC}"
    
    # Pull from Docker Hub
    echo -e "${BLUE}Pulling ${full_image}...${NC}"
    if docker pull "${full_image}"; then
        echo -e "${GREEN}✅ Successfully pulled ${full_image}${NC}"
        
        # Tag for local registry
        echo -e "${BLUE}Tagging for local registry...${NC}"
        docker tag "${full_image}" "${local_image}"
        
        # Push to local registry
        echo -e "${BLUE}Pushing to local registry...${NC}"
        if docker push "${local_image}"; then
            echo -e "${GREEN}✅ Successfully pushed ${local_image}${NC}"
        else
            echo -e "${RED}❌ Failed to push ${local_image}${NC}"
        fi
    else
        echo -e "${RED}❌ Failed to pull ${full_image}${NC}"
    fi
}

# Start local registry if not running
echo -e "\n${BLUE}🏗️  Starting local Docker registry...${NC}"
docker-compose -f docker-registry.yml up -d

# Wait for registry to be ready
echo -e "${BLUE}⏳ Waiting for registry to be ready...${NC}"
sleep 10

# Define images to pull
declare -A IMAGES=(
    # Apollo GraphQL
    ["apollographql/apollo-gateway"]="latest"
    ["apollographql/apollo-studio"]="latest"
    
    # Kafka and Zookeeper (Confluent Platform)
    ["confluentinc/cp-kafka"]="latest"
    ["confluentinc/cp-zookeeper"]="latest"
    
    # Databases
    ["mongo"]="latest"
    ["neo4j"]="latest"
    
    # Repository Manager
    ["sonatype/nexus3"]="latest"
    
    # Web Server
    ["nginx"]="latest"
    
    # Additional useful images
    ["confluentinc/cp-schema-registry"]="latest"
    ["confluentinc/cp-kafka-connect"]="latest"
    ["confluentinc/cp-ksqldb-server"]="latest"
    ["apollographql/federation-demo-gateway"]="latest"
)

echo -e "\n${BLUE}📋 Images to process:${NC}"
for image in "${!IMAGES[@]}"; do
    echo -e "  • ${image}:${IMAGES[$image]}"
done

echo -e "\n${BLUE}🚀 Starting image processing...${NC}"

# Pull and push each image
for image in "${!IMAGES[@]}"; do
    pull_and_push "$image" "${IMAGES[$image]}"
done

echo -e "\n${GREEN}🎉 Image processing complete!${NC}"
echo -e "\n${BLUE}📊 Registry Information:${NC}"
echo -e "  • Registry URL: http://localhost:5001"
echo -e "  • Registry UI: http://localhost:8080"
echo -e "  • To list images: curl http://localhost:5001/v2/_catalog"

echo -e "\n${BLUE}🔧 Usage Examples:${NC}"
echo -e "  • Pull from local registry: docker pull localhost:5001/mongo:latest"
echo -e "  • Run from local registry: docker run localhost:5001/nginx:latest"

echo -e "\n${BLUE}📁 Docker Compose Examples:${NC}"
echo -e "  services:"
echo -e "    mongo:"
echo -e "      image: localhost:5001/mongo:latest"
echo -e "    nginx:"
echo -e "      image: localhost:5001/nginx:latest"
