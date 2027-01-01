/// Signing in with a phone number is hidden until real text messages are sent:
/// without them any six numbers would open any account on the phone.
///
/// Before this becomes true, `AccountRepository.checkCode` must ask a service
/// that really sent the code.
const bool phoneSignIn = false;
