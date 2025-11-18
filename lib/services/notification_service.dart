import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  
  static bool _initialized = false;

  // Inicializar el servicio de notificaciones
  static Future<void> initialize() async {
    if (_initialized) return;

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        debugPrint('Notificación tocada: ${response.payload}');
      },
    );

    _initialized = true;
    debugPrint('✅ Servicio de notificaciones inicializado');
  }

  // Mostrar notificación de puntos ganados
  static Future<void> mostrarNotificacionPuntos({
    required int puntos,
    required double monto,
    required String sucursal,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'puntos_channel', // ID del canal
      'Puntos de Fidelización', // Nombre del canal
      channelDescription: 'Notificaciones de puntos ganados',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      playSound: true,
      enableVibration: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await _notifications.show(
      0, // ID de la notificación
      '🎉 ¡Felicidades! Ganaste $puntos puntos',
      'Por tu compra de Q${monto.toStringAsFixed(2)} en $sucursal',
      details,
      payload: 'puntos:$puntos',
    );

    debugPrint('📱 Notificación local mostrada: $puntos puntos');
  }

  // Mostrar notificación de descuento aplicado
  static Future<void> mostrarNotificacionDescuento({
    required int puntosUsados,
    required double descuento,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'descuento_channel', // ID del canal
      'Descuentos con Puntos', // Nombre del canal
      channelDescription: 'Notificaciones de descuentos aplicados',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      playSound: true,
      enableVibration: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await _notifications.show(
      1, // ID de la notificación diferente
      '💳 ¡Descuento Aplicado!',
      'Usaste $puntosUsados puntos = Q${descuento.toStringAsFixed(2)} de descuento',
      details,
      payload: 'descuento:$descuento',
    );

    debugPrint('📱 Notificación de descuento mostrada: $puntosUsados puntos = Q$descuento');
  }

  // Mostrar notificación de producto canjeado
  static Future<void> mostrarNotificacionCanje({
    required String nombreProducto,
    required int puntosUsados,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'puntos_channel', // Mismo canal que puntos
      'Puntos de Fidelización',
      channelDescription: 'Notificaciones de canjes y puntos',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      playSound: true,
      enableVibration: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await _notifications.show(
      2, // ID único para canjes
      '🎁 ¡Producto Canjeado!',
      'Canjeaste "$nombreProducto" por $puntosUsados puntos',
      details,
      payload: 'canje:$nombreProducto',
    );

    debugPrint('📱 Notificación de canje mostrada: $nombreProducto por $puntosUsados puntos');
  }

  // Solicitar permisos (Android 13+)
  static Future<bool> requestPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation != null) {
      final bool? granted = await androidImplementation.requestNotificationsPermission();
      debugPrint('Permisos de notificación: ${granted ?? false}');
      return granted ?? false;
    }
    return true;
  }
}
