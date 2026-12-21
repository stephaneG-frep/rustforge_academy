import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../data/services/playground_service.dart';
import 'snippets_controller.dart';

const _defaultCode = 'fn main() {\n'
    '    println!("Hello, RustForge !");\n'
    '}';

class PlaygroundScreen extends ConsumerStatefulWidget {
  const PlaygroundScreen({super.key});

  @override
  ConsumerState<PlaygroundScreen> createState() => _PlaygroundScreenState();
}

class _PlaygroundScreenState extends ConsumerState<PlaygroundScreen> {
  final _controller = TextEditingController(text: _defaultCode);
  PlaygroundResult? _result;
  bool _running = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int get _lineCount => '\n'.allMatches(_controller.text).length + 1;

  Future<void> _run() async {
    setState(() => _running = true);
    final service = ref.read(playgroundServiceProvider);
    final result = await service.run(_controller.text);
    if (!mounted) return;
    setState(() {
      _result = result;
      _running = false;
    });
  }

  Future<void> _save() async {
    final titleController = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sauvegarder le snippet'),
        content: TextField(
          controller: titleController,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Titre du snippet'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          FilledButton(
            onPressed: () => Navigator.pop(context, titleController.text),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    if (title == null) return;
    await ref.read(snippetsControllerProvider.notifier).save(title: title, code: _controller.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Snippet enregistré.')));
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentRepositoryProvider);
    final snippets = ref.watch(snippetsControllerProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Playground'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.folder_open_rounded),
            tooltip: 'Charger un exemple',
            onSelected: (code) => setState(() => _controller.text = code),
            itemBuilder: (context) => [
              for (final example in content.playgroundExamples)
                PopupMenuItem(value: example.code, child: Text(example.title)),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.info.withValues(alpha: 0.1),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.info),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Simulateur pédagogique local, hors ligne — pas un vrai compilateur Rust.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.info),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(4),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.charcoal
                      : AppColors.steel.withValues(alpha: 0.05),
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        width: 36,
                        padding: const EdgeInsets.only(top: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (var i = 1; i <= _lineCount; i++)
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: Text(
                                  '$i',
                                  style: TextStyle(
                                    fontFamily: 'JetBrains Mono',
                                    fontSize: 13,
                                    height: 1.5,
                                    color: scheme.onSurfaceVariant.withValues(alpha: 0.5),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          maxLines: null,
                          onChanged: (_) => setState(() {}),
                          style: const TextStyle(fontFamily: 'JetBrains Mono', fontSize: 13, height: 1.5),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.only(top: 12, left: 4, right: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _running ? null : _run,
                  icon: _running
                      ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.play_arrow_rounded),
                  label: const Text('Exécuter'),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: _controller.text));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Code copié.')));
                    }
                  },
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Copier'),
                ),
                OutlinedButton.icon(
                  onPressed: () => setState(() {
                    _controller.clear();
                    _result = null;
                  }),
                  icon: const Icon(Icons.clear_rounded),
                  label: const Text('Effacer'),
                ),
                OutlinedButton.icon(
                  onPressed: () => setState(() {
                    _controller.text = _defaultCode;
                    _result = null;
                  }),
                  icon: const Icon(Icons.restart_alt_rounded),
                  label: const Text('Réinitialiser'),
                ),
                OutlinedButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Sauvegarder'),
                ),
              ],
            ),
          ),
          if (_result != null)
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxHeight: 180),
              margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (_result!.success ? AppColors.success : AppColors.danger).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: (_result!.success ? AppColors.success : AppColors.danger).withValues(alpha: 0.3)),
              ),
              child: SingleChildScrollView(
                child: Text(
                  _result!.output,
                  style: const TextStyle(fontFamily: 'JetBrains Mono', fontSize: 12.5),
                ),
              ),
            ),
          if (snippets.isNotEmpty)
            SizedBox(
              height: 56,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                itemCount: snippets.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final snippet = snippets[index];
                  return InputChip(
                    label: Text(snippet.title),
                    onPressed: () => setState(() {
                      _controller.text = snippet.code;
                      _result = null;
                    }),
                    onDeleted: () => ref.read(snippetsControllerProvider.notifier).delete(snippet.id),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
