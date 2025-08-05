# Laravel Docker Production Setup

A production-ready Laravel application with Docker, featuring S6 overlay process supervision, Redis, phpMyAdmin, RedisInsight, and React frontend building capabilities.

## 🚀 Features

- **Laravel 12** with PHP 8.4
- **Docker** containerized environment
- **S6 Overlay** for robust process supervision
- **Nginx** as web server
- **PHP-FPM** for PHP processing
- **Supervisor** for Laravel queue workers and scheduler
- **Redis** for caching, sessions, and queues
- **phpMyAdmin** for database management
- **RedisInsight** for Redis monitoring
- **React + Vite** frontend build system
- **Production optimized** configurations

## 📋 Prerequisites

- Docker & Docker Compose
- Node.js 24+ (for local development)
- External MySQL database server

## 🛠️ Quick Setup

### 1. Clone and Setup

```bash
# Clone your Laravel project
git clone <your-repo>
cd <your-project>

# Copy environment file
cp .env.example .env

# Install dependencies and setup
make install
```

### 2. Configure Environment

Edit `.env` file with your external MySQL database credentials:

```env
# Database (External MySQL Server)
DB_HOST=your-mysql-server.com
DB_PORT=3306
DB_DATABASE=your_database_name
DB_USERNAME=your_username
DB_PASSWORD=your_password

# Application
APP_URL=http://your-domain.com
```

### 3. Deploy

For production deployment:

```bash
chmod +x deploy.sh
./deploy.sh production
```

Or use Make:

```bash
make deploy
```

## 🏗️ Architecture

### Services

| Service | Port | Description |
|---------|------|-------------|
| **app** | 80 | Main Laravel application |
| **redis** | - | Internal Redis server |
| **phpmyadmin** | 8080 | Database management |
| **redisinsight** | 8001 | Redis monitoring |

### Process Supervision

The main application container runs multiple processes under S6 overlay:

- **Nginx** - Web server
- **PHP-FPM** - PHP processor  
- **Supervisor** - Manages Laravel workers and scheduler

### Laravel Workers

Supervisor manages multiple queue workers:

- **3x Default queue workers** - General job processing
- **2x High priority workers** - Priority job processing  
- **1x Low priority worker** - Background job processing
- **1x Scheduler** - Laravel cron jobs

## 🎯 Development Commands

```bash
# Start services
make up

# View logs
make logs
make logs-app

# Access shell
make shell

# Run artisan commands
make artisan cmd="migrate"
make artisan cmd="queue:work"

# Run composer commands
make composer cmd="install"

# Build frontend assets
npm run build
npm run dev

# Optimization
make optimize
make clear-cache
```

## 🚀 Deployment

### Automatic Deployment

The `deploy.sh` script handles:

- Container shutdown and rebuild
- Laravel optimizations
- Database migrations
- Asset building
- Service health checks

```bash
./deploy.sh production
```

### Manual Deployment Steps

```bash
# Stop services
docker-compose down

# Rebuild images
docker-compose build --no-cache

# Start services
docker-compose up -d

# Run optimizations
make optimize
make artisan cmd="migrate --force"
```

## 🔧 Configuration Files

### Docker Structure
```
docker/
├── nginx/
│   ├── nginx.conf          # Main nginx config
│   ├── default.conf        # Site configuration
│   └── ssl.conf.example    # SSL configuration
├── php/
│   ├── php.ini            # PHP configuration
│   └── php-fpm.conf       # PHP-FPM pool config
├── supervisor/
│   └── supervisord.conf   # Queue workers config
└── s6-rc.d/               # S6 service definitions
```

### Key Configurations

- **PHP**: Optimized for production with OPcache enabled
- **Nginx**: Gzip compression, static file caching, security headers
- **Supervisor**: Multiple queue workers with auto-restart
- **Redis**: Persistent storage with AOF enabled

## 🔒 Security Features

- Nginx security headers
- PHP security configurations
- Restricted file access
- Non-root process execution
- Firewall-ready port configuration

## 📊 Monitoring

### Service Status
```bash
make status        # Container status
make top          # Running processes  
make stats        # Resource usage
```

### Log Access
```bash
make logs         # All service logs
make logs-app     # Application logs only
docker-compose logs redis
docker-compose logs phpmyadmin
```

### Access URLs

- **Application**: `http://your-domain.com`
- **phpMyAdmin**: `http://your-domain.com:8080`
- **RedisInsight**: `http://your-domain.com:8001`

## 🔧 Customization

### Adding Queue Workers

Edit `docker/supervisor/supervisord.conf`:

```ini
[program:laravel-worker-custom]
process_name=%(program_name)s_%(process_num)02d
command=php /var/www/html/artisan queue:work redis --queue=custom
directory=/var/www/html
autostart=true
autorestart=true
numprocs=2
user=nginx
```

### SSL Configuration

1. Copy `docker/nginx/ssl.conf.example` to `docker/nginx/ssl.conf`
2. Update `docker-compose.yml` to mount SSL certificates
3. Configure ports 443 and certificate paths

### Environment-Specific Configs

Create separate compose files:
- `docker-compose.staging.yml`
- `docker-compose.production.yml`

## 🚨 Troubleshooting

### Common Issues

**Container fails to start:**
```bash
docker-compose logs app
```

**Permission issues:**
```bash
docker-compose exec app chown -R nginx:nginx /var/www/html/storage
```

**Queue workers not processing:**
```bash
make artisan cmd="queue:restart"
docker-compose exec app supervisorctl restart all
```

**Database connection issues:**
- Verify external MySQL server is accessible
- Check `.env` database credentials
- Ensure MySQL server allows connections from Docker network

### Health Checks

```bash
# Check all services
make status

# Test application
curl -I http://localhost

# Test database connection
make artisan cmd="migrate:status"

# Test Redis connection  
docker-compose exec redis redis-cli ping
```

## 📦 Production Checklist

- [ ] Configure external MySQL database
- [ ] Set up SSL certificates
- [ ] Configure domain DNS
- [ ] Set production environment variables
- [ ] Configure firewall rules
- [ ] Set up monitoring and alerts
- [ ] Configure automated backups
- [ ] Test deployment process
- [ ] Set up log rotation
- [ ] Configure error reporting

## 🤝 Contributing

1. Fork the repository
2. Create feature branch
3. Make changes
4. Test thoroughly
5. Submit pull request

## 📄 License

This project is licensed under the MIT License.
