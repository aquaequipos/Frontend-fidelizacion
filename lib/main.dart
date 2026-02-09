import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:provider/provider.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/home_cajero_screen.dart';
import 'services/notification_service.dart';
import 'services/fcm_service.dart';
import 'config/app_config.dart';
import 'config/app_theme.dart';
import 'providers/theme_provider.dart';

/// Handler para mensajes FCM en segundo plano (debe estar FUERA de main)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('📩 Mensaje FCM en segundo plano');
  debugPrint('Título: ${message.notification?.title}');
  debugPrint('Body: ${message.notification?.body}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  
  // Registrar handler de mensajes en segundo plano
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  
  // Inicializar notificaciones locales
  await NotificationService.initialize();
  await NotificationService.requestPermissions();
  
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'App Fidelización',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          home: const MyHomePage(title: 'App Fidelización'),
        );
      },
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? _user;
  String? _role;
  String? _codigoCliente;
  String? _firebaseUid;
  
  @override
  void initState() {
    super.initState();
    _user = _auth.currentUser;
    _firebaseUid = _user?.uid;
    _loadRole();
    _loadUserData(); // Cargar datos del usuario del backend
  }

  Future<void> _loadRole() async {
    if (_user != null) {
      final idTokenResult = await _user!.getIdTokenResult(true);
      setState(() {
        _role = idTokenResult.claims?['role']?.toString();
      });
    }
  }

  // Cargar datos del usuario del backend (codigo_cliente, etc)
  Future<void> _loadUserData() async {
    if (_user != null) {
      try {
        final idToken = await _user!.getIdToken();
        if (idToken != null) {
          debugPrint('Cargando datos del usuario desde backend...');
          final response = await http.post(
            Uri.parse(AppConfig.loginUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'idToken': idToken}),
          );
          
          if (response.statusCode == 200) {
            final userData = jsonDecode(response.body);
            if (mounted) {
              setState(() {
                _codigoCliente = userData['codigo_cliente'];
                _firebaseUid = userData['firebase_uid'];
              });
              debugPrint('Código de cliente cargado: $_codigoCliente');
              
              // Inicializar FCM después de cargar datos del usuario
              if (_firebaseUid != null) {
                debugPrint('🔔 Inicializando FCM con firebaseUid: $_firebaseUid');
                FcmService.initialize(_firebaseUid!);
              }
            }
          } else {
            debugPrint('Error al cargar datos del usuario: ${response.statusCode}');
          }
        }
      } catch (error) {
        debugPrint('Error al cargar datos del usuario: $error');
      }
    }
  }

  Future<void> _handleSignIn() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return;
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: googleAuth.accessToken,
      );
      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      setState(() {
        _user = userCredential.user;
      });
      await _loadRole();

      // Enviar idToken al backend para guardar/actualizar usuario
      final idToken = await userCredential.user?.getIdToken();
      if (idToken != null) {
        debugPrint('Enviando idToken al backend: $idToken');
        final response = await http.post(
          Uri.parse(AppConfig.loginUrl),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'idToken': idToken}),
        );
        debugPrint('Respuesta backend status: ${response.statusCode}');
        debugPrint('Respuesta backend body: ${response.body}');
        if (mounted) {
          if (response.statusCode == 200) {
            final userData = jsonDecode(response.body);
            setState(() {
              _codigoCliente = userData['codigo_cliente'];
              _firebaseUid = userData['firebase_uid'];
            });
            
            // Inicializar FCM después del login
            if (_firebaseUid != null) {
              debugPrint('🔔 Inicializando FCM después del login: $_firebaseUid');
              FcmService.initialize(_firebaseUid!);
            }
            
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Usuario guardado en backend')),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error al guardar usuario en backend')),
            );
          }
        }
      }
    } catch (error) {
      debugPrint('Error en Google Sign-In: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al iniciar sesión: $error')),
        );
      }
    }
  }



  @override
  Widget build(BuildContext context) {
    if (_user == null) {
      return LoginScreen(onGoogleSignIn: _handleSignIn);
    } else {
      // Si es CAJERO, mostrar HomeCajeroScreen
      if (_role == 'CAJERO') {
        return HomeCajeroScreen(
          name: _user?.displayName,
          email: _user?.email,
          photoUrl: _user?.photoURL,
          role: _role,
          codigoCliente: _codigoCliente,
          firebaseUid: _firebaseUid,
          onLogout: () async {
            await _auth.signOut();
            await _googleSignIn.signOut();
            setState(() {
              _user = null;
              _role = null;
              _codigoCliente = null;
              _firebaseUid = null;
            });
          },
        );
      }
      
      // Si es CLIENTE o ADMIN, mostrar HomeScreen normal
      return HomeScreen(
        name: _user?.displayName,
        email: _user?.email,
        photoUrl: _user?.photoURL,
        role: _role,
        codigoCliente: _codigoCliente,
        firebaseUid: _firebaseUid,
        onLogout: () async {
          await _auth.signOut();
          await _googleSignIn.signOut();
          setState(() {
            _user = null;
            _role = null;
            _codigoCliente = null;
            _firebaseUid = null;
          });
        },
      );
    }
  }
}