import 'package:flutter/foundation.dart';

import '../models/message.dart';

// PROVIDER: estado del chat (la lista de mensajes).
// Va en Provider, como libros y autores, porque son datos de la app: se crea una sola vez
// en el MultiProvider de main.dart y los mensajes siguen ahí aunque salgas del chat y vuelvas.
// No hay websockets ni API: la lista vive en memoria y se pierde al recargar la página.
class ChatProvider extends ChangeNotifier {
  // La API no tiene login, así que "yo" es un emisor fijo.
  // Un mensaje es propio si su sender es este, y la pantalla lo pinta a la derecha.
  static const me = 'Yo';

  final List<Message> messages = [];

  // Añade un mensaje y avisa a quien escucha (context.watch en ChatScreen) para que se repinte.
  // Por defecto lo manda "yo"; el parámetro sender deja añadir mensajes de otros emisores.
  void send(String text, {String sender = me}) {
    final clean = text.trim();
    if (clean.isEmpty) return; // un mensaje vacío no se guarda
    messages.add(Message(text: clean, sender: sender, date: DateTime.now()));
    notifyListeners();
  }
}
