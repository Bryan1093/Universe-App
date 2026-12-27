import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../application/cosmos_controller.dart';
import '../../domain/engine/physics_calculator.dart';
import '../../domain/models/cosmic_object.dart';
import '../../domain/models/daily_cosmos.dart';
import '../theme/cosmos_colors.dart';
import '../widgets/cosmic_image_banner.dart';
import '../widgets/cosmos_glass_card.dart';
import '../widgets/image_zoom_viewer.dart';
import '../widgets/jwst_hex_badge.dart';

class CosmicDetailScreen extends StatefulWidget {
  const CosmicDetailScreen({
    super.key,
    required this.controller,
    required this.object,
  });

  final CosmosController controller;
  final CosmicObject object;

  @override
  State<CosmicDetailScreen> createState() => _CosmicDetailScreenState();
}

class _CosmicDetailScreenState extends State<CosmicDetailScreen> {
  late Future<List<NasaMediaItem>> _photosFuture;
  int? _selectedAnswer;
  bool? _answerCorrect;

  @override
  void initState() {
    super.initState();
    _photosFuture = widget.controller.loadPhotosForObject(widget.object);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.controller.markDiscovered(widget.object.id);
    });
  }

  Color _parseAccent(String hex) {
    final clean = hex.replaceAll('#', '');
    if (clean.length == 6) {
      return Color(int.parse('FF$clean', radix: 16));
    }
    return CosmosColors.jwstGold;
  }

  @override
  Widget build(BuildContext context) {
    final obj = widget.object;
    final accent = _parseAccent(obj.accentHex);

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final progress = widget.controller.progress;
        final isFav = progress.favoriteIds.contains(obj.id);
        final quizDone = progress.completedQuizIds.contains(obj.id);
        final heroUrl = widget.controller.imageUrlForObject(obj.id);

        return Scaffold(
          backgroundColor: CosmosColors.deepVoid,
          appBar: AppBar(
            backgroundColor: CosmosColors.deepVoid,
            title: Text(
              obj.name,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            actions: [
              IconButton(
                onPressed: () => widget.controller.toggleFavorite(obj.id),
                icon: Icon(
                  isFav ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: isFav ? CosmosColors.jwstGold : CosmosColors.textSecondary,
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              CosmicImageBanner(
                imageUrl: heroUrl,
                height: 190,
                badgeText: obj.imageBadge,
                accentColor: accent,
                onTap: heroUrl == null
                    ? null
                    : () => ImageZoomViewer.open(
                          context,
                          title: obj.name,
                          imageUrl: heroUrl,
                          credit: obj.credit,
                          description: obj.summary,
                        ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  JwstHexBadge(label: obj.category.label, color: accent),
                  const SizedBox(width: 8),
                  if (quizDone)
                    const JwstHexBadge(
                      label: 'Quiz Completado',
                      icon: Icons.verified_rounded,
                      color: CosmosColors.habitableEmerald,
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                obj.tagline,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                obj.summary,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: CosmosColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),

              // 4 Real Metrics Grid (unambiguous Spanish scientific units)
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.05,
                children: [
                  _MetricBox(
                    label: 'DISTANCIA',
                    value: PhysicsCalculator.formatDistance(
                      obj.distanceLightYears,
                    ),
                  ),
                  _MetricBox(
                    label: 'TAMAÑO (RADIO)',
                    value: PhysicsCalculator.formatRadius(obj.radiusInEarths),
                  ),
                  _MetricBox(
                    label: 'GRAVEDAD',
                    value: PhysicsCalculator.formatGravity(obj.gravityInGs),
                  ),
                  _MetricBox(
                    label: 'TEMPERATURA',
                    value: PhysicsCalculator.formatTemperature(
                      obj.temperatureCelsius,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // What If Story Card
              CosmosGlassCard(
                borderColor: CosmosColors.jwstGold.withValues(alpha: 0.55),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 16,
                          color: CosmosColors.jwstGold,
                        ),
                        SizedBox(width: 8),
                        Text(
                          '¿QUÉ PASARÍA SI VIAJARAS AHÍ?',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                            color: CosmosColors.jwstGold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      obj.whatIfStory,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: CosmosColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Fun Facts
              const Text(
                'DATOS QUE VUELAN LA CABEZA',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: CosmosColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              ...obj.funFacts.map(
                (fact) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: CosmosGlassCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.star_rounded, size: 16, color: accent),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            fact,
                            style: const TextStyle(fontSize: 13, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Interactive Mini-Quiz
              CosmosGlassCard(
                borderColor: CosmosColors.pulsarCyan.withValues(alpha: 0.45),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'DESAFÍO RÁPIDO',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                            color: CosmosColors.pulsarCyan,
                          ),
                        ),
                        JwstHexBadge(
                          label: '+50 XP',
                          color: CosmosColors.pulsarCyan,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      obj.quiz.question,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...List.generate(obj.quiz.options.length, (i) {
                      final isSelected = _selectedAnswer == i;
                      final isCorrectOption = i == obj.quiz.correctIndex;
                      Color border = CosmosColors.border;
                      if (_selectedAnswer != null) {
                        if (isCorrectOption) {
                          border = CosmosColors.habitableEmerald;
                        } else if (isSelected) {
                          border = CosmosColors.redGiantRose;
                        }
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            alignment: Alignment.centerLeft,
                            side: BorderSide(color: border),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            final ok =
                                widget.controller.submitQuizAnswer(obj, i);
                            setState(() {
                              _selectedAnswer = i;
                              _answerCorrect = ok;
                            });
                          },
                          child: SizedBox(
                            width: double.infinity,
                            child: Text(
                              obj.quiz.options[i],
                              style: const TextStyle(
                                fontSize: 13,
                                color: CosmosColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                    if (_answerCorrect != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _answerCorrect!
                            ? '¡Correcto! ${obj.quiz.explanation}'
                            : 'Casi... ${obj.quiz.explanation}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _answerCorrect!
                              ? CosmosColors.habitableEmerald
                              : CosmosColors.supernovaAmber,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Live NASA Image Gallery for this object
              const Text(
                'MÁS FOTOS DEL ARCHIVO NASA',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: CosmosColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              FutureBuilder<List<NasaMediaItem>>(
                future: _photosFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SizedBox(
                      height: 110,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: CosmosColors.jwstGold,
                        ),
                      ),
                    );
                  }
                  final items = snapshot.data ?? const [];
                  if (items.isEmpty) {
                    return const CosmosGlassCard(
                      child: Text(
                        'Conectate a internet para cargar más fotografías desde NASA Image Library.',
                        style: TextStyle(
                          fontSize: 12,
                          color: CosmosColors.textSecondary,
                        ),
                      ),
                    );
                  }
                  return SizedBox(
                    height: 130,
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
                              width: 180,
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
                                      color: Colors.black.withValues(alpha: 0.65),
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
              const SizedBox(height: 14),
              Text(
                obj.credit,
                style: const TextStyle(
                  fontSize: 11,
                  color: CosmosColors.textMuted,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MetricBox extends StatelessWidget {
  const _MetricBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return CosmosGlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.9,
              color: CosmosColors.textMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
