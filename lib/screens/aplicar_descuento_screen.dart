import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:convert';
import '../services/api_service.dart';

class AplicarDescuentoScreen extends StatefulWidget {
  const AplicarDescuentoScreen({super.key});

  @override
  State<AplicarDescuentoScreen> createState() => _AplicarDescuentoScreenState();
}

class _AplicarDescuentoScreenState extends State<AplicarDescuentoScreen> {
  final TextEditingController _codigoController = TextEditingController();
  final TextEditingController _montoCompraController = TextEditingController();
  final TextEditingController _puntosUsarController = TextEditingController();
  
  bool _isScanning = false;
  bool _cargandoCliente = false;
  
  Map<String, dynamic>? _clienteInfo;
  String? _codigoClienteActual;
  int _saldoPuntos = 0;
  double _equivalenciaPunto = 0.0;
  double _descuentoCalculado = 0.0;
  double _montoFinal = 0.0;

  @override
  void dispose() {
    _codigoController.dispose();
    _montoCompraController.dispose();
    _puntosUsarController.dispose();
    super.dispose();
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

        // Obtener configuración para saber equivalencia
        final resConfig = await ApiService.get('/configuracion_puntos');
        double equivalencia = 0.0;
        if (resConfig.statusCode == 200) {
          final configs = jsonDecode(resConfig.body) as List;
          if (configs.isNotEmpty) {
            final puntosXQuetzal = configs.first['puntos_por_quetzal'] ?? 10;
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

    // Confirmar aplicación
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
          
          // Actualizar saldo y limpiar formulario
          setState(() {
            _saldoPuntos = data['saldo_puntos_nuevo'] ?? 0;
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
        title: const Text('Aplicar Descuento con Puntos'),
        backgroundColor: Colors.orange,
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
                  border: Border.all(color: Colors.orange, width: 3),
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
                    color: Colors.orange,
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
                  backgroundColor: Colors.orange,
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
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.orange.shade100,
                          child: const Icon(Icons.person, size: 30, color: Colors.orange),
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
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                    if (_equivalenciaPunto > 0) ...[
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
              const Text(
                'Datos de la Compra',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              
              // Monto de compra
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
              
              // Puntos a usar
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
              
              // Resumen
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
}
