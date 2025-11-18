import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'notificaciones_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String? name;
  final String? email;
  final String? photoUrl;
  final String? role;
  final String? codigoCliente;
  final String? firebaseUid;
  final VoidCallback? onLogout;

  const ProfileScreen({
    super.key,
    this.name,
    this.email,
    this.photoUrl,
    this.role,
    this.codigoCliente,
    this.firebaseUid,
    this.onLogout,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool ofertasCorreo = true;
  bool notificacionesApp = false;
  bool mostrarQR = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 8),
              CircleAvatar(
                radius: 54,
                backgroundColor: Colors.grey.shade200,
                backgroundImage: widget.photoUrl != null ? NetworkImage(widget.photoUrl!) : null,
                child: widget.photoUrl == null ? const Icon(Icons.person, size: 54, color: Colors.grey) : null,
              ),
              const SizedBox(height: 16),
              Text(
                widget.name ?? 'Usuario',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                widget.email ?? '',
                style: const TextStyle(fontSize: 15, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              
              // Botón para mostrar/ocultar QR
              if (widget.codigoCliente != null || widget.firebaseUid != null) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        mostrarQR = !mostrarQR;
                      });
                    },
                    icon: Icon(mostrarQR ? Icons.qr_code : Icons.qr_code_scanner),
                    label: Text(mostrarQR ? 'Ocultar Código QR' : 'Mostrar Código QR'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: mostrarQR ? Colors.grey.shade600 : Colors.blue,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              
              // Sección de QR y Código de Cliente (se muestra solo si mostrarQR es true)
              if (mostrarQR && (widget.codigoCliente != null || widget.firebaseUid != null)) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.blue.shade200, width: 2),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Tu Código de Cliente',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      // QR Code
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: QrImageView(
                          data: widget.codigoCliente ?? widget.firebaseUid ?? '',
                          version: QrVersions.auto,
                          size: 200,
                          backgroundColor: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Código numérico
                      if (widget.codigoCliente != null) ...[
                        const Text(
                          'Código:',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.codigoCliente!,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 4,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        'Muestra este código al cajero para acumular puntos',
                        style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Guardar Cambios', style: TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(height: 32),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Preferencias de Notificación', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.all(8),
                    child: const Icon(Icons.mail, color: Colors.black54),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(child: Text('Recibir ofertas por correo', style: TextStyle(fontSize: 15))),
                  Switch(
                    value: ofertasCorreo,
                    onChanged: (v) => setState(() => ofertasCorreo = v),
                    thumbColor: WidgetStateProperty.all(Colors.blue),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.all(8),
                    child: const Icon(Icons.notifications, color: Colors.black54),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(child: Text('Notificaciones de la aplicación', style: TextStyle(fontSize: 15))),
                  Switch(
                    value: notificacionesApp,
                    onChanged: (v) => setState(() => notificacionesApp = v),
                    thumbColor: WidgetStateProperty.all(Colors.blue),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Cuenta', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Container(
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Icon(Icons.notifications_active, color: Colors.blue),
                ),
                title: const Text('Mis Notificaciones'),
                subtitle: const Text('Ver historial de notificaciones'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NotificacionesScreen(
                        codigoCliente: widget.codigoCliente,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: const Icon(Icons.headset_mic, color: Colors.black54),
                ),
                title: const Text('Contactar con Soporte'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
              ListTile(
                leading: Container(
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: const Icon(Icons.logout, color: Colors.red),
                ),
                title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.red)),
                onTap: widget.onLogout,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
