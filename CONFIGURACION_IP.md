# Configuración Centralizada de IP

## Resumen

Se ha centralizado toda la configuración del servidor backend en un solo archivo para facilitar cambios futuros de IP.

## Archivo de Configuración

**Ubicación:** `lib/config/app_config.dart`

### Cómo cambiar la IP del servidor

1. Abre el archivo `lib/config/app_config.dart`
2. Modifica únicamente estas dos líneas:

   ```dart
   static const String serverIp = '192.168.1.34';  // <- Cambia aquí la IP
   static const String serverPort = '3000';        // <- Cambia aquí el puerto (si es necesario)
   ```

3. Guarda el archivo
4. Hot Restart de la aplicación Flutter

**¡Eso es todo!** No necesitas modificar ningún otro archivo.

## Archivos Actualizados

Los siguientes archivos ahora usan `AppConfig` en lugar de IPs hardcodeadas:

### Servicios

- `lib/services/api_service.dart` - Usa `AppConfig.baseUrl`
- `lib/services/socket_service.dart` - Usa `AppConfig.socketUrl`

### Pantallas

- `lib/main.dart` - Usa `AppConfig.loginUrl`
- `lib/screens/crear_temporada_screen.dart` - Usa `AppConfig.uploadUrl`
- `lib/screens/editar_temporada_screen.dart` - Usa `AppConfig.uploadUrl`
- `lib/screens/dar_puntos_screen.dart` - Usa `AppConfig.uploadUrl`
- `lib/screens/admin_noticias_screen.dart` - Usa `AppConfig.uploadUrl`

## URLs Disponibles en AppConfig

El archivo de configuración proporciona las siguientes URLs:

- **baseUrl**: `http://192.168.1.34:3000/api` - Para llamadas HTTP generales
- **socketUrl**: `http://192.168.1.34:3000` - Para conexiones WebSocket
- **uploadUrl**: `http://192.168.1.34:3000/api/storage/upload` - Para subir imágenes
- **loginUrl**: `http://192.168.1.34:3000/api/auth/login` - Para autenticación

## Ejemplo de Uso

```dart
import '../config/app_config.dart';

// Para subir una imagen:
final uri = Uri.parse(AppConfig.uploadUrl);

// Para hacer login:
final response = await http.post(Uri.parse(AppConfig.loginUrl));

// Para conexión WebSocket:
socket = io.io(AppConfig.socketUrl, options);
```

## Importante

- **Nunca** hardcodees IPs directamente en los archivos de código
- **Siempre** usa `AppConfig.nombreDelUrl`
- Recuerda hacer **Hot Restart** (no solo Hot Reload) después de cambiar la IP
- Asegúrate de que el servidor backend esté corriendo en la IP configurada

## Migración Completada

**Fecha:** Actualización de IP a 192.168.1.34

**Archivos migrados:** 8 archivos

**Estado:** Completo - Sin errores de compilación
