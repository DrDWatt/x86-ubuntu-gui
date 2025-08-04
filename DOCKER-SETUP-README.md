# Docker Local Registry & Services Setup

## 🎯 Overview
This setup provides a local Docker registry and a complete services stack including:
- **Apollo Client/Gateway** - GraphQL federation
- **Kafka & Zookeeper** - Message streaming
- **MongoDB** - Document database  
- **Neo4j** - Graph database
- **Nexus3** - Repository manager
- **Nginx** - Web server

## 🚀 Quick Start

### 1. Start Local Registry
```bash
./manage-docker-setup.sh
# Choose option 1: Start local Docker registry
```

### 2. Pull Images to Local Registry
```bash
./manage-docker-setup.sh
# Choose option 3: Pull and push images to local registry
```

### 3. Start All Services
```bash
./manage-docker-setup.sh
# Choose option 4: Start all services stack
```

## 📁 Files Created

| File | Purpose |
|------|---------|
| `docker-registry.yml` | Local Docker registry setup |
| `services-stack.yml` | Complete services stack |
| `pull-images-simple.sh` | Script to pull and push images |
| `manage-docker-setup.sh` | Interactive management script |

## 🌐 Service URLs

| Service | URL | Default Credentials |
|---------|-----|-------------------|
| Registry UI | http://localhost:8080 | - |
| MongoDB | localhost:27017 | admin/password123 |
| Neo4j Browser | http://localhost:7474 | neo4j/password123 |
| Nexus Repository | http://localhost:8081 | admin/admin123 |
| Nginx | http://localhost:8090 | - |
| Apollo Gateway | http://localhost:4000 | - |
| Kafka | localhost:9092 | - |
| Zookeeper | localhost:2181 | - |

## 🔧 Management Commands

### Using the Management Script
```bash
./manage-docker-setup.sh
```

### Manual Commands
```bash
# Start registry
docker-compose -f docker-registry.yml up -d

# Start services
docker-compose -f services-stack.yml up -d

# Stop everything
docker-compose -f services-stack.yml down
docker-compose -f docker-registry.yml down

# View logs
docker-compose -f services-stack.yml logs -f [service-name]
```

## 📦 Local Registry Usage

### Pull from Local Registry
```bash
docker pull localhost:5001/mongo:latest
docker pull localhost:5001/nginx:latest
docker pull localhost:5001/neo4j:latest
```

### Use in Docker Compose
```yaml
services:
  mongodb:
    image: localhost:5001/mongo:latest
    ports:
      - "27017:27017"
  
  nginx:
    image: localhost:5001/nginx:latest
    ports:
      - "80:80"
```

## 🗂️ Data Persistence
All services use Docker volumes for data persistence:
- MongoDB data: `mongo-data` volume
- Neo4j data: `neo4j-data` volume  
- Nexus data: `nexus-data` volume
- Kafka data: `kafka-data` volume
- Registry data: `registry-data` volume

## 🔍 Troubleshooting

### Check Registry Status
```bash
curl http://localhost:5001/v2/_catalog
```

### View Service Logs
```bash
docker-compose -f services-stack.yml logs [service-name]
```

### Clean Up Everything
```bash
./manage-docker-setup.sh
# Choose option 9: Clean up everything
```

## 📋 Images Included
- `confluentinc/cp-kafka:latest`
- `confluentinc/cp-zookeeper:latest`
- `mongo:latest`
- `neo4j:latest`
- `sonatype/nexus3:latest`
- `nginx:latest`
- `apollographql/apollo-gateway:latest`
- `apollographql/apollo-studio:latest`
- `confluentinc/cp-schema-registry:latest`
- `confluentinc/cp-kafka-connect:latest`

## 🎯 Next Steps
1. Run `./manage-docker-setup.sh` to get started
2. Choose option 8 to see all service URLs
3. Access the Registry UI at http://localhost:8080 to manage images
4. Start building your applications using the local registry images!
