import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import '../services/api_service.dart';
import '../config/app_config.dart';

class DarPuntosScreen extends StatefulWidget {
  const DarPuntosScreen({super.key});

  @override
  State<DarPuntosScreen> createState() => _DarPuntosScreenState();
}

class _DarPuntosScreenState extends State<DarPuntosScreen> {
  final TextEditingController _codigoController = TextEditingController();
  final TextEditingController _montoController = TextEditingController();
  
  bool _isScanning = false;
  bool _isProcessing = false;
  String? _clienteInfo;
  String? _codigoClienteActual;
  File? _imagenComprobante;
  
  MobileScannerController cameraController = MobileScannerController();

  @override
  void dispose() {
    _codigoController.dispose();
    _montoController.dispose();
    cameraController.dispose();
    super.dispose();
  }

  void _onQRScanned(BarcodeCapture capture) {
    if (_isProcessing) return;
    
    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;
    
    final String? code = barcodes.first.rawValue;
    if (code != null && code.isNotEmpty) {
      setState(() {
        _isProcessing = true;
        _isScanning = false; // Detener el escáner inmediatamente
        _codigoController.text = code;
      });
      _buscarCliente(code);
    }
  }

  Future<void> _buscarCliente(String codigo) async {
    try {
      final res = await ApiService.get('/usuario/buscar?codigo=$codigo');
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          _clienteInfo = '${data['nombre']} - ${data['correo']}';
          _codigoClienteActual = codigo;
          _isProcessing = false;
        });
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cliente no encontrado')),
          );
        }
        setState(() {
          _isProcessing = false;
          _codigoController.clear(); // Limpiar el código
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al buscar cliente')),
        );
      }
      setState(() {
        _isProcessing = false;
        _codigoController.clear(); // Limpiar el código
      });
    }
  }

  Future<void> _seleccionarImagen(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _imagenComprobante = File(pickedFile.path);
      });
    }
  }

  void _mostrarOpcionesImagen() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Tomar foto'),
              onTap: () {
                Navigator.pop(context);
                _seleccionarImagen(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Seleccionar de galería'),
              onTap: () {
                Navigator.pop(context);
                _seleccionarImagen(ImageSource.gallery);
              },
            ),
            if (_imagenComprobante != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Quitar imagen', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _imagenComprobante = null;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<String?> _subirImagen(File imagen) async {
    final uri = Uri.parse(AppConfig.uploadUrl);
    final request = http.MultipartRequest('POST', uri);
    request.files.add(await http.MultipartFile.fromPath('file', imagen.path));
    try {
      final response = await request.send();
      final respStr = await response.stream.bytesToString();
      if (response.statusCode == 200) {
        final respJson = jsonDecode(respStr);
        return respJson['url'] ?? respJson['path'];
      }
      return null;
    } catch (e) {
      debugPrint('Error al subir imagen: $e');
      return null;
    }
  }

  Future<void> _asignarPuntos() async {
    if (_codigoClienteActual == null || _montoController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa todos los campos')),
      );
      return;
    }

    final monto = double.tryParse(_montoController.text);
    if (monto == null || monto <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa un monto válido')),
      );
      return;
    }

    debugPrint('=== ENVIAR SOLICITUD DE PUNTOS ===');
    debugPrint('Código cliente: $_codigoClienteActual');
    debugPrint('Monto: $monto');
    debugPrint('Tiene imagen: ${_imagenComprobante != null}');

    // Mostrar indicador de carga
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    try {
      String? urlImagen;

      // Si hay imagen, subirla primero
      if (_imagenComprobante != null) {
        debugPrint('Subiendo imagen del comprobante...');
        urlImagen = await _subirImagen(_imagenComprobante!);
        if (urlImagen == null) {
          if (mounted) {
            Navigator.pop(context); // Cerrar loading
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Error al subir la imagen del comprobante'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }
        debugPrint('Imagen subida exitosamente: $urlImagen');
      }

      // Crear solicitud (en lugar de asignar puntos directamente)
      final body = {
        'codigo_cliente': _codigoClienteActual,
        'monto_quetzales': monto,
        'sucursal': 'Sucursal Central',
        if (urlImagen != null) 'imagen_comprobante': urlImagen,
      };
      debugPrint('Body a enviar: $body');
      
      final res = await ApiService.post('/solicitud_puntos', body);
      debugPrint('Response status: ${res.statusCode}');
      debugPrint('Response body: ${res.body}');

      if (mounted) {
        Navigator.pop(context); // Cerrar loading
      }

      if (res.statusCode == 200 || res.statusCode == 201) {
        debugPrint('Solicitud enviada exitosamente');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Solicitud enviada. Esperando aprobación del administrador.'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 4),
            ),
          );
        }
        // Limpiar campos
        setState(() {
          _clienteInfo = null;
          _codigoClienteActual = null;
          _codigoController.clear();
          _montoController.clear();
          _imagenComprobante = null;
        });
      } else {
        final error = jsonDecode(res.body);
        debugPrint('Error del servidor: ${error['mensaje']}');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${error['mensaje']}')),
          );
        }
      }
    } catch (e) {
      debugPrint('EXCEPCIÓN al enviar solicitud: $e');
      if (mounted) {
        Navigator.pop(context); // Cerrar loading si está abierto
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al enviar solicitud: $e')),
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
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.blue, width: 2),
                ),
                clipBehavior: Clip.hardEdge,
                child: MobileScanner(
                  controller: cameraController,
                  onDetect: _onQRScanned,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isScanning = false;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Cancelar Escaneo'),
              ),
            ] else ...[
              // Botón para iniciar escaneo
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _isScanning = true;
                    _isProcessing = false;
                  });
                },
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Escanear QR del Cliente'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              const Text(
                'O ingresa el código manualmente',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              // Campo de código manual
              TextField(
                controller: _codigoController,
                decoration: InputDecoration(
                  labelText: 'Código de Cliente (6 dígitos)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.tag),
                ),
                keyboardType: TextInputType.number,
                maxLength: 10,
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () {
                  if (_codigoController.text.isNotEmpty) {
                    _buscarCliente(_codigoController.text);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Buscar Cliente'),
              ),
              const SizedBox(height: 24),
              
              // Información del cliente
              if (_clienteInfo != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green.shade200, width: 2),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green, size: 48),
                      const SizedBox(height: 8),
                      const Text(
                        'Cliente Encontrado',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(_clienteInfo!, textAlign: TextAlign.center),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                // Campo de monto
                TextField(
                  controller: _montoController,
                  decoration: InputDecoration(
                    labelText: 'Monto de la compra (Q)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.attach_money),
                    helperText: '1 punto por cada Q8',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 24),
                
                // Selector de imagen del comprobante
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.receipt_long, color: Colors.grey),
                          SizedBox(width: 8),
                          Text(
                            'Comprobante de compra',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_imagenComprobante != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            _imagenComprobante!,
                            height: 200,
                            fit: BoxFit.cover,
                          ),
                        )
                      else
                        Container(
                          height: 150,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.camera_alt, size: 50, color: Colors.grey),
                                SizedBox(height: 8),
                                Text(
                                  'Sin comprobante',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _mostrarOpcionesImagen,
                        icon: Icon(_imagenComprobante != null ? Icons.edit : Icons.add_a_photo),
                        label: Text(_imagenComprobante != null
                            ? 'Cambiar foto'
                            : 'Agregar foto del comprobante'),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Botón de enviar solicitud
                ElevatedButton.icon(
                  onPressed: _asignarPuntos,
                  icon: const Icon(Icons.send),
                  label: const Text('Enviar Solicitud'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
