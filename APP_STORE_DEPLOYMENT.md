# Guía para Subir FalconSSH a la App Store

## Requisitos Previos

1. **Cuenta de Apple Developer** ($99/año)
   - Registrarse en: https://developer.apple.com

2. **Xcode instalado** en tu Mac (última versión)

3. **Certificados y Provisioning Profiles**
   - Distribution Certificate
   - App Store Provisioning Profile

## Pasos para Publicar en la App Store

### 1. Configurar App en App Store Connect

1. Ve a https://appstoreconnect.apple.com
2. Haz clic en "My Apps" → "+" → "New App"
3. Completa la información:
   - **Platform**: iOS
   - **Name**: FalconSSH
   - **Primary Language**: Spanish
   - **Bundle ID**: Selecciona o crea uno (ej: com.falconsoft.falconssh)
   - **SKU**: FALCONSSH001

### 2. Configurar el Bundle ID en Xcode

1. Abre el proyecto en Xcode:
   ```bash
   open ios/Runner.xcworkspace
   ```

2. En Xcode:
   - Selecciona el proyecto "Runner" en el navegador
   - Ve a "Signing & Capabilities"
   - **Bundle Identifier**: Usa el mismo Bundle ID de App Store Connect (ej: com.falconsoft.falconssh)
   - **Team**: Selecciona tu equipo de Apple Developer
   - Activa "Automatically manage signing"

### 3. Preparar Metadatos de la App

En App Store Connect, completa:

**Información de la App:**
- **Nombre**: FalconSSH
- **Subtítulo**: Administrador Profesional de Servidores SSH
- **Categoría**: Utilities o Developer Tools
- **Clasificación**: 4+

**Descripción:**
```
FalconSSH es un administrador profesional de servidores SSH que te permite:

✓ Gestionar múltiples servidores SSH
✓ Terminal SSH integrada y completa
✓ Monitoreo en tiempo real de CPU y RAM con gráficos
✓ Programar comandos y tareas
✓ Ping y diagnósticos de red
✓ Editor de archivos remotos
✓ Visualización de logs del sistema
✓ Gestión de comandos favoritos
✓ Modo oscuro y claro
✓ Interfaz moderna y fácil de usar

Características principales:
• Conexión SSH segura con soporte para contraseñas y llaves
• Terminal completa con soporte para comandos interactivos
• Monitoreo en tiempo real con gráficos animados
• Programación de tareas con delay o fecha específica
• Gestión de múltiples servidores
• Ping para verificar conectividad
• Visualización de logs del sistema
• Editor de archivos remotos
• Historial de comandos ejecutados

Perfecto para administradores de sistemas, desarrolladores y usuarios que necesitan gestionar servidores Linux remotamente desde su iPhone o iPad.
```

**Palabras clave:**
```
SSH, servidor, terminal, admin, linux, remote, monitor, devops, sysadmin, shell
```

### 4. Capturas de Pantalla Requeridas

Necesitas capturas de pantalla para:
- **iPhone 6.9"** (iPhone 16 Pro Max): 2868 x 1320 px (mínimo 3, máximo 10)
- **iPhone 6.7"** (iPhone 15 Pro Max): 1290 x 2796 px (mínimo 3, máximo 10)
- **iPad Pro (6ª gen) 12.9"**: 2048 x 2732 px (mínimo 3, máximo 10)

Puedes generarlas ejecutando la app en diferentes simuladores y tomando capturas.

### 5. Construir el Archive para Release

#### Opción A: Usando Flutter (Recomendado)

```bash
cd "/Users/marlonfalcon/Documents/Apps Projects/falconssh"

# Limpiar proyecto
flutter clean
flutter pub get

# Construir para iOS Release
flutter build ios --release

# Esto generará los archivos en: build/ios/iphoneos/Runner.app
```

#### Opción B: Usando Xcode

1. Abre el proyecto en Xcode:
   ```bash
   open ios/Runner.xcworkspace
   ```

2. En Xcode:
   - Selecciona "Any iOS Device (arm64)" como destino
   - Menú: Product → Archive
   - Espera a que termine la compilación

3. Cuando termine, se abrirá el Organizer:
   - Selecciona el archive
   - Haz clic en "Distribute App"
   - Selecciona "App Store Connect"
   - Selecciona "Upload"
   - Sigue el asistente

### 6. Subir a App Store Connect

Una vez que el archive esté listo:

1. En Xcode Organizer:
   - Haz clic en "Distribute App"
   - Selecciona "App Store Connect"
   - Haz clic en "Upload"
   - Marca las opciones necesarias:
     - ✓ Include bitcode for iOS content
     - ✓ Upload your app's symbols
   - Haz clic en "Upload"

