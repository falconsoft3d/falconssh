# Configuración de Permisos de Red para macOS

Para que la aplicación pueda conectarse a servidores SSH en macOS, necesitas habilitar los permisos de red.

## Pasos para habilitar conexiones SSH:

### 1. Editar archivo de permisos de Debug

Abre el archivo: `macos/Runner/DebugProfile.entitlements`

Agrega las siguientes líneas dentro de `<dict>`:

```xml
<key>com.apple.security.network.client</key>
<true/>
<key>com.apple.security.network.server</key>
<true/>
```

El archivo completo debería verse así:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>com.apple.security.app-sandbox</key>
	<true/>
	<key>com.apple.security.cs.allow-jit</key>
	<true/>
	<key>com.apple.security.network.client</key>
	<true/>
	<key>com.apple.security.network.server</key>
	<true/>
	<key>com.apple.security.network.client</key>
	<true/>
</dict>
</plist>
```

### 2. Editar archivo de permisos de Release

Abre el archivo: `macos/Runner/Release.entitlements`

Agrega las mismas líneas:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>com.apple.security.app-sandbox</key>
	<true/>
	<key>com.apple.security.network.client</key>
	<true/>
	<key>com.apple.security.network.server</key>
	<true/>
</dict>
</plist>
```

### 3. Recompilar la aplicación

Después de hacer estos cambios, ejecuta:

```bash
flutter clean
flutter pub get
flutter run -d macos
```

## Agregar datos de ejemplo

Para probar la aplicación con servidores de ejemplo, descomenta la línea en `lib/main.dart`:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Descomenta la siguiente línea para agregar datos de ejemplo
  await SampleDataHelper.addSampleServers();
  
  runApp(const MyApp());
}
```

Esto agregará 6 servidores de ejemplo a la base de datos.

## Uso de la función SSH

### Conectar a un servidor:

1. **Desde la lista**: Toca el icono de terminal en cualquier servidor
2. **Desde los detalles**: Toca el botón "Conectar" o "Abrir Terminal"

### Verificar conexión:

En la pantalla de detalles, selecciona "Verificar Conexión" para probar si el servidor es accesible.

### Terminal interactivo:

Una vez conectado, tendrás acceso a un terminal SSH completo donde puedes:
- Ejecutar comandos
- Ver la salida en tiempo real
- Interactuar con el servidor

## Solución de problemas

### Error: "Operation not permitted"

Este error significa que los permisos de red no están configurados. Sigue los pasos 1 y 2 anteriores.

### Error: "Connection refused"

Verifica que:
- El servidor SSH esté corriendo
- El puerto sea correcto (generalmente 22)
- La dirección IP/hostname sea correcta
- No haya firewall bloqueando la conexión

### Fuentes de Google no cargan

Esto es normal en macOS con sandbox. Las fuentes del sistema se usarán como fallback. Para solucionarlo, agrega también:

```xml
<key>com.apple.security.network.client</key>
<true/>
```

En los archivos de entitlements.
