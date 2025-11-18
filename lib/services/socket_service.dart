import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:flutter/material.dart';
import '../config/app_config.dart';

class SocketService {
  static io.Socket? socket;
  static Function(Map<String, dynamic>)? onPuntosActualizados;
  static Function(Map<String, dynamic>)? onNuevaSolicitudPuntos;

  static void connect() {
    if (socket != null && socket!.connected) {
      debugPrint('Socket ya está conectado');
      return;
    }

    socket = io.io(AppConfig.socketUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });

    socket!.connect();

    socket!.onConnect((_) {
      debugPrint('✅ Conectado a WebSocket');
    });

    socket!.onDisconnect((_) {
      debugPrint('❌ Desconectado de WebSocket');
    });

    socket!.on('puntosActualizados', (data) {
      debugPrint('📡 Evento recibido: puntosActualizados');
      debugPrint('Datos: $data');
      if (onPuntosActualizados != null) {
        onPuntosActualizados!(data as Map<String, dynamic>);
      }
    });

    socket!.on('nuevaSolicitudPuntos', (data) {
      debugPrint('📡 Evento recibido: nuevaSolicitudPuntos');
      debugPrint('Datos: $data');
      if (onNuevaSolicitudPuntos != null) {
        onNuevaSolicitudPuntos!(data as Map<String, dynamic>);
      }
    });
  }

  static void disconnect() {
    if (socket != null) {
      socket!.disconnect();
      socket = null;
      debugPrint('Socket desconectado');
    }
  }
}
