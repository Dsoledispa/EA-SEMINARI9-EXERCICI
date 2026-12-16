// Modelo de un mensaje del chat.
// El chat no usa la API: los mensajes viven en memoria en el ChatProvider.
// Aun así tiene fromJson y toJson, igual que Author y Book, por si un día
// se guardan o se mandan a un servidor.
class Message {
  final String text; // lo que se ha escrito
  final String sender; // quién lo manda (ver ChatProvider.me)
  final DateTime date; // cuándo se envió

  Message({
    required this.text,
    required this.sender,
    required this.date,
  });

  // Convierte un JSON en un Message. La fecha llega como texto ISO 8601
  // ("2026-12-17T10:30:00.000"), que es como viajan las fechas en JSON.
  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      text: json['text'] as String? ?? '',
      sender: json['sender'] as String? ?? '',
      date: DateTime.parse(json['date'] as String),
    );
  }

  // Al revés: el objeto pasa a un mapa. DateTime no es JSON, así que va como texto ISO.
  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'sender': sender,
      'date': date.toIso8601String(),
    };
  }
}
