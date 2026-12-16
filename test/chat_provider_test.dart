import 'package:flutter_test/flutter_test.dart';
import 'package:ea_seminari9_flutter/providers/chat_provider.dart';

// Tests del ChatProvider: send guarda el mensaje y avisa a la pantalla con notifyListeners()
void main() {
  test('send añade el mensaje como propio y llama a notifyListeners', () {
    final provider = ChatProvider();
    var avisos = 0;
    provider.addListener(() => avisos++); // lo mismo que hace context.watch en la pantalla

    provider.send('  Hola  ');

    expect(provider.messages.length, 1);
    expect(provider.messages.first.text, 'Hola'); // sin los espacios de los lados
    expect(provider.messages.first.sender, ChatProvider.me);
    expect(avisos, 1);
  });

  test('send guarda los mensajes en orden y acepta otro emisor', () {
    final provider = ChatProvider();
    provider.send('Primero');
    provider.send('Segundo', sender: 'Ana');

    expect(provider.messages.map((m) => m.text), ['Primero', 'Segundo']);
    expect(provider.messages.last.sender, 'Ana');
  });

  test('send ignora un texto vacío y no avisa', () {
    final provider = ChatProvider();
    var avisos = 0;
    provider.addListener(() => avisos++);

    provider.send('   ');

    expect(provider.messages, isEmpty);
    expect(avisos, 0);
  });
}
