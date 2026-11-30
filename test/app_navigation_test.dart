import 'package:board_kings/app/board_kings_app.dart';
import 'package:board_kings/core/local_game_journal.dart';
import 'package:board_kings/core/local_player_store.dart';
import 'package:board_kings/features/domino/domino_game_screen.dart';
import 'package:board_kings/features/domino/engine/domino_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });
  testWidgets('home screen renders player, games, shortcuts, and recent games', (tester) async {
    await tester.pumpWidget(const BoardKingsApp(initialLocation: '/home'));
    await tester.pumpAndSettle();

    expect(find.text('BOARD KINGS'), findsOneWidget);
    expect(find.text('لاعب محلي'), findsOneWidget);
    expect(find.text('اختر لعبتك'), findsOneWidget);
    expect(find.text('آخر المباريات'), findsOneWidget);
    expect(find.text('الأصدقاء'), findsWidgets);
    expect(find.text('الإعدادات'), findsWidgets);
  });

  testWidgets('game selection opens the Ludo lobby and local game', (tester) async {
    await tester.pumpWidget(const BoardKingsApp(initialLocation: '/home'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('كل الألعاب'));
    await tester.pumpAndSettle();
    expect(find.text('ماذا ستلعب اليوم؟'), findsOneWidget);

    await tester.tap(find.text('اختيار اللعبة').first);
    await tester.pumpAndSettle();
    expect(find.text('ردهة لودو'), findsOneWidget);
    expect(find.text('لاعبان'), findsOneWidget);

    await tester.tap(find.text('العب محلياً'));
    await tester.pumpAndSettle();
    expect(find.text('ارمِ النرد'), findsOneWidget);
    expect(find.text('الأحمر'), findsWidgets);
  });

  testWidgets('Ludo lobby passes saved player names into the local game', (tester) async {
    await LocalPlayerStore.saveProfile(const LocalPlayerProfile(name: 'نور', avatarAsset: 'assets/images/avatars/sara.png'));
    await LocalPlayerStore.savePlayer(const LocalPlayer(id: 'friend-b', name: 'ليلى', avatarAsset: 'assets/images/avatars/ali.png'));
    await tester.pumpWidget(const BoardKingsApp(initialLocation: '/ludo-lobby'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('اللعب السريع المحلي'));
    await tester.pumpAndSettle();

    expect(find.text('نور'), findsWidgets);
    expect(find.text('ليلى'), findsWidgets);
  });

  testWidgets('Domino lobby starts a local game using saved player names', (tester) async {
    await LocalPlayerStore.saveProfile(const LocalPlayerProfile(name: 'نور', avatarAsset: 'assets/images/avatars/sara.png'));
    await LocalPlayerStore.savePlayer(const LocalPlayer(id: 'friend-a', name: 'ليلى', avatarAsset: 'assets/images/avatars/ali.png'));
    await tester.pumpWidget(const BoardKingsApp(initialLocation: '/domino-lobby'));
    await tester.pumpAndSettle();

    expect(find.text('عدد اللاعبين'), findsOneWidget);
    await tester.tap(find.text('3 لاعبين'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ابدأ مباراة محلية'));
    await tester.pumpAndSettle();

    expect(find.text('الدومينو'), findsOneWidget);
    expect(find.textContaining('يد '), findsOneWidget);
    expect(find.textContaining('نور'), findsWidgets);
    expect(find.textContaining('ليلى'), findsWidgets);
    expect(find.textContaining('لاعب 3'), findsWidgets);
  });

  testWidgets('Ludo roll is routed through the playable game screen', (tester) async {
    await tester.pumpWidget(const BoardKingsApp(initialLocation: '/ludo'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ارمِ النرد'));
    await tester.pumpAndSettle();

    final skippedTurn = find.textContaining('لا توجد حركة').evaluate().isNotEmpty;
    final selectedMove = find.textContaining('اختر قطعة').evaluate().isNotEmpty;
    expect(skippedTurn || selectedMove, isTrue);
    expect(find.text('لودو'), findsOneWidget);
  });

  testWidgets('Domino tile selection responds to a tap', (tester) async {
    var selected = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DominoTileFace(
            tile: const DominoTile(id: 10, left: 2, right: 5),
            onTap: () => selected = true,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(DominoTileFace));
    expect(selected, isTrue);
  });

  testWidgets('application uses Arabic right-to-left directionality', (tester) async {
    await tester.pumpWidget(const BoardKingsApp(initialLocation: '/home'));
    await tester.pumpAndSettle();

    final context = tester.element(find.text('اختر لعبتك'));
    expect(Directionality.of(context), TextDirection.rtl);
  });

  testWidgets('shared screens open without placeholder failures', (tester) async {
    final routes = <String, String>{
      '/rooms': 'الغرف والطاولات',
      '/teams': 'الفرق',
      '/history': 'سجل المباريات',
      '/notifications': 'الإشعارات',
      '/profile': 'الملف الشخصي',
      '/settings': 'الإعدادات',
      '/friends': 'الأصدقاء',
      '/store': 'متجر BOARD KINGS',
      '/account': 'حساب BOARD KINGS',
    };

    for (final entry in routes.entries) {
      await tester.pumpWidget(BoardKingsApp(initialLocation: entry.key));
      await tester.pumpAndSettle();
      expect(find.text(entry.value), findsOneWidget, reason: 'Route ${entry.key} should render');
    }
  });

  testWidgets('history and notifications render actual completed local results', (tester) async {
    await LocalGameJournal.recordResult(
      game: 'domino',
      playerCount: 2,
      winner: 'اللاعب 1',
    );

    await tester.pumpWidget(const BoardKingsApp(initialLocation: '/history'));
    await tester.pumpAndSettle();
    expect(find.text('الفائز: اللاعب 1'), findsOneWidget);

    await tester.pumpWidget(const BoardKingsApp(initialLocation: '/notifications'));
    await tester.pumpAndSettle();
    expect(find.text('اكتملت مباراة الدومينو'), findsOneWidget);
  });

  testWidgets('rooms open the existing local game lobby', (tester) async {
    await tester.pumpWidget(const BoardKingsApp(initialLocation: '/rooms'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('طاولة لودو'));
    await tester.pumpAndSettle();
    expect(find.text('ردهة لودو'), findsOneWidget);
    expect(find.text('اللعب السريع المحلي'), findsOneWidget);
  });

  test('local players and groups persist and clean up references', () async {
    const players = [
      LocalPlayer(id: 'player-a', name: 'ليلى', avatarAsset: 'assets/images/avatars/sara.png'),
      LocalPlayer(id: 'player-b', name: 'سامي', avatarAsset: 'assets/images/avatars/ahmed.png'),
    ];
    for (final player in players) {
      await LocalPlayerStore.savePlayer(player);
    }
    await LocalPlayerStore.saveTeam(const LocalTeam(id: 'team-a', name: 'العائلة', playerIds: ['player-a', 'player-b']));

    expect((await LocalPlayerStore.loadPlayers()).map((player) => player.name), containsAll(['ليلى', 'سامي']));
    expect((await LocalPlayerStore.loadTeams()).single.playerIds, hasLength(2));

    await LocalPlayerStore.saveProfile(const LocalPlayerProfile(name: 'ليلى', avatarAsset: 'assets/images/avatars/sara.png'));
    expect((await LocalPlayerStore.loadProfile()).name, 'ليلى');

    await LocalPlayerStore.removePlayer('player-a');
    expect((await LocalPlayerStore.loadTeams()).single.playerIds, ['player-b']);
    await LocalPlayerStore.removeTeam('team-a');
    expect(await LocalPlayerStore.loadTeams(), isEmpty);
  });

  testWidgets('friends page adds a saved local player', (tester) async {
    await tester.pumpWidget(const BoardKingsApp(initialLocation: '/friends'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('إضافة لاعب'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'ليلى');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('ليلى'), findsOneWidget);
    expect(await LocalPlayerStore.loadPlayers(), hasLength(1));
  });

  testWidgets('unknown navigation paths show a recoverable error screen', (tester) async {
    await tester.pumpWidget(const BoardKingsApp(initialLocation: '/not-a-route'));
    await tester.pumpAndSettle();

    expect(find.text('المسار غير متاح'), findsOneWidget);
    expect(find.text('العودة للرئيسية'), findsOneWidget);

    await tester.tap(find.text('العودة للرئيسية'));
    await tester.pumpAndSettle();
    expect(find.text('اختر لعبتك'), findsOneWidget);
  });
}
