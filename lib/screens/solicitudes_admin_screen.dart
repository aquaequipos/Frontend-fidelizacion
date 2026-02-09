import 'package:flutter/material.dart';
import 'dart:convert';
import '../services/api_service.dart';
import 'detalle_solicitud_screen.dart';

class SolicitudesAdminScreen extends StatefulWidget {
  const SolicitudesAdminScreen({super.key});

  @override
  State<SolicitudesAdminScreen> createState() => _SolicitudesAdminScreenState();
}

class _SolicitudesAdminScreenState extends State<SolicitudesAdminScreen> {
  List<dynamic> _solicitudesPendientes = [];
  bool _cargando = false;
  String _filtro = 'PENDIENTE'; // PENDIENTE, APROBADA, RECHAZADA, TODAS

  @override
  void initState() {
    super.initState();
    _cargarSolicitudes();
  }

  Future<void> _cargarSolicitudes() async {
    if (!mounted) return;

    setState(() {
      _cargando = true;
    });

    try {
      final endpoint = _filtro == 'TODAS' 
          ? '/solicitud_puntos/todas'
          : '/solicitud_puntos/todas?estado=$_filtro';
      
      final res = await ApiService.get(endpoint);
      
      if (res.statusCode == 200 && mounted) {
        final data = jsonDecode(res.body);
        setState(() {
          _solicitudesPendientes = data['solicitudes'] ?? [];
          _cargando = false;
        });
      }
    } catch (e) {
      debugPrint('Error al cargar solicitudes: $e');
      if (mounted) {
        setState(() {
          _cargando = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar solicitudes: $e')),
        );
      }
    }
  }

  Color _getEstadoColor(String estado) {
    switch (estado) {
      case 'PENDIENTE':
        return const Color(0xFFFF9800);
      case 'APROBADA':
        return const Color(0xFF00C4B4);
      case 'RECHAZADA':
        return const Color(0xFFE53935);
      default:
        return Colors.grey;
    }
  }

  IconData _getEstadoIcon(String estado) {
    switch (estado) {
      case 'PENDIENTE':
        return Icons.pending;
      case 'APROBADA':
        return Icons.check_circle;
      case 'RECHAZADA':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  String _formatearFecha(String? fecha) {
    if (fecha == null) return 'Fecha desconocida';
    try {
      final dt = DateTime.parse(fecha);
      final ahora = DateTime.now();
      final diferencia = ahora.difference(dt);

      if (diferencia.inDays == 0) {
        if (diferencia.inHours == 0) {
          return 'Hace ${diferencia.inMinutes} min';
        }
        return 'Hace ${diferencia.inHours}h';
      } else if (diferencia.inDays == 1) {
        return 'Ayer';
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
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _cargarSolicitudes,
            tooltip: 'Refrescar',
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtros
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color.fromRGBO(0, 152, 255, 0.1),
                  const Color.fromRGBO(0, 39, 165, 0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFiltroChip('PENDIENTE', Icons.pending, const Color(0xFFFF9800)),
                  const SizedBox(width: 8),
                  _buildFiltroChip('APROBADA', Icons.check_circle, const Color(0xFF00C4B4)),
                  const SizedBox(width: 8),
                  _buildFiltroChip('RECHAZADA', Icons.cancel, const Color(0xFFE53935)),
                  const SizedBox(width: 8),
                  _buildFiltroChip('TODAS', Icons.list, const Color(0xFF0027A5)),
                ],
              ),
            ),
          ),

          // Lista de solicitudes
          Expanded(
            child: _cargando
                ? const Center(child: CircularProgressIndicator())
                : _solicitudesPendientes.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inbox,
                              size: 80,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No hay solicitudes $_filtro',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _cargarSolicitudes,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _solicitudesPendientes.length,
                          itemBuilder: (context, index) {
                            final solicitud = _solicitudesPendientes[index];
                            final estado = solicitud['estado'] ?? 'PENDIENTE';
                            final cliente = solicitud['cliente'] ?? {};
                            final cajero = solicitud['cajero'] ?? {};

                            return Card(
                              margin: const EdgeInsets.only(bottom: 16),
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: _getEstadoColor(estado),
                                  width: 2,
                                ),
                              ),
                              child: InkWell(
                                onTap: () async {
                                  final resultado = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => DetalleSolicitudScreen(
                                        solicitud: solicitud,
                                      ),
                                    ),
                                  );
                                  if (resultado == true) {
                                    _cargarSolicitudes();
                                  }
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Header con estado
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _getEstadoColor(estado),
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  _getEstadoIcon(estado),
                                                  size: 16,
                                                  color: Colors.white,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  estado,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            _formatearFecha(solicitud['fecha_solicitud']),
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 12),
                                      const Divider(),
                                      const SizedBox(height: 12),

                                      // Cliente
                                      Row(
                                        children: [
                                          const Icon(Icons.person, size: 20, color: Color(0xFF0098FF)),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                const Text(
                                                  'Cliente',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                                Text(
                                                  cliente['nombre'] ?? 'Desconocido',
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                Text(
                                                  'Código: ${solicitud['codigo_cliente']}',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey[600],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 12),

                      // Monto y Puntos
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    const Color.fromRGBO(0, 196, 180, 0.1),
                                    const Color.fromRGBO(0, 196, 180, 0.05),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Color.fromRGBO(0, 196, 180, 0.3),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                children: [
                                  const Text(
                                    'Monto',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Q${solicitud['monto_quetzales']}',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF00C4B4),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    const Color.fromRGBO(0, 152, 255, 0.1),
                                    const Color.fromRGBO(0, 39, 165, 0.05),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Color.fromRGBO(0, 152, 255, 0.3),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                children: [
                                  const Text(
                                    'Puntos',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${solicitud['puntos_calculados']}',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0098FF),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),                                      const SizedBox(height: 12),

                                      // Cajero
                                      Row(
                                        children: [
                                          Icon(Icons.person_outline, size: 16, color: Colors.grey[600]),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Cajero: ${cajero['nombre'] ?? 'Desconocido'}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        ],
                                      ),

                                      if (solicitud['imagen_comprobante'] != null)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 8),
                                          child: Row(
                                            children: [
                                              Icon(Icons.image, size: 16, color: Colors.grey[600]),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Tiene comprobante adjunto',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey[600],
                                                  fontStyle: FontStyle.italic,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                      if (estado == 'PENDIENTE') ...[
                                        const SizedBox(height: 12),
                                        const Text(
                                          'Toca para revisar y aprobar/rechazar',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.blue,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltroChip(String label, IconData icon, Color color) {
    final isSelected = _filtro == label;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: Material(
        elevation: isSelected ? 4 : 0,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: () {
            setState(() {
              _filtro = label;
            });
            _cargarSolicitudes();
          },
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? LinearGradient(
                      colors: [
                        color,
                        Color.fromRGBO(
                          color.red,
                          color.green,
                          color.blue,
                          0.8,
                        ),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: isSelected ? null : (isDark ? Colors.grey[800] : Colors.white),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isSelected ? color : (isDark ? Colors.grey[700]! : Colors.grey[300]!),
                width: 2,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: isSelected ? Colors.white : color,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : color,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
