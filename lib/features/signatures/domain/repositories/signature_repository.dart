import '../models/saved_signature.dart';

/// Contract for persisting and querying saved signature metadata.
abstract class SignatureRepository {
  Stream<List<SavedSignature>> watchAll();

  Future<void> save(SavedSignature signature);

  Future<void> deleteById(String id);
}

