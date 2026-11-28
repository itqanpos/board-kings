import 'dart:math' as math;

import 'package:flutter/material.dart';

enum LudoBoardTexture { smooth, royal, crystal, emerald, wood }

class LudoBoardTheme {
  const LudoBoardTheme({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.boardBackground,
    required this.tileColor,
    required this.homeColor,
    required this.gridColor,
    required this.accentColor,
    required this.innerFrameColor,
    required this.frameBorderColor,
    required this.frameGradient,
    required this.texture,
    required this.textureAsset,
  });

  final String id;
  final String name;
  final String subtitle;
  final Color boardBackground;
  final Color tileColor;
  final Color homeColor;
  final Color gridColor;
  final Color accentColor;
  final Color innerFrameColor;
  final Color frameBorderColor;
  final List<Color> frameGradient;
  final LudoBoardTexture texture;
  final String textureAsset;

  static const classic = LudoBoardTheme(
    id: 'classic',
    name: 'Classic',
    subtitle: 'ألوان اللعبة الأصلية بتشطيب أنيق وواضح.',
    boardBackground: Color(0xFF211A18),
    tileColor: Color(0xFFFFF8E9),
    homeColor: Color(0xFFFFF5DF),
    gridColor: Color(0xFF493828),
    accentColor: Color(0xFFFFC95C),
    innerFrameColor: Color(0xFF2D1710),
    frameBorderColor: Color(0xFF60391D),
    frameGradient: [
      Color(0xFFFFE09A),
      Color(0xFF9A541D),
      Color(0xFFFFC95C),
      Color(0xFF4C2514)
    ],
    texture: LudoBoardTexture.smooth,
    textureAsset: 'assets/images/board_kings/boards/texture_wood.webp',
  );

  static const royalKings = LudoBoardTheme(
    id: 'royal_kings',
    name: 'Royal Kings',
    subtitle: 'خشب داكن، تطعيمات ذهبية، وإطار يليق بالعرش.',
    boardBackground: Color(0xFF241924),
    tileColor: Color(0xFFFFF2D4),
    homeColor: Color(0xFFFFF6E4),
    gridColor: Color(0xFF604526),
    accentColor: Color(0xFFFFD274),
    innerFrameColor: Color(0xFF281820),
    frameBorderColor: Color(0xFF9A682B),
    frameGradient: [
      Color(0xFFFFE8A8),
      Color(0xFF9D702C),
      Color(0xFFFFD274),
      Color(0xFF3A1E24)
    ],
    texture: LudoBoardTexture.royal,
    textureAsset: 'assets/images/board_kings/boards/texture_wood.webp',
  );

  static const crystal = LudoBoardTheme(
    id: 'crystal',
    name: 'Crystal',
    subtitle: 'وجوه بلورية باردة ولمعان سماوي عالي التباين.',
    boardBackground: Color(0xFF13232E),
    tileColor: Color(0xFFF1FCFF),
    homeColor: Color(0xFFEAFBFF),
    gridColor: Color(0xFF416775),
    accentColor: Color(0xFF91E7F0),
    innerFrameColor: Color(0xFF10212B),
    frameBorderColor: Color(0xFF4F9BA9),
    frameGradient: [
      Color(0xFFD5FFFF),
      Color(0xFF4A9DA8),
      Color(0xFF9BEAF0),
      Color(0xFF163643)
    ],
    texture: LudoBoardTexture.crystal,
    textureAsset: 'assets/images/board_kings/boards/texture_crystal.webp',
  );


  static const emerald = LudoBoardTheme(
    id: 'emerald',
    name: 'Emerald',
    subtitle: 'زمرد عميق ونقوش نباتية بلمسات ذهبية.',
    boardBackground: Color(0xFF10291F),
    tileColor: Color(0xFFF4F8E8),
    homeColor: Color(0xFFF7F7E8),
    gridColor: Color(0xFF426148),
    accentColor: Color(0xFFD8C36C),
    innerFrameColor: Color(0xFF10281F),
    frameBorderColor: Color(0xFF5C8D58),
    frameGradient: [
      Color(0xFFD9D18B),
      Color(0xFF45834E),
      Color(0xFFB3C967),
      Color(0xFF123B2B)
    ],
    texture: LudoBoardTexture.emerald,
    textureAsset: 'assets/images/board_kings/boards/texture_emerald.webp',
  );

  static const _oak = LudoBoardTheme(
    id: 'oak',
    name: 'Oak',
    subtitle: 'خشب دافئ بتفاصيل طبيعية.',
    boardBackground: Color(0xFF302116),
    tileColor: Color(0xFFFFF0D8),
    homeColor: Color(0xFFFFF4E2),
    gridColor: Color(0xFF66482B),
    accentColor: Color(0xFFE8B75A),
    innerFrameColor: Color(0xFF301D12),
    frameBorderColor: Color(0xFF7A4B26),
    frameGradient: [
      Color(0xFFFFD990),
      Color(0xFF8B542A),
      Color(0xFFE7B960),
      Color(0xFF412516)
    ],
    texture: LudoBoardTexture.wood,
    textureAsset: 'assets/images/board_kings/boards/texture_wood.webp',
  );

