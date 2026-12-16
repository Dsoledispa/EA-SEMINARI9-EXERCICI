import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../controllers/chat_controller.dart';
import '../models/message.dart';
import '../providers/chat_provider.dart';
import '../theme/app_colors.dart';
import '../utils/format.dart';

// Pantalla del chat (ruta /chat).
// Usa los dos gestores de estado del proyecto, cada uno para lo suyo:
// - Provider (ChatProvider): la lista de mensajes, que son datos de la app.
// - GetX (ChatController): el texto que se escribe y si el botón Enviar está activo.
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch: esta pantalla se repinta cada vez que el provider llama a notifyListeners()
    final provider = context.watch<ChatProvider>();
    final c = Get.put(ChatController());
    final messages = provider.messages;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Chat', style: TextStyle(fontWeight: FontWeight.w800)),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.text,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: messages.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.chat_bubble_outline, size: 48, color: AppColors.textSoft),
                          SizedBox(height: 8),
                          Text(
                            'Todavía no hay mensajes',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    )
                  // reverse: true empieza a pintar desde abajo, así el último mensaje
                  // siempre se ve sin tener que mover el scroll a mano.
                  // Por eso el índice se cuenta desde el final de la lista.
                  : ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.all(16),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final message = messages[messages.length - 1 - index];
                        return _MessageBubble(
                          message: message,
                          isMine: message.sender == ChatProvider.me,
                        );
                      },
                    ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: c.textCtrl,
                      onChanged: c.onTextChanged,
                      // Enter también envía (si el campo está vacío, send no hace nada)
                      onSubmitted: (_) => c.send(provider),
                      decoration: InputDecoration(
                        hintText: 'Escribe un mensaje...',
                        isDense: true,
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.inputBorder),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Obx solo repinta el botón: onPressed a null lo desactiva (gris)
                  Obx(
                    () => ElevatedButton.icon(
                      onPressed: c.canSend ? () => c.send(provider) : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.send, size: 18),
                      label: const Text('Enviar', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Una burbuja del chat: las propias a la derecha y en azul, las de otros a la izquierda.
class _MessageBubble extends StatelessWidget {
  final Message message;
  final bool isMine;

  const _MessageBubble({required this.message, required this.isMine});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        // la burbuja no ocupa más del 75% del ancho, como en cualquier chat
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isMine ? AppColors.primary : Colors.white,
          border: isMine ? null : Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isMine)
              Text(
                message.sender,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.indigo,
                ),
              ),
            Text(
              message.text,
              style: TextStyle(fontSize: 15, color: isMine ? Colors.white : AppColors.text),
            ),
            const SizedBox(height: 2),
            Text(
              formatTime(message.date),
              style: TextStyle(
                fontSize: 11,
                color: isMine ? Colors.white70 : AppColors.textSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
