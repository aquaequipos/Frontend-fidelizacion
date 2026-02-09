import 'package:flutter/material.dart';
import 'dart:convert';
import '../services/api_service.dart';

class DetalleSolicitudScreen extends StatefulWidget {
  final Map<String, dynamic> solicitud;

  const DetalleSolicitudScreen({super.key, required this.solicitud});

  @override
  State<DetalleSolicitudScreen> createState() => _DetalleSolicitudScreenState();
}

class _DetalleSolicitudScreenState extends State<DetalleSolicitudScreen> {
  bool _procesando = false;

  Future<void> _aprobarSolicitud() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Aprobar Solicitud'),
        content: Text(
          '¿Estás seguro de aprobar esta solicitud?\n\n'
          'Se asignarán ${widget.solicitud['puntos_calculados']} puntos a ${widget.solicitud['cliente']['nombre']}.'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Aprobar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    setState(() {
      _procesando = true;
    });

    try {
      final res = await ApiService.patch(
        '/solicitud_puntos/${widget.solicitud['id_solicitud']}/aprobar',
        {},
      );

      if (mounted) {
        setState(() {
          _procesando = false;
        });

        if (res.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Solicitud aprobada exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true); // Retornar true para recargar lista
        } else {
          final error = jsonDecode(res.body);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${error['mensaje']}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _procesando = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _rechazarSolicitud() async {
    final motivoController = TextEditingController();

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rechazar Solicitud'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('¿Estás seguro de rechazar esta solicitud?'),
            const SizedBox(height: 16),
            TextField(
              controller: motivoController,
              decoration: const InputDecoration(
                labelText: 'Motivo del rechazo',
                border: OutlineInputBorder(),
                hintText: 'Ej: Comprobante ilegible, monto incorrecto...',
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Rechazar'),
          ),
        ],
      ),
    );

    if (confirmar != true) {
      motivoController.dispose();
      return;
    }

    setState(() {
      _procesando = true;
    });

    try {
      final res = await ApiService.patch(
        '/solicitud_puntos/${widget.solicitud['id_solicitud']}/rechazar',
        {'motivo': motivoController.text},
      );

      motivoController.dispose();

      if (mounted) {
        setState(() {
          _procesando = false;
        });

        if (res.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Solicitud rechazada'),
              backgroundColor: Colors.orange,
            ),
          );
          Navigator.pop(context, true); // Retornar true para recargar lista
        } else {
          final error = jsonDecode(res.body);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${error['mensaje']}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      motivoController.dispose();
      if (mounted) {
        setState(() {
          _procesando = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Color _getEstadoColor() {
    switch (widget.solicitud['estado']) {
      case 'APROBADA':
        return Colors.green;
      case 'RECHAZADA':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cliente = widget.solicitud['cliente'] ?? {};
    final cajero = widget.solicitud['cajero'] ?? {};
    final revisor = widget.solicitud['revisor'];
    final estado = widget.solicitud['estado'] ?? 'PENDIENTE';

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
      ),
      body: _procesando
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header con estado
                  Container(
                    padding: const EdgeInsets.all(24),
                    color: _getEstadoColor(),
                    child: Column(
                      children: [
                        Icon(
                          estado == 'APROBADA'
                              ? Icons.check_circle
                              : estado == 'RECHAZADA'
                                  ? Icons.cancel
                                  : Icons.pending,
                          size: 60,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          estado,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Cliente
                        _buildSeccion(
                          'Cliente',
                          Icons.person,
                          Colors.blue,
                          [
                            _buildInfoRow('Nombre', cliente['nombre'] ?? 'Desconocido'),
                            _buildInfoRow('Correo', cliente['correo'] ?? 'N/A'),
                            _buildInfoRow('Código', widget.solicitud['codigo_cliente'] ?? 'N/A'),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Detalles de la compra
                        _buildSeccion(
                          'Detalles de la Compra',
                          Icons.shopping_cart,
                          Colors.green,
                          [
                            _buildInfoRow('Monto', 'Q${widget.solicitud['monto_quetzales']}'),
                            _buildInfoRow('Puntos a asignar', '${widget.solicitud['puntos_calculados']}'),
                            _buildInfoRow('Sucursal', widget.solicitud['sucursal'] ?? 'N/A'),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Imagen del comprobante
                        if (widget.solicitud['imagen_comprobante'] != null) ...[
                          const Text(
                            'Comprobante',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              widget.solicitud['imagen_comprobante'],
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  height: 200,
                                  color: Colors.grey[200],
                                  child: const Center(
                                    child: Icon(Icons.broken_image, size: 50),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],

                        // Cajero
                        _buildSeccion(
                          'Cajero',
                          Icons.badge,
                          Colors.orange,
                          [
                            _buildInfoRow('Nombre', cajero['nombre'] ?? 'Desconocido'),
                            _buildInfoRow('Correo', cajero['correo'] ?? 'N/A'),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Información de revisión (si ya fue procesada)
                        if (estado != 'PENDIENTE') ...[
                          _buildSeccion(
                            'Información de Revisión',
                            Icons.admin_panel_settings,
                            _getEstadoColor(),
                            [
                              if (revisor != null) ...[
                                _buildInfoRow('Revisado por', revisor['nombre'] ?? 'Desconocido'),
                              ],
                              if (widget.solicitud['fecha_respuesta'] != null)
                                _buildInfoRow(
                                  'Fecha de respuesta',
                                  _formatearFecha(widget.solicitud['fecha_respuesta']),
                                ),
                              if (widget.solicitud['motivo_rechazo'] != null)
                                _buildInfoRow('Motivo', widget.solicitud['motivo_rechazo']),
                            ],
                          ),
                          const SizedBox(height: 24),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: estado == 'PENDIENTE'
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _procesando ? null : _rechazarSolicitud,
                        icon: const Icon(Icons.close),
                        label: const Text('Rechazar'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red, width: 2),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _procesando ? null : _aprobarSolicitud,
                        icon: const Icon(Icons.check),
                        label: const Text('Aprobar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildSeccion(String titulo, IconData icon, Color color, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: color.withAlpha((0.3 * 255).toInt())),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withAlpha((0.1 * 255).toInt()),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  titulo,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatearFecha(String? fecha) {
    if (fecha == null) return 'N/A';
    try {
      final dt = DateTime.parse(fecha);
      return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return fecha;
    }
  }
}
