import 'package:equatable/equatable.dart';

/// The person who uses the app.
class Account extends Equatable {
  const Account({
    required this.name,
    this.phone = '',
    this.email = '',
    this.placeCode = '',
    this.sharedWith = const <String>{},
  });

  final String name;

  /// Without the country code: `12 345 678`. Empty after a Google sign in.
  final String phone;

  /// The Google account. Empty for someone who uses a phone number.
  final String email;

  /// Where the person lives: the official code of a village, or of a bigger
  /// place when that is all we know. Empty when not told.
  final String placeCode;

  /// Ids of the people who may see the farms.
  final Set<String> sharedWith;

  String get fullPhone => phone.isEmpty ? '' : '+855 $phone';

  /// How this person signs in.
  String get contact => phone.isEmpty ? email : fullPhone;

  Account copyWith({String? name, String? phone, String? placeCode, Set<String>? sharedWith}) =>
      Account(
        name: name ?? this.name,
        phone: phone ?? this.phone,
        email: email,
        placeCode: placeCode ?? this.placeCode,
        sharedWith: sharedWith ?? this.sharedWith,
      );

  @override
  List<Object?> get props => <Object?>[name, phone, email, placeCode, sharedWith];
}

/// Someone who can be allowed to see the farms.
enum FarmGuest {
  family('Srey Mom', 'Family. Sees and records everything'),
  worker('Dara', 'Worker. Sees jobs, not money'),
  cooperative('Village cooperative', 'Sees the season report only');

  const FarmGuest(this.label, this.description);

  final String label;
  final String description;
}

abstract interface class AccountRepository {
  /// The account on this phone, or null before the first sign in.
  Future<Account?> current();

  /// Finds an account by its phone number.
  Future<Account?> find(String phone);

  /// Finds an account by its Google address.
  Future<Account?> findByEmail(String email);

  /// Checks the code from the text message.
  Future<bool> checkCode(String phone, String code);

  /// Stores the account and signs in.
  Future<void> save(Account account);

  Future<void> signOut();

  /// Someone chose to use the app without an account.
  Future<bool> isGuest();
  Future<void> startAsGuest();
}
