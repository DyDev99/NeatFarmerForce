import 'package:nff_farmer_app/core/constants/app_constants.dart';
import 'package:nff_farmer_app/features/account/domain/google_accounts.dart';

/// Always gives the same invented person. For tests, web and desktop.
class MockGoogleAccounts implements GoogleAccounts {
  const MockGoogleAccounts({
    this.person = const GooglePerson(name: 'Dara', email: 'dara@example.com'),
    this.problem,
    this.latency = AppConstants.mockLatency,
  });

  final GooglePerson? person;

  /// Set it to see what a failure looks like.
  final GoogleProblem? problem;
  final Duration latency;

  @override
  Future<GooglePerson?> choose() async {
    await Future<void>.delayed(latency);
    if (problem != null) {
      throw GoogleSignInFailure(problem!);
    }
    return person;
  }

  @override
  Future<void> signOut() async {}
}
