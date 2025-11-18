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

  void _mostrarDialogoAgregarUsuario() {
    showDialog(
      context: context,
      builder: (context) => _DialogoAgregarUsuario(
        onUsuarioCreado: () {
          _cargarUsuarios();
        },
      ),
    );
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

  Color _getColorRol(String rol) {
    switch (rol) {
      case 'ADMIN':
        return Colors.purple;
      case 'CAJERO':
        return Colors.blue;
      case 'CLIENTE':
        return Colors.green;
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
        title: const Text('Gestión de Usuarios'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _cargarUsuarios,
            tooltip: 'Recargar',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _mostrarDialogoAgregarUsuario,
        icon: const Icon(Icons.person_add),
        label: const Text('Agregar Usuario'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Column(
        children: [
          // Filtros por rol
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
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
                _buildEstadistica('Total', _usuarios.length, Colors.grey),
                _buildEstadistica('Admins', _usuarios.where((u) => u['rol'] == 'ADMIN').length, Colors.purple),
                _buildEstadistica('Cajeros', _usuarios.where((u) => u['rol'] == 'CAJERO').length, Colors.blue),
                _buildEstadistica('Clientes', _usuarios.where((u) => u['rol'] == 'CLIENTE').length, Colors.green),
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
                            final colorRol = _getColorRol(rol);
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
                                  color: Colors.deepPurple,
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
    return ChoiceChip(
      label: Text(rol),
      selected: seleccionado,
      onSelected: (selected) {
        if (selected) {
          setState(() => _filtroRol = rol);
        }
      },
      selectedColor: Colors.deepPurple,
      labelStyle: TextStyle(
        color: seleccionado ? Colors.white : Colors.black87,
        fontWeight: seleccionado ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildEstadistica(String label, int cantidad, Color color) {
    return Column(
      children: [
        Text(
          cantidad.toString(),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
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

// Diálogo para agregar nuevo usuario
class _DialogoAgregarUsuario extends StatefulWidget {
  final VoidCallback onUsuarioCreado;

  const _DialogoAgregarUsuario({required this.onUsuarioCreado});

  @override
  State<_DialogoAgregarUsuario> createState() => _DialogoAgregarUsuarioState();
}

class _DialogoAgregarUsuarioState extends State<_DialogoAgregarUsuario> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _correoController = TextEditingController();
  String _rolSeleccionado = 'CAJERO';
  bool _creando = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _correoController.dispose();
    super.dispose();
  }

  Future<void> _crearUsuario() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _creando = true);

    try {
      final body = {
        'nombre': _nombreController.text.trim(),
        'correo': _correoController.text.trim(),
        'rol': _rolSeleccionado,
        'estado': true,
      };

      final res = await ApiService.post('/usuario/create', body);

      if (mounted) {
        if (res.statusCode == 200 || res.statusCode == 201) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Usuario creado exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
          widget.onUsuarioCreado();
        } else {
          final error = jsonDecode(res.body);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${error['mensaje'] ?? 'Error desconocido'}')),
          );
        }
        setState(() => _creando = false);
      }
    } catch (e) {
      debugPrint('Error al crear usuario: $e');
      if (mounted) {
        setState(() => _creando = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Agregar Nuevo Usuario'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre completo',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El nombre es requerido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _correoController,
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El correo es requerido';
                  }
                  if (!value.contains('@')) {
                    return 'Correo inválido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Rol',
                  prefixIcon: Icon(Icons.admin_panel_settings),
                  border: OutlineInputBorder(),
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
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'El usuario deberá iniciar sesión con Google usando este correo',
                        style: TextStyle(fontSize: 12, color: Colors.blue.shade700),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _creando ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _creando ? null : _crearUsuario,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
          ),
          child: _creando
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Text('Crear Usuario'),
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
            backgroundColor: Colors.deepPurple,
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