2. O usa Transporter:
   - Descarga "Transporter" de la Mac App Store
   - Arrastra el archivo .ipa
   - Haz clic en "Deliver"

### 7. Configurar la Versión en App Store Connect

1. Ve a App Store Connect
2. Selecciona tu app → "App Store" tab
3. En la sección "Build", haz clic en "+" para seleccionar el build subido
4. Completa toda la información requerida:
   - What's New in This Version
   - Promotional Text
   - Description
   - Keywords
   - Support URL
   - Marketing URL (opcional)
   - Privacy Policy URL (requerido)

### 8. Información de Privacidad

Debes especificar qué datos recopila tu app. Para FalconSSH:

**Datos NO recopilados:**
- ✓ No recopilamos datos de usuarios
- ✓ No compartimos datos con terceros
- ✓ Las credenciales SSH se almacenan localmente en el dispositivo

Asegúrate de crear una página de Privacy Policy. Ejemplo:

```
Privacy Policy para FalconSSH

FalconSSH no recopila, almacena ni comparte información personal de los usuarios.

Almacenamiento Local:
- Todas las credenciales de servidores SSH se almacenan únicamente en el dispositivo del usuario
- No se envía ninguna información a servidores externos
- Los datos se mantienen privados y seguros en el dispositivo

Conexiones SSH:
- Las conexiones SSH se realizan directamente entre tu dispositivo y tus servidores
- No intermediamos en las conexiones
- No tenemos acceso a tus credenciales o datos

Última actualización: Diciembre 2025
```

### 9. Enviar para Revisión

1. En App Store Connect, verifica que todo esté completo (verás checkmarks verdes)
2. Haz clic en "Submit for Review"
3. Responde las preguntas sobre:
   - Export Compliance (generalmente "No" para apps sin encriptación personalizada)
   - Advertising Identifier (IDFA) (generalmente "No")
   - Content Rights

### 10. Tiempos de Revisión

- **Revisión inicial**: 1-3 días normalmente
- **Actualizaciones**: 1-2 días
- Si es rechazada, puedes responder y reenviar

## Comandos Rápidos

```bash
# Verificar configuración de Flutter
flutter doctor

# Limpiar y reconstruir
flutter clean
flutter pub get
flutter build ios --release

# Ver logs durante build
flutter build ios --release --verbose

# Abrir en Xcode
open ios/Runner.xcworkspace
```

## Checklist Pre-Lanzamiento

- [ ] Versión actualizada en pubspec.yaml
- [ ] Bundle ID configurado correctamente
- [ ] Iconos generados (1024x1024 y todos los tamaños)
- [ ] Nombre de app correcto: "FalconSSH"
- [ ] Certificados y provisioning profiles válidos
- [ ] Capturas de pantalla preparadas
- [ ] Descripción y keywords listos
- [ ] Privacy Policy URL disponible
- [ ] Support URL configurado
- [ ] App testeada en dispositivos reales
- [ ] Sin errores o crashes conocidos
- [ ] Todos los features funcionando correctamente

## Solución de Problemas Comunes

### Error de Firma (Signing)
```bash
# Abrir Xcode y configurar manualmente
open ios/Runner.xcworkspace
# En Signing & Capabilities, selecciona tu team y activa automatic signing
```

### Error de Provisioning Profile
- Ve a developer.apple.com
- Genera un nuevo App Store Provisioning Profile
- Descárgalo y haz doble clic para instalarlo

### Error de Build
```bash
# Limpiar completamente
cd ios
rm -rf Pods Podfile.lock
cd ..
flutter clean
flutter pub get
cd ios
pod install
cd ..
flutter build ios --release
```

## Recursos Útiles

- **App Store Connect**: https://appstoreconnect.apple.com
- **Apple Developer**: https://developer.apple.com
- **Human Interface Guidelines**: https://developer.apple.com/design/human-interface-guidelines/
- **App Store Review Guidelines**: https://developer.apple.com/app-store/review/guidelines/
- **Flutter iOS Deployment**: https://docs.flutter.dev/deployment/ios

## Notas Importantes

1. **Primera vez puede tomar más tiempo**: La primera revisión puede ser más exhaustiva
2. **Mantén tu app actualizada**: Apple requiere soporte para las últimas versiones de iOS
3. **Responde rápido**: Si Apple solicita información, responde pronto para no perder tu lugar en la cola
4. **Beta Testing**: Considera usar TestFlight para beta testing antes del lanzamiento público

## Siguiente Pasos Después de la Aprobación

1. La app estará disponible en la App Store
2. Puedes configurar precios (gratis o de pago)
3. Monitorea reseñas y calificaciones
4. Prepara actualizaciones regulares
5. Responde a feedback de usuarios

---

¡Buena suerte con el lanzamiento de FalconSSH! 🚀
