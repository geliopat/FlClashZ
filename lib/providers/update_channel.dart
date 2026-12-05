import 'dart:async';

import 'package:fl_clash/enum/enum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const updateChannelKey = 'app.updateChannel';

final updateChannelProvider =
    NotifierProvider<UpdateChannelController, UpdateChannel>(
      UpdateChannelController.new,
    );

class UpdateChannelController extends Notifier<UpdateChannel> {
  int _revision = 0;
  Future<void> _writes = Future.value();

  @override
  UpdateChannel build() {
    unawaited(_load());
    return UpdateChannel.followBuild;
  }

  Future<void> _load() async {
    final revision = _revision;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(updateChannelKey);
      if (raw != null && ref.mounted && revision == _revision) {
        state = _decode(raw);
      }
    } catch (_) {
      // An unreadable preference keeps this build's own series.
    }
  }

  /// Applies the choice to this run and keeps it for the next start; the
  /// revision check stops a slow read from overwriting a newer pick.
  void set(UpdateChannel value) {
    _revision++;
    state = value;
    final operation = _writes.catchError((Object _) {}).then((_) async {
      final prefs = await SharedPreferences.getInstance();
      if (!await prefs.setString(updateChannelKey, value.name)) {
        throw StateError('Unable to save the update channel');
      }
    });
    _writes = operation;
  }

  UpdateChannel _decode(String raw) => switch (raw) {
    UpdateChannel.stable.name => UpdateChannel.stable,
    UpdateChannel.dev.name => UpdateChannel.dev,
    _ => UpdateChannel.followBuild,
  };
}
