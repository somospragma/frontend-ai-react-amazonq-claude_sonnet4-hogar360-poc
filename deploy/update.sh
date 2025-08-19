#!/bin/bash

# 🔄 Update Script para Hogar360
# Uso: ./update.sh [bucket-name] [distribution-id]

set -e

# Load environment variables if .env exists
if [ -f ".env" ]; then
    source .env
fi

AWS_PROFILE=${AWS_PROFILE:-"default"}
BUCKET_NAME=${1:-$BUCKET_NAME}
DISTRIBUTION_ID=${2:-$CLOUDFRONT_DISTRIBUTION_ID}
PROJECT_DIR=${PROJECT_DIR:-"../hogar360-frontend"}

if [ -z "$BUCKET_NAME" ]; then
    echo "❌ Uso: ./update.sh [bucket-name] [distribution-id]"
    exit 1
fi

echo "🔄 Actualizando Hogar360..."

# Build
cd $PROJECT_DIR
npm run build

# Upload to S3
echo "📤 Subiendo archivos a S3..."
aws s3 sync dist/ s3://$BUCKET_NAME --delete --profile $AWS_PROFILE

# Invalidate CloudFront (if provided)
if [ ! -z "$DISTRIBUTION_ID" ]; then
    echo "⚡ Invalidando caché de CloudFront..."
    aws cloudfront create-invalidation \
        --distribution-id $DISTRIBUTION_ID \
        --paths "/*" \
        --profile $AWS_PROFILE
fi

echo "✅ Actualización completada!"