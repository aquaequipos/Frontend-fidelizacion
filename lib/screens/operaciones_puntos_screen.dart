import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:convert';
import '../services/api_service.dart';

class OperacionesPuntosScreen extends StatefulWidget {
  const OperacionesPuntosScreen({super.key});

  @override
  State<OperacionesPuntosScreen> createState() => _OperacionesPuntosScreenState();
}

class _OperacionesPuntosScreenState extends State<OperacionesPuntosScreen> {
  final TextEditingController _codigoController = TextEditingController();
  final TextEditingController _montoCompraController = TextEditingController();
  final TextEditingController _puntosUsarController = TextEditingController();
  
  bool _isScanning = false;
  bool _cargandoCliente = false;
  bool _cargandoProductos = false;
  
  String _tipoOperacion = 'canjear'; // 'canjear' o 'descuento'
  Map<String, dynamic>? _clienteInfo;
  String? _codigoClienteActual;
  int _saldoPuntos = 0;
  double _equivalenciaPunto = 0.0;
  double _descuentoCalculado = 0.0;
  double _montoFinal = 0.0;
  List<Map<String, dynamic>> _productos = [];

  @override
  void initState() {
    super.initState();
    _cargarProductos();
  }

  @override
  void dispose() {
    _codigoController.dispose();
    _montoCompraController.dispose();
    _puntosUsarController.dispose();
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
          final saldoValue = dataPuntos['saldo_total'];
          saldo = saldoValue is int ? saldoValue : (saldoValue is String ? int.tryParse(saldoValue) ?? 0 : 0);
        }

        // Obtener configuración para saber equivalencia
        final resConfig = await ApiService.get('/configuracion_puntos');
        double equivalencia = 0.0;
        if (resConfig.statusCode == 200) {
          final configs = jsonDecode(resConfig.body) as List;
          if (configs.isNotEmpty) {
            final puntosXQuetzalValue = configs.first['puntos_por_quetzal'];
            final puntosXQuetzal = puntosXQuetzalValue is int 
                ? puntosXQuetzalValue 
                : (puntosXQuetzalValue is String ? int.tryParse(puntosXQuetzalValue) ?? 10 : 10);
            equivalencia = 1 / puntosXQuetzal;
          }
        }

