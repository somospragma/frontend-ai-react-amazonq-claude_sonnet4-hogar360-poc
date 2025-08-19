# 🚀 Deployment Scripts

Scripts para desplegar Hogar360 en AWS S3.

## 📋 Configuración

1. **Crear archivo `.env`** (basado en `.env.example`):
```bash
cp .env.example .env
# Editar .env con tus valores
```

2. **Configurar AWS CLI**:
```bash
aws configure --profile your-profile-name
```

## 🛠️ Uso

### Deploy inicial
```bash
./deploy.sh [bucket-name] [region]
```

### Actualizar sitio
```bash
./update.sh [bucket-name] [distribution-id]
```

## ⚠️ Seguridad

- **NO** commitear archivo `.env`
- Usar perfiles AWS específicos
- Revisar permisos del bucket S3