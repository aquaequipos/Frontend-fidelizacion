/// Configuración global de la aplicación
/// Cambia aquí la IP del servidor backend cuando sea necesario
class AppConfig {
  // ⚙️ CONFIGURACIÓN DEL SERVIDOR
  // Cambia esta IP cuando tu red cambie
  static const String serverIp = '192.168.50.36';
  static const String serverPort = '3000';
  
  // URLs generadas automáticamente (no modificar)
  static String get baseUrl => 'http://$serverIp:$serverPort/api';
  static String get socketUrl => 'http://$serverIp:$serverPort';
  static String get uploadUrl => 'http://$serverIp:$serverPort/api/storage/upload';
  static String get loginUrl => 'http://$serverIp:$serverPort/api/auth/login';
  
  // Otras configuraciones
  static const int connectionTimeout = 30; // segundos
  static const bool enableDebugLogs = true;
}
