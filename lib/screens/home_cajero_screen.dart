import 'package:flutter/material.dart';
import 'dart:convert';
import 'profile_screen.dart';
import 'dar_puntos_screen.dart';
import 'operaciones_puntos_screen.dart';
import 'detalle_noticia_screen.dart';
import '../services/api_service.dart';
import '../widgets/theme_switcher.dart';

class HomeCajeroScreen extends StatefulWidget {
  final String? name;
  final String? email;
  final String? photoUrl;
  final String? role;
  final String? codigoCliente;
  final String? firebaseUid;
  final VoidCallback? onLogout;

  const HomeCajeroScreen({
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
  State<HomeCajeroScreen> createState() => _HomeCajeroScreenState();
}

class _HomeCajeroScreenState extends State<HomeCajeroScreen> {
  int _selectedIndex = 0;

  List<Widget> get _pages => [
    const _DashboardCajeroView(),
    DarPuntosScreen(),
    OperacionesPuntosScreen(),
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
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            label: 'Dar Puntos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: 'Operaciones',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}

class _DashboardCajeroView extends StatefulWidget {
  const _DashboardCajeroView();

  @override
  State<_DashboardCajeroView> createState() => _DashboardCajeroViewState();
}

class _DashboardCajeroViewState extends State<_DashboardCajeroView> {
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
            onPressed: _cargarNoticias,
            tooltip: 'Refrescar',
          ),
          const ThemeSwitcherIconButton(),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _cargarNoticias,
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
