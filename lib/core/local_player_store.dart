import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class LocalPlayer {
  const LocalPlayer({required this.id, required this.name, required this.avatarAsset});

  final String id;
  final String name;
  final String avatarAsset;

  factory LocalPlayer.fromJson(Map<String, dynamic> json) => LocalPlayer(
        id: json['id'] as String,
        name: json['name'] as String,
        avatarAsset: json['avatarAsset'] as String,
      );

  Map<String, Object> toJson() => {'id': id, 'name': name, 'avatarAsset': avatarAsset};
}

class LocalTeam {
  const LocalTeam({required this.id, required this.name, required this.playerIds});

  final String id;
  final String name;
  final List<String> playerIds;

  factory LocalTeam.fromJson(Map<String, dynamic> json) => LocalTeam(
        id: json['id'] as String,
        name: json['name'] as String,
        playerIds: (json['playerIds'] as List<dynamic>).cast<String>(),
      );

  Map<String, Object> toJson() => {'id': id, 'name': name, 'playerIds': playerIds};
}

class LocalPlayerProfile {
  const LocalPlayerProfile({required this.name, required this.avatarAsset});

  final String name;
  final String avatarAsset;
}

class LocalPlayerStore {
  LocalPlayerStore._();

  static const _playersKey = 'board_kings.local_players.v1';
  static const _teamsKey = 'board_kings.local_teams.v1';
  static const _profileKey = 'board_kings.local_profile.v1';
  static const avatarAssets = <String>[
    'assets/images/avatars/ahmed.png',
    'assets/images/avatars/sara.png',
    'assets/images/avatars/mohammed.png',
    'assets/images/avatars/ali.png',
  ];
  static const defaultAvatar = 'assets/images/board_kings/board_kings_logo.png';
  static final ValueNotifier<int> revision = ValueNotifier(0);
  static final Uuid _uuid = Uuid();

  static String newId() => _uuid.v4();

  static Future<List<LocalPlayer>> loadPlayers() async {
    final preferences = await SharedPreferences.getInstance();
    final encodedPlayers = preferences.getStringList(_playersKey) ?? const [];
    final players = <LocalPlayer>[];
    for (final encoded in encodedPlayers) {
      try {
        players.add(LocalPlayer.fromJson(jsonDecode(encoded) as Map<String, dynamic>));
      } on FormatException {
        continue;
      } on TypeError {
        continue;
      }
    }
    return players;
  }

  static Future<void> savePlayer(LocalPlayer player) async {
    final name = player.name.trim();
    if (name.isEmpty) throw const FormatException('أدخل اسم اللاعب.');
    final preferences = await SharedPreferences.getInstance();
    final players = await loadPlayers();
    final duplicate = players.any((saved) => saved.id != player.id && saved.name.toLowerCase() == name.toLowerCase());
    if (duplicate) throw const FormatException('يوجد لاعب بهذا الاسم بالفعل.');
    final updated = [
      ...players.where((saved) => saved.id != player.id),
      LocalPlayer(id: player.id, name: name, avatarAsset: player.avatarAsset),
    ];
    await preferences.setStringList(_playersKey, updated.map((saved) => jsonEncode(saved.toJson())).toList());
    revision.value++;
  }

  static Future<void> removePlayer(String id) async {
    final preferences = await SharedPreferences.getInstance();
    final players = (await loadPlayers()).where((player) => player.id != id).toList();
    final teams = (await loadTeams()).map((team) => LocalTeam(
          id: team.id,
          name: team.name,
          playerIds: team.playerIds.where((playerId) => playerId != id).toList(),
        ));
    await preferences.setStringList(_playersKey, players.map((player) => jsonEncode(player.toJson())).toList());
    await preferences.setStringList(_teamsKey, teams.map((team) => jsonEncode(team.toJson())).toList());
    revision.value++;
  }

  static Future<List<LocalTeam>> loadTeams() async {
    final preferences = await SharedPreferences.getInstance();
    final encodedTeams = preferences.getStringList(_teamsKey) ?? const [];
    final teams = <LocalTeam>[];
    for (final encoded in encodedTeams) {
      try {
        teams.add(LocalTeam.fromJson(jsonDecode(encoded) as Map<String, dynamic>));
      } on FormatException {
        continue;
      } on TypeError {
        continue;
      }
    }
    return teams;
  }

  static Future<void> saveTeam(LocalTeam team) async {
    final name = team.name.trim();
    if (name.isEmpty) throw const FormatException('أدخل اسم المجموعة.');
    final preferences = await SharedPreferences.getInstance();
    final teams = await loadTeams();
    final memberIds = team.playerIds.toSet();
    final knownPlayerIds = (await loadPlayers()).map((player) => player.id).toSet();
    if (memberIds.length < 2 || !knownPlayerIds.containsAll(memberIds)) {
      throw const FormatException('اختر لاعبين محفوظين اثنين على الأقل.');
    }
    final duplicate = teams.any((saved) => saved.id != team.id && saved.name.toLowerCase() == name.toLowerCase());
    if (duplicate) throw const FormatException('توجد مجموعة بهذا الاسم بالفعل.');
    final updated = [
      ...teams.where((saved) => saved.id != team.id),
      LocalTeam(id: team.id, name: name, playerIds: memberIds.toList()),
    ];
    await preferences.setStringList(_teamsKey, updated.map((saved) => jsonEncode(saved.toJson())).toList());
    revision.value++;
  }

  static Future<void> removeTeam(String id) async {
    final preferences = await SharedPreferences.getInstance();
    final teams = (await loadTeams()).where((team) => team.id != id);
    await preferences.setStringList(_teamsKey, teams.map((team) => jsonEncode(team.toJson())).toList());
    revision.value++;
  }

  static Future<LocalPlayerProfile> loadProfile() async {
    final preferences = await SharedPreferences.getInstance();
    final encodedProfile = preferences.getString(_profileKey);
    if (encodedProfile == null) return const LocalPlayerProfile(name: 'لاعب محلي', avatarAsset: defaultAvatar);
    try {
      final json = jsonDecode(encodedProfile) as Map<String, dynamic>;
      return LocalPlayerProfile(
        name: json['name'] as String,
        avatarAsset: json['avatarAsset'] as String,
      );
    } on FormatException {
      return const LocalPlayerProfile(name: 'لاعب محلي', avatarAsset: defaultAvatar);
    } on TypeError {
      return const LocalPlayerProfile(name: 'لاعب محلي', avatarAsset: defaultAvatar);
    }
  }

  static Future<void> saveProfile(LocalPlayerProfile profile) async {
    final name = profile.name.trim();
    if (name.isEmpty) throw const FormatException('أدخل اسم الملف الشخصي.');
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_profileKey, jsonEncode({'name': name, 'avatarAsset': profile.avatarAsset}));
    revision.value++;
  }
}
