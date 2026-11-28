import 'package:flutter/material.dart';

import '../../store/models/cosmetic_item.dart';
import '../engine/ludo_engine.dart';
import 'ludo_board.dart';
import 'ludo_match_controls.dart';

class LudoCosmeticPreview extends StatelessWidget {
  const LudoCosmeticPreview({
    super.key,
    required this.item,
    required this.equippedTable,
    required this.equippedDice,
    required this.equippedPieces,
  });

  final CosmeticItem item;
  final String equippedTable;
  final String equippedDice;
  final String equippedPieces;

  @override
  Widget build(BuildContext context) {
    final tableSkin = item.category == 'table' ? item.id : equippedTable;
    final diceSkin = item.category == 'dice' ? item.id : equippedDice;
    final piecesSkin = item.category == 'pieces' ? item.id : equippedPieces;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.maxWidth.clamp(1.0, 340.0).toDouble();
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: SizedBox.square(
                dimension: size,
                child: LudoBoardView(
                  game: LudoGameState.initial(),
                  legalPieceIds: const {},
                  onPieceTap: (_) {},
                  tableSkin: tableSkin,
                  piecesSkin: piecesSkin,
                ),
              ),
            ),
            const SizedBox(height: 13),
            LudoRollButton(
              value: 4,
              enabled: false,
              onPressed: () {},
              skin: diceSkin,
            ),
            const SizedBox(height: 8),
            const Text(
              'معاينة تفاعلية للمظهر؛ مسارات اللعب وقواعده ثابتة.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        );
      },
    );
  }
}
