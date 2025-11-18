import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'api_service.dart';
import 'notification_service.dart';

class FcmService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  
  /// Inicializar FCM y solicitar permisos
  static Future<void> initialize(String firebaseUid) async {
    try {
      debugPrint('🔔 Inicializando FCM...');
      
      // Solicitar permisos (especialmente importante en iOS)
      NotificationSettings settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );
      
      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        debugPrint('✅ Permisos de notificación concedidos');
        
        // Obtener token FCM del dispositivo
        String? token = await _messaging.getToken();
        
        if (token != null) {
          debugPrint('✅ FCM Token obtenido: ${token.substring(0, 20)}...');
          
          // Enviar token al backend
          await enviarTokenAlBackend(firebaseUid, token);
        } else {
          debugPrint('⚠️ No se pudo obtener el FCM token');
        }
        
        // Escuchar cuando el token se renueva
        _messaging.onTokenRefresh.listen((newToken) {
          debugPrint('🔄 Token FCM renovado');
          enviarTokenAlBackend(firebaseUid, newToken);
        });
        
        // Configurar handlers de mensajes
        configurarHandlers();
      } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
        debugPrint('⚠️ Permisos provisionales concedidos');
      } else {
        debugPrint('❌ Permisos de notificación denegados');
      }
    } catch (e) {
      debugPrint('❌ Error al inicializar FCM: $e');
    }
  }
  
  /// Enviar token FCM al backend
  static Future<void> enviarTokenAlBackend(String firebaseUid, String token) async {
    try {
      debugPrint('📤 Enviando token FCM al backend...');
      
      final res = await ApiService.post('/usuario/fcm-token', {
        'firebase_uid': firebaseUid,
        'fcm_token': token,
      });
      
      if (res.statusCode == 200) {
        debugPrint('✅ Token FCM guardado en backend exitosamente');
      } else {
        debugPrint('⚠️ Error al guardar token: ${res.statusCode} - ${res.body}');
      }
    } catch (e) {
      debugPrint('❌ Error al enviar token al backend: $e');
    }
  }
  
  /// Configurar handlers para diferentes estados de la app
  static void configurarHandlers() {
    // 1. Cuando la app está en PRIMER PLANO (app abierta)
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('📩 Mensaje FCM recibido (app en primer plano)');
      debugPrint('Título: ${message.notification?.title}');
      debugPrint('Body: ${message.notification?.body}');
      debugPrint('Data: ${message.data}');
      
      // Mostrar notificación local cuando app está abierta
      _mostrarNotificacionLocal(message);
    });
    
    // 2. Cuando el usuario TOCA la notificación (app en segundo plano)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('📩 Notificación tocada (app estaba en segundo plano)');
      debugPrint('Data: ${message.data}');
      
      // Aquí puedes navegar a una pantalla específica
      // según el tipo de notificación en message.data
    });
    
    // 3. Verificar si la app se abrió desde una notificación
    _verificarNotificacionInicial();
  }
  
  /// Verificar si la app se abrió desde una notificación
  static Future<void> _verificarNotificacionInicial() async {
    RemoteMessage? initialMessage = await _messaging.getInitialMessage();
    
    if (initialMessage != null) {
      debugPrint('📩 App abierta desde notificación');
      debugPrint('Data: ${initialMessage.data}');
      
      // Manejar la notificación inicial
    }
  }
  
  /// Mostrar notificación local cuando la app está abierta
  static void _mostrarNotificacionLocal(RemoteMessage message) {
    final tipo = message.data['tipo']?.toString();
    
    if (tipo == 'DESCUENTO') {
      // Descuento aplicado
      final puntosUsados = int.tryParse(message.data['puntos']?.toString() ?? '0') ?? 0;
      final descuento = double.tryParse(message.data['descuento']?.toString() ?? '0') ?? 0.0;
      
      NotificationService.mostrarNotificacionDescuento(
        puntosUsados: puntosUsados,
        descuento: descuento,
      );
    } else if (tipo == 'CANJE_PRODUCTO') {
      // Producto canjeado
      final puntos = int.tryParse(message.data['puntos']?.toString() ?? '0') ?? 0;
      final producto = message.data['producto']?.toString() ?? 'Producto';
      
      NotificationService.mostrarNotificacionCanje(
        nombreProducto: producto,
        puntosUsados: puntos,
      );
    } else {
      // Puntos ganados (default)
      final puntos = int.tryParse(message.data['puntos']?.toString() ?? '0') ?? 0;
      final monto = double.tryParse(message.data['monto']?.toString() ?? '0') ?? 0.0;
      final sucursal = message.data['sucursal']?.toString() ?? 'Tienda';
      
      NotificationService.mostrarNotificacionPuntos(
        puntos: puntos,
        monto: monto,
        sucursal: sucursal,
      );
    }
  }
}

/// Handler para mensajes en SEGUNDO PLANO (debe estar fuera de la clase)
/// Esta función se ejecuta cuando llega una notificación y la app está cerrada/segundo plano
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('📩 Mensaje FCM en segundo plano');
  debugPrint('Título: ${message.notification?.title}');
  debugPrint('Body: ${message.notification?.body}');
  debugPrint('Data: ${message.data}');
  
  // Aquí se puede procesar el mensaje en segundo plano
  // No se pueden mostrar notificaciones locales aquí, FCM lo hace automáticamente
}
