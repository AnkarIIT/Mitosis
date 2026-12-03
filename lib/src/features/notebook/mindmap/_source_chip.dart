// lib/src/features/notebook/mindmap/_source_chip.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:neet_mitos/src/features/notebook/notebook_controller.dart';
import 'pdf_viewer_opener_provider.dart';

class SourceChip extends ConsumerWidget {
  final SourceUi source;
  final bool isSelected;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const SourceChip({
    required this.source,
    required this.isSelected,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Color statusColor;
    switch (source.status) {
      case 'indexed':
        statusColor = Colors.green;
        break;
      case 'indexing':
        statusColor = Colors.orange;
        break;
      case 'failed':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Card(
      color: isSelected
          ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3)
          : null,
      child: InkWell(
        onTap: source.status == 'indexed' ? () => _openPdfViewer(context, ref) : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Checkbox(
                value: isSelected,
                onChanged: (_) => onToggle(),
                visualDensity: VisualDensity.compact,
              ),
              CircleAvatar(radius: 4, backgroundColor: statusColor),
              const SizedBox(width: 8),
              Text(source.fileName, style: const TextStyle(fontSize: 13)),
              const SizedBox(width: 8),
              Text('${source.pageCount} pp', style: Theme.of(context).textTheme.bodySmall),
              if (source.status == 'failed') ...[
                const SizedBox(width: 8),
                Tooltip(
                  message: source.errorMessage ?? 'Failed',
                  child: const Icon(Icons.error, size: 16, color: Colors.red),
                ),
              ],
              const SizedBox(width: 8),
              InkWell(onTap: onDelete, child: const Icon(Icons.close, size: 18)),
              if (source.status == 'indexed') ...[
                const SizedBox(width: 4),
                Icon(Icons.open_in_new, size: 16, color: Theme.of(context).colorScheme.outline),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openPdfViewer(BuildContext context, WidgetRef ref) async {
    final opener = ref.read(pdfViewerOpenerProvider);
    await opener.openAtPage(
      context: context,
      sourceId: source.id,
      page: 1,
      fileName: source.fileName,
    );
  }
}
