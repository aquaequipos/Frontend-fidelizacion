import 'package:flutter/material.dart';
import 'dart:convert';
import 'profile_screen.dart';
import 'products_screen.dart';
import 'admin_noticias_screen.dart';
import 'detalle_noticia_screen.dart';
import 'solicitudes_admin_screen.dart';
import 'gestion_usuarios_screen.dart';
import '../services/api_service.dart';
import '../services/socket_service.dart';
import '../services/notification_service.dart';
import '../widgets/theme_switcher.dart';

class HomeScreen extends StatefulWidget {
  final String? name;
  final String? email;
  final String? photoUrl;
  final String? role;
  final String? codigoCliente;
  final String? firebaseUid;
  final VoidCallback? onLogout;

  const HomeScreen({
    super.key,
    this.name,
    this.email,
    this.photoUrl,
    this.role,
    this.codigoCliente,
    this.firebaseUid,
    this.onLogout,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  int _userPoints = 0;

  @override
  void initState() {
    super.initState();
    _inicializarWebSocket();
    // Cargar puntos después de que el widget esté montado
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargarPuntos();
    });
  }

  @override
  void didUpdateWidget(HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Si el codigo_cliente cambió, recargar puntos
    if (oldWidget.codigoCliente != widget.codigoCliente && widget.codigoCliente != null) {
      _cargarPuntos();
    }
  }

