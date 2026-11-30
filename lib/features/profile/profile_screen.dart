import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/local_game_journal.dart';
import '../../core/local_player_store.dart';
import '../../shared/widgets/game_ui.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editProfile(BuildContext context, LocalPlayerProfile profile) async {
    final controller = TextEditingController(text: profile.name);
    final formKey = GlobalKey<FormState>();
    var avatarAsset = profile.avatarAsset;
    final updated = await showDialog<LocalPlayerProfile>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, refresh) => AlertDialog(
          title: const Text('تعديل الملف المحلي'),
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
                  decoration: const InputDecoration(labelText: 'اسمك على هذا الجهاز', prefixIcon: Icon(Icons.person_outline_rounded)),
                  validator: (value) => value == null || value.trim().isEmpty ? 'أدخل اسماً.' : null,
                ),
                const SizedBox(height: 8),
                const Text('الصورة الرمزية', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 8,
                  children: LocalPlayerStore.avatarAssets.map((asset) => Semantics(
                    label: 'اختيار صورة ${asset.split('/').last.split('.').first}',
                    button: true,
                    selected: avatarAsset == asset,
                    child: InkWell(
                      onTap: () => refresh(() => avatarAsset = asset),
                      borderRadius: BorderRadius.circular(28),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: avatarAsset == asset ? aqua : Colors.transparent, width: 2)),
                        child: CircleAvatar(radius: 20, backgroundImage: AssetImage(asset)),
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
                Navigator.pop(dialogContext, LocalPlayerProfile(name: controller.text.trim(), avatarAsset: avatarAsset));
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (updated == null || !context.mounted) return;
    await LocalPlayerStore.saveProfile(updated);
  }

  @override
  Widget build(BuildContext context) => GameScaffold(
        title: 'الملف الشخصي',
        child: Column(
          children: [
            ValueListenableBuilder<int>(
              valueListenable: LocalPlayerStore.revision,
              builder: (context, revision, _) => FutureBuilder<LocalPlayerProfile>(
                key: ValueKey(revision),
                future: LocalPlayerStore.loadProfile(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) return const SurfaceCard(child: Text('تعذر تحميل الملف المحلي.', style: TextStyle(color: mutedText)));
                  if (!snapshot.hasData) return const SurfaceCard(child: Center(child: CircularProgressIndicator()));
                  final profile = snapshot.data!;
                  return SurfaceCard(
                    child: Column(
                      children: [
                        CircleAvatar(radius: 40, backgroundImage: AssetImage(profile.avatarAsset)),
                        const SizedBox(height: 14),
                        Text(profile.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 5),
                        const Text('الملف محفوظ على هذا الجهاز فقط', style: TextStyle(color: mutedText)),
                        const SizedBox(height: 14),
                        OutlinedButton.icon(onPressed: () => _editProfile(context, profile), icon: const Icon(Icons.edit_outlined), label: const Text('تعديل الاسم والصورة')),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            ValueListenableBuilder<int>(
              valueListenable: LocalGameJournal.revision,
              builder: (context, revision, _) => FutureBuilder<List<LocalMatchRecord>>(
                key: ValueKey(revision),
                future: LocalGameJournal.loadMatches(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return SurfaceCard(
                      child: snapshot.hasError
                          ? const Text('تعذر تحميل الإحصاءات المحلية.', style: TextStyle(color: mutedText))
                          : const Center(child: CircularProgressIndicator()),
                    );
                  }
                  final matches = snapshot.data!;
                  final ludoCount = matches.where((match) => match.game == 'ludo').length;
                  final dominoCount = matches.length - ludoCount;
                  return SurfaceCard(
                    child: Row(
                      children: [
                        Expanded(child: _Stat(label: 'مباريات مكتملة', value: '${matches.length}')),
                        Expanded(child: _Stat(label: 'لودو', value: '$ludoCount')),
                        Expanded(child: _Stat(label: 'دومينو', value: '$dominoCount')),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            const Text('لا نحتسب انتصارات لملف لاعب واحد لأن الجولات الحالية محلية ومتعددة المقاعد.', style: TextStyle(color: mutedText), textAlign: TextAlign.center),
            const SizedBox(height: 18),
            OutlinedButton.icon(onPressed: () => context.push('/history'), icon: const Icon(Icons.history_rounded), label: const Text('عرض سجل المباريات'), style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50))),
          ],
        ),
      );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(children: [Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: aqua)), const SizedBox(height: 5), Text(label, style: const TextStyle(color: mutedText, fontSize: 12))]);
}
