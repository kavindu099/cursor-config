# Docker Commands Cheat Sheet

## Container Management
```bash
# List containers
docker ps                     # Running containers
docker ps -a                  # All containers
docker ps -a -q               # All container IDs

# Start/Stop containers
docker start <container-id>
docker stop <container-id>
docker restart <container-id>

# Remove containers
docker rm <container-id>
docker rm $(docker ps -a -q)  # Remove all stopped
docker container prune        # Remove all stopped
```

## Images
```bash
# List images
docker images
docker image ls

# Pull image
docker pull nginx
docker pull node:18-alpine

# Remove images
docker rmi <image-id>
docker rmi $(docker images -q)  # Remove all
docker image prune             # Remove unused
```

## Running Containers
```bash
# Run container
docker run nginx
docker run -d nginx                    # Detached mode
docker run -p 8080:80 nginx           # Port mapping
docker run --name my-nginx nginx      # Named container
docker run -v $(pwd):/app node        # Volume mount
docker run -e NODE_ENV=production     # Environment variable

# Interactive mode
docker run -it ubuntu bash
docker exec -it <container-id> bash   # Enter running container
```

## Docker Compose
```bash
# Start services
docker-compose up
docker-compose up -d           # Detached mode
docker-compose up --build      # Rebuild images

# Stop services
docker-compose down
docker-compose down -v         # Remove volumes
docker-compose down --rmi all  # Remove images

# View logs
docker-compose logs
docker-compose logs -f         # Follow logs
docker-compose logs app        # Specific service

# Restart services
docker-compose restart
docker-compose restart app     # Specific service

# Execute commands
docker-compose exec app bash
docker-compose exec app npm install
```

## Building Images
```bash
# Build image
docker build -t my-app .
docker build -t my-app:1.0.0 .
docker build -f Dockerfile.prod -t my-app .

# Build with no cache
docker build --no-cache -t my-app .

# Multi-stage build
docker build --target production -t my-app .
```

## Volumes
```bash
# Create volume
docker volume create my-volume

# List volumes
docker volume ls

# Inspect volume
docker volume inspect my-volume

# Remove volume
docker volume rm my-volume
docker volume prune            # Remove unused
```

## Networks
```bash
# List networks
docker network ls

# Create network
docker network create my-network

# Connect container to network
docker network connect my-network <container-id>

# Disconnect
docker network disconnect my-network <container-id>

# Remove network
docker network rm my-network
docker network prune           # Remove unused
```

## Logs & Debugging
```bash
# View logs
docker logs <container-id>
docker logs -f <container-id>  # Follow logs
docker logs --tail 100 <container-id>  # Last 100 lines

# Inspect container
docker inspect <container-id>

# Container stats
docker stats
docker stats <container-id>

# Container processes
docker top <container-id>
```

## Cleanup
```bash
# Remove everything stopped/unused
docker system prune

# Remove everything including volumes
docker system prune -a --volumes

# Disk usage
docker system df
```

## Common Workflows

### Next.js Development
```bash
# docker-compose.yml for Next.js + PostgreSQL
docker-compose up -d

# View logs
docker-compose logs -f app

# Run migrations
docker-compose exec app npm run db:migrate

# Shell into container
docker-compose exec app sh
```

### Production Build
```bash
# Build production image
docker build -t my-app:production -f Dockerfile.prod .

# Tag for registry
docker tag my-app:production registry.example.com/my-app:latest

# Push to registry
docker push registry.example.com/my-app:latest
```

### Database Backup
```bash
# Backup PostgreSQL
docker exec <postgres-container> pg_dump -U user dbname > backup.sql

# Restore PostgreSQL
docker exec -i <postgres-container> psql -U user dbname < backup.sql

# Backup MongoDB
docker exec <mongo-container> mongodump --out /backup

# Restore MongoDB
docker exec <mongo-container> mongorestore /backup
```