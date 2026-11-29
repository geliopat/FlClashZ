import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/manager/status_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/core.dart';
import 'package:fl_clash/providers/config.dart' show currentProfileIdProvider;
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/glyph_finders.dart';

class _MockCoreHandlerInterface extends Mock implements CoreHandlerInterface {}

Future<ProviderContainer> _pumpGeoResourceAction(
  WidgetTester tester,
  CoreHandlerInterface coreInterface, {
  int? selectedProfileId,
}) async {
  final container = ProviderContainer(
    overrides: [
      if (selectedProfileId != null)
        currentProfileIdProvider.overrideWithBuild((_, _) => selectedProfileId),
      coreHandlerProvider.overrideWithValue(
        CoreController.scoped(coreInterface),
      ),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        navigatorKey: globalState.navigatorKey,
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        builder: (context, child) {
          globalState.measure = Measure.of(context, 1);
          return StatusManager(child: child!);
        },
        home: const SizedBox(),
      ),
    ),
  );
  return container;
}

void main() {
  const source = 'https://example.invalid/Country.mmdb';

  setUpAll(() {
    registerFallbackValue(ScopedGeoRequest(
      resource: GeoResource.MMDB,
      originalUrl: source,
      requestId: 'fallback',
    ));
  });

  ScopedGeoStatus completed(ScopedGeoRequest request) => ScopedGeoStatus(
    resource: request.resource,
    profileId: request.profileId,
    requestId: request.requestId,
    updating: false,
    skipped: true,
    pending: false,
  );

  testWidgets('scoped callers wait for acknowledgement even after completion',
      (tester) async {
    final core = _MockCoreHandlerInterface();
    final ack = Completer<String>();
    late ScopedGeoRequest request;
    when(() => core.updateScopedGeoData(any())).thenAnswer((invocation) {
      request = invocation.positionalArguments.single as ScopedGeoRequest;
      return ack.future;
    });
    final container = await _pumpGeoResourceAction(tester, core);
    container.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    final action = container.read(geoResourceActionProvider.notifier);
    final first = action.updateScopedResource(GeoResource.MMDB,
      originalUrl: source, announceSuccess: false);
    await tester.pump();
    final status = completed(request);
    action.handleScopedUpdate(status);
    await tester.pump();
    final joined = action.updateScopedResource(GeoResource.MMDB,
      originalUrl: source, announceSuccess: false);
    var finished = false;
    unawaited(joined.then<void>((_) { finished = true; }));
    await tester.pump();
    expect(finished, isFalse);
    expect(container.read(isUpdatingProvider(GeoResource.MMDB.updatingKey)), isTrue);
    ack.complete('');
    expect(await first, same(status));
    expect(await joined, same(status));
    verify(() => core.updateScopedGeoData(any())).called(1);
    expect(container.read(isUpdatingProvider(GeoResource.MMDB.updatingKey)), isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('lost scoped completion is recovered without a second download',
      (tester) async {
    final core = _MockCoreHandlerInterface();
    late ScopedGeoRequest request;
    when(() => core.updateScopedGeoData(any())).thenAnswer((invocation) async {
      request = invocation.positionalArguments.single as ScopedGeoRequest;
      return '';
    });
    when(() => core.getScopedGeoUpdateStatus(any())).thenAnswer((_) async => completed(request));
    final container = await _pumpGeoResourceAction(tester, core);
    container.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    final action = container.read(geoResourceActionProvider.notifier);
    final result = action.updateScopedResource(GeoResource.MMDB,
      originalUrl: source, announceSuccess: false);
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect((await result).requestId, request.requestId);
    verify(() => core.updateScopedGeoData(any())).called(1);
    verify(() => core.getScopedGeoUpdateStatus(any())).called(1);
    expect(container.read(isUpdatingProvider(GeoResource.MMDB.updatingKey)), isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('lost acknowledgement and completion recover via native registry',
      (tester) async {
    final core = _MockCoreHandlerInterface();
    late ScopedGeoRequest request;
    when(() => core.updateScopedGeoData(any())).thenAnswer((invocation) async {
      request = invocation.positionalArguments.single as ScopedGeoRequest;
      throw const CoreMethodException(code: 'no_response', message: 'lost ack');
    });
    when(() => core.getScopedGeoUpdateStatus(any())).thenAnswer((_) async => completed(request));
    final container = await _pumpGeoResourceAction(tester, core);
    container.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    final action = container.read(geoResourceActionProvider.notifier);
    final result = action.updateScopedResource(GeoResource.MMDB,
      originalUrl: source, announceSuccess: false);
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    expect((await result).requestId, request.requestId);
    verify(() => core.updateScopedGeoData(any())).called(1);
    verify(() => core.getScopedGeoUpdateStatus(any())).called(1);
    expect(container.read(isUpdatingProvider(GeoResource.MMDB.updatingKey)), isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('missing registry entry cannot acknowledge a lost request',
      (tester) async {
    final core = _MockCoreHandlerInterface();
    late ScopedGeoRequest request;
    when(() => core.updateScopedGeoData(any())).thenAnswer((invocation) async {
      request = invocation.positionalArguments.single as ScopedGeoRequest;
      throw const CoreMethodException(code: 'no_response', message: 'lost ack');
    });
    when(() => core.getScopedGeoUpdateStatus(any())).thenAnswer((_) async => null);
    final container = await _pumpGeoResourceAction(tester, core);
    container.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    final action = container.read(geoResourceActionProvider.notifier);
    final result = action.updateScopedResource(GeoResource.MMDB,
      originalUrl: source, announceSuccess: false);
    final failure = expectLater(result, throwsA(isA<StateError>()));
    await tester.pump();
    action.handleScopedUpdate(completed(request));
    await tester.pump(const Duration(seconds: 5));
    expect(container.read(isUpdatingProvider(GeoResource.MMDB.updatingKey)), isTrue);
    container.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
    await failure;
    verify(() => core.updateScopedGeoData(any())).called(1);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('scoped completion cannot hide a rejected acknowledgement',
      (tester) async {
    final core = _MockCoreHandlerInterface();
    final ack = Completer<String>();
    late ScopedGeoRequest request;
    when(() => core.updateScopedGeoData(any())).thenAnswer((invocation) {
      request = invocation.positionalArguments.single as ScopedGeoRequest;
      return ack.future;
    });
    final container = await _pumpGeoResourceAction(tester, core);
    container.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    final action = container.read(geoResourceActionProvider.notifier);
    final first = action.updateScopedResource(GeoResource.MMDB,
      originalUrl: source, announceSuccess: false);
    final firstError = expectLater(first, throwsA(isA<MessageException>()));
    await tester.pump();
    action.handleScopedUpdate(completed(request));
    final joined = action.updateScopedResource(GeoResource.MMDB,
      originalUrl: source, announceSuccess: false);
    final joinedError = expectLater(joined, throwsA(isA<MessageException>()));
    ack.complete('rejected');
    await firstError;
    await joinedError;
    verify(() => core.updateScopedGeoData(any())).called(1);
    expect(container.read(isUpdatingProvider(GeoResource.MMDB.updatingKey)), isFalse);
    expect(action.originalCheckDue(GeoResource.MMDB, source,
      DateTime.now().add(const Duration(minutes: 6)), const Duration(hours: 24)), isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('scoped disconnect invalidates completed but unacknowledged requests',
      (tester) async {
    final core = _MockCoreHandlerInterface();
    final ack = Completer<String>();
    late ScopedGeoRequest request;
    when(() => core.updateScopedGeoData(any())).thenAnswer((invocation) {
      request = invocation.positionalArguments.single as ScopedGeoRequest;
      return ack.future;
    });
    final container = await _pumpGeoResourceAction(tester, core);
    container.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    final action = container.read(geoResourceActionProvider.notifier);
    final first = action.updateScopedResource(GeoResource.MMDB,
      originalUrl: source, announceSuccess: false);
    final error = expectLater(first, throwsA(isA<StateError>()));
    await tester.pump();
    action.handleScopedUpdate(completed(request));
    container.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
    await error;
    container.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    ack.complete('');
    await tester.pump();
    expect(action.originalCheckDue(GeoResource.MMDB, source,
      DateTime.now(), const Duration(hours: 24)), isTrue);
    expect(container.read(isUpdatingProvider(GeoResource.MMDB.updatingKey)), isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('selected but unacknowledged profile cannot start a geo update',
      (tester) async {
    final core = _MockCoreHandlerInterface();
    final container = await _pumpGeoResourceAction(tester, core, selectedProfileId: 7);
    container.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    final action = container.read(geoResourceActionProvider.notifier);
    await expectLater(action.updateScopedResource(GeoResource.MMDB,
      profileId: 7, announceSuccess: false), throwsA(isA<StateError>()));
    verifyNever(() => core.updateScopedGeoData(any()));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('old profile completion is not credited after a new apply',
      (tester) async {
    final core = _MockCoreHandlerInterface();
    late ScopedGeoRequest request;
    when(() => core.updateScopedGeoData(any())).thenAnswer((invocation) async {
      request = invocation.positionalArguments.single as ScopedGeoRequest;
      return '';
    });
    final container = await _pumpGeoResourceAction(tester, core, selectedProfileId: 7);
    container.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    final applied = container.read(appliedProfileResourcesProvider.notifier);
    applied.publish(7);
    final action = container.read(geoResourceActionProvider.notifier);
    final first = action.updateScopedResource(GeoResource.MMDB,
      profileId: 7, announceSuccess: false);
    final error = expectLater(first, throwsA(isA<StateError>()));
    await tester.pump();
    applied.publish(null);
    applied.publish(7);
    await expectLater(action.updateScopedResource(GeoResource.MMDB,
      profileId: 7, announceSuccess: false), throwsA(isA<StateError>()));
    action.handleScopedUpdate(ScopedGeoStatus(
      resource: request.resource, profileId: request.profileId,
      requestId: request.requestId, updating: false, skipped: false, pending: true,
    ));
    await error;
    expect(action.pendingState(GeoResource.MMDB, profileId: 7), isNull);
    expect(container.read(isUpdatingProvider(scopedGeoKey(GeoResource.MMDB, profileId: 7))), isFalse);
    verify(() => core.updateScopedGeoData(any())).called(1);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('stale passive progress does not block explicit native admission',
      (tester) async {
    final core = _MockCoreHandlerInterface();
    late ScopedGeoRequest request;
    when(() => core.updateScopedGeoData(any())).thenAnswer((invocation) async {
      request = invocation.positionalArguments.single as ScopedGeoRequest;
      return '';
    });
    final container = await _pumpGeoResourceAction(tester, core);
    container.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    final action = container.read(geoResourceActionProvider.notifier);
    action.handleScopedUpdate(const ScopedGeoStatus(
      resource: GeoResource.MMDB, profileId: null, requestId: null,
      updating: true, skipped: false, pending: false,
    ));
    final result = action.updateScopedResource(GeoResource.MMDB,
      originalUrl: source, announceSuccess: false);
    await tester.pump();
    action.handleScopedUpdate(const ScopedGeoStatus(
      resource: GeoResource.MMDB, profileId: null, requestId: null,
      updating: false, skipped: true, pending: false,
    ));
    expect(container.read(isUpdatingProvider(GeoResource.MMDB.updatingKey)), isTrue);
    action.handleScopedUpdate(completed(request));
    expect((await result).requestId, request.requestId);
    verify(() => core.updateScopedGeoData(any())).called(1);
    expect(container.read(isUpdatingProvider(GeoResource.MMDB.updatingKey)), isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('passive updates change progress without surfacing messages', (
    tester,
  ) async {
    final coreInterface = _MockCoreHandlerInterface();
    final container = await _pumpGeoResourceAction(tester, coreInterface);
    final action = container.read(geoResourceActionProvider.notifier);
    final key = GeoResource.MMDB.updatingKey;
    final subscription = container.listen<bool>(
      isUpdatingProvider(key),
      (_, _) {},
    );
    addTearDown(subscription.close);

    action.handleCoreUpdate('MMDB', true, false, null);

    expect(container.read(isUpdatingProvider(key)), isTrue);

    action.handleCoreUpdate('MMDB', false, false, 'background failure');
    await tester.pump();

    expect(container.read(isUpdatingProvider(key)), isFalse);
    expect(find.text('background failure'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a manually skipped update is shown as info', (tester) async {
    final coreInterface = _MockCoreHandlerInterface();
    when(() => coreInterface.updateGeoData('MMDB')).thenAnswer((_) async => '');
    final container = await _pumpGeoResourceAction(tester, coreInterface);
    final action = container.read(geoResourceActionProvider.notifier);
    final key = GeoResource.MMDB.updatingKey;

    await action.updateGeoResource(GeoResource.MMDB);

    expect(container.read(isUpdatingProvider(key)), isTrue);

    action.handleCoreUpdate('MMDB', false, true, null);
    await tester.pump();

    expect(container.read(isUpdatingProvider(key)), isFalse);
    expect(
      find.text(currentAppLocalizations.geoSkipped(GeoResource.MMDB.name)),
      findsOneWidget,
    );
    expect(find.byGlyph(AppGlyphs.checkCircle), findsNothing);
    expect(find.byGlyph(AppGlyphs.error), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a rejected manual request clears progress', (tester) async {
    final coreInterface = _MockCoreHandlerInterface();
    when(
      () => coreInterface.updateGeoData('MMDB'),
    ).thenAnswer((_) async => 'unknown geo resource');
    final container = await _pumpGeoResourceAction(tester, coreInterface);
    final action = container.read(geoResourceActionProvider.notifier);
    final key = GeoResource.MMDB.updatingKey;

    await expectLater(
      action.updateGeoResource(GeoResource.MMDB),
      throwsA(
        isA<MessageException>().having(
          (error) => error.message,
          'message',
          'unknown geo resource',
        ),
      ),
    );

    expect(container.read(isUpdatingProvider(key)), isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a repeated manual request stays one operation', (tester) async {
    final coreInterface = _MockCoreHandlerInterface();
    when(() => coreInterface.updateGeoData('MMDB')).thenAnswer((_) async => '');
    final container = await _pumpGeoResourceAction(tester, coreInterface);
    final action = container.read(geoResourceActionProvider.notifier);
    final key = GeoResource.MMDB.updatingKey;

    await action.updateGeoResource(GeoResource.MMDB);
    action.handleCoreUpdate('MMDB', true, false, null);
    await action.updateGeoResource(GeoResource.MMDB);

    expect(container.read(isUpdatingProvider(key)), isTrue);

    action.handleCoreUpdate('MMDB', false, false, null);
    await tester.pump();

    expect(container.read(isUpdatingProvider(key)), isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a request the Core turns down leaves a running update be', (
    tester,
  ) async {
    final coreInterface = _MockCoreHandlerInterface();
    var requests = 0;
    when(() => coreInterface.updateGeoData('MMDB')).thenAnswer(
      (_) async => requests++ == 0 ? '' : 'geo update already in progress',
    );
    final container = await _pumpGeoResourceAction(tester, coreInterface);
    final action = container.read(geoResourceActionProvider.notifier);
    final key = GeoResource.MMDB.updatingKey;

    await action.updateGeoResource(GeoResource.MMDB);
    await expectLater(
      action.updateGeoResource(GeoResource.MMDB, announceSuccess: false),
      throwsA(isA<MessageException>()),
    );

    expect(container.read(isUpdatingProvider(key)), isTrue);

    action.handleCoreUpdate('MMDB', false, false, null);
    await tester.pump();

    expect(container.read(isUpdatingProvider(key)), isFalse);
    expect(
      find.text(currentAppLocalizations.geoUpdated(GeoResource.MMDB.name)),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('late rejection cannot remove a newer geo update after restart',
      (tester) async {
    final coreInterface = _MockCoreHandlerInterface();
    final oldResponse = Completer<String>();
    var requests = 0;
    when(() => coreInterface.updateGeoData('MMDB')).thenAnswer(
      (_) => requests++ == 0 ? oldResponse.future : Future.value(''),
    );
    final container = await _pumpGeoResourceAction(tester, coreInterface);
    container.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    final action = container.read(geoResourceActionProvider.notifier);
    final key = GeoResource.MMDB.updatingKey;
    final old = action.updateGeoResource(GeoResource.MMDB, announceSuccess: false);
    final rejected = expectLater(old, throwsA(isA<MessageException>()));
    container.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
    container.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    await action.updateGeoResource(GeoResource.MMDB);
    oldResponse.complete('old request rejected');
    await rejected;
    expect(container.read(isUpdatingProvider(key)), isTrue);
    action.handleCoreUpdate('MMDB', false, false, null);
    await tester.pump();
    expect(container.read(isUpdatingProvider(key)), isFalse);
    expect(find.text(currentAppLocalizations.geoUpdated(GeoResource.MMDB.name)),
        findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a core disconnect drops the pending geo operation', (
    tester,
  ) async {
    final coreInterface = _MockCoreHandlerInterface();
    when(() => coreInterface.updateGeoData('MMDB')).thenAnswer((_) async => '');
    final container = await _pumpGeoResourceAction(tester, coreInterface);
    container.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    final action = container.read(geoResourceActionProvider.notifier);
    final key = GeoResource.MMDB.updatingKey;

    await action.updateGeoResource(GeoResource.MMDB);

    expect(container.read(isUpdatingProvider(key)), isTrue);

    container.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
    await tester.pump();

    expect(container.read(isUpdatingProvider(key)), isFalse);

    action.handleCoreUpdate('MMDB', false, false, null);
    await tester.pump();

    expect(container.read(isUpdatingProvider(key)), isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('the stale sweep preserves late manual completion', (
    tester,
  ) async {
    final coreInterface = _MockCoreHandlerInterface();
    when(() => coreInterface.updateGeoData('MMDB')).thenAnswer((_) async => '');
    final container = await _pumpGeoResourceAction(tester, coreInterface);
    container.read(updatingActionProvider.notifier);
    final action = container.read(geoResourceActionProvider.notifier);
    final key = GeoResource.MMDB.updatingKey;

    await action.updateGeoResource(GeoResource.MMDB);
    await tester.pump(updatingStaleTimeout + updatingSweepInterval);

    expect(container.read(isUpdatingProvider(key)), isFalse);

    action.handleCoreUpdate('MMDB', false, false, null);
    await tester.pump();

    expect(
      find.text(currentAppLocalizations.geoUpdated(GeoResource.MMDB.name)),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('an update after the stale sweep shows its progress again', (
    tester,
  ) async {
    final coreInterface = _MockCoreHandlerInterface();
    when(() => coreInterface.updateGeoData('MMDB')).thenAnswer((_) async => '');
    final container = await _pumpGeoResourceAction(tester, coreInterface);
    container.read(updatingActionProvider.notifier);
    final action = container.read(geoResourceActionProvider.notifier);
    final key = GeoResource.MMDB.updatingKey;

    await action.updateGeoResource(GeoResource.MMDB);
    await tester.pump(updatingStaleTimeout + updatingSweepInterval);
    expect(container.read(isUpdatingProvider(key)), isFalse);

    await action.updateGeoResource(GeoResource.MMDB);
    expect(container.read(isUpdatingProvider(key)), isTrue);

    action.handleCoreUpdate('MMDB', false, false, null);
    await tester.pump();
    expect(container.read(isUpdatingProvider(key)), isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a manual update failure is surfaced as an error', (
    tester,
  ) async {
    final coreInterface = _MockCoreHandlerInterface();
    when(() => coreInterface.updateGeoData('MMDB')).thenAnswer((_) async => '');
    final container = await _pumpGeoResourceAction(tester, coreInterface);
    final action = container.read(geoResourceActionProvider.notifier);

    await action.updateGeoResource(GeoResource.MMDB);
    action.handleCoreUpdate('MMDB', false, false, 'download failed');
    await tester.pump();

    expect(find.text('download failed'), findsOneWidget);
    expect(find.byGlyph(AppGlyphs.error), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('an update that announces no success still reports failure', (
    tester,
  ) async {
    final coreInterface = _MockCoreHandlerInterface();
    when(() => coreInterface.updateGeoData(any())).thenAnswer((_) async => '');
    final container = await _pumpGeoResourceAction(tester, coreInterface);
    final action = container.read(geoResourceActionProvider.notifier);
    final key = GeoResource.MMDB.updatingKey;

    await action.updateGeoResource(GeoResource.MMDB, announceSuccess: false);
    await action.updateGeoResource(GeoResource.ASN, announceSuccess: false);
    action.handleCoreUpdate('MMDB', false, false, null);
    action.handleCoreUpdate('ASN', false, false, 'download failed');
    await tester.pump();

    expect(container.read(isUpdatingProvider(key)), isFalse);
    expect(
      find.text(currentAppLocalizations.geoUpdated(GeoResource.MMDB.name)),
      findsNothing,
    );
    expect(find.text('download failed'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('leaving the connected Core clears manual feedback', (
    tester,
  ) async {
    final coreInterface = _MockCoreHandlerInterface();
    when(() => coreInterface.updateGeoData('MMDB')).thenAnswer((_) async => '');
    final container = await _pumpGeoResourceAction(tester, coreInterface);
    container.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    final action = container.read(geoResourceActionProvider.notifier);

    await action.updateGeoResource(GeoResource.MMDB);
    container.read(coreStatusProvider.notifier).value = CoreStatus.connecting;
    action.handleCoreUpdate('MMDB', false, false, null);
    await tester.pump();

    expect(
      find.text(currentAppLocalizations.geoUpdated(GeoResource.MMDB.name)),
      findsNothing,
    );

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
