import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class DetalleTemporadaScreen extends StatefulWidget {
  final dynamic temporada;
  const DetalleTemporadaScreen({super.key, required this.temporada});

  @override
  State<DetalleTemporadaScreen> createState() => _DetalleTemporadaScreenState();
}

class _DetalleTemporadaScreenState extends State<DetalleTemporadaScreen> {
  bool loading = false;
  List<dynamic> productos = [];

  @override
  void initState() {
    super.initState();
    fetchProductos();
  }

  Future<void> fetchProductos() async {
    setState(() => loading = true);
    try {
     
     
      final res = await ApiService.get('/temporada/${widget.temporada['id_temporada']}/productos');
      if (res.statusCode == 200) {
        productos = jsonDecode(res.body);
      }
    } catch (e) {
      // Error al cargar productos
    }
    setState(() => loading = false);
  }

  void _mostrarProductosWooCommerce() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ProductosWooCommerceScreen(
          idTemporada: widget.temporada['id_temporada'],
          onProductoAgregado: fetchProductos,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.temporada;
    final esActiva = t['activa'] == true;
    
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
          // Badge de estado en el AppBar
          Center(
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: esActiva ? Colors.green : Colors.grey.shade600,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                esActiva ? 'ACTIVA' : 'INACTIVA',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Agregar productos',
            onPressed: _mostrarProductosWooCommerce,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (t['imagen'] != null && t['imagen'].toString().isNotEmpty)
            Image.network(
              t['imagen'],
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 200,
                color: Colors.grey.shade300,
                child: const Icon(Icons.broken_image, size: 50),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t['nombre'] ?? 'Sin nombre',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (t['descripcion'] != null)
                  Text(
                    t['descripcion'],
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 16, color: Colors.blue),
                    const SizedBox(width: 4),
                    Text('Inicio: ${t['fecha_inicio'] ?? 'N/A'}'),
                    const SizedBox(width: 16),
                    const Icon(Icons.event, size: 16, color: Colors.red),
                    const SizedBox(width: 4),
                    Text('Fin: ${t['fecha_fin'] ?? 'N/A'}'),
                  ],
                ),
                const Divider(height: 32),
                const Text(
                  'Productos en esta temporada:',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : productos.isEmpty
                    ? const Center(child: Text('No hay productos en esta temporada.'))
                    : ListView.builder(
                        itemCount: productos.length,
                        itemBuilder: (context, idx) {
                          final p = productos[idx];
                          return ListTile(
                            leading: p['imagen'] != null
                                ? Image.network(p['imagen'], width: 50, height: 50, fit: BoxFit.cover)
                                : const Icon(Icons.image),
                            title: Text(p['nombre'] ?? 'Sin nombre'),
                            subtitle: Text('Puntos: ${p['puntos_requeridos'] ?? 'N/A'}'),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

// Pantalla completa para mostrar productos de WooCommerce y agregarlos a la temporada
class ProductosWooCommerceScreen extends StatefulWidget {
  final int idTemporada;
  final VoidCallback onProductoAgregado;
  const ProductosWooCommerceScreen({
    super.key,
    required this.idTemporada,
    required this.onProductoAgregado,
  });

  @override
  State<ProductosWooCommerceScreen> createState() => _ProductosWooCommerceScreenState();
}

class _ProductosWooCommerceScreenState extends State<ProductosWooCommerceScreen> {
  bool loading = false;
  bool loadingMore = false;
  List<dynamic> productosWoo = [];
  List<dynamic> productosFiltrados = [];
  String searchQuery = '';
  int currentPage = 1;
  int totalPages = 1;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    fetchProductosWoo();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      if (!loadingMore && currentPage < totalPages && searchQuery.isEmpty) {
        _loadMoreProducts();
      }
    }
  }

  Future<void> _loadMoreProducts() async {
    if (loadingMore) return;
    setState(() => loadingMore = true);
    try {
      final res = await ApiService.get('/producto/woocommerce?page=${currentPage + 1}&per_page=20');
      if (res.statusCode == 200) {
        final result = jsonDecode(res.body);
        setState(() {
          productosWoo.addAll(result['products']);
          productosFiltrados = productosWoo;
          currentPage = result['currentPage'];
          totalPages = result['totalPages'];
        });
      }
    } catch (e) {
      // Error al cargar más productos
    }
    setState(() => loadingMore = false);
  }

  Future<void> fetchProductosWoo() async {
    setState(() => loading = true);
    try {
      final res = await ApiService.get('/producto/woocommerce?page=1&per_page=20');
      if (res.statusCode == 200) {
        final result = jsonDecode(res.body);
        productosWoo = result['products'];
        productosFiltrados = productosWoo;
        currentPage = result['currentPage'];
        totalPages = result['totalPages'];
      }
    } catch (e) {
      // Error al cargar productos WooCommerce
    }
    setState(() => loading = false);
  }

  void filtrarProductos(String query) {
    setState(() {
      searchQuery = query;
      if (query.isEmpty) {
        productosFiltrados = productosWoo;
      } else {
        productosFiltrados = productosWoo.where((p) {
          final nombre = (p['name'] ?? '').toString().toLowerCase();
          return nombre.contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  Future<void> agregarProducto(dynamic productoWoo) async {
    // Mostrar diálogo para ingresar puntos requeridos
    final TextEditingController puntosController = TextEditingController();
    
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Agregar ${productoWoo['name']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Precio: Q${productoWoo['price'] ?? '0'}'),
            const SizedBox(height: 16),
            TextField(
              controller: puntosController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Puntos requeridos',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Agregar'),
          ),
        ],
      ),
    );

    if (confirmar != true || puntosController.text.isEmpty) return;

    try {
      final puntosRequeridos = int.tryParse(puntosController.text);
      if (puntosRequeridos == null || puntosRequeridos <= 0) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Ingresa un número válido de puntos')),
          );
        }
        return;
      }

      // Enviar al backend
      final body = {
        'id_temporada': widget.idTemporada,
        'productoWoo': productoWoo,
        'puntos_requeridos': puntosRequeridos,
      };

      final res = await ApiService.post('/producto/agregar-woo-a-temporada', body);
      
      if (mounted) {
        if (res.statusCode == 201) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${productoWoo['name']} agregado exitosamente')),
          );
          widget.onProductoAgregado();
          Navigator.pop(context);
        } else if (res.statusCode == 409) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('El producto ya está vinculado a esta temporada')),
          );
        } else {
          final error = jsonDecode(res.body);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${error['mensaje']}')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al agregar producto')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Productos de WooCommerce'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Selecciona productos para agregar a la temporada',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                hintText: 'Buscar producto...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
              onChanged: filtrarProductos,
            ),
            const SizedBox(height: 16),
            Text(
              'Mostrando ${productosFiltrados.length} de ${productosWoo.length} productos',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : productosFiltrados.isEmpty
                      ? Center(
                          child: Text(
                            searchQuery.isEmpty 
                              ? 'No se encontraron productos.' 
                              : 'No hay resultados para "$searchQuery"',
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          itemCount: productosFiltrados.length + (loadingMore ? 1 : 0),
                          itemBuilder: (context, idx) {
                            if (idx == productosFiltrados.length) {
                              return const Padding(
                                padding: EdgeInsets.all(16.0),
                                child: Center(child: CircularProgressIndicator()),
                              );
                            }
                            final p = productosFiltrados[idx];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: p['images'] != null && p['images'].isNotEmpty
                                    ? Image.network(
                                        p['images'][0]['src'],
                                        width: 50,
                                        height: 50,
                                        fit: BoxFit.cover,
                                      )
                                    : const Icon(Icons.image),
                                title: Text(p['name'] ?? ''),
                                subtitle: Text(p['price'] != null ? 'Q${p['price']}' : 'Sin precio'),
                                trailing: ElevatedButton(
                                  child: const Text('Agregar'),
                                  onPressed: () => agregarProducto(p),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
