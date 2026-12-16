# Seminari 9: API REST para el BackOffice de Flutter

Backoffice adaptado a **Flutter** y Dart para el **Seminario 9 de EA**. Es la versión de Flutter del backoffice que antes hicimos en React Native: usa **la misma API REST** (`EA-Seminari9-Flutter-API`) y dispone de las pantallas de gestión de autores y libros (listar, buscar en tiempo real, crear, editar y borrar autores y libros, vista en lista o tarjetas y permisos de hardware/cámara).

Incluye además la solución completa al ejercicio del campo **Editorial (`publisher`)** y el ejercicio del **chat sencillo** (ver [Chat](#chat)).

## Requisitos

- [Flutter](https://docs.flutter.dev/get-started/install) 3.x (comprueba la instalación con `flutter doctor`).
- [Node.js](https://nodejs.org/) 22 o superior, para el backend.
- [MongoDB](https://www.mongodb.com/), local o en Atlas, para el backend.
- El backend arrancado (carpeta `EA-Seminari9-Flutter-API`, en el puerto 1337).

## Cómo arrancarlo

Hacen falta dos terminales: una para la API y otra para Flutter.

**1. Backend (API)**

```bash
git clone https://github.com/elpunyal/EA-Seminari9-Flutter-API
cd EA-Seminari9-Flutter-API
npm install
cp .env.example .env
npm run seed
npm run dev
```

La API queda disponible en `http://localhost:1337` (y en `http://10.0.2.2:1337` para emuladores Android).

**2. Frontend (Flutter)**

```bash
git clone https://github.com/elpunyal/EA-Seminari9-Flutter
cd EA-Seminari9-Flutter
flutter pub get
flutter run -d chrome   # Para probar directamente en el navegador
# o
flutter run             # Para probar en emulador Android/iOS o móvil conectado por USB
```

Si el proyecto no trae las carpetas de plataforma (`android/`, `ios/`, `web/`), se generan con:

```bash
flutter create --platforms=android,ios,web .
```

## Configuración de Red

La URL de la API se gestiona automáticamente según la plataforma en `lib/config/environment.dart`:
- En **Android Emulator**, redirige automáticamente a `http://10.0.2.2:1337`.
- En **iOS Simulator, Web y escritorio**, utiliza `http://localhost:1337`.
- Para usar otra dirección (por ejemplo, un móvil real en tu red): `flutter run --dart-define=API_URL=http://192.168.1.10:1337`.

## Permisos nativos

- **Android** (`android/app/src/main/AndroidManifest.xml`): permisos `INTERNET` y `CAMERA`, y `android:usesCleartextTraffic="true"` porque la API va por `http`.
- **iOS** (`ios/Runner/Info.plist`): `NSCameraUsageDescription` y `NSPhotoLibraryUsageDescription`.

## Estructura del proyecto

```
lib/
├── main.dart                 punto de entrada: providers y rutas con nombre (GetX)
├── config/environment.dart   URL de la API según la plataforma
├── models/                   Author, Book y Message (con fromJson y toJson)
├── services/                 http_client, author_service, book_service, permissions_service
├── providers/                BooksProvider, AuthorsProvider y ChatProvider (estado de los datos, Provider)
├── controllers/              estado de cada pantalla (GetX): formularios, detalles, buscador, pestañas, permisos y chat
├── utils/format.dart         formato de fechas, precios, removeEmpty...
├── theme/app_colors.dart     colores de la app
├── widgets/                  tarjetas, buscador, diálogos, campos...
└── screens/                  las pantallas
```

## Estado y navegación

- **Provider** (`providers/`): guarda los libros y autores que vienen de la API y los comparten varias pantallas.
- **GetX** (`controllers/`): guarda el estado de cada pantalla (`.obs` y `Obx`) y se encarga de las rutas, los diálogos y los avisos.
- No se usa `setState` en ninguna pantalla.

## Rutas (GetX)

| Ruta | Pantalla | Fichero |
|---|---|---|
| `/` | Pestañas: Libros, Autores y Permisos | `screens/home_screen.dart` |
| `/books/new` | Nuevo Libro | `screens/book_form_screen.dart` |
| `/books/:id` | Detalle Libro | `screens/book_detail_screen.dart` |
| `/books/:id/edit` | Editar Libro | `screens/book_form_screen.dart` |
| `/authors/new` | Nuevo Autor | `screens/author_form_screen.dart` |
| `/authors/:id` | Detalle Autor | `screens/author_detail_screen.dart` |
| `/authors/:id/edit` | Editar Autor | `screens/author_form_screen.dart` |
| `/chat` | Chat | `screens/chat_screen.dart` |

## Pantallas

| Pantalla | Fichero | Descripción |
|---|---|---|
| Libros | `screens/books_screen.dart` | Catálogo de libros con buscador en tiempo real (título, ISBN, descripción, **editorial**), pull-to-refresh y vista lista/tarjetas. |
| Nuevo / Editar Libro | `screens/book_form_screen.dart` | Formulario de libro con campo editorial (`publisher`), precarga al editar y selección de foto con cámara/galería (permisos nativos). |
| Detalle Libro | `screens/book_detail_screen.dart` | Vista de detalle de portada grande, editorial, autores, tags y precio. |
| Autores | `screens/authors_screen.dart` | Listado con buscador, pull-to-refresh, edición y diálogo de borrado. |
| Nuevo / Editar Autor | `screens/author_form_screen.dart` | Formulario con roles, estado activo y foto de perfil. |
| Detalle Autor | `screens/author_detail_screen.dart` | Información del autor, biografía y estado. |
| Permisos Nativos | `screens/permissions_screen.dart` | Demostrador interactivo de permisos de Cámara y Galería (`permissions_service.dart`). |
| Chat | `screens/chat_screen.dart` | Chat sencillo en memoria: lista de mensajes (los propios a la derecha), campo de texto y botón Enviar. |

## Chat

Ejercicio del seminario: un chat sencillo, **sin websockets** y sin tocar la API. Se entra con el botón
flotante de la pantalla principal, que navega con `Get.toNamed('/chat')`.

| Pieza | Fichero | Qué hace |
|---|---|---|
| Modelo | `models/message.dart` | `Message` con texto, emisor y fecha, y su `fromJson` / `toJson` (la fecha viaja como texto ISO 8601). |
| Provider | `providers/chat_provider.dart` | Guarda la lista de mensajes. `send()` añade un mensaje y llama a `notifyListeners()`. |
| Controlador GetX | `controllers/chat_controller.dart` | Guarda el texto escrito en una variable `.obs`. `canSend` es falso si el campo está vacío. |
| Pantalla | `screens/chat_screen.dart` | `Scaffold`, `ListView.builder` con burbujas, `TextField` y botón Enviar dentro de un `Obx`. |

Cómo funciona:

- Al escribir, el `TextField` actualiza `text` en el `ChatController`. El botón Enviar está dentro de un
  `Obx`, así que se repinta solo y queda desactivado (`onPressed: null`) mientras el campo está vacío.
- Al pulsar Enviar (o Enter), el controlador llama a `ChatProvider.send()` y vacía el campo. El provider
  añade el mensaje y avisa con `notifyListeners()`; la pantalla, que lo escucha con `context.watch`, pinta
  la lista de nuevo.
- **Por qué Provider para los mensajes**: son datos de la app, igual que los libros y los autores. El
  `ChatProvider` se crea una sola vez en el `MultiProvider` de `main.dart`, así que los mensajes siguen ahí
  aunque salgas del chat y vuelvas.
- **Por qué GetX para la pantalla**: el texto que se está escribiendo y si Enviar está activo solo
  importan a esta pantalla. El controlador se crea al entrar y se borra al salir.
- La API no tiene usuarios, así que "yo" es un emisor fijo (`ChatProvider.me`). Los mensajes con ese
  emisor se pintan a la derecha y los de cualquier otro emisor, a la izquierda.
- Los mensajes viven en memoria: se pierden al recargar la página, y dos navegadores no se ven entre sí
  (para eso haría falta un servidor, por ejemplo con websockets).

## Comprobar el proyecto

```bash
flutter analyze   # busca errores en el código
flutter test      # ejecuta los tests de formato, de serialización (fromJson / toJson) y del ChatProvider
```
