import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:convert';
import '../services/api_service.dart';

class CanjearCajeroScreen extends StatefulWidget {
  const CanjearCajeroScreen({super.key});

  @override
  State<CanjearCajeroScreen> createState() => _CanjearCajeroScreenState();
}

class _CanjearCajeroScreenState extends State<CanjearCajeroScreen> {
  final TextEditingController _codigoController = TextEditingController();
  bool _isScanning = false;
  bool _cargandoCliente = false;
  bool _cargandoProductos = false;
  
  Map<String, dynamic>? _clienteInfo;
  String? _codigoClienteActual;
  int _saldoPuntos = 0;
  List<Map<String, dynamic>> _productos = [];

  @override
  void initState() {
    super.initState();
    _cargarProductos();
  }

  @override
  void dispose() {
    _codigoController.dispose();
    super.dispose();
  }

  Future<void> _cargarProductos() async {
    setState(() => _cargandoProductos = true);

    try {
      final res = await ApiService.get('/producto');
      if (res.statusCode == 200) {
        final List<dynamic> data = jsonDecode(res.body);
        if (mounted) {
          setState(() {
            _productos = data
                .where((p) => p['disponible'] == true)
                .map((p) => Map<String, dynamic>.from(p))
                .toList();
            _cargandoProductos = false;
          });
        }
      }
    } catch (e) {
      debugPrint('Error al cargar productos: $e');
      if (mounted) {
        setState(() => _cargandoProductos = false);
      }
    }
  }

  void _onQRScanned(BarcodeCapture capture) {
    if (!_isScanning) return;

    final String? code = capture.barcodes.firstOrNull?.rawValue;
    if (code != null && code.isNotEmpty) {
      setState(() => _isScanning = false);
      _codigoController.text = code;
      _buscarCliente(code);
    }
  }

  Future<void> _buscarCliente(String codigo) async {
    if (codigo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa un código de cliente')),
      );
      return;
    }

    setState(() => _cargandoCliente = true);

    try {
      final res = await ApiService.get('/usuario/buscar?codigo=$codigo');

      if (res.statusCode == 200) {
        final cliente = jsonDecode(res.body);
        
        // Obtener saldo de puntos
        final resPuntos = await ApiService.get('/puntos/saldo?codigo_cliente=$codigo');
        int saldo = 0;
        if (resPuntos.statusCode == 200) {
          final dataPuntos = jsonDecode(resPuntos.body);
          saldo = dataPuntos['saldo_total'] ?? 0;
        }

        if (mounted) {
          setState(() {
            _clienteInfo = cliente;
            _codigoClienteActual = codigo;
            _saldoPuntos = saldo;
            _cargandoCliente = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _clienteInfo = null;
            _codigoClienteActual = null;
            _saldoPuntos = 0;
            _cargandoCliente = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cliente no encontrado')),
          );
        }
      }
    } catch (e) {
      debugPrint('Error al buscar cliente: $e');
      if (mounted) {
        setState(() => _cargandoCliente = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _canjearProducto(Map<String, dynamic> producto) async {
    if (_codigoClienteActual == null) return;

    final puntosRequeridos = producto['puntos_requeridos'] ?? 0;
    
    if (_saldoPuntos < puntosRequeridos) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Puntos insuficientes. Necesita $puntosRequeridos puntos'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Confirmar canje
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Canje'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Cliente: ${_clienteInfo?['nombre']}'),
            const SizedBox(height: 8),
            Text('Producto: ${producto['nombre']}'),
            const SizedBox(height: 8),
            Text('Puntos a descontar: $puntosRequeridos'),
            const SizedBox(height: 8),
            Text('Saldo actual: $_saldoPuntos'),
            Text('Saldo después: ${_saldoPuntos - puntosRequeridos}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      final body = {
        'codigo_cliente': _codigoClienteActual,
        'id_producto': producto['id_producto'],
      };

      final res = await ApiService.post('/puntos/canjear', body);

      if (res.statusCode == 200 || res.statusCode == 201) {
        final data = jsonDecode(res.body);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ Producto canjeado: ${data['producto']}'),
              backgroundColor: Colors.green,
            ),
          );
          
          // Actualizar saldo
          setState(() {
            _saldoPuntos = data['saldo_nuevo'] ?? 0;
          });
        }
      } else {
        final error = jsonDecode(res.body);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${error['mensaje']}')),
          );
        }
      }
    } catch (e) {
      debugPrint('Error al canjear: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al canjear: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Canjear Producto'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Sección de escaneo
            if (_isScanning) ...[
              const Text(
                'Escanea el QR del cliente',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                height: 300,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.green, width: 3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: MobileScanner(
                    onDetect: _onQRScanned,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => setState(() => _isScanning = false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Cancelar Escaneo'),
              ),
            ] else ...[
              // Input manual
              const Text(
                'Código del Cliente',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _codigoController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: const InputDecoration(
                        hintText: 'Ej: 149812',
                        border: OutlineInputBorder(),
                        counterText: '',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => setState(() => _isScanning = true),
                    icon: const Icon(Icons.qr_code_scanner, size: 32),
                    color: Colors.green,
                    tooltip: 'Escanear QR',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _cargandoCliente
                    ? null
                    : () => _buscarCliente(_codigoController.text),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _cargandoCliente
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Buscar Cliente', style: TextStyle(fontSize: 16)),
              ),
            ],

            // Información del cliente
            if (_clienteInfo != null) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.green.shade100,
                          child: const Icon(Icons.person, size: 30, color: Colors.green),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _clienteInfo!['nombre'] ?? 'Cliente',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Código: ${_clienteInfo!['codigo_cliente']}',
                                style: TextStyle(color: Colors.grey.shade700),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.stars, color: Colors.amber, size: 28),
                        const SizedBox(width: 8),
                        Text(
                          '$_saldoPuntos puntos',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              const Text(
                'Productos Disponibles',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              
              // Lista de productos
              if (_cargandoProductos)
                const Center(child: CircularProgressIndicator())
              else if (_productos.isEmpty)
                const Center(child: Text('No hay productos disponibles'))
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _productos.length,
                  itemBuilder: (context, index) {
                    final producto = _productos[index];
                    final puntosReq = producto['puntos_requeridos'] ?? 0;
                    final disponible = _saldoPuntos >= puntosReq;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: disponible
                                ? Colors.green.shade100
                                : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.card_giftcard,
                            color: disponible ? Colors.green : Colors.grey,
                          ),
                        ),
                        title: Text(
                          producto['nombre'] ?? '',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (producto['descripcion'] != null)
                              Text(producto['descripcion']),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.stars, size: 16, color: Colors.amber),
                                const SizedBox(width: 4),
                                Text(
                                  '$puntosReq puntos',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: disponible ? Colors.green : Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        trailing: ElevatedButton(
                          onPressed: disponible
                              ? () => _canjearProducto(producto)
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Canjear'),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ],
        ),
      ),
    );
  }
}
