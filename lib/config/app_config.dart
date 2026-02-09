/// Configuración global de la aplicación
class AppConfig {
  // ⚙️ CONFIGURACIÓN DEL SERVIDOR EN PRODUCCIÓN
  static const String serverUrl = 'https://api.productosdelagua.com';
  
  // URLs generadas automáticamente (no modificar)
  static String get baseUrl => '$serverUrl/api';
  static String get socketUrl => serverUrl;
  static String get uploadUrl => '$serverUrl/api/storage/upload';
  static String get loginUrl => '$serverUrl/api/auth/login';
  
  // Otras configuraciones
  static const int connectionTimeout = 30; // segundos
  static const bool enableDebugLogs = false; // Desactivado en producción
}
