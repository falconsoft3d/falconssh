# SSH Manager - Administrador de Servidores SSH

Una aplicación Flutter moderna y elegante para administrar servidores SSH con base de datos local SQLite.

## 🚀 Características

- ✅ **Gestión completa de servidores SSH**
  - Agregar, editar y eliminar servidores
  - Información detallada de conexión (host, puerto, usuario, contraseña)
  - Soporte para autenticación por contraseña o llave privada

- ✅ **Organización inteligente**
  - Marcar servidores como favoritos
  - Búsqueda en tiempo real por nombre, IP o usuario
  - Categorización automática (Favoritos/Todos)

- ✅ **Personalización visual**
  - 6 colores de iconos disponibles
  - 5 tipos de iconos diferentes
  - Indicadores de estado (en línea/desconectado)

- ✅ **Base de datos local**
  - SQLite para almacenamiento persistente
  - Sin necesidad de login o conexión a internet
  - Todos los datos se guardan localmente

- ✅ **Diseño moderno**
  - Tema claro y oscuro automático
  - Interfaz inspirada en Material Design 3
  - Animaciones y transiciones suaves
  - Diseño responsive

## 📱 Capturas de pantalla

La aplicación incluye:
- **Lista de servidores**: Vista principal con búsqueda y categorías
- **Detalles del servidor**: Información completa con acciones rápidas
- **Agregar/Editar**: Formulario completo con validación

## 🛠️ Tecnologías utilizadas

- **Flutter**: Framework de desarrollo
- **SQLite (sqflite)**: Base de datos local
- **Provider**: Gestión de estado
- **dartssh2**: Cliente SSH para conexiones reales
- **xterm**: Terminal interactivo
- **Google Fonts**: Tipografías (Inter y Noto Sans)
- **Material Design 3**: Sistema de diseño

## 📦 Instalación

### Requisitos previos
- Flutter SDK (3.10.3 o superior)
- Dart SDK
- Xcode (para macOS)
- Android Studio (para Android)

### Pasos de instalación

1. **Clonar el repositorio**
   ```bash
   cd /Users/marlonfalcon/Documents/Apps\ Projects/falconssh
   ```

2. **Instalar dependencias**
   ```bash
   flutter pub get
   ```

3. **Ejecutar la aplicación**
   
   Para macOS:
   ```bash
   flutter run -d macos
   ```
   
   Para Android:
   ```bash
   flutter run -d android
   ```
   
   Para iOS:
   ```bash
   flutter run -d ios
   ```

## 📚 Estructura del proyecto

```
lib/
├── database/
│   └── database_helper.dart      # Helper de SQLite
├── models/
│   └── server.dart                # Modelo de datos Server
├── providers/
│   └── server_provider.dart       # Provider para gestión de estado
├── screens/
│   ├── server_list_screen.dart    # Pantalla principal
│   ├── server_detail_screen.dart  # Detalles del servidor
│   ├── add_edit_server_screen.dart # Agregar/Editar servidor
│   └── ssh_terminal_screen.dart   # Terminal SSH interactivo ⭐
├── services/
│   └── ssh_service.dart           # Servicio SSH ⭐
├── theme/
│   └── app_theme.dart             # Temas claro y oscuro
├── utils/
│   └── sample_data_helper.dart    # Datos de ejemplo
└── main.dart                      # Punto de entrada
```

## 🎨 Paleta de colores

### Colores principales
- **Primary**: `#1773CF` (Azul)
- **Primary Dark**: `#125CA8`

### Tema claro
- **Background**: `#F6F7F8`
- **Surface**: `#FFFFFF`
- **Text**: `#0F172A`

### Tema oscuro
- **Background**: `#111921`
- **Surface**: `#1C252E`
- **Text**: `#FFFFFF`

### Colores de iconos
- Azul, Morado, Naranja, Índigo, Verde, Rojo

## 🔧 Uso

