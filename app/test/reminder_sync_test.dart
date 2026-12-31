import 'dart:io';

import 'package:finquest/models/game_state.dart';
import 'package:finquest/providers/game_store.dart';
import 'package:finquest/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fakes.dart';

typedef _Context = ({
  GameStore store,
  FakeDatabaseHelper db,
  FakeNotificationService notif,
  FakeSyncApiService sync,
});

_Context _create({required bool reminderEnabled, bool permitted = true}) {
  final db = FakeDatabaseHelper(
    initialGameState: GameState.initial(todayKey())
        .copyWith(reminderEnabled: reminderEnabled),
  );
  final notif = FakeNotificationService()..enableResult = permitted;
  final sync = FakeSyncApiService();
  final store = GameStore(
    databaseHelper: db,
    notificationService: notif,
    tokenStorage: FakeTokenStorage('token'),
    authApiService: FakeAuthApiService(),
    syncApiService: sync,
  );
  return (store: store, db: db, notif: notif, sync: sync);
}

Map<String, dynamic> _snapshot({required bool reminderEnabled}) => {
      'schema_version': 2,
      'game_state': GameState.initial(todayKey())
          .copyWith(reminderEnabled: reminderEnabled)
          .toJson(),
    };

void main() {
  test('startup reschedules an enabled reminder without prompting', () async {
    final ctx = _create(reminderEnabled: true);
    await ctx.store.init();
    expect(ctx.notif.permissionRequests, [false]);
    expect(ctx.store.gameState.reminderEnabled, true);
  });

  test('startup leaves a disabled reminder alone', () async {
    final ctx = _create(reminderEnabled: false);
    await ctx.store.init();
    expect(ctx.notif.enableCalls, 0);
    expect(ctx.notif.cancelCalls, 0);
  });

  test('startup turns the switch off when permission was revoked', () async {
    final ctx = _create(reminderEnabled: true, permitted: false);
    await ctx.store.init();
    expect(ctx.store.gameState.reminderEnabled, false);
    expect(ctx.db.gameState.reminderEnabled, false);
  });

  test('restore schedules the reminder saved in the backup', () async {
    final ctx = _create(reminderEnabled: false);
    await ctx.store.init();
    ctx.sync.payloadToRestore = _snapshot(reminderEnabled: true);
    await ctx.store.restoreFromCloud();
    expect(ctx.notif.permissionRequests, [false]);
    expect(ctx.store.gameState.reminderEnabled, true);
  });

  test('restore without permission does not show an active reminder', () async {
    final ctx = _create(reminderEnabled: false, permitted: false);
    await ctx.store.init();
    ctx.sync.payloadToRestore = _snapshot(reminderEnabled: true);
    await ctx.store.restoreFromCloud();
    expect(ctx.store.gameState.reminderEnabled, false);
    expect(ctx.db.gameState.reminderEnabled, false);
  });

  test('restore cancels the schedule when the backup has it off', () async {
    final ctx = _create(reminderEnabled: true);
    await ctx.store.init();
    ctx.sync.payloadToRestore = _snapshot(reminderEnabled: false);
    await ctx.store.restoreFromCloud();
    expect(ctx.notif.cancelCalls, 1);
    expect(ctx.store.gameState.reminderEnabled, false);
  });

  test('manual toggle still asks for permission', () async {
    final ctx = _create(reminderEnabled: false);
    await ctx.store.init();
    await ctx.store.toggleReminder(true);
    expect(ctx.notif.permissionRequests, [true]);
  });

  test('AndroidManifest declares both scheduled notification receivers', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    for (final name in [
      'ScheduledNotificationReceiver',
      'ScheduledNotificationBootReceiver',
    ]) {
      expect(
        manifest,
        contains('com.dexterous.flutterlocalnotifications.$name'),
      );
    }
  });
}
