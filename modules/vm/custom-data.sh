#!/bin/bash
set -euxo pipefail

# Update system
apt-get update -y

# Install Docker
apt-get install -y docker.io openssl

# Enable Docker
systemctl enable docker
systemctl start docker

# Pull published application image
docker pull egamor/azure-document-portal:1.0

# Generate Flask secret
FLASK_SECRET_KEY=$(openssl rand -hex 32)

# Run the Document Portal
docker run -d \
  --name document-portal \
  -p 80:8000 \
  -e AZURE_STORAGE_ACCOUNT_NAME="${storage_account_name}" \
  -e AZURE_STORAGE_CONTAINER_NAME="${storage_container_name}" \
  -e FLASK_SECRET_KEY="$${FLASK_SECRET_KEY}" \
  --restart unless-stopped \
  egamor/azure-document-portal:1.0

# Verify container is running
docker ps
