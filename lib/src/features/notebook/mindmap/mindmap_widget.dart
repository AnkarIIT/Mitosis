// lib/src/features/notebook/mindmap/mindmap_widget.dart
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'pdf_viewer_opener_provider.dart' show pdfViewerOpenerProvider;
export '_source_chip.dart' show SourceChip;
export 'mindmap_widget.dart' show MindMapWidget;

import '../../../api/notebook_api.dart';
import '../../../api/notebook_api_provider.dart';

// ==========================================
// FORCE-DIRECTED LAYOUT
// ==========================================

class ForceDirectedLayout {
  static const double k = 120; // Spring constant
  static const double repulsion = 2000; // Repulsion force
  static const double damping = 0.9;
  static const double minDistance = 80;
  static const int iterations = 100;

  static void compute(
    List<MindMapNode> nodes,
    List<MindMapEdge> edges,
    Size canvasSize, {
    double width = 800,
    double height = 600,
  }) {
    final nodeMap = {for (var n in nodes) n.id: n};

    // Initialize positions in a circle around center
    final center = Offset(width / 2, height / 2);
    final rootNode = nodes.firstWhere((n) => n.level == 0, orElse: () => nodes.first);
    rootNode.position = center;
    rootNode.radius = rootNode.baseRadius;

    // Position children in concentric circles
    _positionHierarchically(nodes, nodeMap, center);

    // Force-directed refinement
    for (int i = 0; i < iterations; i++) {
      final forces = <String, Offset>{for (var n in nodes) n.id: Offset.zero};

      // Repulsion between all nodes
      for (int i = 0; i < nodes.length; i++) {
        for (int j = i + 1; j < nodes.length; j++) {
          final n1 = nodes[i];
          final n2 = nodes[j];
          final delta = n1.position - n2.position;
          final dist = math.max(delta.distance, 1.0);
          final force = repulsion / (dist * dist);
          final direction = delta / dist;
          forces[n1.id] = (forces[n1.id] ?? Offset.zero) + direction * force;
          forces[n2.id] = (forces[n2.id] ?? Offset.zero) - direction * force;
        }
      }

      // Spring attraction for edges
      for (final edge in edges) {
        final n1 = nodeMap[edge.from];
        final n2 = nodeMap[edge.to];
        if (n1 == null || n2 == null) continue;

        final delta = n2.position - n1.position;
        final dist = math.max(delta.distance, 1.0);
        final force = k * (dist - minDistance) / math.max(nodes.length, 1);
        final direction = delta / dist;
        forces[n1.id] = (forces[n1.id] ?? Offset.zero) + direction * force;
        forces[n2.id] = (forces[n2.id] ?? Offset.zero) - direction * force;
      }

      // Apply forces
      for (final node in nodes) {
        final force = forces[node.id] ?? Offset.zero;
        node.position += force * damping;
        // Keep within bounds
        node.position = Offset(
          node.position.dx.clamp(node.radius, width - node.radius),
          node.position.dy.clamp(node.radius, height - node.radius),
        );
      }
    }
  }

  static void _positionHierarchically(
    List<MindMapNode> nodes,
    Map<String, MindMapNode> nodeMap,
    Offset center,
  ) {
    // Group by level
    final byLevel = <int, List<MindMapNode>>{};
    for (final node in nodes) {
      byLevel.putIfAbsent(node.level, () => []).add(node);
    }

    // Position root at center
    final rootNodes = byLevel[0] ?? [];
    if (rootNodes.isNotEmpty) {
      rootNodes.first.position = center;
    }

    // Position each level in concentric circles
    final maxLevel = byLevel.keys.isEmpty ? 0 : byLevel.keys.reduce(math.max);
    for (int level = 1; level <= maxLevel; level++) {
      final levelNodes = byLevel[level] ?? [];
      if (levelNodes.isEmpty) continue;

      final radius = 180.0 * level;
      for (int i = 0; i < levelNodes.length; i++) {
        final angle = (2 * math.pi * i) / levelNodes.length;
        levelNodes[i].position = center + Offset(
          radius * math.cos(angle),
          radius * math.sin(angle),
        );
      }
    }

    // Ensure all nodes have radius set
    for (final node in nodes) {
      node.radius = node.baseRadius;
    }
  }
}

// ==========================================
// MAIN WIDGET
// ==========================================

