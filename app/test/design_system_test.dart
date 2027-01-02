import 'dart:math' as math;

import 'package:finquest/core/theme/app_theme.dart';
import 'package:finquest/models/game_state.dart';
import 'package:finquest/models/monster.dart';
import 'package:finquest/models/wallet.dart';
import 'package:finquest/screens/arena/widgets/monster_battle_card.dart';
import 'package:finquest/screens/arena/widgets/transaction_form_parts.dart';
import 'package:finquest/utils/formatters.dart';
import 'package:finquest/utils/validators.dart';
import 'package:finquest/widgets/hp_bar.dart';
import 'package:finquest/widgets/responsive_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

const _monster = Monster(
  id: 'kopi',
  name: 'Monster Kopi Susu Mahal',
  description: 'Penggoda harian',
  maxHp: 300,
  currentHp: 210,
  assetImagePath: 'assets/images/monster/monster_kopi.png',
  sortOrder: 0,
);

Widget _host(Widget child, {ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? AppTheme.light,
    home: Scaffold(
      body: SingleChildScrollView(child: ResponsiveBody(child: child)),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Fonts must resolve from bundled assets only (NFR2 offline).
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('id_ID', null);
  });

  group('WCAG contrast (NFR4)', () {
    for (final entry in {
      'light': AppTheme.light,
      'dark': AppTheme.dark,
    }.entries) {
      test('${entry.key} theme text pairs are >= 4.5:1', () {
        final scheme = entry.value.colorScheme;
        final game = entry.value.extension<GameColors>()!;
        final pairs = <String, List<Color>>{
          'onPrimary/primary': [scheme.onPrimary, scheme.primary],
          'onSurface/card': [scheme.onSurface, game.surfaceCard],
          'onSurfaceVariant/card': [scheme.onSurfaceVariant, game.surfaceCard],
          'onPrimaryContainer': [
            scheme.onPrimaryContainer,
            scheme.primaryContainer,
          ],
          'gold badge': [game.goldBadgeText, game.goldBadgeFill],
          'xp badge': [game.xpBadgeText, game.xpBadgeFill],
          'buff badge': [game.buffBadgeText, game.buffBadgeFill],
          'heroHp label/card': [game.heroHpText, game.surfaceCard],
          'monsterHp label/card': [game.monsterHpText, game.surfaceCard],
          'saving action': [game.onSavingAction, game.savingActionFill],
          'damage badge': [game.onDamageBadge, game.damageBadgeFill],
          'monster stage': [game.onMonsterStage, game.monsterStageBg],
        };
        pairs.forEach((name, colors) {
          expect(
            _contrast(colors[0], colors[1]),
            greaterThanOrEqualTo(4.5),
            reason: '$name contrast too low',
          );
        });
        for (final walletColor in WalletColor.values) {
          final palette = AppColors.walletPalette(
            walletColor,
            entry.value.brightness,
          );
          expect(
            _contrast(palette.foreground, palette.fill),
            greaterThanOrEqualTo(4.5),
            reason: 'wallet ${walletColor.key} fill contrast too low',
          );
          expect(
            _contrast(palette.foreground, palette.fillEnd),
            greaterThanOrEqualTo(4.5),
            reason: 'wallet ${walletColor.key} fillEnd contrast too low',
          );
        }
      });
    }
  });

  group('formatters & validators (NFR8)', () {
    test('formatRupiah uses id_ID integer Rupiah', () {
      expect(formatRupiah(50000), 'Rp 50.000');
      expect(formatRupiah(-50000), '-Rp 50.000');
      expect(formatRupiah(0), 'Rp 0');
      expect(formatRupiah(1250000), 'Rp 1.250.000');
    });

    test('dateKey pads to yyyy-MM-dd', () {
      expect(dateKey(DateTime(2026, 3, 7)), '2026-03-07');
    });

    test('Validators reject invalid amounts and budgets', () {
      expect(Validators.validateAmount(''), isNotNull);
      expect(Validators.validateAmount('0'), isNotNull);
      expect(Validators.validateAmount('12.5'), isNotNull);
      expect(Validators.validateAmount('15000'), isNull);
      expect(Validators.validateBudgetLimit('999'), isNotNull);
      expect(Validators.validateBudgetLimit('1000'), isNull);
      expect(Validators.validateDescription('a' * 101), isNotNull);
    });
  });

  group('shared widgets', () {
    testWidgets('HpBar shows ratio label and clamps overflow', (tester) async {
      await tester.pumpWidget(
        _host(
          const HpBar(
            label: 'HP Hero',
            current: 120,
            max: 100,
            fillColor: Colors.green,
          ),
        ),
      );
      expect(find.text('120 / 100 HP (100%)'), findsOneWidget);
    });

    testWidgets('ResponsiveBody caps width at 600 dp on tablets', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const key = Key('content');
      await tester.pumpWidget(
        _host(const SizedBox(key: key, width: double.infinity, height: 10)),
      );
      expect(tester.getSize(find.byKey(key)).width, lessThanOrEqualTo(600));
    });
  });

  group('Arena widgets at 360x640', () {
    testWidgets('MonsterBattleCard renders without overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _host(
          MonsterBattleCard(
            state: GameState.initial('2026-12-23'),
            monster: _monster,
            onSwitchMonster: () {},
            onRestartAdventure: () {},
            feedbackText: 'Hero -5 HP',
            feedbackIsPositive: false,
          ),
          theme: AppTheme.dark,
        ),
      );
      expect(find.text('Monster Kopi Susu Mahal'), findsOneWidget);
      expect(find.text('210 / 300 HP (70%)'), findsOneWidget);
      expect(find.text('Kalahkan dengan tabungan Rp 205.000'), findsOneWidget);
      expect(find.text('Hero -5 HP'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('adventure complete shows restart CTA', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var restarted = false;
      await tester.pumpWidget(
        _host(
          MonsterBattleCard(
            state: GameState.initial('2026-12-23').copyWith(
              isAdventureComplete: true,
            ),
            monster: _monster,
            onSwitchMonster: () {},
            onRestartAdventure: () => restarted = true,
          ),
        ),
      );
      await tester.tap(find.text('Mulai Petualangan Baru'));
      expect(restarted, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('TransactionPreviewBanner warns with icon + text', (tester) async {
      await tester.pumpWidget(
        _host(
          const TransactionPreviewBanner(
            isSaving: false,
            hpLost: 5,
            text: 'Melewati batas! Prediksi penalti: -5 HP Hero',
          ),
        ),
      );
      expect(find.textContaining('Prediksi penalti: -5 HP Hero'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);

      await tester.pumpWidget(
        _host(
          const TransactionPreviewBanner(
            isSaving: false,
            hpLost: 0,
            text: 'Batas Transportasi: Rp 5.000 / Rp 20.000',
          ),
        ),
      );
      expect(find.textContaining('Rp 5.000 / Rp 20.000'), findsOneWidget);
      expect(find.byIcon(Icons.account_balance_wallet_outlined), findsOneWidget);
    });
  });
}
