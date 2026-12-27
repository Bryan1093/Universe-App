import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../application/cosmos_controller.dart';
import '../../domain/engine/physics_calculator.dart';
import '../../domain/engine/star_projector.dart';
import '../../domain/models/daily_cosmos.dart';
import '../../domain/models/star_data.dart';
import '../theme/cosmos_colors.dart';
import '../widgets/cosmos_glass_card.dart';
import '../widgets/image_zoom_viewer.dart';
import '../widgets/jwst_hex_badge.dart';

class SkyMapScreen extends StatefulWidget {
  const SkyMapScreen({
    super.key,
    required this.controller,
  });

  final CosmosController controller;

  @override
  State<SkyMapScreen> createState() => _SkyMapScreenState();
}

class _SkyMapScreenState extends State<SkyMapScreen> {
  double _yawRad = 1.45;
  double _pitchRad = 0.0;
  bool _showLines = true;
  bool _showLabels = true;
  StarEntry? _selectedStar;
  Size _canvasSize = Size.zero;

  static const double _fovRad = 1.15;

  void _handleTap(Offset localPos) {
    if (_canvasSize.isEmpty) return;
    StarEntry? closest;
    var minDist = 28.0;

    for (final star in widget.controller.starCatalog.stars) {
      final proj = StarProjector.project(
        star,
        yawRad: _yawRad,
        pitchRad: _pitchRad,
        fovRad: _fovRad,
        width: _canvasSize.width,
        height: _canvasSize.height,
      );
      if (!proj.visible) continue;
      final d = (Offset(proj.x, proj.y) - localPos).distance;
      if (d < minDist) {
        minDist = d;
        closest = star;
      }
    }

    setState(() => _selectedStar = closest);
  }