class MindMapWidget extends ConsumerStatefulWidget {
  final String notebookId;
  final String? question;
  final List<String>? sourceIds;

  const MindMapWidget({
    super.key,
    required this.notebookId,
    this.question,
    this.sourceIds,
  });

  @override
  ConsumerState<MindMapWidget> createState() => _MindMapWidgetState();
}

class _MindMapWidgetState extends ConsumerState<MindMapWidget> with TickerProviderStateMixin {
  MindMapData? _mindMap;
  bool _isLoading = false;
  String? _error;
  double _scale = 1.0;
  Offset _panOffset = Offset.zero;
  String? _selectedNodeId;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _loadMindMap();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadMindMap() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final api = ref.read(notebookApiProvider);
      final response = await api.generateMindMap(
        notebookId: widget.notebookId,
        question: widget.question,
        sourceIds: widget.sourceIds,
      );
      setState(() {
        _mindMap = response.mindMap;
        _isLoading = false;
        _animationController.forward();
      });
    } on NotebookApiError catch (e) {
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to generate mind map: $e';
        _isLoading = false;
      });
    }
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _panOffset += details.delta / _scale;
    });
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    setState(() {
      _scale = (_scale * details.scale).clamp(0.3, 3.0);
      _panOffset += details.focalPointDelta / _scale;
    });
  }

  void _onNodeTap(String nodeId) {
    setState(() {
      _selectedNodeId = _selectedNodeId == nodeId ? null : nodeId;
    });
  }

  void _onCitationTap(String chunkId) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Open PDF for citation: $chunkId')),
    );
  }

  void _resetView() {
    setState(() {
      _scale = 1.0;
      _panOffset = Offset.zero;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Generating mind map...'),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Failed to generate mind map', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(_error!, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                onPressed: _loadMindMap,
              ),
            ],
          ),
        ),
      );
    }

    if (_mindMap == null) {
      return const Center(child: Text('No mind map data'));
    }

    return GestureDetector(
      onPanStart: (_) {},
      onPanUpdate: _onPanUpdate,
      onScaleUpdate: _onScaleUpdate,
      child: Stack(
        children: [
          // Mind map canvas
          AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Transform.translate(
                offset: _panOffset,
                child: Transform.scale(
                  scale: _scale * _animationController.value,
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _MindMapPainter(
                      mindMap: _mindMap!,
                      selectedNodeId: _selectedNodeId,
                      onNodeTap: _onNodeTap,
                      onCitationTap: _onCitationTap,
                    ),
                  ),
                ),
              );
            },
          ),

          // Controls overlay
          Positioned(
            top: 16,
            right: 16,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.zoom_in),
                      onPressed: () => setState(() => _scale = (_scale * 1.2).clamp(0.3, 3.0)),
                      tooltip: 'Zoom in',
                    ),
                    IconButton(
                      icon: const Icon(Icons.zoom_out),
                      onPressed: () => setState(() => _scale = (_scale / 1.2).clamp(0.3, 3.0)),
                      tooltip: 'Zoom out',
                    ),
                    IconButton(
                      icon: const Icon(Icons.fit_screen),
                      onPressed: _resetView,
                      tooltip: 'Reset view',
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      onPressed: _loadMindMap,
                      tooltip: 'Regenerate',
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Node info panel
          if (_selectedNodeId != null) _buildInfoPanel(),

          // Legend
          Positioned(
            bottom: 16,
            left: 16,
            child: _buildLegend(),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoPanel() {
    final node = _mindMap!.nodes.firstWhere((n) => n.id == _selectedNodeId);
    return Positioned(
      right: 16,
      top: 100,
      bottom: 16,
      width: 280,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      node.label,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: node.typeColor,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() => _selectedNodeId = null),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Chip(
                label: Text(node.type.toUpperCase()),
                backgroundColor: node.typeColor.withValues(alpha: 0.15),
                labelStyle: TextStyle(color: node.typeColor, fontSize: 11),
              ),
              const SizedBox(height: 16),
              if (node.citations.isNotEmpty) ...[
                Text('Citations', style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 8),
                ...node.citations.map((citation) => ListTile(
                  dense: true,
                  leading: const Icon(Icons.description, size: 18),
                  title: Text('Page ${_getPageFromCitation(citation)}'),
                  subtitle: Text('Chunk: ${citation.split(':').last}'),
                  onTap: () => _onCitationTap(citation),
                )),
              ],
            ],
          ),
        ),
      ),
    );
  }

  int _getPageFromCitation(String citation) {
    final parts = citation.split(':');
    return int.tryParse(parts[1]) ?? 1;
  }

  Widget _buildLegend() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Legend', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            _LegendItem(color: const Color(0xFF1565C0), label: 'Concept (Root)'),
            _LegendItem(color: const Color(0xFF2E7D32), label: 'Topic'),
            _LegendItem(color: const Color(0xFFE65100), label: 'Detail'),
            _LegendItem(color: const Color(0xFF6A1B9A), label: 'Example'),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