  void _inicializarWebSocket() {
    SocketService.connect();
    
    // Escuchar eventos de puntos actualizados
    SocketService.onPuntosActualizados = (data) {
      debugPrint('🔔 Notificación de puntos actualizados recibida');
      debugPrint('Data completa: $data');
      
      // Verificar si es para este usuario
      final codigoActualizado = data['codigo_cliente']?.toString();
      debugPrint('Código del evento: $codigoActualizado');
      debugPrint('Código del widget: ${widget.codigoCliente}');
      
      if (codigoActualizado == widget.codigoCliente) {
        debugPrint('✅ Los puntos son para este usuario, recargando...');
        
        // Recargar puntos
        _cargarPuntos();
        
        // Verificar si es un descuento o puntos ganados
        final tipo = data['tipo']?.toString();
        
        if (tipo == 'DESCUENTO') {
          // Es un descuento aplicado
          final puntosUsados = (data['puntos'] ?? 0) is int 
              ? data['puntos'] 
              : int.tryParse(data['puntos'].toString()) ?? 0;
          final descuento = (data['descuento_quetzales'] ?? 0).toDouble();
          
          debugPrint('💳 Descuento aplicado: $puntosUsados puntos = Q$descuento');
          
          if (mounted) {
            debugPrint('📱 Mostrando notificación de descuento...');
            NotificationService.mostrarNotificacionDescuento(
              puntosUsados: puntosUsados,
              descuento: descuento,
            );
          }
        } else if (data['puntos_canjeados'] != null && data['producto'] != null) {
          // Es un canje de producto
          final puntosCanjeados = (data['puntos_canjeados'] ?? 0) is int
              ? data['puntos_canjeados']
              : int.tryParse(data['puntos_canjeados'].toString()) ?? 0;
          final nombreProducto = data['producto']?.toString() ?? 'Producto';
          
          debugPrint('🎁 Producto canjeado: $nombreProducto por $puntosCanjeados puntos');
          
          if (mounted) {
            debugPrint('📱 Mostrando notificación de canje...');
            NotificationService.mostrarNotificacionCanje(
              nombreProducto: nombreProducto,
              puntosUsados: puntosCanjeados,
            );
          }
        } else {
          // Son puntos ganados normales
          final puntosGanados = data['puntos_ganados'] ?? 0;
          final montoCompra = (data['monto_quetzales'] ?? 0).toDouble();
          final sucursal = data['sucursal'] ?? 'Tienda';
          
          debugPrint('Puntos ganados: $puntosGanados');
          debugPrint('Monto compra: $montoCompra');
          debugPrint('Sucursal: $sucursal');
          
          if (mounted) {
            debugPrint('📱 Mostrando notificación de puntos...');
            NotificationService.mostrarNotificacionPuntos(
              puntos: puntosGanados,
              monto: montoCompra,
              sucursal: sucursal,
            );
          }
        }
      } else {
        debugPrint('❌ Los puntos no son para este usuario');
      }
    };

    // Escuchar eventos de nuevas solicitudes (solo para ADMIN)
    if (widget.role == 'ADMIN') {
      SocketService.onNuevaSolicitudPuntos = (data) {
        debugPrint('🔔 Nueva solicitud de puntos recibida');
        debugPrint('Data: $data');
        
        if (mounted) {
          final cliente = data['cliente'] ?? 'Cliente';
          final puntos = data['puntos'] ?? 0;
          final monto = data['monto'] ?? 0.0;
          final cajero = data['cajero'] ?? 'Cajero';
          
          // Mostrar SnackBar con la notificación
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.approval, color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          '🔔 Nueva Solicitud',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '$cajero solicita $puntos pts para $cliente (Q${monto.toStringAsFixed(2)})',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              backgroundColor: const Color(0xFF0098FF),
              duration: const Duration(seconds: 5),
              behavior: SnackBarBehavior.floating,
              action: SnackBarAction(
                label: 'Ver',
                textColor: Colors.white,
                onPressed: () {
                  // Cambiar a la pestaña de solicitudes (índice 2)
                  setState(() {
                    _selectedIndex = 2;
                  });
                },
              ),
            ),
          );
        }
      };
    }
  }

  @override
  void dispose() {
    SocketService.onPuntosActualizados = null;
    SocketService.onNuevaSolicitudPuntos = null;
    super.dispose();
  }

  Future<void> _cargarPuntos() async {
    debugPrint('=== CARGAR PUNTOS ===');
    debugPrint('codigoCliente: ${widget.codigoCliente}');
    debugPrint('Estado montado: $mounted');
    
    if (widget.codigoCliente == null || widget.codigoCliente!.isEmpty) {
      debugPrint('ERROR: codigoCliente es null o vacío, no se pueden cargar puntos');
      return;
    }

    if (!mounted) {
      debugPrint('Widget no está montado, cancelando carga');
      return;
    }

    try {
      final url = '/puntos/saldo?codigo_cliente=${widget.codigoCliente}';
      debugPrint('URL a consultar: $url');
      
      final res = await ApiService.get(url);
      debugPrint('Response status: ${res.statusCode}');
      debugPrint('Response body: ${res.body}');
      
      if (res.statusCode == 200 && mounted) {
        final data = jsonDecode(res.body);
        debugPrint('Saldo total recibido: ${data['saldo_total']}');
        setState(() {
          _userPoints = data['saldo_total'] ?? 0;
        });
        debugPrint('✅ Puntos actualizados en el estado: $_userPoints');
      } else {
        debugPrint('ERROR: Response con código ${res.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ EXCEPCIÓN al cargar puntos: $e');
    }
  }

  List<Widget> get _pages => [
    _DashboardView(
      puntos: _userPoints,
      onRefresh: _cargarPuntos,
      role: widget.role,
    ),
    ProductsScreen(
      userPoints: _userPoints,
      role: widget.role,
      onRefreshPoints: _cargarPuntos,
    ),
    // Tercera pantalla: Solicitudes (solo ADMIN)
    if (widget.role == 'ADMIN') 
      SolicitudesAdminScreen(),
    // Cuarta pantalla: Gestión de Usuarios (solo ADMIN)
    if (widget.role == 'ADMIN') 
      const GestionUsuariosScreen(),
    ProfileScreen(
      name: widget.name,
      email: widget.email,
      photoUrl: widget.photoUrl,
      role: widget.role,
      codigoCliente: widget.codigoCliente,
      firebaseUid: widget.firebaseUid,
      onLogout: widget.onLogout,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: const Color(0xFF0098FF),
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Inicio',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Productos',
          ),
          // Tercera opción: Solicitudes (solo ADMIN)
          if (widget.role == 'ADMIN')
            const BottomNavigationBarItem(
              icon: Icon(Icons.approval),
              label: 'Solicitudes',
            ),
          // Cuarta opción: Usuarios (solo ADMIN)
          if (widget.role == 'ADMIN')
            const BottomNavigationBarItem(
              icon: Icon(Icons.people),
              label: 'Usuarios',
            ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}

class _DashboardView extends StatefulWidget {
  final int puntos;
  final VoidCallback onRefresh;
  final String? role;

  const _DashboardView({
    required this.puntos,
    required this.onRefresh,
    this.role,
  });

  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView> {
  List<dynamic> _noticias = [];
  bool _cargandoNoticias = false;

  @override
  void initState() {
    super.initState();
    _cargarNoticias();
  }

  Future<void> _cargarNoticias() async {
    if (!mounted) return;

    setState(() {
      _cargandoNoticias = true;
    });

    try {
      final res = await ApiService.get('/noticia');
      if (res.statusCode == 200 && mounted) {
        final data = jsonDecode(res.body);
        setState(() {
          // El backend devuelve un array directo, no un objeto con 'noticias'
          _noticias = data is List ? data : [];
          _cargandoNoticias = false;
        });
      }
    } catch (e) {
      debugPrint('Error al cargar noticias: $e');
      if (mounted) {
        setState(() {
          _cargandoNoticias = false;
        });
      }
    }
  }

  Future<void> _onRefresh() async {
    widget.onRefresh();
    await _cargarNoticias();
  }

  void _verDetalleNoticia(Map<String, dynamic> noticia) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetalleNoticiaScreen(noticia: noticia),
      ),
    );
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
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _onRefresh,
            tooltip: 'Refrescar',
          ),
          const ThemeSwitcherIconButton(),
        ],
      ),
      floatingActionButton: widget.role == 'ADMIN'
          ? FloatingActionButton.extended(
              onPressed: () async {
                final resultado = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminNoticiasScreen(),
                  ),
                );
                if (resultado == true) {
                  _cargarNoticias();
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('Gestionar Noticias'),
              backgroundColor: const Color(0xFF0098FF),
              foregroundColor: Colors.white,
            )
          : null,
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: CustomScrollView(
          slivers: [
            // Título de noticias
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                child: Row(
                  children: [
                    const Icon(Icons.article, color: Color(0xFF0098FF)),
                    const SizedBox(width: 8),
                    const Text(
                      'Últimas Noticias',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Lista de noticias
            if (_cargandoNoticias)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_noticias.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.article_outlined, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'No hay noticias disponibles',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final noticia = _noticias[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: InkWell(
                          onTap: () => _verDetalleNoticia(noticia),
                          borderRadius: BorderRadius.circular(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (noticia['imagen_url'] != null &&
                                  noticia['imagen_url'].toString().isNotEmpty)
                                ClipRRect(
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(12),
                                    topRight: Radius.circular(12),
                                  ),
                                  child: Image.network(
                                    noticia['imagen_url'],
                                    width: double.infinity,
                                    height: 180,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        height: 180,
                                        color: Colors.grey[200],
                                        child: const Center(
                                          child: Icon(Icons.broken_image, size: 50),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      noticia['titulo'] ?? 'Sin título',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      noticia['contenido'] ?? '',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[700],
                                      ),
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                                        const SizedBox(width: 4),
                                        Text(
                                          _formatearFecha(noticia['fecha_publicacion']),
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                        const Spacer(),
                                        TextButton(
                                          onPressed: () => _verDetalleNoticia(noticia),
                                          child: const Text('Leer más'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    childCount: _noticias.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// _CanjeView removed because the app uses `CanjeScreen()` from `canje_screen.dart`.
// If you need a small placeholder view, reintroduce it or use the real `CanjeScreen`.