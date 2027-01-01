import 'package:nff_farmer_app/core/core.dart';
import 'package:nff_farmer_app/features/sync/domain/sync_service.dart';

const String noInternet = 'No internet. You can keep working.';
const String notSentYet = 'Not sent yet. We will try again.';
const String allSaved = 'All saved online';

extension SyncWords on BuildContext {
  /// `1 record will be sent later`, `3 records will be sent later`
  String willBeSent(int n) => n == 1
      ? tr('1 record will be sent later')
      : tr('{n} records will be sent later', <String, Object>{'n': n});

  /// How the sync is, in one short line.
  String syncLine(SyncState s) {
    if (!s.hasAccount) {
      return tr('Kept on this phone. Sign in to save online too.');
    }
    if (!s.online) {
      return tr(noInternet);
    }
    if (!s.connected) {
      return tr('Saved on this phone. Not online yet.');
    }
    if (s.photosWaitForWifi) {
      return tr('Photos wait for Wi-Fi');
    }
    if (s.failed && s.waiting > 0 && !s.syncing) {
      return tr(notSentYet);
    }
    return s.waiting > 0 ? willBeSent(s.waiting) : tr(allSaved);
  }

  /// `today 16:00`, `yesterday 16:00`, `31 December 16:00`
  String whenWords(DateTime at, DateTime now) {
    final String time = '${at.hour}:${at.minute.toString().padLeft(2, '0')}';
    final int days = (now.dayOnly.difference(at.dayOnly).inHours / 24).round();
    return switch (days) {
      0 => time,
      1 => tr('yesterday {time}', <String, Object>{'time': time}),
      _ => '${dayAndMonth(at)} $time',
    };
  }
}
