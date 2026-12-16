# AI_LOG

Herramienta: Claude Code (Anthropic). Modelo: Claude Opus 5.5.

## 1. Punto de control: qué hay hecho y qué pide el ejercicio

- **Pregunta:** cómo funciona el proyecto actual, qué está hecho y cómo encaja el modelo `Message` del ejercicio.
- **Prompt:** «Este seminario no lo hice yo y no conozco el proyecto. Antes de tocar nada, hazme un tour: entiendo
  que `EA-Seminari9-Flutter-API` es el backend y `EA-Seminari9-Flutter` el frontend. Dime cómo arranco los dos, qué
  hay hecho y cómo está organizado el frontend. Me suena que ya teníamos un chat: confírmame si hay algo. Después,
  preséntame el modelo `Message` que pide el ejercicio (texto, emisor, fecha) y cómo se conecta con lo que ya existe.
  Y resuélveme estas dudas: ¿hay usuarios o login? La gracia de un chat es tener dos navegadores abiertos, ¿se puede
  con este enunciado? ¿El modelo va también en el backend? ¿Tengo que usar el Chrome que se abre desde WSL o puedo
  abrir la app en el navegador de Windows?»
- **Incoherencias:** el chat que me sonaba era del Seminari 7 (JWT y WebSockets); en este repositorio no había
  nada. El README hablaba de una pestaña Teoría (`info_screen.dart`) que ya se había quitado. Sin usuarios ni
  servidor, dos navegadores no pueden verse: cada pestaña tiene su propia lista. Claude propuso una respuesta
  simulada para que en la demo hubiera mensajes a los dos lados, y la descarté.
- **Solución:** el chat es solo frontend y vive en memoria, en un `ChatProvider` que se crea una vez en el
  `MultiProvider` (una instancia para toda la app). La API no se toca. Nada simulado: se hace lo que pide el
  enunciado y en el vídeo explico por qué no hay dos navegadores. Me quedo con el Chrome de WSL
  (`flutter run -d chrome`); para Windows bastaría `flutter run -d web-server --web-port 8080`.

## 2. Plan e implementación del chat

- **Pregunta:** cómo montar las cinco piezas del enunciado siguiendo las convenciones del proyecto.
- **Prompt:** «Ya lo tengo claro. Haz el ejercicio tal como lo pide el enunciado, sin simular nada: modelo
  `Message` con `fromJson` y `toJson`; `ChatProvider` con la lista de mensajes y un `send` que llame a
  `notifyListeners()`; `ChatScreen` con `Scaffold`, `ListView.builder` (los míos a la derecha), `TextField` y botón
  Enviar; ruta `/chat` a la que se llegue con `Get.toNamed('/chat')`; y un controlador GetX con `.obs` y `Obx` que
  guarde el texto y desactive Enviar si el campo está vacío. Sin `setState` en ningún sitio. Copia las convenciones
  del proyecto (comentarios en español, `AppColors`, cómo se registran providers y rutas). Decide tú quién es "yo"
  y cómo se entra al chat. Commits pequeños en español con prefijo, tests de `Message` y de `ChatProvider.send`,
  y una sección en el README. Antes de cerrar: `flutter analyze` sin errores nuevos, `flutter test` en verde, grep
  de `setState` vacío y pruébalo en Chrome con la API arrancada. Sin push. Al final, un guion para el vídeo.»
- **Incoherencias:** el botón flotante del chat tapaba el icono de borrar de la última tarjeta al bajar del todo
  en las listas. `flutter analyze` pasa de 25 a 27 avisos: los dos nuevos son el mismo aviso de upstream (import
  de `material.dart`, obsoleto en este Flutter) en los dos ficheros nuevos, que usan los mismos imports que el
  resto. El grep de `setState` solo encuentra un comentario de upstream en `home_controller.dart`, no código.
- **Solución:** "yo" es la constante `ChatProvider.me`; se entra con un botón flotante en la home, visible en las
  tres pestañas. Las listas de Libros y Autores y la pantalla de Permisos dejan 88 px abajo para el botón. La
  lista del chat usa `reverse: true` para que el último mensaje se vea siempre sin mover el scroll. Probado en el
  navegador con la API: Enviar desactivado con el campo vacío (y con solo espacios), mensajes propios a la derecha
  con su hora, Enter también envía y los mensajes siguen al salir y volver al chat.
