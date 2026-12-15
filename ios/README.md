# Room CRUD App — versión iOS

Versión nativa para iPhone de la app Android del repositorio (*Gestión de Usuarios con Archivos (CRUD)*).
Está escrita en **SwiftUI** y usa **SQLite** (librería `SQLite3` incluida en iOS), por lo que no tiene
dependencias externas ni usa la red.

## Equivalencias con la versión Android

| Android (`app/`)                     | iOS (`ios/RoomCRUD/`)                     |
|--------------------------------------|-------------------------------------------|
| `SplashActivity` / `activity_splash` | `SplashView.swift` (3 s, integrantes)     |
| `MainActivity` / `activity_main`     | `MainView.swift`                          |
| `User.java` (`@Entity usuarios`)     | `User.swift`                              |
| `UserDao.java`                       | `UserDao.swift`                           |
| `AppDatabase.java` (Room, versión 2) | `AppDatabase.swift` (SQLite, `user_version` 2) |
| `copiarArchivoAAlmacenamientoInterno`| `FileStorage.swift` (`Documents/archivos_usuarios/archivo_<ms>`) |
| `Toast`                              | Mensaje flotante en la parte inferior     |
| `applicationId` `com.example.room`   | Bundle ID `mx.tesoem.roomcrud`            |
| `versionName 1.1` / `versionCode 2`  | `MARKETING_VERSION 1.1` / `CURRENT_PROJECT_VERSION 2` |

Datos de la ficha (según la documentación): nombre **Room CRUD App**, categoría **Productividad**
(`LSApplicationCategoryType`), clasificación **4+**, sin recopilación de datos (`PrivacyInfo.xcprivacy`),
sin cifrado propio (`ITSAppUsesNonExemptEncryption = NO` en `RoomCRUD-Info.plist`), sin permisos
especiales (solo el selector de archivos del sistema). Icono de 1024 × 1024 px en `Assets.xcassets/AppIcon`.

## Requisitos

- Mac con **Xcode 16 o superior** (el proyecto usa carpetas sincronizadas de Xcode 16).
- iOS 16.0 o superior (iPhone).
- Para firmar y publicar: cuenta del **Apple Developer Program**.

## Parte 1 de la práctica, paso a paso

1. **Preparación del proyecto**
   - Abrir `ios/RoomCRUD.xcodeproj` en Xcode.
   - Target *RoomCRUD* → *Signing & Capabilities*: elegir el **Team** y, si hace falta,
     cambiar el **Bundle Identifier** (`mx.tesoem.roomcrud`) por uno único de la cuenta.
   - *Product → Clean Build Folder* y *Product → Build* (⌘B): debe terminar en **Build Succeeded**.
   - Probar en un simulador (⌘R): splash con los integrantes y después la pantalla CRUD.
2. **Empaquetado y firmado**
   - Seleccionar el destino *Any iOS Device (arm64)* → *Product → Archive*.
   - En el *Organizer*: *Distribute App → App Store Connect → Export* genera el **.ipa** firmado con el
     certificado *Apple Distribution* y el perfil de aprovisionamiento de App Store (firma automática).
   - Por terminal (opcional), después de poner el Team ID en `ExportOptions.plist`:
     ```bash
     xcodebuild -project ios/RoomCRUD.xcodeproj -scheme RoomCRUD -configuration Release -destination 'generic/platform=iOS' -archivePath build/RoomCRUD.xcarchive archive
     ```
     ```bash
     xcodebuild -exportArchive -archivePath build/RoomCRUD.xcarchive -exportOptionsPlist ios/ExportOptions.plist -exportPath build/ipa
     ```
   - Verificar la firma: `codesign -dv --verbose=4 Payload/RoomCRUD.app` (tras descomprimir el .ipa).
3. **App Store Connect** → *Apps → +  Nueva app*: plataforma iOS, nombre *Room CRUD App*,
   idioma Español (México), Bundle ID `mx.tesoem.roomcrud`, SKU (p. ej. `ROOMCRUD-001`).
4. **Carga**: *Distribute App → App Store Connect → Upload* desde Xcode, o arrastrar el .ipa en
   **Transporter**. La compilación 1.1 (2) aparece en **TestFlight → Pruebas internas**.
5. **Metadatos y cumplimiento**: subtítulo *Gestión local de usuarios*, descripción, capturas
   (iPhone 6.9"), URL de privacidad y soporte, clasificación 4+, cifrado: *No*, privacidad: *No se recopilan datos*.
6. **Precios y disponibilidad**: Gratis; México y países de Latinoamérica.
7. **Envío a revisión (simulado)**: *Añadir para revisión* → estados *Waiting for Review*,
   *In Review*, *Ready for Distribution*.

## Compilación automática

El workflow `.github/workflows/ios-build.yml` compila el proyecto en macOS (sin firma) cada vez que
cambia algo dentro de `ios/`, para comprobar que no hay errores de compilación.
