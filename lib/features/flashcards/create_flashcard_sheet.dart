import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/providers.dart';
import '../../core/services/flashcard_generation_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import 'flashcard_draft_provider.dart';
import 'flashcard_generation_request.dart';

/// Opens the full-height "Create Flashcards" sheet.
///
/// Returns the collected [FlashcardGenerationRequest] when the student taps
/// **Generate now**, or `null` when the sheet is dismissed / saved for later.
Future<FlashcardGenerationRequest?> showCreateFlashcardSheet(
  BuildContext context,
) {
  return showModalBottomSheet<FlashcardGenerationRequest>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.4),
    builder: (_) => const CreateFlashcardSheet(),
  );
}

/// Expected proxy calls for a deck of [cardCount] cards. Mirrors
/// `FlashcardGenerationService`: one call per source section (capped at 24)
/// plus the final quality-review pass.
int expectedAiCallsFor(int cardCount) => (cardCount < 24 ? cardCount : 24) + 1;

class CreateFlashcardSheet extends ConsumerStatefulWidget {
  const CreateFlashcardSheet({super.key});

  @override
  ConsumerState<CreateFlashcardSheet> createState() =>
      _CreateFlashcardSheetState();
}

class _CreateFlashcardSheetState extends ConsumerState<CreateFlashcardSheet> {
  final _deckNameController = TextEditingController();
  final _textController = TextEditingController();
  final _startPageController = TextEditingController(text: '1');
  final _endPageController = TextEditingController();

  FlashcardDraftSource _sourceMode = FlashcardDraftSource.files;
  FlashcardDensity _density = FlashcardDensity.standard;
  FlashcardDifficulty _difficulty = FlashcardDifficulty.medium;
  bool _includeImages = true;
  FlashcardLanguage _language = FlashcardLanguage.english;
  String _subject = 'Biology';
  final List<_PickedFile> _files = [];
  String? _error;

