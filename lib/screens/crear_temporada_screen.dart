import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';
import '../config/app_config.dart';

class CrearTemporadaScreen extends StatefulWidget {
  const CrearTemporadaScreen({super.key});

  @override
  State<CrearTemporadaScreen> createState() => _CrearTemporadaScreenState();
}

class _CrearTemporadaScreenState extends State<CrearTemporadaScreen> {
  final _formKey = GlobalKey<FormState>();
  String nombre = '';
  String descripcion = '';
  String imagenUrl = '';
  File? imagenFile;
  DateTime? fechaInicio;
  DateTime? fechaFin;
  bool loading = false;

  Future<void> seleccionarImagen() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        imagenFile = File(pickedFile.path);
      });
    }
  }

  Future<String?> subirImagen(File imagen) async {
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
      return null;
    }
  }

  Future<void> crearTemporada() async {
    if (!_formKey.currentState!.validate()) return;
    if (fechaInicio == null || fechaFin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debes seleccionar fechas de inicio y fin')),
      );
      return;
    }
    setState(() => loading = true);
    String? urlImagen;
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
      final res = await ApiService.post('/temporada', {
        'nombre': nombre,
        'descripcion': descripcion,
        'imagen': urlImagen ?? '',
        'fecha_inicio': fechaInicio!.toIso8601String(),
        'fecha_fin': fechaFin!.toIso8601String(),
      });
      if (!mounted) return;
      if (res.statusCode == 200 || res.statusCode == 201) {
        Navigator.pop(context, true); // Regresa a la pantalla anterior y actualiza
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al crear temporada')),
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
      appBar: AppBar(title: const Text('Crear Temporada')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (v) => v == null || v.trim().isEmpty ? 'Campo requerido' : null,
                onChanged: (v) => nombre = v,
              ),
              const SizedBox(height: 16),
              TextFormField(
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
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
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
                    initialDate: fechaInicio ?? DateTime.now(),
                    firstDate: fechaInicio ?? DateTime.now(),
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
                    label: const Text('Seleccionar imagen'),
                    onPressed: seleccionarImagen,
                  ),
                  const SizedBox(width: 16),
                  if (imagenFile != null)
                    SizedBox(
                      width: 60,
                      height: 60,
                      child: Image.file(imagenFile!, fit: BoxFit.cover),
                    ),
                ],
              ),
              const SizedBox(height: 32),
              loading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      icon: const Icon(Icons.save),
                      label: const Text('Crear Temporada'),
                      onPressed: crearTemporada,
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
