import 'package:flutter/material.dart';
import 'dart:convert';
import '../services/api_service.dart';

class NotificacionesScreen extends StatefulWidget {
  final String? codigoCliente;

  const NotificacionesScreen({
    super.key,
    this.codigoCliente,
  });

  @override
  State<NotificacionesScreen> createState() => _NotificacionesScreenState();
}

class _NotificacionesScreenState extends State<NotificacionesScreen> {
  List<Map<String, dynamic>> _notificaciones = [];
  bool _cargando = true;
  int _noLeidas = 0;

  @override
  void initState() {
    super.initState();
    _cargarNotificaciones();
  }

  Future<void> _cargarNotificaciones() async {
    if (widget.codigoCliente == null) return;

    setState(() => _cargando = true);

    try {
      final url = '/notificacion/usuario?codigo_cliente=${widget.codigoCliente}';
      final res = await ApiService.get(url);

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (mounted) {
          setState(() {
            _notificaciones = List<Map<String, dynamic>>.from(data['notificaciones']);
            _noLeidas = data['no_leidas'] ?? 0;
            _cargando = false;
          });
        }
      }
    } catch (e) {
      debugPrint('Error al cargar notificaciones: $e');
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  Future<void> _marcarComoLeida(int idNotificacion, int index) async {
    try {
      final res = await ApiService.patch('/notificacion/$idNotificacion/leida', {});

      if (res.statusCode == 200) {
        setState(() {
          _notificaciones[index]['leido'] = true;
          _noLeidas = _notificaciones.where((n) => !n['leido']).length;
        });
      }
    } catch (e) {
      debugPrint('Error al marcar como leída: $e');
    }
  }

  Future<void> _marcarTodasComoLeidas() async {
    try {
      final res = await ApiService.post(
        '/notificacion/marcar-todas-leidas',
        {'codigo_cliente': widget.codigoCliente},
      );

      if (res.statusCode == 200) {
        setState(() {
          for (var notif in _notificaciones) {
            notif['leido'] = true;
          }
          _noLeidas = 0;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Todas las notificaciones marcadas como leídas')),
          );
        }
      }
    } catch (e) {
      debugPrint('Error al marcar todas: $e');
    }
  }

  String _formatearFecha(String fecha) {
    try {
      final dt = DateTime.parse(fecha);
      final ahora = DateTime.now();
      final diferencia = ahora.difference(dt);

      if (diferencia.inMinutes < 1) {
        return 'Justo ahora';
      } else if (diferencia.inHours < 1) {
        return 'Hace ${diferencia.inMinutes} min';
      } else if (diferencia.inHours < 24) {
        return 'Hace ${diferencia.inHours} h';
      } else if (diferencia.inDays == 1) {
        return 'Ayer';
      } else if (diferencia.inDays < 7) {
        return 'Hace ${diferencia.inDays} días';
      } else {
        return '${dt.day}/${dt.month}/${dt.year}';
      }
    } catch (e) {
      return fecha;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Image.asset(
          'assets/loglogin.png',
          height: 32,
          fit: BoxFit.contain,
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF0098FF),
        foregroundColor: Colors.white,
        actions: [
          if (_noLeidas > 0)
            TextButton(
              onPressed: _marcarTodasComoLeidas,
              child: const Text(
                'Marcar todas',
                style: TextStyle(color: Colors.white),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _cargarNotificaciones,
          ),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _notificaciones.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.notifications_off,
                        size: 80,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No tienes notificaciones',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _cargarNotificaciones,
                  child: ListView.builder(
                    itemCount: _notificaciones.length,
                    itemBuilder: (context, index) {
                      final notif = _notificaciones[index];
                      final leida = notif['leido'] ?? false;

                      return InkWell(
                        onTap: () {
                          if (!leida) {
                            _marcarComoLeida(notif['id_notificacion'], index);
                          }
                        },
                        child: Container(
                          color: leida ? Colors.white : Colors.blue.shade50,
                          child: Column(
                            children: [
                              ListTile(
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: leida
                                        ? Colors.grey.shade300
                                        : Colors.blue.shade100,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.notifications,
                                    color: leida ? Colors.grey : const Color(0xFF0098FF),
                                  ),
                                ),
                                title: Text(
                                  notif['titulo'] ?? '',
                                  style: TextStyle(
                                    fontWeight: leida
                                        ? FontWeight.normal
                                        : FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(
                                      notif['mensaje'] ?? '',
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _formatearFecha(notif['fecha_envio']),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: !leida
                                    ? Container(
                                        width: 12,
                                        height: 12,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF0098FF),
                                          shape: BoxShape.circle,
                                        ),
                                      )
                                    : null,
                              ),
                              Divider(height: 1, color: Colors.grey.shade300),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
