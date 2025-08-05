#!/bin/bash

# Laravel Docker Deployment Script
# Usage: ./deploy.sh [environment]

set -e

ENVIRONMENT=${1:-production}
COMPOSE_FILE="docker-compose.yml"

echo "🚀 Starting deployment for environment: $ENVIRONMENT"

# Check if .env file exists
if [ ! -f ".env" ]; then
    echo "❌ .env file not found. Please create one based on .env.example"
    exit 1
fi

# Check if docker-compose is available
if ! command -v docker-compose &> /dev/null; then
    echo "❌ docker-compose not found. Please install Docker Compose"
    exit 1
fi

# Create necessary directories
echo "📁 Creating necessary directories..."
mkdir -p storage/logs
mkdir -p storage/app/public
mkdir -p storage/framework/{cache,sessions,views}
mkdir -p bootstrap/cache

echo "🛑 Stopping existing containers..."
docker-compose -f $COMPOSE_FILE down

echo "🔄 Pulling latest images..."
docker-compose -f $COMPOSE_FILE pull

echo "🏗️  Building application image..."
docker-compose -f $COMPOSE_FILE build --no-cache

echo "🚀 Starting services..."
docker-compose -f $COMPOSE_FILE up -d

echo "⏳ Waiting for services to be ready..."
sleep 30

echo "🗄️  Running database migrations..."
docker-compose -f $COMPOSE_FILE exec -T app php artisan migrate

echo "🔧 Running Laravel optimizations..."
docker-compose -f $COMPOSE_FILE exec -T app php artisan optimize:clear
docker-compose -f $COMPOSE_FILE exec -T app php artisan optimize
docker-compose -f $COMPOSE_FILE exec -T app php artisan storage:link

echo "📊 Checking service status..."
docker-compose -f $COMPOSE_FILE ps

echo "✅ Deployment completed successfully!"
echo ""
echo "📋 Service URLs:"
echo "   Application: http://your-domain.com"
echo "   phpMyAdmin: http://your-domain.com:8080"
echo "   RedisInsight: http://your-domain.com:8001"
echo ""
echo "🚨 Don't forget to:"
echo "   1. Configure your domain DNS to point to this server"
echo "   2. Set up SSL certificates (consider using Certbot)"
echo "   3. Configure firewall rules if necessary"
echo "   4. Set up monitoring and backups"