// ==========================================
// CUSTOM PAINTER
// ==========================================

class _MindMapPainter extends CustomPainter {
  final MindMapData mindMap;
  final String? selectedNodeId;
  final Function(String) onNodeTap;
  final Function(String) onCitationTap;

  _MindMapPainter({
    required this.mindMap,
    this.selectedNodeId,
    required this.onNodeTap,
    required this.onCitationTap,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final nodeMap = {for (var n in mindMap.nodes) n.id: n};

    // Draw edges first (behind nodes)
    for (final edge in mindMap.edges) {
      final from = nodeMap[edge.from];
      final to = nodeMap[edge.to];
      if (from == null || to == null) continue;

      _drawEdge(canvas, from.position, to.position,
        isSelected: selectedNodeId == edge.from || selectedNodeId == edge.to);
    }

    // Draw nodes
    for (final node in mindMap.nodes) {
      _drawNode(canvas, node, size);
    }
  }

  void _drawEdge(Canvas canvas, Offset from, Offset to, {bool isSelected = false}) {
    final paint = Paint()
      ..color = isSelected ? Colors.blue : Colors.grey.shade400
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Draw curved line
    final mid = (from + to) / 2;
    final control = Offset(mid.dx, from.dy); // Horizontal curve

    final path = Path()
      ..moveTo(from.dx, from.dy)
      ..quadraticBezierTo(control.dx, control.dy, to.dx, to.dy);

    canvas.drawPath(path, paint);

    // Draw arrowhead
    _drawArrowhead(canvas, to, paint);
  }

  void _drawArrowhead(Canvas canvas, Offset to, Paint paint) {
    const double arrowSize = 6;
    final path = Path()
      ..moveTo(to.dx, to.dy)
      ..lineTo(to.dx - arrowSize, to.dy - arrowSize / 2)
      ..lineTo(to.dx - arrowSize, to.dy + arrowSize / 2)
      ..close();

    canvas.drawPath(path, paint..style = PaintingStyle.fill);
  }

  void _drawNode(Canvas canvas, MindMapNode node, Size canvasSize) {
    final radius = node.radius;
    final pos = node.position;

    // Selection glow
    if (node.id == selectedNodeId) {
      final glowPaint = Paint()
        ..color = Colors.blue.withValues(alpha: 0.3)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(pos, radius + 6, glowPaint);
    }

    // Shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(pos.translate(2, 2), radius, shadowPaint);

    // Node background
    final bgPaint = Paint()
      ..color = node.typeColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(pos, radius, bgPaint);

    // Border
    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(pos, radius, borderPaint);

    // Label (truncated)
    final textPainter = TextPainter(
      text: TextSpan(
        text: _truncateLabel(node.label, radius),
        style: TextStyle(
          color: Colors.white,
          fontSize: _getFontSize(radius),
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 2,
      ellipsis: '...',
    );
    textPainter.layout(maxWidth: radius * 1.8);
    textPainter.paint(canvas, pos - Offset(textPainter.width / 2, textPainter.height / 2));

    // Level indicator (small dot)
    if (node.level > 0) {
      final indicatorPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.7)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(pos + Offset(radius - 6, -radius + 6), 4, indicatorPaint);
    }
  }

  String _truncateLabel(String label, double radius) {
    final maxChars = (radius * 0.15).toInt().clamp(8, 25);
    return label.length > maxChars ? '${label.substring(0, maxChars)}...' : label;
  }

  double _getFontSize(double radius) => (radius * 0.22).clamp(9, 14);

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;

  @override
  bool? hitTest(Offset position) {
    for (final node in mindMap.nodes) {
      if ((position - node.position).distance <= node.radius + 10) {
        return true;
      }
    }
    return false;
  }
}