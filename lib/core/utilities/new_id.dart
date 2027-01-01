import 'package:uuid/uuid.dart';

const Uuid _uuid = Uuid();

/// An id for a new row, made on the phone without asking a server.
String newId() => _uuid.v4();

/// Always the same id for the same [parts], so two phones that make the same
/// thing make one row.
String sameId(List<String> parts) =>
    _uuid.v5('6f1c2f2e-6c0b-4f55-9a0e-0d6a5f0c3b11', parts.join('|'));
