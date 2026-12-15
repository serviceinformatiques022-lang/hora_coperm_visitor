/// Erreur métier ou technique remontée jusqu'à la présentation.
///
/// Le [message] est destiné à être affiché tel quel à l'utilisateur.
class Failure implements Exception {
  final String message;

  const Failure(this.message);

  @override
  String toString() => message;
}
