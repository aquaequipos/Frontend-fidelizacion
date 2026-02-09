import 'dart:convert';
import 'package:flutter/material.dart';
import 'crear_temporada_screen.dart';
import 'editar_temporada_screen.dart';
import 'detalle_temporada_screen.dart';
import '../services/api_service.dart';

class TemporadasAdminScreen extends StatefulWidget {
  const TemporadasAdminScreen({super.key});

  @override
  State<TemporadasAdminScreen> createState() => _TemporadasAdminScreenState();
}

class _TemporadasAdminScreenState extends State<TemporadasAdminScreen> {
  bool loading = false;
  List<dynamic> temporadas = [];

  Future<void> fetchTemporadas() async {
    setState(() => loading = true);
    try {
      final res = await ApiService.get('/temporada');
      if (res.statusCode == 200) {
        temporadas = jsonDecode(res.body);
      }
    } catch (e) {
      // Puedes mostrar un error si lo deseas
    }
    setState(() => loading = false);
  }

  @override
  void initState() {
    super.initState();
    fetchTemporadas();
  }

  void _irACrearTemporada() async {
    final creado = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const CrearTemporadaScreen(),
      ),
    );
    if (creado == true) fetchTemporadas();
  }

  Future<void> _toggleActivarTemporada(dynamic temporada) async {
    final esActiva = temporada['activa'] == true;
    final accion = esActiva ? 'desactivar' : 'activar';
    
    try {
      final endpoint = esActiva 
        ? '/temporada/${temporada['id_temporada']}/desactivar'
        : '/temporada/${temporada['id_temporada']}/activar';
      
      final res = await ApiService.post(endpoint, {});
      
      if (mounted) {
        if (res.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Temporada ${esActiva ? 'desactivada' : 'activada'} exitosamente')),
          );
          fetchTemporadas();
        } else {
          final error = jsonDecode(res.body);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(error['mensaje'] ?? 'Error al $accion temporada'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al $accion temporada')),
        );
      }
    }
  }

  Future<void> _eliminarTemporada(dynamic temporada) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar'),
        content: Text('¿Eliminar la temporada "${temporada['nombre']}"?'),
        actions: [
          TextButton(
            child: const Text('Cancelar'),
            onPressed: () => Navigator.pop(context, false),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    
    if (confirm == true) {
      try {
        final res = await ApiService.delete('/temporada/${temporada['id_temporada']}');
        if (mounted) {
          if (res.statusCode == 200) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Temporada eliminada exitosamente')),
            );
            fetchTemporadas();
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error al eliminar temporada')),
          );
        }
      }
    }
  }

  Future<void> _irAEditarTemporada(dynamic temporada) async {
    final actualizado = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EditarTemporadaScreen(temporada: temporada),
      ),
    );
    if (actualizado == true) fetchTemporadas();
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
            icon: const Icon(Icons.add),
            tooltip: 'Crear temporada',
            onPressed: _irACrearTemporada,
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : temporadas.isEmpty
              ? const Center(child: Text('No hay temporadas registradas.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: temporadas.length,
                  itemBuilder: (context, idx) {
                    final t = temporadas[idx];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: InkWell(
                        onTap: () {
                          // Navegar a detalle de temporada
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => DetalleTemporadaScreen(temporada: t),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (t['imagen'] != null && t['imagen'].toString().isNotEmpty)
                              Image.network(
                                t['imagen'],
                                height: 150,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  height: 150,
                                  color: Colors.grey.shade300,
                                  child: const Icon(Icons.broken_image, size: 50),
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          t['nombre'] ?? 'Sin nombre',
                                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      // Badge de estado
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: t['activa'] == true ? Colors.green : Colors.grey,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          t['activa'] == true ? 'ACTIVA' : 'INACTIVA',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  if (t['descripcion'] != null)
                                    Text(
                                      t['descripcion'],
                                      style: const TextStyle(color: Colors.grey),
                                    ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(Icons.calendar_today, size: 16, color: Colors.blue),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Inicio: ${t['fecha_inicio'] ?? 'N/A'}',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      const SizedBox(width: 16),
                                      const Icon(Icons.event, size: 16, color: Colors.red),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Fin: ${t['fecha_fin'] ?? 'N/A'}',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      // Botón Activar/Desactivar
                                      TextButton.icon(
                                        icon: Icon(
                                          t['activa'] == true ? Icons.pause : Icons.play_arrow,
                                          size: 18,
                                        ),
                                        label: Text(t['activa'] == true ? 'Desactivar' : 'Activar'),
                                        onPressed: () => _toggleActivarTemporada(t),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.edit, color: Colors.blue),
                                        onPressed: () => _irAEditarTemporada(t),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.red),
                                        onPressed: () => _eliminarTemporada(t),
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
                ),
    );
  }
}
