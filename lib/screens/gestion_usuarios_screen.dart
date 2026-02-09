import 'package:flutter/material.dart';
import 'dart:convert';
import '../services/api_service.dart';

class GestionUsuariosScreen extends StatefulWidget {
  const GestionUsuariosScreen({super.key});

  @override
  State<GestionUsuariosScreen> createState() => _GestionUsuariosScreenState();
}

class _GestionUsuariosScreenState extends State<GestionUsuariosScreen> {
  List<Map<String, dynamic>> _usuarios = [];
  bool _cargando = false;
  String _filtroRol = 'TODOS'; // TODOS, ADMIN, CAJERO, CLIENTE

  @override
  void initState() {
    super.initState();
    _cargarUsuarios();
  }

  Future<void> _cargarUsuarios() async {
    setState(() => _cargando = true);

    try {
      final res = await ApiService.get('/usuario');
      if (res.statusCode == 200) {
        final List<dynamic> data = jsonDecode(res.body);
        if (mounted) {
          setState(() {
            _usuarios = data.map((u) => Map<String, dynamic>.from(u)).toList();
            _cargando = false;
          });
        }
      }
    } catch (e) {
      debugPrint('Error al cargar usuarios: $e');
      if (mounted) {
        setState(() => _cargando = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar usuarios: $e')),
        );
      }
    }
  }

  List<Map<String, dynamic>> get _usuariosFiltrados {
    if (_filtroRol == 'TODOS') return _usuarios;
    return _usuarios.where((u) => u['rol'] == _filtroRol).toList();
  }

  void _mostrarDialogoEditarRol(Map<String, dynamic> usuario) {
    showDialog(
      context: context,
      builder: (context) => _DialogoEditarRol(
        usuario: usuario,
        onRolActualizado: () {
          _cargarUsuarios();
        },
      ),
    );
  }

  Color _getColorRol(String rol, {bool forDarkMode = false}) {
    switch (rol) {
      case 'ADMIN':
        return forDarkMode ? const Color(0xFF5B9FFF) : const Color(0xFF0027A5); // Azul más claro en oscuro
      case 'CAJERO':
        return const Color(0xFF0098FF); // Cyan
      case 'CLIENTE':
        return const Color(0xFF00C4B4); // Teal
      default:
        return Colors.grey;
    }
  }

