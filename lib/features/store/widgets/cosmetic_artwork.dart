import 'package:flutter/material.dart';

import '../../../shared/widgets/game_ui.dart';
import '../models/cosmetic_item.dart';

class CosmeticArtwork extends StatelessWidget {
  const CosmeticArtwork({super.key, required this.item, this.height = 128, this.iconSize = 46});

  final CosmeticItem item;
  final double height;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final palette = _palette(item.previewStyle);
    final artwork = _assetForItem();

    return ExcludeSemantics(
      child: Container(
        height: height,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: palette,
          ),
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: Colors.white.withOpacity(0.12)),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (item.category == 'table' && artwork != null) ...[
              Positioned.fill(
                child: Image.asset(artwork, fit: BoxFit.cover),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [
                        palette.first.withOpacity(0.16),
                        Colors.black.withOpacity(0.5),
                      ],
                    ),
                  ),
                ),
              ),
            ] else if (item.category == 'pieces')
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: const ['red', 'blue', 'green', 'yellow']
                    .map(
                      (color) => Image.asset(
                        'assets/images/board_kings/ludo/pawns/pawn_$color.webp',
                        width: 76,
                        height: 100,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                      ),
                    )
                    .toList(growable: false),
              )
            else if (artwork != null)
              Image.asset(
                artwork,
                width: iconSize + 76,
                height: iconSize + 76,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              )
            else
              Icon(
                item.category == 'tiles'
                    ? Icons.extension_rounded
                    : Icons.grid_view_rounded,
                color: Colors.white,
                size: iconSize + 36,
                shadows: const [Shadow(color: Colors.black38, blurRadius: 12)],
              ),
            Positioned(
              bottom: 10,
              right: 11,
              child: Text(
                item.gameScope == 'ludo' ? 'LUDO' : 'DOMINO',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.75),
                  fontSize: 9,
                  letterSpacing: 1.8,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _assetForItem() {
    const root = 'assets/images/board_kings';
    if (item.category == 'dice') {
      final diceStyle = switch (item.previewStyle) {
        'gold' => 'gold',
        'crown' => 'obsidian',
        'crystal' => 'crystal',
        'flame' => 'flame',
        'neon' => 'neon',
        _ => 'classic',
      };
      return '$root/ludo/dice/dice_$diceStyle.webp';
    }
    if (item.category == 'table') {
      if (item.gameScope == 'domino') {
        return switch (item.previewStyle) {
          'marble' || 'obsidian' || 'regal' || 'classic' =>
            '$root/domino/table_ebony.webp',
          _ => '$root/boards/texture_wood.webp',
        };
      }
      final tableStyle = switch (item.previewStyle) {
        'regal' || 'royal_kings' || 'oak' || 'classic' => 'wood',
        'crystal' => 'crystal',
        'forest' || 'emerald' => 'emerald',
        'galaxy' || 'neon' => 'galaxy',
        _ => 'wood',
      };
      return '$root/boards/texture_$tableStyle.webp';
    }
    return null;
  }

  List<Color> _palette(String style) => switch (style) {
        'oak' => const [Color(0xFF96704C), Color(0xFF4B332C)],
        'regal' || 'crown' || 'gold' => const [Color(0xFFB98B37), Color(0xFF3D2B21)],
        'neon' => const [Color(0xFF1A5464), Color(0xFF242146)],
        'galaxy' => const [Color(0xFF59478E), Color(0xFF171D3A)],
        'forest' => const [Color(0xFF4B7C5B), Color(0xFF1B3B3A)],
        'flame' => const [Color(0xFFCB6844), Color(0xFF452334)],
        'crystal' => const [Color(0xFF70B9C7), Color(0xFF354675)],
        'marble' || 'obsidian' => const [Color(0xFF556274), Color(0xFF171D28)],
        'desert' || 'ivory' => const [Color(0xFFD0AD78), Color(0xFF70523A)],
        'winter' => const [Color(0xFF80BDCE), Color(0xFF354F7B)],
        _ => const [Color(0xFF536D87), Color(0xFF263750)],
      };
}
