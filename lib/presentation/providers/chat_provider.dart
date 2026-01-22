import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/service/firebase_service.dart';
import '../../domain/models/mensaje.dart';

//instnancia de FirebaseService accede a firebase desde cualquier parte de la app
final firebaseServiceProvider = Provider<FirebaseService>((ref) => FirebaseService());

final mensajesProvider = StreamProvider<List<Mensaje>>((ref) {

  final service = ref.read(firebaseServiceProvider);

  return service.recibirMensajes();

});

/*
final mensajeProvider = StreamProvider<List<Mensaje>>((ref) {

  final service = ref.read(firebaseServiceProvider);

  return service.MensajeRef.onValue.map((event){

    final data = event.snapshot.value as Map<dynamic, dynamic>?;

    if(data == null) return [];
    return data.values
                  .map((e) => Mensaje.fromJson(e))
                  .toList()
                  ..sort((a,b) => a.timestamp.compareTo(b.timestamp));
    
    
  });

});
*/
