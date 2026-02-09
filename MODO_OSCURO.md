# Modo Oscuro - Guía de Implementación

## 📱 Características Implementadas

Se ha agregado un sistema completo de modo oscuro/claro a la aplicación con las siguientes características:

### ✨ Funcionalidades

1. **Cambio de Tema**: Los usuarios pueden alternar entre modo claro y oscuro
2. **Persistencia**: La preferencia del tema se guarda automáticamente y se restaura al reiniciar la app
3. **Temas Personalizados**: Diseño Material 3 con colores personalizados para ambos modos
4. **Integración Completa**: El cambio de tema afecta todas las pantallas de la aplicación

## 🏗️ Arquitectura

### Archivos Nuevos

1. **`lib/providers/theme_provider.dart`**
   - Gestiona el estado del tema usando `ChangeNotifier`
   - Persiste la preferencia usando `SharedPreferences`
   - Métodos: `toggleTheme()`, `setTheme(ThemeMode)`

2. **`lib/config/app_theme.dart`**
   - Define los temas claro y oscuro
   - Configuración de colores, estilos de botones, cards, etc.
   - Usa Material Design 3

3. **`lib/widgets/theme_switcher.dart`**
   - Widget reutilizable con switch de tema
   - Dos variantes: `ThemeSwitcher` (con etiquetas) y `ThemeSwitcherIconButton` (solo icono)

### Archivos Modificados

1. **`lib/main.dart`**
   - Agregado `ChangeNotifierProvider` para el ThemeProvider
   - Configurado `MaterialApp` con `theme`, `darkTheme` y `themeMode`
   - Uso de `Consumer<ThemeProvider>` para escuchar cambios

2. **`lib/screens/profile_screen.dart`**
   - Agregada sección "Apariencia" con switch para modo oscuro
   - Ubicada antes de las preferencias de notificación

3. **`lib/screens/home_screen.dart`**
   - Botón de cambio de tema en el AppBar de la vista principal

4. **`lib/screens/home_cajero_screen.dart`**
   - Botón de cambio de tema en el AppBar para cajeros

## 🎨 Personalización del Tema

Los colores principales están definidos en `app_theme.dart`:

```dart
// Colores personalizados
static const Color primaryLight = Color(0xFF6750A4);
static const Color primaryDark = Color(0xFFD0BCFF);
static const Color secondaryLight = Color(0xFF625B71);
static const Color secondaryDark = Color(0xFFCCC2DC);
```

Para personalizar los colores, edita estos valores en `lib/config/app_theme.dart`.

## 🔧 Uso en Nuevas Pantallas

### Opción 1: Agregar botón en AppBar

```dart
import '../widgets/theme_switcher.dart';

AppBar(
  title: Text('Mi Pantalla'),
  actions: [
    ThemeSwitcherIconButton(),
  ],
)
```

### Opción 2: Agregar switch en configuración

```dart
import '../widgets/theme_switcher.dart';

// Switch con etiquetas (sol/luna)
ThemeSwitcher(showLabel: true)

// Switch simple sin etiquetas
ThemeSwitcher(showLabel: false)
```

### Opción 3: Acceder al tema programáticamente

```dart
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

// En un widget
final themeProvider = Provider.of<ThemeProvider>(context);

// Verificar si está en modo oscuro
if (themeProvider.isDarkMode) {
  // hacer algo específico para modo oscuro
}

// Cambiar el tema
themeProvider.toggleTheme();

// O establecer un tema específico
themeProvider.setTheme(ThemeMode.dark);
```

## 📦 Dependencias Agregadas

```yaml
dependencies:
  provider: ^6.1.5+1
  shared_preferences: ^2.5.3
```

## 🚀 Cómo Usar

1. **Para usuarios**: 
   - Ir a la pantalla de Perfil
   - En la sección "Apariencia", activar el switch "Modo oscuro"
   - O usar el botón de sol/luna en la barra superior de Inicio

2. **Para desarrolladores**:
   - El tema se aplica automáticamente a todos los widgets de Material
   - Los colores se adaptan según `Theme.of(context)`
   - No es necesario cambiar código existente, solo usar los colores del tema

## 💡 Mejoras Futuras Sugeridas

- [ ] Modo "Automático" que siga el tema del sistema
- [ ] Más opciones de personalización de colores
- [ ] Animaciones en la transición de temas
- [ ] Previsualizador de temas antes de aplicar

## 🐛 Solución de Problemas

**Problema**: El tema no se guarda después de cerrar la app
- Verificar que `SharedPreferences` esté correctamente inicializado
- Revisar permisos de almacenamiento en el dispositivo

**Problema**: Algunos widgets no cambian de color
- Asegurarse de usar `Theme.of(context).colorScheme` en lugar de colores fijos
- Ejemplo: `Colors.blue` → `Theme.of(context).colorScheme.primary`

**Problema**: Errores de compilación después de actualizar
- Ejecutar `flutter pub get`
- Limpiar el proyecto: `flutter clean` seguido de `flutter pub get`
