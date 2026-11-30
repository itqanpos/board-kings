import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/local_player_store.dart';
import '../../shared/widgets/game_ui.dart';

class TeamsScreen extends StatelessWidget {
  const TeamsScreen({super.key});

  Future<void> _editTeam(BuildContext context, List<LocalPlayer> players, {LocalTeam? team}) async {
    final controller = TextEditingController(text: team?.name ?? '');
    final formKey = GlobalKey<FormState>();
    final selectedIds = <String>{...?team?.playerIds};
    final teams = await LocalPlayerStore.loadTeams();
    if (!context.mounted) return;
    final result = await showDialog<LocalTeam>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, refresh) => AlertDialog(
          title: Text(team == null ? 'إنشاء مجموعة محلية' : 'تعديل المجموعة'),
          content: Form(
            key: formKey,
            child: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: controller,
                    autofocus: true,
                    maxLength: 24,
                    decoration: const InputDecoration(labelText: 'اسم المجموعة'),
                    validator: (value) {
                      final name = value?.trim() ?? '';
                      if (name.isEmpty) return 'أدخل اسم المجموعة.';
                      if (teams.any((saved) => saved.id != team?.id && saved.name.toLowerCase() == name.toLowerCase())) return 'هذا الاسم مستخدم بالفعل.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 6),
                  const Text('الأعضاء', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 7),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 220),
                    child: SingleChildScrollView(
                      child: Column(
                        children: players.map((player) => CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          secondary: CircleAvatar(radius: 18, backgroundImage: AssetImage(player.avatarAsset)),
                          title: Text(player.name),
                          value: selectedIds.contains(player.id),
                          onChanged: (selected) => refresh(() {
                            if (selected == true) {
                              selectedIds.add(player.id);
                            } else {
                              selectedIds.remove(player.id);
                            }
                          }),
                        )).toList(),
                      ),
                    ),
                  ),
                  if (selectedIds.length < 2)
                    const Padding(
                      padding: EdgeInsets.only(top: 5),
                      child: Text('اختر لاعبين على الأقل.', style: TextStyle(color: mutedText, fontSize: 12)),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
            FilledButton(
              onPressed: selectedIds.length < 2
                  ? null
                  : () {
                      if (formKey.currentState?.validate() != true) return;
                      Navigator.pop(dialogContext, LocalTeam(
                        id: team?.id ?? LocalPlayerStore.newId(),
                        name: controller.text.trim(),
                        playerIds: selectedIds.toList(),
                      ));
                    },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (result == null || !context.mounted) return;
    try {
      await LocalPlayerStore.saveTeam(result);
    } on FormatException catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _removeTeam(BuildContext context, LocalTeam team) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف المجموعة؟'),
        content: Text('سيُحذف إعداد مجموعة «${team.name}» من هذا الجهاز.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('حذف')),
        ],
      ),
    );
    if (confirmed == true) await LocalPlayerStore.removeTeam(team.id);
  }

  @override
  Widget build(BuildContext context) => GameScaffold(
        title: 'الفرق',
        child: ValueListenableBuilder<int>(
          valueListenable: LocalPlayerStore.revision,
          builder: (context, revision, _) => FutureBuilder<List<Object>>(
            key: ValueKey(revision),
            future: Future.wait<Object>([LocalPlayerStore.loadPlayers(), LocalPlayerStore.loadTeams()]),
            builder: (context, snapshot) {
              if (snapshot.hasError) return const SurfaceCard(child: Text('تعذر تحميل المجموعات المحلية.', style: TextStyle(color: mutedText)));
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              final players = snapshot.data![0] as List<LocalPlayer>;
              final teams = snapshot.data![1] as List<LocalTeam>;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('مجموعات اللاعبين', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  const Text('رتّب لاعبي الجهاز في مجموعات محفوظة محلياً.', style: TextStyle(color: mutedText)),
                  const SizedBox(height: 14),
                  if (players.length < 2)
                    SurfaceCard(
                      child: Column(
                        children: [
                          const Icon(Icons.groups_2_rounded, color: aqua, size: 34),
                          const SizedBox(height: 10),
                          const Text('أضف لاعبين أولاً', style: TextStyle(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 6),
                          const Text('تحتاج المجموعة إلى لاعبين اثنين على الأقل.', textAlign: TextAlign.center, style: TextStyle(color: mutedText)),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(onPressed: () => context.push('/friends'), icon: const Icon(Icons.person_add_alt_1_rounded), label: const Text('إدارة اللاعبين')),
                        ],
                      ),
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      child: GameActionButton(label: 'إنشاء مجموعة', icon: Icons.group_add_rounded, onPressed: () => _editTeam(context, players)),
                    ),
                  const SizedBox(height: 12),
                  if (teams.isEmpty)
                    const SurfaceCard(
                      child: Row(
                        children: [
                          Icon(Icons.groups_2_outlined, color: mutedText),
                          SizedBox(width: 11),
                          Expanded(child: Text('لا توجد مجموعات محفوظة بعد.', style: TextStyle(color: mutedText))),
                        ],
                      ),
                    )
                  else
                    ...teams.map((team) {
                      final members = players.where((player) => team.playerIds.contains(player.id)).toList();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: SurfaceCard(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.groups_2_rounded, color: aqua),
                                  const SizedBox(width: 10),
                                  Expanded(child: Text(team.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                                  IconButton(tooltip: 'تعديل ${team.name}', onPressed: players.length < 2 ? null : () => _editTeam(context, players, team: team), icon: const Icon(Icons.edit_outlined, color: aqua)),
                                  IconButton(tooltip: 'حذف ${team.name}', onPressed: () => _removeTeam(context, team), icon: const Icon(Icons.delete_outline_rounded, color: coral)),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: members.map((player) => Chip(
                                  avatar: CircleAvatar(backgroundImage: AssetImage(player.avatarAsset)),
                                  label: Text(player.name),
                                )).toList(),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: 8),
                  const SurfaceCard(
                    child: Text('المجموعات للتنظيم على هذا الجهاز فقط. لا توجد دعوات أو مزامنة، كما أن وضع ٢ ضد ٢ غير مدعوم في محرك لودو الحالي.', style: TextStyle(color: mutedText, height: 1.5)),
                  ),
                ],
              );
            },
          ),
        ),
      );
}