  /// True once the student changed anything — an in-flight draft restore must
  /// not overwrite edits made while the sheet was opening.
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _restoreDraft();
  }

  @override
  void dispose() {
    _deckNameController.dispose();
    _textController.dispose();
    _startPageController.dispose();
    _endPageController.dispose();
    super.dispose();
  }

  Future<void> _restoreDraft() async {
    final notifier = ref.read(flashcardDraftProvider.notifier);
    var draft = ref.read(flashcardDraftProvider);
    draft ??= await notifier.ensureLoaded().then(
      (_) => ref.read(flashcardDraftProvider),
    );
    if (!mounted || _dirty || draft == null) return;
    _applyDraft(draft);
  }

  void _applyDraft(FlashcardDraft draft) {
    setState(() {
      _sourceMode = draft.sourceMode;
      _density = draft.density;
      _difficulty = draft.difficulty;
      _includeImages = draft.includeImages;
      _language = draft.language;
      _subject = draft.subject;
      _deckNameController.text = draft.deckName;
      _textController.text = draft.pastedText;
      _startPageController.text = '${draft.startPage}';
      _endPageController.text = draft.endPage?.toString() ?? '';
      _files
        ..clear()
        ..addAll([
          for (var i = 0; i < draft.filePaths.length; i++)
            if (File(draft.filePaths[i]).existsSync())
              _PickedFile(
                path: draft.filePaths[i],
                name: i < draft.fileNames.length
                    ? draft.fileNames[i]
                    : draft.filePaths[i],
              ),
        ]);
    });
  }

  // ---------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------

  Future<void> _pickFiles() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (!mounted || result.isEmpty) return;

    final picked = <_PickedFile>[];
    var total = 0;
    String? error;
    for (final file in result) {
      final path = file.path;
      if (path == null) {
        error =
            'Could not open one of the files. Choose files stored on this device.';
        continue;
      }
      total += await File(path).length();
      if (total > 50 * 1024 * 1024) {
        error =
            'That is over 50 MB in total. Remove a file or use a smaller copy.';
        continue;
      }
      picked.add(_PickedFile(path: path, name: file.name));
    }

    if (!mounted) return;
    setState(() {
      _dirty = true;
      if (error != null) _error = error;
      for (final file in picked) {
        if (!_files.any((f) => f.path == file.path)) _files.add(file);
      }
      if (_files.isNotEmpty) _error = null;
      if (_deckNameController.text.trim().isEmpty && _files.isNotEmpty) {
        _deckNameController.text = _files.first.name.replaceAll(
          RegExp(r'\.pdf$', caseSensitive: false),
          '',
        );
      }
    });
  }

  void _removeFile(int index) {
    setState(() {
      _dirty = true;
      _files.removeAt(index);
    });
  }

  void _toggleMode(FlashcardDraftSource mode) {
    if (_sourceMode == mode) return;
    setState(() {
      _dirty = true;
      _sourceMode = mode;
      _error = null;
    });
  }

  bool get _canGenerate {
    final hasSource = _sourceMode == FlashcardDraftSource.files
        ? _files.isNotEmpty
        : _textController.text.trim().length >= 80;
    if (!hasSource) return false;
    final endText = _endPageController.text.trim();
    if (endText.isNotEmpty && int.tryParse(endText) == null) return false;
    return (int.tryParse(_startPageController.text.trim()) ?? 1) >= 1;
  }

  Future<void> _generateNow() async {
    if (!_canGenerate) {
      setState(() {
        _error = _sourceMode == FlashcardDraftSource.files && _files.isEmpty
            ? 'Add at least one file to generate flashcards.'
            : 'Paste at least 80 characters so there is enough context for useful cards.';
      });
      return;
    }
    final request = FlashcardGenerationRequest(
      sourceMode: _sourceMode,
      filePaths: [for (final f in _files) f.path],
      fileNames: [for (final f in _files) f.name],
      pastedText: _textController.text,
      density: _density,
      difficulty: _difficulty,
      includeImages: _includeImages,
      language: _language,
      subject: _subject,
      deckName: _deckNameController.text.trim(),
      startPage: int.tryParse(_startPageController.text.trim()) ?? 1,
      endPage: int.tryParse(_endPageController.text.trim()),
    );
    // Any existing draft is now superseded by a real run.
    await ref.read(flashcardDraftProvider.notifier).clear();
    if (mounted) Navigator.of(context).pop(request);
  }

  Future<void> _generateLater() async {
    final draft = FlashcardDraft(
      density: _density,
      difficulty: _difficulty,
      includeImages: _includeImages,
      language: _language,
      subject: _subject,
      deckName: _deckNameController.text.trim(),
      sourceMode: _sourceMode,
      filePaths: [for (final f in _files) f.path],
      fileNames: [for (final f in _files) f.name],
      pastedText: _textController.text,
      startPage: int.tryParse(_startPageController.text.trim()) ?? 1,
      endPage: int.tryParse(_endPageController.text.trim()),
      savedAt: DateTime.now(),
    );
    await ref.read(flashcardDraftProvider.notifier).save(draft);
    if (mounted) Navigator.of(context).pop();
  }

  // ---------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.94,
      ),
      decoration: BoxDecoration(
        color: AdaptiveColors.surface(context),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
      ),
      child: Column(
        children: [
          _header(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                _sourceSection(),
                const SizedBox(height: 24),
                _choiceSection(
                  title: 'Number of Cards',
                  children: [
                    _pill(
                      label: 'Fewer',
                      count: '${FlashcardDensity.lean.defaultCount} cards',
                      selected: _density == FlashcardDensity.lean,
                      onTap: () => setState(() {
                        _dirty = true;
                        _density = FlashcardDensity.lean;
                      }),
                    ),
                    _pill(
                      label: 'Standard (Default)',
                      count: '${FlashcardDensity.standard.defaultCount} cards',
                      selected: _density == FlashcardDensity.standard,
                      onTap: () => setState(() {
                        _dirty = true;
                        _density = FlashcardDensity.standard;
                      }),
                    ),
                    _pill(
                      label: 'More',
                      count: '${FlashcardDensity.deep.defaultCount} cards',
                      selected: _density == FlashcardDensity.deep,
                      onTap: () => setState(() {
                        _dirty = true;
                        _density = FlashcardDensity.deep;
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                _choiceSection(
                  title: 'Level of Difficulty',
                  children: [
                    _pill(
                      label: 'Easy',
                      selected: _difficulty == FlashcardDifficulty.easy,
                      onTap: () => setState(() {
                        _dirty = true;
                        _difficulty = FlashcardDifficulty.easy;
                      }),
                    ),
                    _pill(
                      label: 'Medium (Default)',
                      selected: _difficulty == FlashcardDifficulty.medium,
                      onTap: () => setState(() {
                        _dirty = true;
                        _difficulty = FlashcardDifficulty.medium;
                      }),
                    ),
                    _pill(
                      label: 'Hard',
                      selected: _difficulty == FlashcardDifficulty.hard,
                      onTap: () => setState(() {
                        _dirty = true;
                        _difficulty = FlashcardDifficulty.hard;
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                _choiceSection(
                  title: 'Include Images',
                  children: [
                    _pill(
                      label: 'Include (Default)',
                      badge: 'New!',
                      selected: _includeImages,
                      onTap: () => setState(() {
                        _dirty = true;
                        _includeImages = true;
                      }),
                    ),
                    _pill(
                      label: 'Text Only',
                      selected: !_includeImages,
                      onTap: () => setState(() {
                        _dirty = true;
                        _includeImages = false;
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                _sourcesSection(),
                const SizedBox(height: 22),
                _aiUsageSection(),
                const SizedBox(height: 24),
                _deckDetailsSection(),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  _errorBanner(_error!),
                ],
              ],
            ),
          ),
          _footer(),
        ],
      ),
    );
  }

  Widget _header() {
    final theme = Theme.of(context);
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
          child: Column(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AdaptiveColors.primary(context),
                      AppColors.primaryDark,
                    ],
                  ),
                  borderRadius: AppRadius.lgAll,
                  boxShadow: [
                    BoxShadow(
                      color: AdaptiveColors.primary(
                        context,
                      ).withValues(alpha: 0.28),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.note_add_rounded,
                  size: 36,
                  color: AdaptiveColors.onPrimary(context),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Create Flashcards',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Upload your study material and customize your flashcards',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AdaptiveColors.textSecondary(context),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: 6,
          right: 8,
          child: IconButton(
            tooltip: 'Close',
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(
              Icons.close_rounded,
              color: AdaptiveColors.textPrimary(context),
            ),
          ),
        ),
      ],
    );
  }

  Widget _choiceSection({
    required String title,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: children),
      ],
    );
  }

  Widget _pill({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    String? count,
    String? badge,
  }) {
    final theme = Theme.of(context);
    final primary = AdaptiveColors.primary(context);
    final fg = selected
        ? AdaptiveColors.onPrimary(context)
        : AdaptiveColors.textPrimary(context);
    return Semantics(
      button: true,
      selected: selected,
      label: badge == null ? label : '$label, $badge',
      child: Material(
        color: selected ? primary : AdaptiveColors.surfaceWarm(context),
        borderRadius: AppRadius.fullAll,
        child: InkWell(
          borderRadius: AppRadius.fullAll,
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: AppRadius.fullAll,
              border: Border.all(
                color: selected ? primary : AdaptiveColors.outline(context),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected) ...[
                  Icon(Icons.check_rounded, size: 18, color: fg),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: fg,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    count,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: selected
                          ? AdaptiveColors.onPrimary(
                              context,
                            ).withValues(alpha: 0.85)
                          : AdaptiveColors.textSecondary(context),
                    ),
                  ),
                ],
                if (badge != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? AdaptiveColors.onPrimary(
                              context,
                            ).withValues(alpha: 0.2)
                          : primary,
                      borderRadius: AppRadius.fullAll,
                    ),
                    child: Text(
                      badge,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: selected
                            ? AdaptiveColors.onPrimary(context)
                            : Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // -- Source ----------------------------------------------------------

  Widget _sourceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _modeChip(
              label: 'Files',
              icon: Icons.folder_open_outlined,
              selected: _sourceMode == FlashcardDraftSource.files,
              onTap: () => _toggleMode(FlashcardDraftSource.files),
            ),
            const SizedBox(width: 8),
            _modeChip(
              label: 'Paste notes',
              icon: Icons.notes_rounded,
              selected: _sourceMode == FlashcardDraftSource.paste,
              onTap: () => _toggleMode(FlashcardDraftSource.paste),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_sourceMode == FlashcardDraftSource.files) ...[
          _dashedUploadBox(),
          if (_files.isNotEmpty) ...[
            const SizedBox(height: 12),
            _pageRangeRow(),
          ],
        ],
        if (_sourceMode == FlashcardDraftSource.paste) _pasteBox(),
      ],
    );
  }

  Widget _modeChip({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final primary = AdaptiveColors.primary(context);
    return Material(
      color: selected
          ? AdaptiveColors.primaryContainer(context)
          : AdaptiveColors.surfaceWarm(context),
      borderRadius: AppRadius.fullAll,
      child: InkWell(
        borderRadius: AppRadius.fullAll,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: AppRadius.fullAll,
            border: Border.all(
              color: selected ? primary : AdaptiveColors.outline(context),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected
                    ? primary
                    : AdaptiveColors.textSecondary(context),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: selected
                      ? primary
                      : AdaptiveColors.textPrimary(context),
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dashedUploadBox() {
    final theme = Theme.of(context);
    return CustomPaint(
      painter: _DashedBorderPainter(color: AdaptiveColors.primary(context)),
      child: Material(
        color: AdaptiveColors.primaryContainer(context).withValues(alpha: 0.35),
        borderRadius: AppRadius.lgAll,
        child: InkWell(
          borderRadius: AppRadius.lgAll,
          onTap: _pickFiles,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
            child: Column(
              children: [
                Icon(
                  Icons.cloud_upload_outlined,
                  size: 40,
                  color: AdaptiveColors.primary(context),
                ),
                const SizedBox(height: 8),
                Text(
                  _files.isEmpty
                      ? 'Add Files'
                      : '${_files.length} file${_files.length == 1 ? '' : 's'} selected',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _files.isEmpty
                      ? 'Upload PDF, Notes, or Images'
                      : 'Tap to add more files',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AdaptiveColors.textSecondary(context),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _sourceTag('PDF'),
                    _sourceTag('JPG/PNG'),
                    _sourceTag('DOCX'),
                    _sourceTag('Max 50 MB'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sourceTag(String text) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AdaptiveColors.surfaceWarm(context),
        borderRadius: AppRadius.fullAll,
      ),
      child: Text(text, style: theme.textTheme.labelSmall),
    );
  }

  Widget _pasteBox() {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _textController,
          minLines: 6,
          maxLines: 12,
          maxLength: 40000,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => _dirty = true,
          decoration: const InputDecoration(
            labelText: 'Paste chapter notes or a short excerpt',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Add at least 80 characters so there is enough context to draft useful cards.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: AdaptiveColors.textSecondary(context),
          ),
        ),
      ],
    );
  }

  Widget _pageRangeRow() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _startPageController,
            keyboardType: TextInputType.number,
            onChanged: (_) => _dirty = true,
            decoration: const InputDecoration(
              labelText: 'Start page',
              prefixIcon: Icon(Icons.first_page_rounded),
              isDense: true,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: _endPageController,
            keyboardType: TextInputType.number,
            onChanged: (_) => _dirty = true,
            decoration: const InputDecoration(
              labelText: 'End page',
              hintText: 'Optional',
              prefixIcon: Icon(Icons.last_page_rounded),
              isDense: true,
            ),
          ),
        ),
      ],
    );
  }

  // -- Sources ---------------------------------------------------------

  Widget _sourcesSection() {
    final theme = Theme.of(context);
    final count = _sourceMode == FlashcardDraftSource.files ? _files.length : 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sources',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Material(
          color: AdaptiveColors.surfaceWarm(context),
          borderRadius: AppRadius.fullAll,
          child: InkWell(
            borderRadius: AppRadius.fullAll,
            onTap: _showSourcesSheet,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              decoration: BoxDecoration(
                borderRadius: AppRadius.fullAll,
                border: Border.all(color: AdaptiveColors.outline(context)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.folder_outlined,
                    size: 18,
                    color: AdaptiveColors.primary(context),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$count',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: AdaptiveColors.textSecondary(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showSourcesSheet() {
    final theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AdaptiveColors.surface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (sheetContext) {
        final entries = _sourceMode == FlashcardDraftSource.paste
            ? <_SourceEntry>[
                _SourceEntry('Pasted notes', Icons.notes_rounded, index: -1),
              ]
            : [
                for (var i = 0; i < _files.length; i++)
                  _SourceEntry(
                    _files[i].name,
                    Icons.picture_as_pdf_outlined,
                    index: i,
                  ),
              ];
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AdaptiveColors.divider(context),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Sources',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                if (entries.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'No files added yet.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AdaptiveColors.textSecondary(context),
                      ),
                    ),
                  ),
                for (final entry in entries)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      entry.icon,
                      color: AdaptiveColors.primary(context),
                    ),
                    title: Text(
                      entry.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: entry.index < 0
                        ? null
                        : IconButton(
                            tooltip: 'Remove',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              Navigator.of(sheetContext).pop();
                              _removeFile(entry.index);
                            },
                          ),
                  ),
                const SizedBox(height: 4),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    _pickFiles();
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add files'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // -- AI usage --------------------------------------------------------

  Widget _aiUsageSection() {
    final theme = Theme.of(context);
    final usageAsync = ref.watch(aiUsageProvider);
    final expected = expectedAiCallsFor(_density.defaultCount);

    return usageAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (usage) {
        if (usage == null) return const SizedBox.shrink();
        final usedFrac = usage.limit == 0 ? 0.0 : usage.used / usage.limit;
        final expectedFrac = usage.limit == 0 ? 0.0 : expected / usage.limit;
        final totalFrac = (usedFrac + expectedFrac).clamp(0.0, 1.0);
        final overBudget = usage.used + expected > usage.limit;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'AI Usage',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 6),
                Tooltip(
                  message:
                      'AI calls made in the last hour (${usage.used} of ${usage.limit}). '
                      'The limit resets on a rolling hourly window.',
                  child: Icon(
                    Icons.info_outline_rounded,
                    size: 17,
                    color: AdaptiveColors.textSecondary(context),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: ClipRRect(
                    borderRadius: AppRadius.fullAll,
                    child: SizedBox(
                      height: 8,
                      child: Stack(
                        children: [
                          Container(
                            color: AdaptiveColors.primary(
                              context,
                            ).withValues(alpha: 0.15),
                          ),
                          FractionallySizedBox(
                            widthFactor: totalFrac,
                            child: Row(
                              children: [
                                if (usedFrac > 0)
                                  Expanded(
                                    flex: (usedFrac * 1000).round().clamp(
                                      1,
                                      1000,
                                    ),
                                    child: Container(
                                      color: AdaptiveColors.primary(context),
                                    ),
                                  ),
                                if (expectedFrac > 0 && totalFrac > usedFrac)
                                  Expanded(
                                    flex: (expectedFrac * 1000).round().clamp(
                                      1,
                                      1000,
                                    ),
                                    child: Container(
                                      color: AdaptiveColors.primary(
                                        context,
                                      ).withValues(alpha: 0.35),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 2),
              child: Wrap(
                spacing: 16,
                runSpacing: 4,
                children: [
                  _legendDot(AdaptiveColors.primary(context), 'Already used'),
                  _legendDot(
                    AdaptiveColors.primary(context).withValues(alpha: 0.35),
                    'Expected use',
                  ),
                ],
              ),
            ),
            if (overBudget) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    size: 16,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'This deck may hit your hourly AI limit ($expected calls needed, '
                      '${usage.remaining} left). Generate fewer cards or try again shortly.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _legendDot(Color color, String label) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: theme.textTheme.labelSmall),
      ],
    );
  }

  // -- Deck details ----------------------------------------------------

  Widget _deckDetailsSection() {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Deck details',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _deckNameController,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => _dirty = true,
          decoration: const InputDecoration(
            labelText: 'Deck name',
            hintText: 'e.g. Human Physiology - Breathing',
            prefixIcon: Icon(Icons.style_outlined),
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _subject,
          decoration: const InputDecoration(
            labelText: 'Subject',
            prefixIcon: Icon(Icons.menu_book_outlined),
          ),
          items: const [
            DropdownMenuItem(value: 'Physics', child: Text('Physics')),
            DropdownMenuItem(value: 'Chemistry', child: Text('Chemistry')),
            DropdownMenuItem(value: 'Botany', child: Text('Botany')),
            DropdownMenuItem(value: 'Zoology', child: Text('Zoology')),
            DropdownMenuItem(
              value: 'General Biology',
              child: Text('General Biology'),
            ),
          ],
          onChanged: (value) => setState(() {
            _dirty = true;
            _subject = value ?? _subject;
          }),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<FlashcardLanguage>(
          initialValue: _language,
          decoration: const InputDecoration(
            labelText: 'Card language',
            prefixIcon: Icon(Icons.translate_rounded),
          ),
          items: const [
            DropdownMenuItem(
              value: FlashcardLanguage.english,
              child: Text('English'),
            ),
            DropdownMenuItem(
              value: FlashcardLanguage.hinglish,
              child: Text('Hinglish'),
            ),
          ],
          onChanged: (value) => setState(() {
            _dirty = true;
            _language = value ?? FlashcardLanguage.english;
          }),
        ),
      ],
    );
  }

  Widget _errorBanner(String message) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AdaptiveColors.error(context).withValues(alpha: 0.08),
        borderRadius: AppRadius.mdAll,
        border: Border.all(
          color: AdaptiveColors.error(context).withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: AdaptiveColors.error(context),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(message, style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }

  Widget _footer() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        decoration: BoxDecoration(
          color: AdaptiveColors.surface(context),
          border: Border(
            top: BorderSide(color: AdaptiveColors.divider(context)),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 52,
                child: OutlinedButton(
                  onPressed: _generateLater,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AdaptiveColors.primary(context),
                    side: BorderSide(color: AdaptiveColors.primary(context)),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.mdAll,
                    ),
                  ),
                  child: const Text('Generate later', maxLines: 1),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: _generateNow,
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.mdAll,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.auto_awesome_rounded, size: 18),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Generate now',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickedFile {
  const _PickedFile({required this.path, required this.name});

  final String path;
  final String name;
}

class _SourceEntry {
  const _SourceEntry(this.title, this.icon, {required this.index});

  final String title;
  final IconData icon;
  final int index;
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 1.4;
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(AppRadius.lg)),
      );
    final paint = Paint()
      ..color = color.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + 7).clamp(0.0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += 12;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}
