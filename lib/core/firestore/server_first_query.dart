import 'package:cloud_firestore/cloud_firestore.dart';

/// Reads a query from the server, and from the device cache only when the
/// server cannot be reached.
///
/// A plain `get()` may answer from the cache without saying so, and the cache
/// can hold only some of the documents, so a list would silently miss rows
/// until the next refresh.
extension ServerFirstQuery<T> on Query<T> {
  Future<QuerySnapshot<T>> getServerFirst() async {
    try {
      return await get(const GetOptions(source: Source.server));
    } on FirebaseException catch (error) {
      if (error.code != 'unavailable') rethrow;
      return get(const GetOptions(source: Source.cache));
    }
  }
}