### Agregar un servidor
1. Toca el botón flotante "+" en la pantalla principal
2. Completa el formulario con la información del servidor
3. Selecciona un icono y color
4. Marca como favorito si lo deseas
5. Guarda el servidor

### Editar un servidor
1. Toca en un servidor de la lista
2. Presiona el icono de edición en la barra superior
3. Modifica los campos necesarios
4. Guarda los cambios

### Eliminar un servidor
1. Toca en un servidor de la lista
2. Presiona el menú de tres puntos
3. Selecciona "Eliminar"
4. Confirma la acción

### Buscar servidores
1. Usa la barra de búsqueda en la parte superior
2. Escribe el nombre, IP o usuario
3. Los resultados se filtran en tiempo real

### Conectar a un servidor SSH ⭐
1. **Desde la lista**: Toca el icono de terminal en cualquier servidor
2. **Desde los detalles**: Toca el botón "Conectar" o "Abrir Terminal"
3. La aplicación abrirá un terminal SSH interactivo
4. Podrás ejecutar comandos en tiempo real

### Verificar conexión
1. Entra a los detalles de un servidor
2. Selecciona "Verificar Conexión"
3. La app probará si el servidor es accesible

**Nota para macOS**: Para que las conexiones SSH funcionen, debes configurar los permisos de red. Ver [NETWORK_PERMISSIONS.md](NETWORK_PERMISSIONS.md) para instrucciones detalladas.

## 📝 Base de datos

La aplicación utiliza SQLite para almacenar los servidores localmente. La base de datos se crea automáticamente en el primer uso.

### Esquema de la tabla `servers`

| Campo | Tipo | Descripción |
|-------|------|-------------|
| id | INTEGER | ID único (auto-incremental) |
| name | TEXT | Nombre del servidor |
| host | TEXT | Dirección IP o hostname |
| port | INTEGER | Puerto SSH (default: 22) |
| username | TEXT | Usuario para conexión |
| password | TEXT | Contraseña (opcional) |
| privateKey | TEXT | Llave privada (opcional) |
| isFavorite | INTEGER | 1 si es favorito, 0 si no |
| iconType | TEXT | Tipo de icono |
| iconColor | TEXT | Color del icono |
| isOnline | INTEGER | Estado del servidor |
| description | TEXT | Descripción (opcional) |
| createdAt | TEXT | Fecha de creación |
| updatedAt | TEXT | Fecha de actualización |

## 🚧 Funcionalidades futuras

- [x] Conexión SSH real desde la app ✅
- [x] Terminal integrada ✅
- [x] Verificación de conexión ✅
- [ ] Explorador de archivos SFTP
- [ ] Historial de conexiones
- [ ] Gestión de llaves SSH
- [ ] Exportar/Importar configuración
- [ ] Widgets de acceso rápido
- [ ] Sincronización en la nube (opcional)
- [ ] Soporte para múltiples sesiones simultáneas
- [ ] Snippets de comandos guardados

## 📄 Licencia

Este proyecto es de código abierto y está disponible bajo la licencia MIT.

## 👨‍💻 Autor

**Marlon Falcon**
- FalconSoft3D

## 🙏 Agradecimientos

- Diseño inspirado en las mejores prácticas de Material Design 3
- Iconos de Material Symbols
- Fuentes de Google Fonts

---

## ⚙️ Configuración adicional

### Permisos de red en macOS

Para habilitar las conexiones SSH en macOS, consulta [NETWORK_PERMISSIONS.md](NETWORK_PERMISSIONS.md).

### Datos de ejemplo

Para agregar servidores de prueba, descomenta la línea en `lib/main.dart`:

```dart
await SampleDataHelper.addSampleServers();
```

---

**Nota**: Esta aplicación incluye funcionalidad completa de conexión SSH con terminal interactivo. Asegúrate de configurar los permisos de red en macOS para usar estas características.
