#!/bin/bash
set -euo pipefail

exec > >(tee -a /var/log/inventario-init.log) 2>&1

echo "Iniciando despliegue del sistema de inventario"

# Instalacion de dependencias.
dnf install -y docker jq

systemctl enable --now docker

# Autenticacion en ECR.
aws ecr get-login-password --region "${region}" | \
docker login --username AWS --password-stdin \
$(echo "${repository}" | cut -d/ -f1)

# Obtener las credenciales de RDS.
DB_SECRET=$(aws secretsmanager get-secret-value \
  --region "${region}" \
  --secret-id "${db_secret}" \
  --query SecretString \
  --output text)

DB_USER=$(echo "$DB_SECRET" | jq -r '.username')
DB_PASSWORD=$(echo "$DB_SECRET" | jq -r '.password | @uri')

# Obtener la clave compartida de Flask.
APP_SECRET=$(aws secretsmanager get-secret-value \
  --region "${region}" \
  --secret-id "${app_secret}" \
  --query SecretString \
  --output text)

SECRET_KEY=$(echo "$APP_SECRET" | jq -r '.SECRET_KEY')

# Red interna de Docker.
docker network inspect inventario >/dev/null 2>&1 || \
docker network create inventario
docker rm -f app 2>/dev/null || true

# Descargar y ejecutar Flask.
docker pull "${repository}:${image_tag}"

docker run -d \
  --name app \
  --restart unless-stopped \
  --network inventario \
  -e "DATABASE_URL=postgresql+psycopg2://$DB_USER:$DB_PASSWORD@${db_host}:5432/inventario?sslmode=require" \
  -e "REDIS_URL=rediss://${redis_host}:6379/0" \
  -e "SECRET_KEY=$SECRET_KEY" \
  "${repository}:${image_tag}"

# Configuracion del proxy inverso.
mkdir -p /opt/inventario

cat > /opt/inventario/nginx.conf <<'EOF'
server {
    listen 80;

    location / {
        proxy_pass http://app:5000;

        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $http_x_forwarded_proto;
    }
}
EOF
docker rm -f nginx 2>/dev/null || true

# Ejecutar Nginx.
docker run -d \
  --name nginx \
  --restart unless-stopped \
  --network inventario \
  -p 8080:80 \
  -v /opt/inventario/nginx.conf:/etc/nginx/conf.d/default.conf:ro \
  nginx:alpine