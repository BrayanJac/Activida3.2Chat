import 'package:firebase_database/firebase_database.dart';
import 'dart:async';
import 'dart:math';

import '../../domain/models/mensaje.dart';

class FirebaseService {
  //instancia firebase -- ruta de la base de datos
  final DatabaseReference _ref = FirebaseDatabase.instance.ref("chat/general");

  //esto para enviar el mensaje
  Future<void> enviarMensaje(Mensaje mensaje) async{

    await _ref.push().set(mensaje.toJson());
    
    //generar respuesta automática después de 1 segundo
    await Future.delayed(const Duration(seconds: 1));
    await _enviarRespuestaAutomatica();
  
  }

  //método para obtener respuestas automáticas de Firebase
  Future<List<String>> _obtenerRespuestasDeFirebase() async {
    try {
      final snapshot = await _ref.get();
      
      if(!snapshot.exists) return [];
      
      final data = snapshot.value as Map<dynamic, dynamic>?;
      if(data == null) return [];
      
      //extraer los mensajes con autor "Chat Bot"
      final respuestas = <String>[];
      data.forEach((key, value) {
        if(value is Map) {
          final autor = value['autor'] as String? ?? '';
          final texto = value['texto'] as String? ?? '';
          
          if(autor == 'Chat Bot' && texto.isNotEmpty) {
            respuestas.add(texto);
          }
        }
      });
      
      return respuestas;
    } catch(e) {
      print("Error obteniendo respuestas: $e");
      return [];
    }
  }

  //método para generar y enviar respuesta automática
  Future<void> _enviarRespuestaAutomatica() async {
    final respuestas = await _obtenerRespuestasDeFirebase();
    
    if(respuestas.isEmpty) return; //si no hay respuestas, no hacer nada
    
    //seleccionar una respuesta aleatoria
    final respuesta = respuestas[Random().nextInt(respuestas.length)];

    final mensajeBot = Mensaje(
      texto: respuesta,
      autor: "Chat Bot",
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );

    await _ref.push().set(mensajeBot.toJson());
  }

  //metodo para recibir mensajes en tiempo real
  Stream<List<Mensaje>> recibirMensajes(){
    return _ref.onValue.map((event) {

      final data = event.snapshot.value as Map<dynamic, dynamic>?;

      //no hay mensajes
      if(data == null) return [];
      
      //convertir el json en mensaje
      final mensajes = data.values
            .map((e) => Mensaje.fromJson(e))
            .toList();
      mensajes.sort((a,b) => a.timestamp.compareTo(b.timestamp));
      return mensajes;
    });
  }

  //leer los mensajes
  DatabaseReference get MensajeRef => _ref;
}