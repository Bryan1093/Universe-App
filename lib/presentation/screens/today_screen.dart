import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../application/cosmos_controller.dart';
import '../../domain/engine/physics_calculator.dart';
import '../theme/cosmos_colors.dart';
import '../widgets/cosmic_image_banner.dart';
import '../widgets/cosmos_glass_card.dart';
import '../widgets/image_zoom_viewer.dart';
import '../widgets/jwst_hex_badge.dart';
import 'cosmic_detail_screen.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.controller,
  });

  final CosmosController controller;

  Future<void> _pickBirthday(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1995, 6, 16),
      lastDate: DateTime.now(),
      helpText: 'Elegí una fecha (desde junio 1995)',
    );
    if (picked != null) {
      await controller.fetchBirthdayApod(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = controller.progress;
    final featured = controller.dailyFeaturedObject;
    final apod = controller.dailyApod;
    final bdayApod = controller.birthdayApod;
    final epicEarth = controller.latestEpicEarth;
    final telescopePhotos = controller.activeTelescopePhotos;
    final totalObjects = controller.objects.length;
    final activeTelescope = CosmosController.telescopes.firstWhere(
      (t) => t.id == controller.selectedTelescopeId,
      orElse: () => CosmosController.telescopes.first,
    );

    return RefreshIndicator(
      color: CosmosColors.jwstGold,
      onRefresh: controller.refreshLiveFeed,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // Explorer Rank & XP Card
          CosmosGlassCard(
            borderColor: CosmosColors.jwstGold.withValues(alpha: 0.45),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      progress.rankTitle.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: CosmosColors.jwstGold,
                      ),
                    ),
                    JwstHexBadge(
                      label:
                          '${progress.xp} XP • ${progress.discoveredIds.length}/$totalObjects',
                      color: CosmosColors.pulsarCyan,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: (progress.xp / progress.nextRankXp).clamp(0.0, 1.0),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(4),
                  backgroundColor: CosmosColors.border,
                  color: CosmosColors.jwstGold,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Live Telescope Galleries Section (with capture date)
          const Text(
            'GALERÍAS POR TELESCOPIO (FOTOS REALES)',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: CosmosColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: CosmosController.telescopes.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final t = CosmosController.telescopes[idx];
                final selected = t.id == controller.selectedTelescopeId;
                return ChoiceChip(
                  label: Text(t.name),
                  selected: selected,
                  onSelected: (_) => controller.selectTelescope(t.id),
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Text(
            activeTelescope.subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: CosmosColors.textSecondary,
            ),
          ),
          if (activeTelescope.center != null ||
              activeTelescope.yearStart != null) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: [
                if (activeTelescope.center != null)
                  JwstHexBadge(
                    label: 'Centro: ${activeTelescope.center}',
                    icon: Icons.apartment_rounded,
                    color: CosmosColors.pulsarCyan,
                  ),
                if (activeTelescope.yearStart != null)
                  JwstHexBadge(
                    label: 'Desde ${activeTelescope.yearStart}',
                    icon: Icons.filter_alt_outlined,
                    color: CosmosColors.jwstGold,
                  ),
              ],
            ),
          ],
          if (activeTelescope.topics.isNotEmpty) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 34,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: activeTelescope.topics.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final topic = activeTelescope.topics[idx];
                  final selected = idx == controller.selectedTopicIndex;
                  return ChoiceChip(
                    label: Text(
                      topic.label,
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    visualDensity: VisualDensity.compact,
                    selected: selected,
                    onSelected: (_) => controller.selectTelescopeTopic(idx),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 10),
          if (controller.loadingTelescopeGallery && telescopePhotos.isEmpty)
            const SizedBox(
              height: 165,
              child: Center(
                child: CircularProgressIndicator(color: CosmosColors.jwstGold),
              ),
            )
          else if (controller.activeTelescopeError != null &&
              telescopePhotos.isEmpty)
            CosmosGlassCard(
              borderColor: CosmosColors.redGiantRose.withValues(alpha: 0.55),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.activeTelescopeError!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: CosmosColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => controller.retryActiveTelescopeGallery(),
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('Reintentar'),
                  ),
                ],
              ),
            )
          else if (telescopePhotos.isEmpty)
            const CosmosGlassCard(
              child: Text(
                'No encontramos fotos con ese filtro en este momento. Probá otro tema o verificá tu conexión.',
                style: TextStyle(
                  fontSize: 12,
                  color: CosmosColors.textSecondary,
                ),
              ),
            )
          else
            SizedBox(
              height: 185,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: telescopePhotos.length +
                    (controller.canLoadMoreTelescopePhotos ? 1 : 0),
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, idx) {
                  if (idx == telescopePhotos.length) {
                    return GestureDetector(
                      onTap: controller.loadingMoreTelescopePhotos
                          ? null
                          : () => controller.loadMoreTelescopePhotos(),
                      child: Container(
                        width: 140,
                        decoration: BoxDecoration(
                          color: CosmosColors.observatorySurface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: CosmosColors.jwstGold.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Center(
                          child: controller.loadingMoreTelescopePhotos
                              ? const CircularProgressIndicator(
                                  color: CosmosColors.jwstGold,
                                )
                              : const Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.add_photo_alternate_outlined,
                                      color: CosmosColors.jwstGold,
                                      size: 28,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Cargar más\nfotos +',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: CosmosColors.jwstGold,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    );
                  }
                  final item = telescopePhotos[idx];
                  final dateLabel = item.dateCreated.isNotEmpty
                      ? PhysicsCalculator.formatIsoDateEs(item.dateCreated)
                      : 'Archivo NASA';
                  return GestureDetector(
                    onTap: () => ImageZoomViewer.open(
                      context,
                      title: item.title,
                      imageUrl: item.imageUrl,
                      credit: 'Capturada: $dateLabel • ${item.center} / NASA',
                      description: item.description,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: SizedBox(
                        width: 240,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CachedNetworkImage(
                              imageUrl: item.imageUrl,
                              fit: BoxFit.cover,
                            ),
                            Positioned(
                              top: 8,
                              left: 8,
                              child: JwstHexBadge(
                                label: dateLabel,
                                icon: Icons.calendar_today_rounded,
                                color: CosmosColors.jwstGold,
                              ),
                            ),
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withValues(alpha: 0.85),
                                    ],
                                  ),
                                ),
                                child: Text(
                                  item.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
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
            ),
          const SizedBox(height: 20),

          // Birthday / Historical APOD Feature
          CosmosGlassCard(
            borderColor: CosmosColors.jwstGold.withValues(alpha: 0.5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'MÁQUINA DEL TIEMPO NASA (APOD)',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: CosmosColors.jwstGold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  '¿Qué vio el universo el día que naciste?',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Elegí cualquier fecha desde 1995 y descubrí la foto astronómica oficial de ese día.',
                  style: TextStyle(
                    fontSize: 12,
                    color: CosmosColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: controller.loadingBirthdayApod
                        ? null
                        : () => _pickBirthday(context),
                    icon: const Icon(Icons.cake_outlined, size: 17),
                    label: Text(
                      controller.loadingBirthdayApod
                          ? 'Buscando en archivos NASA...'
                          : 'Elegir fecha',
                    ),
                  ),
                ),
                if (controller.birthdayApodError != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    controller.birthdayApodError!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: CosmosColors.redGiantRose,
                    ),
                  ),
                ],
                if (bdayApod != null) ...[
                  const SizedBox(height: 12),
                  CosmicImageBanner(
                    imageUrl: bdayApod.imageUrl,
                    height: 165,
                    badgeText: PhysicsCalculator.formatIsoDateEs(bdayApod.date),
                    onTap: () => ImageZoomViewer.open(
                      context,
                      title: bdayApod.title,
                      imageUrl: bdayApod.imageUrl,
                      credit: bdayApod.credit,
                      description: bdayApod.explanation,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    bdayApod.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    bdayApod.credit,
                    style: const TextStyle(
                      fontSize: 11,
                      color: CosmosColors.jwstGold,
                    ),
                  ),
                  if (bdayApod.explanation.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      bdayApod.explanation,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: CosmosColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Live Earth from DSCOVR EPIC
          if (epicEarth != null) ...[
            const Text(
              'LA TIERRA EN VIVO (NASA EPIC • 1.5M KM)',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: CosmosColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            CosmosGlassCard(
              padding: EdgeInsets.zero,
              onTap: () => ImageZoomViewer.open(
                context,
                title: 'Planeta Tierra (${epicEarth.date})',
                imageUrl: epicEarth.imageUrl,
                credit: 'NASA DSCOVR / EPIC Camera',
                description: epicEarth.caption,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CosmicImageBanner(
                    imageUrl: epicEarth.imageUrl,
                    height: 185,
                    badgeText: 'EPIC • ${epicEarth.date}',
                    accentColor: CosmosColors.pulsarCyan,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      epicEarth.caption,
                      style: const TextStyle(
                        fontSize: 13,
                        color: CosmosColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Hero Card: NASA APOD (when available)
          if (apod != null) ...[
            const Text(
              'IMAGEN ASTRONÓMICA DEL DÍA (NASA APOD)',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: CosmosColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            CosmosGlassCard(
              padding: EdgeInsets.zero,
              onTap: () => ImageZoomViewer.open(
                context,
                title: apod.title,
                imageUrl: apod.imageUrl,
                credit: apod.credit,
                description: apod.explanation,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CosmicImageBanner(
                    imageUrl: apod.imageUrl,
                    height: 185,
                    badgeText: 'APOD • ${apod.date}',
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          apod.title,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          apod.credit,
                          style: const TextStyle(
                            fontSize: 11,
                            color: CosmosColors.jwstGold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Daily What-If Capsule with real NASA image
          const Text(
            '¿QUÉ PASARÍA SI...?',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: CosmosColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          CosmosGlassCard(
            borderColor: CosmosColors.pulsarCyan.withValues(alpha: 0.45),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CosmicDetailScreen(
                  controller: controller,
                  object: featured,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CosmicImageBanner(
                  imageUrl: controller.imageUrlForObject(featured.id),
                  height: 135,
                  badgeText: featured.imageBadge,
                  accentColor: CosmosColors.pulsarCyan,
                ),
                const SizedBox(height: 12),
                Text(
                  featured.name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: CosmosColors.pulsarCyan,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  featured.whatIfStory,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: CosmosColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'Abrir ficha y mini-quiz →',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: CosmosColors.jwstGold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
