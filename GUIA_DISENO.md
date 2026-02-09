# 🎨 Guía de Diseño - Paleta de Colores Personalizada

## Colores Principales

### Modo Claro

- **Cyan Principal**: `#0098FF` - Color primario de la aplicación
- **Cyan Claro**: `#67C4F9` - Acentos y elementos secundarios
- **Azul Profundo**: `#0027A5` - Gradientes y botones
- **Azul Cielo**: `#1877A0` - Variaciones

### Modo Oscuro

- **Cyan Brillante**: `#00D9FF` - Color primario en oscuro
- **Cyan Base**: `#0098FF` - Acentos
- **Teal**: `#00C4B4` - Elementos de acento

### Fondos y Superficies

- **Fondo Claro**: `#F8FBFF` - Fondo principal modo claro
- **Fondo Oscuro**: `#0A1929` - Fondo principal modo oscuro
- **Superficie Clara**: `#FFFFFF` - Cards y elementos elevados
- **Superficie Oscura**: `#132F4C` - Cards en modo oscuro

## 🔤 Tipografía

**Fuente Principal**: Roboto

- Todas las pantallas usan la fuente Roboto de Google Fonts
- Pesos disponibles: 400 (Regular), 500 (Medium), 600 (Semi-Bold), 700 (Bold)

### Jerarquía Tipográfica

```dart
// Títulos grandes
headlineLarge: 32px, weight: 600
headlineMedium: 28px, weight: 600
headlineSmall: 24px, weight: 600

// Títulos de sección
titleLarge: 22px, weight: 500
titleMedium: 16px, weight: 500
titleSmall: 14px, weight: 500

// Texto de cuerpo
bodyLarge: 16px, weight: 400
bodyMedium: 14px, weight: 400
bodySmall: 12px, weight: 400

// Etiquetas
labelLarge: 14px, weight: 500
labelMedium: 12px, weight: 500
labelSmall: 11px, weight: 500
```

## 🎯 Componentes Modernos

### 1. ModernCard

Card con diseño elevado y opcional gradiente

```dart
ModernCard(
  padding: EdgeInsets.all(16),
  useGradient: true,
  onTap: () {},
  child: YourContent(),
)
```

### 2. ModernHeaderCard

Card con header destacado y gradiente

```dart
ModernHeaderCard(
  title: 'Título',
  icon: Icons.star,
  child: YourContent(),
)
```

### 3. StatCard

Card para mostrar estadísticas

```dart
StatCard(
  label: 'Puntos',
  value: '1,250',
  icon: Icons.star,
  color: AppTheme.cyan,
)
```

### 4. GradientButton

Botón con gradiente personalizado

```dart
GradientButton(
  text: 'Botón Principal',
  icon: Icons.add,
  isFullWidth: true,
  onPressed: () {},
)
```

### 5. GradientIconButton

Botón circular con gradiente

```dart
GradientIconButton(
  icon: Icons.add,
  size: 56,
  onPressed: () {},
)
```

### 6. ThemeSwitcher

Switch animado para cambio de tema

```dart
// Con etiquetas
ThemeSwitcher(showLabel: true)

// Sin etiquetas (solo switch)
ThemeSwitcher(showLabel: false)

// Botón en AppBar
ThemeSwitcherIconButton()
```

## 🎨 Gradientes Predefinidos

### Gradiente Principal

```dart
LinearGradient(
  colors: [AppTheme.cyan, AppTheme.deepBlue],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
)
```

### Gradiente de Acento

```dart
LinearGradient(
  colors: [AppTheme.accentCyan, AppTheme.cyan],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
)
```

## 📐 Espaciado y Bordes

### Border Radius

- Botones: `12px`
- Cards: `16px`
- Inputs: `12px`
- Chips: `8px`

### Padding

- Botones: `32px horizontal, 16px vertical`
- Cards: `16px all`
- Inputs: `16px all`

### Elevation

- Cards: `3-4px`
- Botones elevados: `2-3px`
- FAB: `4-6px`

## 🎭 Sombras

### Sombra de Card

```dart
BoxShadow(
  color: AppTheme.cyan.withValues(alpha: 0.08),
  blurRadius: 12,
  offset: Offset(0, 4),
)
```

### Sombra de Botón

```dart
BoxShadow(
  color: AppTheme.cyan.withValues(alpha: 0.3),
  blurRadius: 12,
  offset: Offset(0, 6),
)
```

## 🚀 Uso en Código

### Acceder a Colores del Tema

```dart
// Color primario
Theme.of(context).colorScheme.primary

// Color de superficie
Theme.of(context).colorScheme.surface

// Acceso directo a paleta personalizada
AppTheme.cyan
AppTheme.deepBlue
AppTheme.accentCyan
```

### Usar Tipografía

```dart
Text(
  'Título',
  style: Theme.of(context).textTheme.headlineMedium,
)

// O directamente con Google Fonts
Text(
  'Texto',
  style: GoogleFonts.roboto(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppTheme.cyan,
  ),
)
```

## 📱 Bottom Navigation Bar

- Background: Blanco (claro) / Surface Dark (oscuro)
- Seleccionado: Cyan / Accent Cyan
- No seleccionado: Gris medio
- Fuente: Roboto, peso 600 (seleccionado), 400 (no seleccionado)

## ✨ Animaciones

- Duración estándar: `300ms`
- Curva: `Curves.easeInOut`
- Transiciones: Fade + Scale/Rotation

## 💡 Mejores Prácticas

1. **Siempre usar colores del tema** en lugar de valores fijos
2. **Aplicar gradientes** en elementos destacados (botones principales, headers)
3. **Mantener jerarquía visual** con tamaños de fuente apropiados
4. **Usar sombras sutiles** para profundidad
5. **Aplicar border radius consistente** según el tipo de componente
6. **Respetar espaciado** definido para consistencia visual

## 🎯 Ejemplos de Uso

### AppBar con Gradiente

```dart
AppBar(
  flexibleSpace: Container(
    decoration: BoxDecoration(
      gradient: AppTheme.primaryGradient,
    ),
  ),
  title: Text('Título'),
)
```

### Card con Diseño Moderno

```dart
ModernHeaderCard(
  title: 'Mis Puntos',
  icon: Icons.stars,
  child: Column(
    children: [
      Text('1,250', style: Theme.of(context).textTheme.displaySmall),
      Text('Puntos disponibles'),
    ],
  ),
)
```

### Botón de Acción Principal

```dart
GradientButton(
  text: 'Canjear Ahora',
  icon: Icons.shopping_cart,
  isFullWidth: true,
  onPressed: () => _realizarCanje(),
)
```
