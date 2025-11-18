import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';
import '../config/app_config.dart';

class EditarTemporadaScreen extends StatefulWidget {
  final dynamic temporada;
  const EditarTemporadaScreen({super.key, required this.temporada});

  @override
  State<EditarTemporadaScreen> createState() => _EditarTemporadaScreenState();
}

class _EditarTemporadaScreenState extends State<EditarTemporadaScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late String nombre;
  late String? descripcion;
  DateTime? fechaInicio;
  DateTime? fechaFin;
  File? imagenFile;
  String? urlImagenActual;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    // Inicializar con valores actuales
    nombre = widget.temporada['nombre'] ?? '';
    descripcion = widget.temporada['descripcion'];
    urlImagenActual = widget.temporada['imagen'];
    
    // Parsear fechas
    if (widget.temporada['fecha_inicio'] != null) {
      fechaInicio = DateTime.parse(widget.temporada['fecha_inicio']);
    }
    if (widget.temporada['fecha_fin'] != null) {
      fechaFin = DateTime.parse(widget.temporada['fecha_fin']);
    }
  }

  Future<void> seleccionarImagen() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        imagenFile = File(pickedFile.path);
        urlImagenActual = null; // Limpiar URL actual si se selecciona nueva imagen
      });
    }
  }

  Future<String?> subirImagen(File imagen) async {
    final uri = Uri.parse(AppConfig.uploadUrl);
    final request = http.MultipartRequest('POST', uri);
    request.files.add(await http.MultipartFile.fromPath('file', imagen.path));
    try {
      final response = await request.send();
      if (response.statusCode == 200) {
        final respStr = await response.stream.bytesToString();
        final respJson = jsonDecode(respStr);
        return respJson['url'] ?? respJson['path'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> actualizarTemporada() async {
    if (!_formKey.currentState!.validate()) return;
    if (fechaInicio == null || fechaFin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debes seleccionar fechas de inicio y fin')),
      );
      return;
    }
    
    setState(() => loading = true);
    
    String? urlImagen = urlImagenActual;
    
    // Si se seleccionó nueva imagen, subirla
    if (imagenFile != null) {
      urlImagen = await subirImagen(imagenFile!);
      if (urlImagen == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error al subir imagen')),
          );
        }
        setState(() => loading = false);
        return;
      }
    }

    try {
      final res = await ApiService.patch('/temporada/${widget.temporada['id_temporada']}', {
        'nombre': nombre,
        'descripcion': descripcion,
        'imagen': urlImagen ?? '',
        'fecha_inicio': fechaInicio!.toIso8601String(),
        'fecha_fin': fechaFin!.toIso8601String(),
      });
      
      if (!mounted) return;
      
      if (res.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Temporada actualizada exitosamente')),
        );
        Navigator.pop(context, true); // Regresar e indicar que se actualizó
      } else {
        final error = jsonDecode(res.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${error['mensaje']}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar Temporada')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                initialValue: nombre,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (v) => v == null || v.trim().isEmpty ? 'Campo requerido' : null,
                onChanged: (v) => nombre = v,
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: descripcion,
                decoration: const InputDecoration(labelText: 'Descripción'),
                onChanged: (v) => descripcion = v,
              ),
              const SizedBox(height: 16),
              ListTile(
                title: Text(fechaInicio == null 
                  ? 'Fecha de inicio' 
                  : 'Inicio: ${fechaInicio!.day}/${fechaInicio!.month}/${fechaInicio!.year}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: fechaInicio ?? DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) setState(() => fechaInicio = picked);
                },
              ),
              ListTile(
                title: Text(fechaFin == null 
                  ? 'Fecha de fin' 
                  : 'Fin: ${fechaFin!.day}/${fechaFin!.month}/${fechaFin!.year}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: fechaFin ?? fechaInicio ?? DateTime.now(),
                    firstDate: fechaInicio ?? DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) setState(() => fechaFin = picked);
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton.icon(
                    icon: const Icon(Icons.image),
                    label: const Text('Cambiar imagen'),
                    onPressed: seleccionarImagen,
                  ),
                  const SizedBox(width: 16),
                  if (imagenFile != null)
                    SizedBox(
                      width: 60,
                      height: 60,
                      child: Image.file(imagenFile!, fit: BoxFit.cover),
                    )
                  else if (urlImagenActual != null && urlImagenActual!.isNotEmpty)
                    SizedBox(
                      width: 60,
                      height: 60,
                      child: Image.network(
                        urlImagenActual!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => 
                          const Icon(Icons.broken_image),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 32),
              loading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      icon: const Icon(Icons.save),
                      label: const Text('Actualizar Temporada'),
                      onPressed: actualizarTemporada,
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
