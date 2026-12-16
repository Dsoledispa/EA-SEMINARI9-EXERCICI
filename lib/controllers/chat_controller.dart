import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../providers/chat_provider.dart';

// GETX: estado de la pantalla del chat.
// Aquí solo va lo que es de la pantalla (el texto que se está escribiendo);
// los mensajes son datos de la app y viven en el ChatProvider.
class ChatController extends GetxController {
  final textCtrl = TextEditingController();

  // Copia observable del texto escrito: el Obx del botón Enviar la lee
  // y se repinta solo cuando cambia, sin repintar la pantalla entera a mano.
  final text = ''.obs;

  // El botón Enviar solo se activa si hay algo escrito (sin contar espacios)
  bool get canSend => text.value.trim().isNotEmpty;

  void onTextChanged(String value) => text.value = value;

  // Pasa el texto al provider y deja el campo vacío (lo que vuelve a desactivar Enviar)
  void send(ChatProvider provider) {
    if (!canSend) return;
    provider.send(text.value);
    textCtrl.clear();
    text.value = '';
  }

  @override
  void onClose() {
    textCtrl.dispose();
    super.onClose();
  }
}