  IconData _getIconoRol(String rol) {
    switch (rol) {
      case 'ADMIN':
        return Icons.admin_panel_settings;
      case 'CAJERO':
        return Icons.point_of_sale;
      case 'CLIENTE':
        return Icons.person;
      default:
        return Icons.account_circle;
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
            onPressed: _cargarUsuarios,
            tooltip: 'Recargar',
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtros por rol
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color.fromRGBO(0, 152, 255, 0.1),
                  const Color.fromRGBO(0, 39, 165, 0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                const Text('Filtrar por rol: ', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildChipFiltro('TODOS'),
                        const SizedBox(width: 8),
                        _buildChipFiltro('ADMIN'),
                        const SizedBox(width: 8),
                        _buildChipFiltro('CAJERO'),
                        const SizedBox(width: 8),
                        _buildChipFiltro('CLIENTE'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Estadísticas rápidas
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildEstadistica('Total', _usuarios.length, Colors.grey, context),
                _buildEstadistica('Admins', _usuarios.where((u) => u['rol'] == 'ADMIN').length, null, context, 'ADMIN'),
                _buildEstadistica('Cajeros', _usuarios.where((u) => u['rol'] == 'CAJERO').length, null, context, 'CAJERO'),
                _buildEstadistica('Clientes', _usuarios.where((u) => u['rol'] == 'CLIENTE').length, null, context, 'CLIENTE'),
              ],
            ),
          ),

          const Divider(height: 1),

          // Lista de usuarios
          Expanded(
            child: _cargando
                ? const Center(child: CircularProgressIndicator())
                : _usuariosFiltrados.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text(
                              'No hay usuarios con rol $_filtroRol',
                              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _cargarUsuarios,
                        child: ListView.builder(
                          itemCount: _usuariosFiltrados.length,
                          itemBuilder: (context, index) {
                            final usuario = _usuariosFiltrados[index];
                            final rol = usuario['rol'] ?? 'CLIENTE';
                            final isDark = Theme.of(context).brightness == Brightness.dark;
                            final colorRol = _getColorRol(rol, forDarkMode: isDark);
                            final iconoRol = _getIconoRol(rol);

                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              child: ListTile(
                                leading: usuario['photoUrl'] != null && usuario['photoUrl'].toString().isNotEmpty
                                    ? CircleAvatar(
                                        backgroundImage: NetworkImage(usuario['photoUrl']),
                                        backgroundColor: Colors.grey[200],
                                      )
                                    : CircleAvatar(
                                        backgroundColor: colorRol.withValues(alpha: 0.2),
                                        child: Icon(iconoRol, color: colorRol),
                                      ),
                                title: Text(
                                  usuario['nombre'] ?? 'Sin nombre',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(usuario['correo'] ?? ''),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: colorRol.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: colorRol),
                                          ),
                                          child: Text(
                                            rol,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: colorRol,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        if (usuario['codigo_cliente'] != null) ...[
                                          const SizedBox(width: 8),
                                          Text(
                                            'Código: ${usuario['codigo_cliente']}',
                                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.edit),
                                  color: const Color(0xFF0098FF),
                                  onPressed: () => _mostrarDialogoEditarRol(usuario),
                                  tooltip: 'Editar rol',
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildChipFiltro(String rol) {
    final seleccionado = _filtroRol == rol;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return ChoiceChip(
      label: Text(rol),
      selected: seleccionado,
      onSelected: (selected) {
        if (selected) {
          setState(() => _filtroRol = rol);
        }
      },
      selectedColor: const Color(0xFF0098FF),
      backgroundColor: isDark ? Colors.grey[800] : Colors.white,
      labelStyle: TextStyle(
        color: seleccionado ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
        fontWeight: seleccionado ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildEstadistica(String label, int cantidad, Color? color, BuildContext context, [String? rol]) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final finalColor = color ?? (rol != null ? _getColorRol(rol, forDarkMode: isDark) : Colors.grey);
    
    return Column(
      children: [
        Text(
          cantidad.toString(),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: finalColor,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );
  }
}

// Diálogo para editar rol de usuario
class _DialogoEditarRol extends StatefulWidget {
  final Map<String, dynamic> usuario;
  final VoidCallback onRolActualizado;

  const _DialogoEditarRol({
    required this.usuario,
    required this.onRolActualizado,
  });

  @override
  State<_DialogoEditarRol> createState() => _DialogoEditarRolState();
}

class _DialogoEditarRolState extends State<_DialogoEditarRol> {
  late String _rolSeleccionado;
  bool _actualizando = false;

  @override
  void initState() {
    super.initState();
    _rolSeleccionado = widget.usuario['rol'] ?? 'CLIENTE';
  }

  Future<void> _actualizarRol() async {
    if (_rolSeleccionado == widget.usuario['rol']) {
      Navigator.pop(context);
      return;
    }

    setState(() => _actualizando = true);

    try {
      final idUsuario = widget.usuario['id_usuario'];
      final body = {'rol': _rolSeleccionado};

      final res = await ApiService.patch('/usuario/$idUsuario', body);

      if (mounted) {
        if (res.statusCode == 200) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Rol actualizado exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
          widget.onRolActualizado();
        } else {
          final error = jsonDecode(res.body);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${error['mensaje'] ?? 'Error desconocido'}')),
          );
        }
        setState(() => _actualizando = false);
      }
    } catch (e) {
      debugPrint('Error al actualizar rol: $e');
      if (mounted) {
        setState(() => _actualizando = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Editar Rol de Usuario'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Usuario: ${widget.usuario['nombre']}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text('Correo: ${widget.usuario['correo']}'),
          const SizedBox(height: 16),
          const Text('Seleccionar nuevo rol:'),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.admin_panel_settings),
            ),
            initialValue: _rolSeleccionado,
            items: const [
              DropdownMenuItem(value: 'ADMIN', child: Text('Administrador')),
              DropdownMenuItem(value: 'CAJERO', child: Text('Cajero')),
              DropdownMenuItem(value: 'CLIENTE', child: Text('Cliente')),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => _rolSeleccionado = value);
              }
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _actualizando ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _actualizando ? null : _actualizarRol,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0098FF),
            foregroundColor: Colors.white,
          ),
          child: _actualizando
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Text('Actualizar'),
        ),
      ],
    );
  }
}
