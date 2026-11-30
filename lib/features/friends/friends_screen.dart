import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/local_player_store.dart';
import '../../shared/widgets/game_ui.dart';

class FriendsScreen extends StatelessWidget {
  const FriendsScreen({super.key});

  Future<void> _editPlayer(BuildContext context, {LocalPlayer? player}) async {
    final players = await LocalPlayerStore.loadPlayers();
    if (!context.mounted) return;
    final controller = TextEditingController(text: player?.name ?? '');
    final formKey = GlobalKey<FormState>();
    var avatarAsset = player?.avatarAsset ?? LocalPlayerStore.avatarAssets.first;
    final result = await showDialog<LocalPlayer>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, refresh) => AlertDialog(
          title: Text(player == null ? 'إضافة لاعب محلي' : 'تعديل اللاعب'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: controller,
                  autofocus: true,
                  maxLength: 24,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(labelText: 'اسم اللاعب', prefixIcon: Icon(Icons.person_outline_rounded)),
                  validator: (value) {
                    final name = value?.trim() ?? '';
                    if (name.isEmpty) return 'أدخل اسم اللاعب.';
                    if (players.any((saved) => saved.id != player?.id && saved.name.toLowerCase() == name.toLowerCase())) return 'هذا الاسم مستخدم بالفعل.';
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                const Text('الصورة الرمزية', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 9,
                  children: LocalPlayerStore.avatarAssets.map((asset) => Semantics(
                    label: 'اختيار صورة ${asset.split('/').last.split('.').first}',
                    button: true,
                    selected: avatarAsset == asset,
                    child: InkWell(
                      onTap: () => refresh(() => avatarAsset = asset),
                      borderRadius: BorderRadius.circular(30),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: avatarAsset == asset ? aqua : Colors.transparent, width: 2)),
                        child: CircleAvatar(radius: 22, backgroundImage: AssetImage(asset)),
                      ),
                    ),
                  )).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() != true) return;
                Navigator.pop(dialogContext, LocalPlayer(
                  id: player?.id ?? LocalPlayerStore.newId(),
                  name: controller.text.trim(),
                  avatarAsset: avatarAsset,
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
      await LocalPlayerStore.savePlayer(result);
    } on FormatException catch (exception) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(exception.message)));
    }
  }

  Future<void> _removePlayer(BuildContext context, LocalPlayer player) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف اللاعب؟'),
        content: Text('سيُحذف ${player.name} من القائمة ومن أي مجموعات محلية.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('حذف')),
        ],
      ),
    );
    if (confirmed == true) await LocalPlayerStore.removePlayer(player.id);
  }

  @override
  Widget build(BuildContext context) => GameScaffold(
        title: 'الأصدقاء',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('لاعبون على هذا الجهاز', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            const Text('احفظ أسماء وصور اللاعبين الذين يتشاركون الطاولة محلياً.', style: TextStyle(color: mutedText)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: GameActionButton(label: 'إضافة لاعب', icon: Icons.person_add_alt_1_rounded, onPressed: () => _editPlayer(context)),
            ),
            const SizedBox(height: 12),
            ValueListenableBuilder<int>(
              valueListenable: LocalPlayerStore.revision,
              builder: (context, revision, _) => FutureBuilder<List<LocalPlayer>>(
                key: ValueKey(revision),
                future: LocalPlayerStore.loadPlayers(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) return const SurfaceCard(child: Text('تعذر تحميل اللاعبين المحفوظين.', style: TextStyle(color: mutedText)));
                  if (!snapshot.hasData) return const SurfaceCard(child: Center(child: CircularProgressIndicator()));
                  final players = snapshot.data!;
                  if (players.isEmpty) {
                    return const SurfaceCard(
                      child: Column(
                        children: [
                          Icon(Icons.people_outline_rounded, color: aqua, size: 34),
                          SizedBox(height: 12),
                          Text('قائمتك المحلية فارغة', style: TextStyle(fontWeight: FontWeight.w800)),
                          SizedBox(height: 6),
                          Text('أضف أسماء اللاعبين الذين يشاركونك اللعب على هذا الجهاز.', textAlign: TextAlign.center, style: TextStyle(color: mutedText)),
                        ],
                      ),
                    );
                  }
                  return Column(
                    children: players.map((player) => Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: SurfaceCard(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        child: Row(
                          children: [
                            CircleAvatar(radius: 23, backgroundImage: AssetImage(player.avatarAsset)),
                            const SizedBox(width: 12),
                            Expanded(child: Text(player.name, style: const TextStyle(fontWeight: FontWeight.w800))),
                            IconButton(tooltip: 'تعديل ${player.name}', onPressed: () => _editPlayer(context, player: player), icon: const Icon(Icons.edit_outlined, color: aqua)),
                            IconButton(tooltip: 'حذف ${player.name}', onPressed: () => _removePlayer(context, player), icon: const Icon(Icons.delete_outline_rounded, color: coral)),
                          ],
                        ),
                      ),
                    )).toList(),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            const SurfaceCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.phonelink_rounded, color: gold),
                  SizedBox(width: 11),
                  Expanded(child: Text('هذه قائمة محلية فقط؛ لا ترسل دعوات ولا تتم مزامنتها مع أجهزة أخرى.', style: TextStyle(color: mutedText))),
                ],
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(onPressed: () => context.push('/rooms'), icon: const Icon(Icons.table_restaurant_rounded), label: const Text('اختيار طاولة محلية'), style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48))),
          ],
        ),
      );
}
