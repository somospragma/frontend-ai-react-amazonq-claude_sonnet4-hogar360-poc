#!/bin/bash

# 🚀 Deploy Script para Hogar360 en AWS S3 + CloudFront
# Uso: ./deploy.sh [bucket-name] [region]

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuración
# Load environment variables if .env exists
if [ -f ".env" ]; then
    source .env
fi

AWS_PROFILE=${AWS_PROFILE:-"default"}
BUCKET_NAME=${1:-${BUCKET_NAME:-"hogar360-frontend-$(date +%s)"}}
REGION=${2:-${AWS_REGION:-"us-east-1"}}
PROJECT_DIR=${PROJECT_DIR:-"../hogar360-frontend"}

echo -e "${BLUE}🏠 Desplegando Hogar360 en AWS${NC}"
echo -e "${YELLOW}Perfil AWS: ${AWS_PROFILE}${NC}"
echo -e "${YELLOW}Bucket: ${BUCKET_NAME}${NC}"
echo -e "${YELLOW}Región: ${REGION}${NC}"

# Verificar AWS CLI
if ! command -v aws &> /dev/null; then
    echo -e "${RED}❌ AWS CLI no está instalado${NC}"
    echo "Instala AWS CLI: https://aws.amazon.com/cli/"
    exit 1
fi

# Verificar credenciales AWS con perfil específico
if ! aws sts get-caller-identity --profile $AWS_PROFILE &> /dev/null; then
    echo -e "${RED}❌ Perfil AWS '$AWS_PROFILE' no configurado${NC}"
    echo "Ejecuta: aws configure --profile $AWS_PROFILE"
    exit 1
fi

echo -e "${BLUE}🔍 Verificando permisos del perfil...${NC}"
aws sts get-caller-identity --profile $AWS_PROFILE

echo -e "${BLUE}📦 Construyendo aplicación...${NC}"
cd $PROJECT_DIR
npm run build

echo -e "${BLUE}☁️ Creando bucket S3...${NC}"
aws s3 mb s3://$BUCKET_NAME --region $REGION --profile $AWS_PROFILE

echo -e "${BLUE}🌐 Configurando bucket para hosting web...${NC}"
aws s3 website s3://$BUCKET_NAME \
    --index-document index.html \
    --error-document index.html \
    --profile $AWS_PROFILE

echo -e "${BLUE}📤 Subiendo archivos...${NC}"
aws s3 sync dist/ s3://$BUCKET_NAME --delete --profile $AWS_PROFILE

echo -e "${BLUE}🔓 Configurando permisos públicos...${NC}"
cat > bucket-policy-temp.json << EOF
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "PublicReadGetObject",
            "Effect": "Allow",
            "Principal": "*",
            "Action": "s3:GetObject",
            "Resource": "arn:aws:s3:::${BUCKET_NAME}/*"
        }
    ]
}
EOF

aws s3api put-bucket-policy --bucket $BUCKET_NAME --policy file://bucket-policy-temp.json --profile $AWS_PROFILE
rm bucket-policy-temp.json

echo -e "${GREEN}✅ Despliegue completado!${NC}"
echo -e "${YELLOW}📍 URL del sitio web:${NC}"
echo -e "   http://$BUCKET_NAME.s3-website-$REGION.amazonaws.com"

echo -e "${BLUE}💡 Para CloudFront (opcional):${NC}"
echo -e "   Crear distribución manualmente en AWS Console"