import 'package:board_kings/features/ludo/engine/ludo_engine.dart';
import 'package:board_kings/features/ludo/ludo_board_theme.dart';
import 'package:board_kings/features/ludo/widgets/ludo_board.dart';
import 'package:board_kings/features/ludo/widgets/ludo_match_controls.dart';
import 'package:board_kings/features/ludo/widgets/ludo_theme_preview.dart';
import 'package:board_kings/features/store/models/cosmetic_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Ludo board themes', () {
    test('exposes the four named, distinct templates', () {
      expect(LudoBoardTheme.featured.map((theme) => theme.name), [
        'Royal Kings',
        'Crystal',
        'Emerald',
        'Classic',
      ]);
      expect(LudoBoardTheme.featured.map((theme) => theme.id).toSet(),
          hasLength(4));
      expect(
        LudoBoardTheme.featured.map((theme) => theme.boardBackground).toSet(),
        hasLength(4),
      );
    });

    test('recognizes legacy store styles without changing their item IDs', () {
      expect(LudoBoardTheme.fromStyle('ludo_table_regal').id, 'royal_kings');
      expect(LudoBoardTheme.fromStyle('forest').id, 'emerald');
      expect(LudoBoardTheme.fromStyle('oak').texture, LudoBoardTexture.wood);
      expect(LudoBoardTheme.fromStyle('galaxy').textureAsset,
          'assets/images/board_kings/boards/texture_galaxy.webp');
      expect(LudoBoardTheme.fromStyle('unknown').id, 'classic');
    });

    testWidgets(
        'Ludo cosmetic preview composes the live board with a sample die',
        (tester) async {
      final item = CosmeticItem.catalog
          .singleWhere((item) => item.id == 'ludo_table_emerald');
      await tester.binding.setSurfaceSize(const Size(420, 900));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: LudoCosmeticPreview(
                item: item,
                equippedTable: 'ludo_table_classic',
                equippedDice: 'ludo_dice_crown',
                equippedPieces: 'ludo_pieces_crystal',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LudoBoardView), findsOneWidget);
      expect(tester.widget<LudoBoardView>(find.byType(LudoBoardView)).tableSkin,
          item.id);
      expect(tester.widget<LudoRollButton>(find.byType(LudoRollButton)).skin,
          'ludo_dice_crown');
      expect(
          tester.widget<LudoBoardView>(find.byType(LudoBoardView)).piecesSkin,
          'ludo_pieces_crystal');
      expect(tester.takeException(), isNull);
      await tester.binding.setSurfaceSize(null);
    });

    for (final theme in LudoBoardTheme.featured) {
      for (final boardSide in const [280.0, 360.0, 720.0]) {
        testWidgets(
            '${theme.name} paints at ${boardSide.toInt()} logical pixels',
            (tester) async {
          await tester.binding.setSurfaceSize(Size(boardSide, boardSide + 80));
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: Center(
                  child: SizedBox.square(
                    dimension: boardSide,
                    child: LudoBoardView(
                      game: LudoGameState.initial(),
                      legalPieceIds: const {},
                      onPieceTap: (_) {},
                      tableSkin: 'ludo_table_${theme.id}',
                      piecesSkin: 'ludo_pieces_crystal',
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(LudoBoardView), findsOneWidget);
          expect(tester.takeException(), isNull);
          await tester.binding.setSurfaceSize(null);
        });
      }
    }
  });
}