  static const _neon = LudoBoardTheme(
    id: 'neon',
    name: 'Neon',
    subtitle: 'سطح ليلي بخطوط مضيئة.',
    boardBackground: Color(0xFF10272D),
    tileColor: Color(0xFFF0FFFF),
    homeColor: Color(0xFFE8FCFF),
    gridColor: Color(0xFF2D6971),
    accentColor: Color(0xFF69E7E1),
    innerFrameColor: Color(0xFF10252B),
    frameBorderColor: Color(0xFF277E80),
    frameGradient: [
      Color(0xFF87FFF0),
      Color(0xFF167A82),
      Color(0xFF54D8D0),
      Color(0xFF102B36)
    ],
    texture: LudoBoardTexture.crystal,
    textureAsset: 'assets/images/board_kings/boards/texture_galaxy.webp',
  );

  static const _galaxy = LudoBoardTheme(
    id: 'galaxy',
    name: 'Galaxy',
    subtitle: 'سطح ليلي مرصع بوميض سماوي هادئ.',
    boardBackground: Color(0xFF0A1228),
    tileColor: Color(0xFFF1F8FF),
    homeColor: Color(0xFFEFF5FF),
    gridColor: Color(0xFF34476B),
    accentColor: Color(0xFF83B9FF),
    innerFrameColor: Color(0xFF0A1228),
    frameBorderColor: Color(0xFF5678B2),
    frameGradient: [
      Color(0xFFB5D4FF),
      Color(0xFF4364A2),
      Color(0xFF83B9FF),
      Color(0xFF0A1228)
    ],
    texture: LudoBoardTexture.crystal,
    textureAsset: 'assets/images/board_kings/boards/texture_galaxy.webp',
  );

  static const featured = <LudoBoardTheme>[
    royalKings,
    crystal,
    emerald,
    classic
  ];

  static LudoBoardTheme fromStyle(String style) {
    final normalized = style.replaceFirst('ludo_table_', '');
    return switch (normalized) {
      'royal_kings' || 'regal' => royalKings,
      'crystal' => crystal,
      'galaxy' => _galaxy,
      'emerald' || 'forest' => emerald,
      'oak' => _oak,
      'neon' => _neon,
      _ => classic,
    };
  }

  void paintTexture(Canvas canvas, Size size, double cell) {
    final paint = Paint()
      ..color = accentColor.withValues(alpha: 0.11)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.55, cell * 0.035).toDouble();

    switch (texture) {
      case LudoBoardTexture.smooth:
        return;
      case LudoBoardTexture.wood:
        for (var row = 0; row < 15; row += 2) {
          final y = row * cell + cell * 0.5;
          final grain = Path()
            ..moveTo(0, y)
            ..cubicTo(size.width * 0.28, y - cell * 0.16, size.width * 0.68,
                y + cell * 0.16, size.width, y - cell * 0.04);
          canvas.drawPath(grain, paint);
        }
        break;
      case LudoBoardTexture.crystal:
        for (var index = -6; index < 22; index += 3) {
          final shard = Path()
            ..moveTo(index * cell, 0)
            ..lineTo((index + 4) * cell, 0)
            ..lineTo((index - 1) * cell, size.height)
            ..lineTo((index - 5) * cell, size.height)
            ..close();
          canvas.drawPath(shard, paint);
          canvas.drawLine(Offset(index * cell, 0),
              Offset((index - 7) * cell, size.height), paint);
        }
        break;
      case LudoBoardTexture.royal:
        for (var row = 1; row < 15; row += 3) {
          for (var column = 1; column < 15; column += 3) {
            final center = Offset((column + 0.5) * cell, (row + 0.5) * cell);
            final diamond = Path()
              ..moveTo(center.dx, center.dy - cell * 0.42)
              ..lineTo(center.dx + cell * 0.42, center.dy)
              ..lineTo(center.dx, center.dy + cell * 0.42)
              ..lineTo(center.dx - cell * 0.42, center.dy)
              ..close();
            canvas.drawPath(diamond, paint);
          }
        }
        break;
      case LudoBoardTexture.emerald:
        for (var row = 1; row < 15; row += 4) {
          for (var column = 1; column < 15; column += 4) {
            final center = Offset((column + 0.5) * cell, (row + 0.5) * cell);
            final leaf = Path()
              ..moveTo(center.dx - cell * 0.42, center.dy + cell * 0.22)
              ..quadraticBezierTo(
                  center.dx - cell * 0.3,
                  center.dy - cell * 0.54,
                  center.dx + cell * 0.42,
                  center.dy - cell * 0.22)
              ..quadraticBezierTo(
                  center.dx + cell * 0.3,
                  center.dy + cell * 0.54,
                  center.dx - cell * 0.42,
                  center.dy + cell * 0.22)
              ..close();
            canvas.drawPath(leaf, paint);
            canvas.drawLine(
                Offset(center.dx - cell * 0.26, center.dy + cell * 0.16),
                Offset(center.dx + cell * 0.27, center.dy - cell * 0.14),
                paint);
          }
        }
    }
  }
}
