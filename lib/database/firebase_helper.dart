import 'package:firebase_database/firebase_database.dart';
import '../models/entrega.dart';

class FirebaseHelper {
  static final DatabaseReference _ref = FirebaseDatabase.instance.ref(
    'entregas',
  );

  static DatabaseReference getRef() => _ref;

  // Inserir entrega no Firebase
  static Future<void> inserir(Entrega entrega) async {
    final novaRef = _ref.push();
    await novaRef.set(entrega.toFirebaseMap());
  }

  // Listar todas as entregas do Firebase
  static Future<List<Entrega>> listar() async {
    final snapshot = await _ref.get();
    if (!snapshot.exists) return [];

    final List<Entrega> entregas = [];
    final data = snapshot.value as Map<dynamic, dynamic>;

    data.forEach((key, value) {
      final map = Map<String, dynamic>.from(value as Map);
      map['firebaseKey'] = key;
      entregas.add(Entrega.fromMap(map));
    });

    return entregas;
  }

  // Atualizar entrega no Firebase
  static Future<void> atualizar(Entrega entrega) async {
    if (entrega.firebaseKey == null) return;
    await _ref.child(entrega.firebaseKey!).update(entrega.toFirebaseMap());
  }

  // Excluir entrega no Firebase
  static Future<void> excluir(String firebaseKey) async {
    await _ref.child(firebaseKey).remove();
  }
}