  void _openStarNasaGallery(StarEntry star) {
    final future = widget.controller.loadPhotosForStar(star);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: CosmosColors.observatorySurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Fotos NASA: ${star.name} (${star.constellation})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: CosmosColors.jwstGold,
                ),
              ),
              const SizedBox(height: 12),
              FutureBuilder<List<NasaMediaItem>>(
                future: future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SizedBox(
                      height: 130,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: CosmosColors.jwstGold,
                        ),
                      ),
                    );
                  }
                  final items = snapshot.data ?? const [];
                  if (items.isEmpty) {
                    return const Text(
                      'Conectate a internet para ver fotos reales del archivo NASA de esta estrella o constelación.',
                      style: TextStyle(
                        fontSize: 12,
                        color: CosmosColors.textSecondary,
                      ),
                    );
                  }
                  return SizedBox(
                    height: 145,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, idx) {
                        final item = items[idx];
                        return GestureDetector(
                          onTap: () => ImageZoomViewer.open(
                            context,
                            title: item.title,
                            imageUrl: item.imageUrl,
                            credit: 'Fuente: ${item.center} / NASA',
                            description: item.description,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: SizedBox(
                              width: 185,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  CachedNetworkImage(
                                    imageUrl: item.imageUrl,
                                    fit: BoxFit.cover,
                                  ),
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    bottom: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      color: Colors.black.withValues(alpha: 0.7),
                                      child: Text(
                                        item.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 10),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = widget.controller.starCatalog;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Deslizá para girar 360° • Tocá una estrella',
                  style: TextStyle(
                    fontSize: 12,
                    color: CosmosColors.textSecondary,
                  ),
                ),
              ),
              FilterChip(
                label: const Text('Líneas'),
                selected: _showLines,
                onSelected: (v) => setState(() => _showLines = v),
              ),
              const SizedBox(width: 6),
              FilterChip(
                label: const Text('Nombres'),
                selected: _showLabels,
                onSelected: (v) => setState(() => _showLabels = v),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      _canvasSize =
                          Size(constraints.maxWidth, constraints.maxHeight);
                      return GestureDetector(
                        onPanUpdate: (details) {
                          setState(() {
                            _yawRad -= details.delta.dx * 0.006;
                            _pitchRad = (_pitchRad + details.delta.dy * 0.006)
                                .clamp(-1.35, 1.35);
                          });
                        },
                        onTapUp: (details) =>
                            _handleTap(details.localPosition),
                        child: CustomPaint(
                          painter: _SkyDomePainter(
                            catalog: catalog,
                            yawRad: _yawRad,
                            pitchRad: _pitchRad,
                            fovRad: _fovRad,
                            showLines: _showLines,
                            showLabels: _showLabels,
                            selectedStarId: _selectedStar?.id,
                          ),
                        ),
                      );
                    },
                  ),
                  if (_selectedStar != null)
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12,
                      child: CosmosGlassCard(
                        borderColor:
                            CosmosColors.jwstGold.withValues(alpha: 0.6),
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _selectedStar!.name,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w800,
                                          color: CosmosColors.jwstGold,
                                        ),
                                      ),
                                      Text(
                                        '${_selectedStar!.starTypeEs} • ${_selectedStar!.constellation}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: CosmosColors.pulsarCyan,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () =>
                                      setState(() => _selectedStar = null),
                                  icon: const Icon(Icons.close_rounded, size: 18),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                JwstHexBadge(
                                  label:
                                      'Dist: ${PhysicsCalculator.formatDistance(_selectedStar!.distanceLy)}',
                                  color: CosmosColors.pulsarCyan,
                                ),
                                JwstHexBadge(
                                  label:
                                      'Luz de: ${PhysicsCalculator.lightEmittedYear(_selectedStar!.distanceLy)}',
                                  color: CosmosColors.jwstGold,
                                ),
                                JwstHexBadge(
                                  label: PhysicsCalculator.formatTemperature(
                                    _selectedStar!.tempCelsius,
                                  ),
                                  color: CosmosColors.supernovaAmber,
                                ),
                                JwstHexBadge(
                                  label:
                                      '${_selectedStar!.solarRadii.toStringAsFixed(1)}× Sol',
                                  color: CosmosColors.habitableEmerald,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _selectedStar!.fact,
                              style: const TextStyle(fontSize: 12, height: 1.4),
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: FilledButton.tonalIcon(
                                style: FilledButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                ),
                                onPressed: () =>
                                    _openStarNasaGallery(_selectedStar!),
                                icon: const Icon(Icons.photo_library_outlined,
                                    size: 15),
                                label: const Text(
                                  'Ver fotos reales en NASA →',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SkyDomePainter extends CustomPainter {
  const _SkyDomePainter({
    required this.catalog,
    required this.yawRad,
    required this.pitchRad,
    required this.fovRad,
    required this.showLines,
    required this.showLabels,
    this.selectedStarId,
  });

  final StarCatalogData catalog;
  final double yawRad;
  final double pitchRad;
  final double fovRad;
  final bool showLines;
  final bool showLabels;
  final String? selectedStarId;

  Color _parseColor(String hex) {
    final clean = hex.replaceAll('#', '');
    if (clean.length == 6) {
      return Color(int.parse('FF$clean', radix: 16));
    }
    return Colors.white;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF03050B),
    );

    final projected = <String, ProjectedStar>{};
    for (final star in catalog.stars) {
      projected[star.id] = StarProjector.project(
        star,
        yawRad: yawRad,
        pitchRad: pitchRad,
        fovRad: fovRad,
        width: size.width,
        height: size.height,
      );
    }

    if (showLines) {
      final linePaint = Paint()
        ..color = CosmosColors.pulsarCyan.withValues(alpha: 0.35)
        ..strokeWidth = 1.2;
      for (final line in catalog.lines) {
        final a = projected[line.fromId];
        final b = projected[line.toId];
        if (a != null && b != null && a.visible && b.visible) {
          canvas.drawLine(Offset(a.x, a.y), Offset(b.x, b.y), linePaint);
        }
      }
    }

    for (final star in catalog.stars) {
      final p = projected[star.id]!;
      if (!p.visible) continue;

      final color = _parseColor(star.colorHex);
      final radius = max(1.8, 4.6 - star.magnitude * 0.75);
      final isSelected = star.id == selectedStarId;

      if (isSelected) {
        canvas.drawCircle(
          Offset(p.x, p.y),
          radius + 6,
          Paint()
            ..color = CosmosColors.jwstGold
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }

      canvas.drawCircle(
        Offset(p.x, p.y),
        radius + 2.5,
        Paint()..color = color.withValues(alpha: 0.22),
      );
      canvas.drawCircle(Offset(p.x, p.y), radius, Paint()..color = color);

      if (showLabels && (star.magnitude < 2.1 || isSelected)) {
        final tp = TextPainter(
          text: TextSpan(
            text: star.name,
            style: TextStyle(
              fontSize: 10,
              color: isSelected
                  ? CosmosColors.jwstGold
                  : CosmosColors.textSecondary,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(p.x + radius + 4, p.y - 6));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SkyDomePainter oldDelegate) {
    return oldDelegate.yawRad != yawRad ||
        oldDelegate.pitchRad != pitchRad ||
        oldDelegate.showLines != showLines ||
        oldDelegate.showLabels != showLabels ||
        oldDelegate.selectedStarId != selectedStarId;
  }
}
