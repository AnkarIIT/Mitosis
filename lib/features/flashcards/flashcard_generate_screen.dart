import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/drift_database.dart' show FlashcardsCompanion;
import '../../core/providers/current_user_provider.dart';
import '../../core/providers/providers.dart';
import '../../core/services/flashcard_generation_service.dart';
import '../../core/services/pdf_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/mitos_loading.dart';
import 'flashcard_draft_provider.dart';
import 'flashcard_generation_request.dart';

enum _SourceMode { pdf, paste }

class FlashcardGenerateScreen extends ConsumerStatefulWidget {
  const FlashcardGenerateScreen({super.key, this.request});

  /// Settings collected by the Create Flashcards sheet. When present the
  /// screen skips setup, auto-starts generation with every chosen setting
  /// applied, and shows only the summary, progress, and review.
  final FlashcardGenerationRequest? request;

  @override
  ConsumerState<FlashcardGenerateScreen> createState() =>
      _FlashcardGenerateScreenState();
}

class _FlashcardGenerateScreenState
    extends ConsumerState<FlashcardGenerateScreen> {
  final _deckNameController = TextEditingController();
  final _textController = TextEditingController();
  final _startPageController = TextEditingController(text: '1');
  final _endPageController = TextEditingController();
  final _statusKey = GlobalKey();
  final _reviewKey = GlobalKey();

  FlashcardGenerationRequest? _request;
  _SourceMode _sourceMode = _SourceMode.pdf;
  FlashcardDensity _density = FlashcardDensity.standard;
  FlashcardDifficulty _difficulty = FlashcardDifficulty.medium;
  bool _includeImages = true;
  FlashcardLanguage _language = FlashcardLanguage.english;
  String _subject = 'Biology';
  File? _selectedPdf;
  String? _selectedFileName;
  bool _isGenerating = false;
  bool _isSaving = false;
  String? _status;
  String? _error;
  int _processed = 0;
  int _total = 0;
  List<GeneratedFlashcard> _cards = const [];
  String _sourceName = '';
  String _deckId = const Uuid().v4();

  @override
  void initState() {
    super.initState();
    final request = widget.request;
    if (request != null) _adoptRequest(request);
  }

  /// Loads a sheet-built request into local state and starts generating.
  void _adoptRequest(FlashcardGenerationRequest request) {
    _request = request;
    _difficulty = request.difficulty;
    _includeImages = request.includeImages;
    _density = request.density;
    _language = request.language;
    _subject = request.subject;
    _deckNameController.text = request.deckName;
    _startPageController.text = '${request.startPage}';
    _endPageController.text = request.endPage?.toString() ?? '';
    if (request.sourceMode == FlashcardDraftSource.paste) {
      _sourceMode = _SourceMode.paste;
      _textController.text = request.pastedText;
    } else {
      _sourceMode = _SourceMode.pdf;
      _selectedFileName = request.fileNames.isEmpty
          ? 'Your files'
          : request.fileNames.join(', ');
      _selectedPdf = request.filePaths.isEmpty
          ? null
          : File(request.filePaths.first);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _generate();
    });
  }

  @override
  void dispose() {
    _deckNameController.dispose();
    _textController.dispose();
    _startPageController.dispose();
    _endPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdaptiveColors.background(context),
      appBar: AppBar(title: const Text('Create flashcards')),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  children: [
                    if (_request == null) _setupSheet() else _requestSummary(),
                    if (_cards.isNotEmpty) _reviewSection(),
                  ],
                ),
              ),
            ),
          ),
          _actionBar(),
        ],
      ),
    );
  }

  // Shown instead of the setup sheet when the deck came pre-configured from
  // the Create Flashcards sheet: everything below was already chosen there.
  Widget _requestSummary() {
    final theme = Theme.of(context);
    final request = _request!;
    final sourceLabel = request.sourceMode == FlashcardDraftSource.files
        ? '${request.filePaths.length} file${request.filePaths.length == 1 ? '' : 's'}'
        : 'Pasted notes';
    return Container(
      key: const ValueKey('request-summary'),
      decoration: BoxDecoration(
        color: AdaptiveColors.surface(context),
        borderRadius: AppRadius.xlAll,
        border: Border.all(color: AdaptiveColors.outlineVariant(context)),
        boxShadow: AppShadows.card(AdaptiveColors.isDark(context)),
      ),
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 20, AppSpacing.xl, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            request.deckName.isEmpty ? 'Study deck' : request.deckName,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          AppSpacing.smBox,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _summaryChip(sourceLabel),
              _summaryChip('${request.density.defaultCount} cards'),
              _summaryChip(request.difficulty.label),
              _summaryChip(
                request.includeImages ? 'Images included' : 'Text only',
              ),
              _summaryChip(request.subject),
              _summaryChip(
                request.language == FlashcardLanguage.hinglish
                    ? 'Hinglish'
                    : 'English',
              ),
            ],
          ),
          if (_isGenerating) ...[AppSpacing.xlBox, _generationStatus()],
          if (_error != null) ...[
            AppSpacing.lgBox,
            _messageCard(_error!, isError: true),
          ],
          if (_status != null && !_isGenerating && _error == null) ...[
            AppSpacing.lgBox,
            _messageCard(_status!),
          ],
        ],
      ),
    );
  }

  Widget _summaryChip(String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: AdaptiveColors.primaryContainer(context),
      borderRadius: AppRadius.fullAll,
      border: Border.all(color: AdaptiveColors.outlineVariant(context)),
    ),
    child: Text(
      label,
      style: Theme.of(
        context,
      ).textTheme.labelMedium?.copyWith(letterSpacing: 0),
    ),
  );

  // The setup task lives on one white sheet over the pale-mint canvas; drafted
  // cards review below it, and the single primary action stays pinned above the
  // system inset.
  Widget _setupSheet() {
    final isDark = AdaptiveColors.isDark(context);
    return Container(
      decoration: BoxDecoration(
        color: AdaptiveColors.surface(context),
        borderRadius: AppRadius.xlAll,
        border: Border.all(color: AdaptiveColors.outlineVariant(context)),
        boxShadow: AppShadows.card(isDark),
      ),
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 24, AppSpacing.xl, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _intro(),
          AppSpacing.lgBox,
          _betaNotice(),
          AppSpacing.xlBox,
          _sectionHeading(
            'Study material',
            detail: 'Choose one source for your cards.',
          ),
          SizedBox(
            height: 48,
            child: SegmentedButton<_SourceMode>(
              segments: const [
                ButtonSegment(
                  value: _SourceMode.pdf,
                  label: Text('PDF'),
                  icon: Icon(Icons.picture_as_pdf_outlined),
                ),
                ButtonSegment(
                  value: _SourceMode.paste,
                  label: Text('Paste notes'),
                  icon: Icon(Icons.notes_rounded),
                ),
              ],
              selected: {_sourceMode},
              onSelectionChanged: _isGenerating
                  ? null
                  : (selection) => setState(() {
                      _sourceMode = selection.first;
                      _error = null;
                      _status = null;
                      _cards = const [];
                    }),
            ),
          ),
          AppSpacing.mdBox,
          if (_sourceMode == _SourceMode.pdf) _pdfSourceControls(),
          if (_sourceMode == _SourceMode.paste) _pasteControls(),
          AppSpacing.xlBox,
          _sectionHeading(
            'Number of cards',
            detail: 'Choose how much of the source to turn into prompts.',
          ),
          _densityRow(),
          AppSpacing.xlBox,
          _sectionHeading(
            'Level of difficulty',
            detail: 'Sets how challenging the drafted questions are.',
          ),
          _difficultyRow(),
          AppSpacing.xlBox,
          _sectionHeading(
            'Include images',
            detail:
                'Ask for visual, diagram-based recall cards when the source has figures.',
          ),
          _imagesRow(),
          AppSpacing.xlBox,
          _sectionHeading('Deck details'),
          TextField(
            controller: _deckNameController,
            enabled: !_isGenerating,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Deck name',
              hintText: 'e.g. Human Physiology · Breathing',
              prefixIcon: Icon(Icons.style_outlined),
            ),
          ),
          AppSpacing.mdBox,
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
            onChanged: _isGenerating
                ? null
                : (value) => setState(() => _subject = value ?? _subject),
          ),
          AppSpacing.mdBox,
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
            onChanged: _isGenerating
                ? null
                : (value) => setState(
                    () => _language = value ?? FlashcardLanguage.english,
                  ),
          ),
          if (_isGenerating) ...[AppSpacing.xlBox, _generationStatus()],
          if (_error != null) ...[
            AppSpacing.lgBox,
            _messageCard(_error!, isError: true),
          ],
          if (_status != null && !_isGenerating && _error == null) ...[
            AppSpacing.lgBox,
            _messageCard(_status!),
          ],
        ],
      ),
    );
  }

  Widget _intro() {
    final theme = Theme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          children: [
            SizedBox(
              width: 96,
              height: 74,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(left: 8, bottom: 0, child: _introTile()),
                  Positioned(right: 4, top: 4, child: _introSparks()),
                ],
              ),
            ),
            AppSpacing.lgBox,
            Text(
              'Upload your study material and choose how your deck is built.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AdaptiveColors.textSecondary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _introTile() {
    final primary = AdaptiveColors.primary(context);
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primary, primary.withValues(alpha: 0.82)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.26),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(
        Icons.note_add_rounded,
        size: 32,
        color: AdaptiveColors.onPrimary(context),
      ),
    );
  }

  Widget _introSparks() {
    final primary = AdaptiveColors.primary(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _spark(14, -0.9, 0.75, primary),
        const SizedBox(width: 5),
        _spark(11, -0.3, 0.55, primary),
        const SizedBox(width: 5),
        _spark(8, 0.3, 0.4, primary),
      ],
    );
  }

  Widget _spark(double length, double angle, double opacity, Color color) =>
      Transform.rotate(
        angle: angle,
        child: Container(
          width: length,
          height: 4,
          decoration: BoxDecoration(
            color: color.withValues(alpha: opacity),
            borderRadius: AppRadius.fullAll,
          ),
        ),
      );

  Widget _sectionHeading(String title, {String? detail}) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        if (detail != null) ...[
          AppSpacing.xsBox,
          Text(
            detail,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AdaptiveColors.textSecondary(context),
            ),
          ),
        ],
      ],
    ),
  );

  Widget _densityRow() => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _densityChoice(
            FlashcardDensity.lean,
            title: 'Fewer',
            count: '10 cards',
          ),
        ),
        AppSpacing.smBox,
        Expanded(
          child: _densityChoice(
            FlashcardDensity.standard,
            title: 'Standard',
            count: '20 cards',
            isDefault: true,
          ),
        ),
        AppSpacing.smBox,
        Expanded(
          child: _densityChoice(
            FlashcardDensity.deep,
            title: 'More',
            count: '30 cards',
          ),
        ),
      ],
    ),
  );

  Widget _densityChoice(
    FlashcardDensity density, {
    required String title,
    required String count,
    bool isDefault = false,
  }) {
    final selected = _density == density;
    final primary = AdaptiveColors.primary(context);
    final onPrimary = AdaptiveColors.onPrimary(context);
    return Semantics(
      button: true,
      selected: selected,
      label: '$title, $count${isDefault ? ', default option' : ''}',
      child: Material(
        color: selected ? primary : AdaptiveColors.surface(context),
        borderRadius: AppRadius.fullAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: AppRadius.fullAll,
          onTap: _isGenerating
              ? null
              : () => setState(() => _density = density),
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: AppRadius.fullAll,
              border: Border.all(
                color: selected ? primary : AdaptiveColors.outline(context),
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // A wrap keeps the whole label intact when large accessibility
                // text pushes the check onto its own line.
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4,
                  children: [
                    if (selected)
                      Icon(Icons.check_rounded, size: 15, color: onPrimary),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: selected
                            ? onPrimary
                            : AdaptiveColors.textPrimary(context),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                AppSpacing.xsBox,
                Text(
                  count,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: selected
                        ? onPrimary.withValues(alpha: 0.88)
                        : AdaptiveColors.textSecondary(context),
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0,
                  ),
                ),
                SizedBox(
                  height: 15,
                  child: Center(
                    child: Text(
                      isDefault ? 'Default' : ' ',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                        color: selected
                            ? onPrimary.withValues(alpha: 0.88)
                            : AdaptiveColors.textTertiary(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _difficultyRow() => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      _settingPill(
        label: 'Easy',
        selected: _difficulty == FlashcardDifficulty.easy,
        onTap: _isGenerating
            ? null
            : () => setState(() => _difficulty = FlashcardDifficulty.easy),
      ),
      _settingPill(
        label: 'Medium (Default)',
        selected: _difficulty == FlashcardDifficulty.medium,
        onTap: _isGenerating
            ? null
            : () => setState(() => _difficulty = FlashcardDifficulty.medium),
      ),
      _settingPill(
        label: 'Hard',
        selected: _difficulty == FlashcardDifficulty.hard,
        onTap: _isGenerating
            ? null
            : () => setState(() => _difficulty = FlashcardDifficulty.hard),
      ),
    ],
  );

  Widget _imagesRow() => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      _settingPill(
        label: 'Include (Default)',
        badge: 'New!',
        selected: _includeImages,
        onTap: _isGenerating
            ? null
            : () => setState(() => _includeImages = true),
      ),
      _settingPill(
        label: 'Text Only',
        selected: !_includeImages,
        onTap: _isGenerating
            ? null
            : () => setState(() => _includeImages = false),
      ),
    ],
  );

  Widget _settingPill({
    required String label,
    required bool selected,
    required VoidCallback? onTap,
    String? badge,
  }) {
    final primary = AdaptiveColors.primary(context);
    final onPrimary = AdaptiveColors.onPrimary(context);
    return Semantics(
      button: true,
      selected: selected,
      label: badge == null ? label : '$label, $badge',
      child: Material(
        color: selected ? primary : AdaptiveColors.surface(context),
        borderRadius: AppRadius.fullAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: AppRadius.fullAll,
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: AppRadius.fullAll,
              border: Border.all(
                color: selected ? primary : AdaptiveColors.outline(context),
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected) ...[
                  Icon(Icons.check_rounded, size: 15, color: onPrimary),
                  AppSpacing.xsBox,
                ],
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: selected
                        ? onPrimary
                        : AdaptiveColors.textPrimary(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (badge != null) ...[
                  AppSpacing.smBox,
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? onPrimary.withValues(alpha: 0.2)
                          : primary,
                      borderRadius: AppRadius.fullAll,
                    ),
                    child: Text(
                      badge,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: selected
                            ? onPrimary
                            : AdaptiveColors.onPrimary(context),
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0,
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

  Widget _betaNotice() => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AdaptiveColors.primaryContainer(context),
      borderRadius: AppRadius.mdAll,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: 18,
          color: AdaptiveColors.primary(context),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'AI drafts can be inaccurate. Selected source text is sent to the configured Gemini service for generation; review each card before saving.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AdaptiveColors.onPrimaryContainer(context),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _pdfSourceControls() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CustomPaint(
        painter: _DashedBorderPainter(color: AdaptiveColors.primary(context)),
        child: Material(
          color: AdaptiveColors.primaryContainer(
            context,
          ).withValues(alpha: 0.35),
          borderRadius: AppRadius.lgAll,
          child: InkWell(
            borderRadius: AppRadius.lgAll,
            onTap: _isGenerating ? null : _pickPdf,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
              child: Column(
                children: [
                  Icon(
                    _selectedFileName == null
                        ? Icons.cloud_upload_outlined
                        : Icons.picture_as_pdf_rounded,
                    size: 36,
                    color: AdaptiveColors.primary(context),
                  ),
                  AppSpacing.smBox,
                  Text(
                    _selectedFileName == null
                        ? 'Add a PDF'
                        : _selectedFileName!,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  AppSpacing.xsBox,
                  Text(
                    _selectedFileName == null
                        ? 'Choose a text-based PDF from this device'
                        : 'Tap to choose a different PDF',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AdaptiveColors.textSecondary(context),
                    ),
                  ),
                  AppSpacing.mdBox,
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AdaptiveColors.surface(context),
                      borderRadius: AppRadius.fullAll,
                    ),
                    child: Text(
                      'PDF · One file · Max 10 MB',
                      style: Theme.of(
                        context,
                      ).textTheme.labelSmall?.copyWith(letterSpacing: 0),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      AppSpacing.mdBox,
      Row(
        children: [
          Expanded(
            child: TextField(
              controller: _startPageController,
              enabled: !_isGenerating,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Start page',
                prefixIcon: Icon(Icons.first_page_rounded),
              ),
            ),
          ),
          AppSpacing.mdBox,
          Expanded(
            child: TextField(
              controller: _endPageController,
              enabled: !_isGenerating,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'End page',
                hintText: 'Optional',
                prefixIcon: Icon(Icons.last_page_rounded),
              ),
            ),
          ),
        ],
      ),
      AppSpacing.xsBox,
      Text(
        'Leave the end page blank to use the rest of the PDF. Scanned image-only PDFs are not supported.',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AdaptiveColors.textSecondary(context),
        ),
      ),
    ],
  );

  Widget _pasteControls() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextField(
        controller: _textController,
        enabled: !_isGenerating,
        minLines: 7,
        maxLines: 14,
        maxLength: 40000,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          labelText: 'Paste chapter notes or a short excerpt',
          alignLabelWithHint: true,
        ),
      ),
      AppSpacing.xsBox,
      Text(
        'Add at least 80 characters so there is enough context to draft useful cards.',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AdaptiveColors.textSecondary(context),
        ),
      ),
    ],
  );

  Widget _generationStatus() => Container(
    key: _statusKey,
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AdaptiveColors.primaryContainer(context),
      borderRadius: AppRadius.mdAll,
    ),
    child: Column(
      children: [
        MitosLoading(label: _status ?? 'Building a focused deck', size: 40),
        if (_total > 0) ...[
          AppSpacing.mdBox,
          LinearProgressIndicator(
            value: _processed / _total,
            minHeight: 6,
            borderRadius: AppRadius.fullAll,
          ),
          AppSpacing.smBox,
          Text(
            'Section ${_processed.clamp(0, _total)} of $_total',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ],
      ],
    ),
  );

  Widget _messageCard(String message, {bool isError = false}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: isError
          ? AdaptiveColors.error(context).withValues(alpha: 0.08)
          : AdaptiveColors.primaryContainer(context),
      borderRadius: AppRadius.mdAll,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          isError ? Icons.error_outline_rounded : Icons.check_circle_outline,
          color: isError
              ? AdaptiveColors.error(context)
              : AdaptiveColors.primary(context),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(message)),
      ],
    ),
  );

  // Drafted cards review on the canvas below the setup sheet.
  Widget _reviewSection() {
    final theme = Theme.of(context);
    return Padding(
      key: _reviewKey,
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Review ${_cards.length} cards',
                  style: theme.textTheme.titleLarge,
                ),
              ),
              TextButton.icon(
                onPressed: _isGenerating || _isSaving
                    ? null
                    : () {
                        _generate();
                      },
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Generate again'),
              ),
            ],
          ),
          AppSpacing.xsBox,
          Text(
            'Check each draft and remove anything you do not want. Cards are saved on this device.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AdaptiveColors.textSecondary(context),
            ),
          ),
          AppSpacing.mdBox,
          for (var i = 0; i < _cards.length; i++) _cardPreview(i, _cards[i]),
        ],
      ),
    );
  }

  Widget _cardPreview(int index, GeneratedFlashcard card) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  card.front,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              IconButton(
                tooltip: 'Remove card',
                onPressed: () => setState(() => _cards.removeAt(index)),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          Text(card.back, style: Theme.of(context).textTheme.bodyMedium),
          AppSpacing.smBox,
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _metaChip(card.type),
              _metaChip('Importance ${card.importance}/5'),
              _metaChip(card.difficulty),
              _metaChip(
                '${card.ncertReference}${card.sourcePage > 0 ? ' · p.${card.sourcePage}' : ''}',
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _metaChip(String label) => Chip(
    visualDensity: VisualDensity.compact,
    label: Text(label, style: Theme.of(context).textTheme.labelSmall),
    side: BorderSide(color: AdaptiveColors.outlineVariant(context)),
  );

  String? _sourceHint() {
    if (_request != null) return null;
    if (_sourceMode == _SourceMode.pdf) {
      return _selectedPdf == null ? 'Add a text-based PDF to continue.' : null;
    }
    return _textController.text.trim().length >= 80
        ? null
        : 'Paste at least 80 characters to continue.';
  }

  // One pinned primary action, driven by state: generate while setting up,
  // save once drafts exist. The hint names what is missing.
  Widget _actionBar() {
    final isDark = AdaptiveColors.isDark(context);
    final reviewing = _cards.isNotEmpty;
    final hint = reviewing || _isGenerating ? null : _sourceHint();
    final busy = _isGenerating || _isSaving;
    final loadingIcon = SizedBox.square(
      dimension: 20,
      child: CircularProgressIndicator(strokeWidth: 2),
    );

    return Container(
      decoration: BoxDecoration(
        color: AdaptiveColors.surface(context),
        border: Border(
          top: BorderSide(color: AdaptiveColors.outlineVariant(context)),
        ),
        boxShadow: isDark
            ? const []
            : const [
                BoxShadow(
                  color: Color(0x140F172A),
                  blurRadius: 14,
                  offset: Offset(0, -4),
                ),
              ],
      ),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hint != null) ...[
                    Text(
                      hint,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AdaptiveColors.textSecondary(context),
                      ),
                    ),
                    AppSpacing.mdBox,
                  ],
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: reviewing
                          ? (busy ? null : _saveDeck)
                          : (_canGenerate ? _generate : null),
                      icon: reviewing
                          ? (_isSaving
                                ? loadingIcon
                                : const Icon(Icons.save_rounded))
                          : (_isGenerating
                                ? loadingIcon
                                : const Icon(Icons.auto_awesome_rounded)),
                      label: Text(
                        reviewing
                            ? (_isSaving
                                  ? 'Saving…'
                                  : 'Save ${_cards.length} cards')
                            : 'Generate now',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _scrollTo(GlobalKey key, {double alignment = 0.05}) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || key.currentContext == null) return;
      Scrollable.ensureVisible(
        key.currentContext!,
        duration: reduceMotion ? Duration.zero : AppDuration.normal,
        curve: Curves.easeOutCubic,
        alignment: alignment,
      );
    });
  }

  bool get _canGenerate {
    if (_request != null) return !_isGenerating && !_isSaving;
    final hasSource = _sourceMode == _SourceMode.pdf
        ? _selectedPdf != null
        : _textController.text.trim().length >= 80;
    return hasSource && !_isGenerating && !_isSaving;
  }

  Future<void> _pickPdf() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (!mounted || result.isEmpty) return;
    // The picker may return several files; this legacy fallback path models a
    // single source, so take the first. Multi-file decks come from the sheet.
    final picked = result.first;
    if (picked.path == null) {
      setState(
        () => _error =
            'Could not open this PDF. Choose a file stored on this device.',
      );
      return;
    }
    final file = File(picked.path!);
    final size = await file.length();
    if (size > 10 * 1024 * 1024) {
      setState(
        () => _error =
            'This PDF is over 10 MB. Choose a smaller file or use a page range in a compressed copy.',
      );
      return;
    }
    setState(() {
      _selectedPdf = file;
      _selectedFileName = picked.name;
      _sourceName = picked.name;
      _deckNameController.text = picked.name.replaceAll(
        RegExp(r'\.pdf$', caseSensitive: false),
        '',
      );
      _error = null;
      _cards = const [];
    });
  }

  Future<void> _generate() async {
    setState(() {
      _isGenerating = true;
      _error = null;
      _status = 'Preparing your source…';
      _processed = 0;
      _total = 0;
      _cards = const [];
    });
    _scrollTo(_statusKey);
    try {
      final List<PdfParagraph> paragraphs;
      if (_sourceMode == _SourceMode.pdf) {
        final start = int.tryParse(_startPageController.text.trim()) ?? 1;
        final endText = _endPageController.text.trim();
        final end = endText.isEmpty ? null : int.tryParse(endText);
        if (start < 1 || (endText.isNotEmpty && end == null)) {
          throw const FormatException('Enter a valid page range.');
        }
        final request = _request;
        if (request != null && request.filePaths.isNotEmpty) {
          // Sheet flow: concatenate every selected file's text so all
          // sources feed the deck, not just the first one.
          final extracted = <PdfParagraph>[];
          for (final path in request.filePaths) {
            final file = File(path);
            if (!file.existsSync()) continue;
            extracted.addAll(
              await PdfService.extractParagraphsFromFile(
                file,
                startPage: start,
                endPage: end,
              ),
            );
          }
          paragraphs = extracted;
          _sourceName = request.fileNames.isEmpty
              ? 'Your files'
              : request.fileNames.join(', ');
        } else {
          final pdf = _selectedPdf;
          if (pdf == null) throw StateError('Choose a PDF first.');
          paragraphs = await PdfService.extractParagraphsFromFile(
            pdf,
            startPage: start,
            endPage: end,
          );
          _sourceName = _selectedFileName ?? 'Your PDF';
        }
      } else {
        _sourceName = 'Pasted notes';
        paragraphs = PdfService.segmentParagraphs(_textController.text, 0);
      }

      if (!mounted) return;
      if (paragraphs.isEmpty) {
        throw const FormatException(
          'No selectable text was found. This PDF may be scanned; try a text-based PDF or paste the chapter text.',
        );
      }

      final proxy = ref.read(geminiProxyServiceProvider);
      final gemini = ref.read(geminiServiceProvider);
      if ((proxy == null || !proxy.isConfigured) && !gemini.isConfigured) {
        throw StateError(
          'Flashcards are in beta. AI is not configured in this build — set up Cloud Configuration in Settings first.',
        );
      }
      final service = FlashcardGenerationService(
        proxy: proxy,
        directGenerate: (prompt, systemPrompt) =>
            gemini.generateWithSystemPrompt(prompt, systemPrompt),
        batchSize: 1,
        delayBetweenBatchesMs: 350,
      );
      final generated = <GeneratedFlashcard>[];
      await for (final progress in service.generateFromSource(
        paragraphs: paragraphs,
        sourceName: _sourceName,
        subject: _subject,
        deckName: _deckNameController.text.trim().isEmpty
            ? 'Study deck'
            : _deckNameController.text.trim(),
        density: _density,
        language: _language,
        difficulty: _difficulty,
        includeImages: _includeImages,
      )) {
        if (!mounted) return;
        setState(() {
          _status = progress.status;
          _processed = progress.processed ?? 0;
          _total = progress.total ?? 0;
          _error = progress.lastError == null ? null : progress.status;
        });
        if (progress.hasCards) generated.addAll(progress.cards!);
      }
      if (!mounted) return;
      setState(() {
        _cards = generated;
        _isGenerating = false;
        if (generated.isEmpty && _error == null) {
          _error = _status ?? 'No cards were generated.';
        }
        _deckId = const Uuid().v4();
      });
      if (generated.isNotEmpty) _scrollTo(_reviewKey, alignment: 0.02);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isGenerating = false;
        _error = _readableError(error);
      });
      _scrollTo(_statusKey);
    }
  }

  Future<void> _saveDeck() async {
    if (_cards.isEmpty || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      final db = ref.read(databaseProvider);
      final userId = ref.read(currentLocalUserIdProvider) ?? guestOwnerId;
      final now = DateTime.now();
      final deckName = _deckNameController.text.trim().isEmpty
          ? 'Study deck'
          : _deckNameController.text.trim();
      final companions = [
        for (final card in _cards)
          FlashcardsCompanion.insert(
            userId: Value(userId),
            id: const Uuid().v4(),
            front: card.front,
            back: card.back,
            subject: _subject,
            topicId: Value(_deckId),
            deckId: Value(_deckId),
            deckName: Value(deckName),
            cardType: Value(card.type),
            importance: Value(card.importance),
            failedReviews: const Value(0),
            ncertReference: Value(card.ncertReference),
            sourcePage: Value(card.sourcePage),
            difficulty: Value(card.difficulty),
            chapterId: Value(deckName),
            isGenerated: const Value(true),
            dueAt: now,
          ),
      ];
      await db.insertFlashcardsBatch(companions);
      ref.invalidate(flashcardsFromDbProvider);
      ref.invalidate(dueFlashcardsProvider);
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved ${companions.length} cards on this phone.'),
        ),
      );
      context.push('/flashcards/study', extra: _deckId);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _error = 'Could not save this deck: $error';
      });
    }
  }

  String _readableError(Object error) {
    final text = error
        .toString()
        .replaceFirst('Exception: ', '')
        .replaceFirst('Bad state: ', '');
    return text;
  }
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
