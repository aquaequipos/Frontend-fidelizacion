import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';
import '../config/app_config.dart';

class AdminNoticiasScreen extends StatefulWidget {
  const AdminNoticiasScreen({super.key});

  @override
  State<AdminNoticiasScreen> createState() => _AdminNoticiasScreenState();
}

class _AdminNoticiasScreenState extends State<AdminNoticiasScreen> {
  List<Map<String, dynamic>> _noticias = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarTodasNoticias();
  }

  Future<void> _cargarTodasNoticias() async {
    setState(() => _cargando = true);

    try {
      final res = await ApiService.get('/noticia/admin/todas');
      
      if (res.statusCode == 200) {
        final List<dynamic> data = jsonDecode(res.body);
        if (mounted) {
          setState(() {
            _noticias = data.map((n) => Map<String, dynamic>.from(n)).toList();
            _cargando = false;
          });
        }
      }
    } catch (e) {
      debugPrint('Error al cargar noticias: $e');
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  Future<void> _eliminarNoticia(int idNoticia) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Eliminación'),
        content: const Text('¿Estás seguro de que deseas eliminar esta noticia?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      final res = await ApiService.delete('/noticia/$idNoticia');

      if (res.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Noticia eliminada')),
          );
          _cargarTodasNoticias();
        }
      }
    } catch (e) {
      debugPrint('Error al eliminar: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _toggleActivo(Map<String, dynamic> noticia) async {
    try {
      final nuevoEstado = !(noticia['activo'] ?? false);
      final res = await ApiService.patch(
        '/noticia/${noticia['id_noticia']}',
        {'activo': nuevoEstado},
      );

      if (res.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(nuevoEstado ? 'Noticia activada' : 'Noticia desactivada'),
            ),
          );
          _cargarTodasNoticias();
        }
      }
    } catch (e) {
      debugPrint('Error al cambiar estado: $e');
    }
  }

  void _crearOEditarNoticia([Map<String, dynamic>? noticia]) async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FormularioNoticiaScreen(noticia: noticia),
      ),
    );

    if (resultado == true) {
      _cargarTodasNoticias();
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
            onPressed: _cargarTodasNoticias,
          ),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _noticias.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.article_outlined,
                        size: 80,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No hay noticias',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => _crearOEditarNoticia(),
                        icon: const Icon(Icons.add),
                        label: const Text('Crear Primera Noticia'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0098FF),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _noticias.length,
                  itemBuilder: (context, index) {
                    final noticia = _noticias[index];
                    final activo = noticia['activo'] ?? false;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      elevation: 2,
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: activo
                                ? const Color.fromRGBO(0, 196, 180, 0.2)
                                : Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            activo ? Icons.article : Icons.article_outlined,
                            color: activo ? const Color(0xFF00C4B4) : Colors.grey,
                          ),
                        ),
                        title: Text(
                          noticia['titulo'] ?? '',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              noticia['contenido'] ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              activo ? 'Activa' : 'Inactiva',
                              style: TextStyle(
                                fontSize: 12,
                                color: activo ? const Color(0xFF00C4B4) : const Color(0xFFE53935),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        trailing: PopupMenuButton(
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'editar',
                              child: const Row(
                                children: [
                                  Icon(Icons.edit, size: 20),
                                  SizedBox(width: 8),
                                  Text('Editar'),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'toggle',
                              child: Row(
                                children: [
                                  Icon(
                                    activo ? Icons.visibility_off : Icons.visibility,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(activo ? 'Desactivar' : 'Activar'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'eliminar',
                              child: Row(
                                children: [
                                  Icon(Icons.delete, size: 20, color: Colors.red),
                                  SizedBox(width: 8),
                                  Text('Eliminar', style: TextStyle(color: Colors.red)),
                                ],
                              ),
                            ),
                          ],
                          onSelected: (value) {
                            if (value == 'editar') {
                              _crearOEditarNoticia(noticia);
                            } else if (value == 'toggle') {
                              _toggleActivo(noticia);
                            } else if (value == 'eliminar') {
                              _eliminarNoticia(noticia['id_noticia']);
                            }
                          },
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _crearOEditarNoticia(),
        backgroundColor: const Color(0xFF0098FF),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nueva Noticia'),
      ),
    );
  }
}

// Formulario para crear/editar noticia
class FormularioNoticiaScreen extends StatefulWidget {
  final Map<String, dynamic>? noticia;

  const FormularioNoticiaScreen({super.key, this.noticia});

  @override
  State<FormularioNoticiaScreen> createState() => _FormularioNoticiaScreenState();
}

class _FormularioNoticiaScreenState extends State<FormularioNoticiaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _contenidoController = TextEditingController();
  File? _imagenFile;
  String? _imagenUrlExistente;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    if (widget.noticia != null) {
      _tituloController.text = widget.noticia!['titulo'] ?? '';
      _contenidoController.text = widget.noticia!['contenido'] ?? '';
      _imagenUrlExistente = widget.noticia!['imagen_url'];
    }
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _contenidoController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarImagen() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imagenFile = File(pickedFile.path);
      });
    }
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

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    try {
      String? urlImagen = _imagenUrlExistente;

      // Si hay una nueva imagen seleccionada, subirla
      if (_imagenFile != null) {
        urlImagen = await _subirImagen(_imagenFile!);
        if (urlImagen == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Error al subir la imagen'),
                backgroundColor: Colors.red,
              ),
            );
            setState(() => _guardando = false);
          }
          return;
        }
      }

      final body = {
        'titulo': _tituloController.text,
        'contenido': _contenidoController.text,
        'imagen_url': urlImagen ?? '',
      };

      final res = widget.noticia == null
          ? await ApiService.post('/noticia', body)
          : await ApiService.patch('/noticia/${widget.noticia!['id_noticia']}', body);

      if (res.statusCode == 200 || res.statusCode == 201) {
        if (mounted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(widget.noticia == null
                  ? 'Noticia creada exitosamente'
                  : 'Noticia actualizada exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        throw Exception('Error en la respuesta del servidor');
      }
    } catch (e) {
      debugPrint('Error al guardar: $e');
      if (mounted) {
        setState(() => _guardando = false);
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
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _tituloController,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
                maxLength: 200,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El título es requerido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contenidoController,
                decoration: const InputDecoration(
                  labelText: 'Contenido',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.article),
                  alignLabelWithHint: true,
                ),
                maxLines: 8,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El contenido es requerido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Selector de imagen
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.image, color: Colors.grey),
                        SizedBox(width: 8),
                        Text(
                          'Imagen de la noticia',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_imagenFile != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          _imagenFile!,
                          height: 200,
                          fit: BoxFit.cover,
                        ),
                      )
                    else if (_imagenUrlExistente != null && _imagenUrlExistente!.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          _imagenUrlExistente!,
                          height: 200,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 200,
                              color: Colors.grey[200],
                              child: const Icon(Icons.broken_image, size: 50),
                            );
                          },
                        ),
                      )
                    else
                      Container(
                        height: 200,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_photo_alternate, size: 50, color: Colors.grey),
                              SizedBox(height: 8),
                              Text(
                                'Sin imagen',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _seleccionarImagen,
                      icon: const Icon(Icons.photo_library),
                      label: Text(_imagenFile != null || _imagenUrlExistente != null
                          ? 'Cambiar imagen'
                          : 'Seleccionar imagen'),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _guardando ? null : _guardar,
                icon: _guardando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save),
                label: Text(_guardando ? 'Guardando...' : 'Guardar Noticia'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0098FF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
