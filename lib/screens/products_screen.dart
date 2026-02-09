import 'package:flutter/material.dart';
import 'dart:convert';
import '../services/api_service.dart';
import 'temporadas_admin_screen.dart';

class ProductsScreen extends StatefulWidget {
  final int userPoints;
  final String? role;
  final VoidCallback? onRefreshPoints;
  
  const ProductsScreen({
    super.key,
    this.userPoints = 0,
    this.role,
    this.onRefreshPoints,
  });

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  bool loading = true;
  dynamic temporada;
  List<dynamic> productos = [];

  @override
  void initState() {
    super.initState();
    fetchTemporadaActiva();
  }

  Future<void> fetchTemporadaActiva() async {
    setState(() => loading = true);
    try {
      final res = await ApiService.get('/temporada/activa');
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        temporada = data['temporada'];
        productos = data['productos'] ?? [];
      }
    } catch (e) {
      // Error al cargar temporada activa
    }
    setState(() => loading = false);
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
            onPressed: () {
              fetchTemporadaActiva();
              if (widget.onRefreshPoints != null) {
                widget.onRefreshPoints!();
              }
            },
            tooltip: 'Refrescar',
          ),
          if (widget.role == 'ADMIN')
            IconButton(
              icon: const Icon(Icons.settings),
              tooltip: 'Gestión de temporadas',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const TemporadasAdminScreen(),
                  ),
                );
              },
            ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : temporada == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.event_busy, size: 80, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text(
                        'No hay temporadas activas',
                        style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Los productos aparecerán cuando se active una temporada',
                        style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : productos.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey.shade400),
                          const SizedBox(height: 16),
                          Text(
                            'No hay productos en esta temporada',
                            style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Banner de temporada
                        if (temporada['imagen'] != null && temporada['imagen'].toString().isNotEmpty)
                          Image.network(
                            temporada['imagen'],
                            height: 150,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                          ),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          temporada['nombre'] ?? '',
                                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                        ),
                                        if (temporada['descripcion'] != null)
                                          Text(
                                            temporada['descripcion'],
                                            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade50,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.star, color: Colors.blue, size: 20),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${widget.userPoints} Puntos',
                                          style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: GridView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.65,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 16,
                            ),
                            itemCount: productos.length,
                            itemBuilder: (context, idx) {
                              final p = productos[idx];
                              final puntosRequeridos = p['puntos_requeridos'] ?? 0;
                              final hasPoints = widget.userPoints >= puntosRequeridos;
                              return Card(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                elevation: 2,
                                child: Stack(
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ClipRRect(
                                          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                          child: p['imagen'] != null && p['imagen'].toString().isNotEmpty
                                              ? Image.network(
                                                  p['imagen'],
                                                  height: 100,
                                                  width: double.infinity,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error, stackTrace) => Container(
                                                    height: 100,
                                                    color: Colors.grey.shade200,
                                                    child: const Icon(Icons.image, size: 40),
                                                  ),
                                                )
                                              : Container(
                                                  height: 100,
                                                  color: Colors.grey.shade200,
                                                  child: const Icon(Icons.image, size: 40),
                                                ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(12.0),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                p['nombre'] ?? 'Sin nombre',
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 4),
                                              if (p['descripcion'] != null)
                                                Text(
                                                  p['descripcion'],
                                                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              const SizedBox(height: 8),
                                              Text(
                                                '$puntosRequeridos Puntos',
                                                style: TextStyle(
                                                  color: hasPoints ? Colors.blue : Colors.grey,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (!hasPoints)
                                      Positioned.fill(
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: const Color.fromRGBO(255, 255, 255, 0.8),
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                          child: const Center(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(Icons.lock, color: Colors.amber, size: 32),
                                                SizedBox(height: 8),
                                                Text(
                                                  'Puntos Insuficientes',
                                                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
    );
  }
}

// ...existing code...
