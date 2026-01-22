import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/chat_provider.dart';
import '../../domain/models/mensaje.dart';

class ChatView extends ConsumerWidget {
  ChatView({super.key});

  final TextEditingController controller = TextEditingController();
  final String usuario = "Usuario Doris";

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mensajesAsync = ref.watch(mensajesProvider);
    final service = ref.read(firebaseServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat en Tiempo Real'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          //para los mensajes
          Expanded(
            child: mensajesAsync.when(
              data: (mensajes) {
                //si no hay mensajes mostrar "Nueva conversación"
                if(mensajes.isEmpty) {
                  return const Center(
                    child: Text(
                      'Nueva conversación',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey,
                      ),
                    ),
                  );
                }
                
                return ListView.builder(
                  reverse: true,
                  itemCount: mensajes.length,
                  itemBuilder: (_, i) {
                    final m = mensajes[mensajes.length - 1 - i];
                    final esDelUsuario = m.autor == usuario;
                    
                    return Align(
                      alignment: esDelUsuario 
                        ? Alignment.centerRight 
                        : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: esDelUsuario 
                            ? Colors.blue 
                            : Colors.grey[300],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          m.texto,
                          style: TextStyle(
                            color: esDelUsuario 
                              ? Colors.white 
                              : Colors.black,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () =>
              const Center(child: CircularProgressIndicator()),
              error: (e, _) =>
                  Center(child: Text('Error: $e')),
            ),
          ),

          //la barrita de mensaje
          SafeArea(
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 8),
                    child: TextField(
                      controller: controller,
                      decoration: const InputDecoration(
                        hintText: 'Escribe un mensaje...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(
                            Radius.circular(20),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                Container(
                  margin: const EdgeInsets.only(right: 8),
                  decoration: const BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.send,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      if (controller.text.trim().isEmpty) return;

                      service.enviarMensaje(
                        Mensaje(
                          texto: controller.text.trim(),
                          autor: usuario,
                          timestamp:
                          DateTime.now().millisecondsSinceEpoch,
                        ),
                      );
                      controller.clear();
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