        if (mounted) {
          setState(() {
            _clienteInfo = cliente;
            _codigoClienteActual = codigo;
            _saldoPuntos = saldo;
            _equivalenciaPunto = equivalencia;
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

  void _calcularDescuento() {
    if (_puntosUsarController.text.isEmpty || _montoCompraController.text.isEmpty) {
      return;
    }

    final puntosUsar = int.tryParse(_puntosUsarController.text) ?? 0;
    final montoCompra = double.tryParse(_montoCompraController.text) ?? 0.0;

    if (puntosUsar > _saldoPuntos) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Puntos insuficientes. Saldo: $_saldoPuntos'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final descuento = puntosUsar * _equivalenciaPunto;
    final montoFinal = montoCompra - descuento;

    setState(() {
      _descuentoCalculado = descuento;
      _montoFinal = montoFinal;
    });
  }

  Future<void> _canjearProducto(Map<String, dynamic> producto) async {
    if (_codigoClienteActual == null) return;

    final puntosReqValue = producto['puntos_requeridos'];
    final puntosRequeridos = puntosReqValue is int 
        ? puntosReqValue 
        : (puntosReqValue is String ? int.tryParse(puntosReqValue) ?? 0 : 0);
    
    if (_saldoPuntos < puntosRequeridos) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Puntos insuficientes. Necesita $puntosRequeridos puntos'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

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
          
          final saldoNuevoValue = data['saldo_nuevo'];
          setState(() {
            _saldoPuntos = saldoNuevoValue is int 
                ? saldoNuevoValue 
                : (saldoNuevoValue is String ? int.tryParse(saldoNuevoValue) ?? 0 : 0);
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

  Future<void> _aplicarDescuento() async {
    if (_codigoClienteActual == null) return;

    final puntosUsar = int.tryParse(_puntosUsarController.text) ?? 0;
    final montoCompra = double.tryParse(_montoCompraController.text) ?? 0.0;

    if (puntosUsar <= 0 || montoCompra <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa valores válidos')),
      );
      return;
    }

    if (puntosUsar > _saldoPuntos) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Puntos insuficientes'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Descuento'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Cliente: ${_clienteInfo?['nombre']}'),
            const Divider(),
            Text('Monto de compra: Q${montoCompra.toStringAsFixed(2)}'),
            Text('Puntos a usar: $puntosUsar'),
            Text('Descuento: Q${_descuentoCalculado.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
            const Divider(),
            Text('Monto final: Q${_montoFinal.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Saldo después: ${_saldoPuntos - puntosUsar} puntos'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Aplicar Descuento'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      final body = {
        'codigo_cliente': _codigoClienteActual,
        'puntos_a_usar': puntosUsar,
        'monto_compra': montoCompra,
      };

      final res = await ApiService.post('/puntos/descuento', body);

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ ${data['mensaje']}'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 4),
            ),
          );
          
          final saldoNuevoValue = data['saldo_puntos_nuevo'];
          setState(() {
            _saldoPuntos = saldoNuevoValue is int 
                ? saldoNuevoValue 
                : (saldoNuevoValue is String ? int.tryParse(saldoNuevoValue) ?? 0 : 0);
            _montoCompraController.clear();
            _puntosUsarController.clear();
            _descuentoCalculado = 0.0;
            _montoFinal = 0.0;
          });
        }
      } else {
        final error = jsonDecode(res.body);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${error['mensaje']}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error al aplicar descuento: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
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
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Selector de tipo de operación
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.purple),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tipo de Operación',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _tipoOperacion = 'canjear'),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: _tipoOperacion == 'canjear' ? Colors.green : Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: _tipoOperacion == 'canjear' ? Colors.green : Colors.grey.shade300,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.card_giftcard,
                                  color: _tipoOperacion == 'canjear' ? Colors.white : Colors.green,
                                  size: 32,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Canjear\nProducto',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: _tipoOperacion == 'canjear' ? Colors.white : Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _tipoOperacion = 'descuento'),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: _tipoOperacion == 'descuento' ? Colors.orange : Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: _tipoOperacion == 'descuento' ? Colors.orange : Colors.grey.shade300,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.discount,
                                  color: _tipoOperacion == 'descuento' ? Colors.white : Colors.orange,
                                  size: 32,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Aplicar\nDescuento',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: _tipoOperacion == 'descuento' ? Colors.white : Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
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
                  border: Border.all(color: const Color(0xFF0027A5), width: 3),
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
                    color: Colors.purple,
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
                  backgroundColor: const Color(0xFF0027A5),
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
                  color: Colors.purple.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.purple),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: const Color(0xFFE3F2FD),
                          child: const Icon(Icons.person, size: 30, color: Color(0xFF0098FF)),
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
                            color: Color(0xFF0098FF),
                          ),
                        ),
                      ],
                    ),
                    if (_equivalenciaPunto > 0 && _tipoOperacion == 'descuento') ...[
                      const SizedBox(height: 8),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '1 punto = Q${_equivalenciaPunto.toStringAsFixed(4)}',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Contenido según tipo de operación
              if (_tipoOperacion == 'canjear') ...[
                const Text(
                  'Productos Disponibles',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                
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
                      final puntosReqValue = producto['puntos_requeridos'];
                      final puntosReq = puntosReqValue is int 
                          ? puntosReqValue 
                          : (puntosReqValue is String ? int.tryParse(puntosReqValue) ?? 0 : 0);
                      final disponible = _saldoPuntos >= puntosReq;
                      final imagenUrl = producto['imagen_url'];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: InkWell(
                          onTap: disponible ? () => _canjearProducto(producto) : null,
                          borderRadius: BorderRadius.circular(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Imagen del producto
                              if (imagenUrl != null && imagenUrl.toString().isNotEmpty)
                                ClipRRect(
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(12),
                                    topRight: Radius.circular(12),
                                  ),
                                  child: Image.network(
                                    imagenUrl,
                                    height: 150,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        height: 150,
                                        color: Colors.grey[200],
                                        child: const Center(
                                          child: Icon(Icons.card_giftcard, size: 50, color: Colors.grey),
                                        ),
                                      );
                                    },
                                  ),
                                )
                              else
                                Container(
                                  height: 150,
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade50,
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(12),
                                      topRight: Radius.circular(12),
                                    ),
                                  ),
                                  child: const Center(
                                    child: Icon(Icons.card_giftcard, size: 60, color: Colors.green),
                                  ),
                                ),
                              
                              // Información del producto
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Nombre
                                    Text(
                                      producto['nombre'] ?? '',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 12),
                                    
                                    // Puntos requeridos
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.stars,
                                          size: 24,
                                          color: disponible ? Colors.amber : Colors.grey,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '$puntosReq puntos',
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: disponible ? Colors.green : Colors.red,
                                          ),
                                        ),
                                        const Spacer(),
                                        
                                        // Botón canjear
                                        ElevatedButton.icon(
                                          onPressed: disponible ? () => _canjearProducto(producto) : null,
                                          icon: const Icon(Icons.card_giftcard, size: 18),
                                          label: const Text('Canjear'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: disponible ? Colors.green : Colors.grey,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                          ),
                                        ),
                                      ],
                                    ),
                                    
                                    // Indicador de disponibilidad
                                    if (!disponible) ...[
                                      const SizedBox(height: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: Colors.red.shade50,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: Colors.red.shade200),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.info_outline, size: 16, color: Colors.red.shade700),
                                            const SizedBox(width: 6),
                                            Text(
                                              'Necesitas ${puntosReq - _saldoPuntos} puntos más',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.red.shade700,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
              ] else ...[
                // Formulario de descuento
                const Text(
                  'Datos de la Compra',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                
                // Sugerencias de conversión
                if (_equivalenciaPunto > 0) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.lightbulb_outline, color: Colors.blue.shade700, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Sugerencias de Conversión',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildSugerenciaChip(100, _equivalenciaPunto),
                            _buildSugerenciaChip(500, _equivalenciaPunto),
                            _buildSugerenciaChip(1000, _equivalenciaPunto),
                            _buildSugerenciaChip(2000, _equivalenciaPunto),
                            _buildSugerenciaChip(5000, _equivalenciaPunto),
                            _buildSugerenciaChip(10000, _equivalenciaPunto),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                
                TextField(
                  controller: _montoCompraController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Monto de compra (Q)',
                    hintText: '100.00',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                  onChanged: (_) => _calcularDescuento(),
                ),
                
                const SizedBox(height: 16),
                
                TextField(
                  controller: _puntosUsarController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Puntos a usar (máx: $_saldoPuntos)',
                    hintText: '0',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.stars),
                  ),
                  onChanged: (_) => _calcularDescuento(),
                ),
                
                const SizedBox(height: 16),
                
                ElevatedButton(
                  onPressed: _calcularDescuento,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Calcular Descuento'),
                ),
                
                if (_descuentoCalculado > 0) ...[
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green, width: 2),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Resumen del Descuento',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(height: 24),
                        _buildResumenRow('Monto original:', 'Q${_montoCompraController.text}'),
                        const SizedBox(height: 8),
                        _buildResumenRow('Descuento:', '- Q${_descuentoCalculado.toStringAsFixed(2)}',
                            color: Colors.green),
                        const Divider(height: 16),
                        _buildResumenRow('TOTAL A PAGAR:', 'Q${_montoFinal.toStringAsFixed(2)}',
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _aplicarDescuento,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'Aplicar Descuento',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResumenRow(String label, String valor, {Color? color, double fontSize = 16, FontWeight? fontWeight}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: fontSize, fontWeight: fontWeight)),
        Text(valor, style: TextStyle(fontSize: fontSize, fontWeight: fontWeight, color: color)),
      ],
    );
  }

  Widget _buildSugerenciaChip(int puntos, double equivalencia) {
    final quetzales = puntos * equivalencia;
    final puedeUsar = puntos <= _saldoPuntos;
    
    return InkWell(
      onTap: puedeUsar ? () {
        setState(() {
          _puntosUsarController.text = puntos.toString();
          _calcularDescuento();
        });
      } : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: puedeUsar ? Colors.blue.shade100 : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: puedeUsar ? Colors.blue.shade400 : Colors.grey.shade400,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.stars,
              size: 16,
              color: puedeUsar ? Colors.blue.shade700 : Colors.grey.shade600,
            ),
            const SizedBox(width: 4),
            Text(
              '$puntos pts',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: puedeUsar ? Colors.blue.shade700 : Colors.grey.shade600,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '=',
              style: TextStyle(
                fontSize: 12,
                color: puedeUsar ? Colors.blue.shade600 : Colors.grey.shade500,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              'Q${quetzales.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: puedeUsar ? Colors.green.shade700 : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
