import 'package:equatable/equatable.dart';

/// What Google tells about a person.
class GooglePerson extends Equatable {
  const GooglePerson({required this.name, required this.email, this.idToken, this.accessToken});

  final String name;
  final String email;

  /// Google's proof for the server. Valid for about an hour. Never log it.
  final String? idToken;
  final String? accessToken;

  @override
  List<Object?> get props => <Object?>[name, email];
}

/// Why Google sign in did not work, in words for the farmer.
enum GoogleProblem {
  notSetUp('Google sign in is not set up yet.'),
  noInternet('No internet. Try again when you have a signal.'),
  failed('Google sign in did not work. Try again.');

  const GoogleProblem(this.message);

  final String message;
}

class GoogleSignInFailure implements Exception {
  const GoogleSignInFailure(this.problem, [this.details]);

  final GoogleProblem problem;

  /// For developers. Never shown in the app.
  final String? details;

  @override
  String toString() => 'GoogleSignInFailure(${problem.name}, $details)';
}

abstract interface class GoogleAccounts {
  /// Lets the person choose a Google account. Null when they close the window.
  ///
  /// Throws a [GoogleSignInFailure] when it does not work.
  Future<GooglePerson?> choose();

  Future<void> signOut();
}
