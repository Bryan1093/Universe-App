import 'package:flutter/material.dart';

import '../../application/cosmos_controller.dart';
import '../../domain/engine/physics_calculator.dart';
import '../theme/cosmos_colors.dart';
import '../widgets/cosmos_glass_card.dart';
import '../widgets/jwst_hex_badge.dart';

enum _RadarTab { asteroids, solar, earth, exoplanets }

class LiveRadarScreen extends StatefulWidget {
  const LiveRadarScreen({
    super.key,
    required this.controller,
  });

  final CosmosController controller;

  @override
  State<LiveRadarScreen> createState() => _LiveRadarScreenState();
}

class _LiveRadarScreenState extends State<LiveRadarScreen> {
  _RadarTab _tab = _RadarTab.asteroids;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.controller.loadRadarData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;

    return RefreshIndicator(
      color: CosmosColors.jwstGold,
      onRefresh: () => ctrl.loadRadarData(force: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'TELEMETRÍA NASA EN TIEMPO REAL',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                    color: CosmosColors.jwstGold,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Actualizar radar',
                onPressed: ctrl.loadingRadar
                    ? null
                    : () => ctrl.loadRadarData(force: true),
                icon: const Icon(Icons.refresh_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<_RadarTab>(
              segments: const [
                ButtonSegment(
                  value: _RadarTab.asteroids,
                  label: Text('Asteroides'),
                ),
                ButtonSegment(
                  value: _RadarTab.solar,
                  label: Text('Sol'),
                ),
                ButtonSegment(
                  value: _RadarTab.earth,
                  label: Text('Tierra'),
                ),
                ButtonSegment(
                  value: _RadarTab.exoplanets,
                  label: Text('Exoplanetas'),
                ),
              ],
              selected: {_tab},
              onSelectionChanged: (v) => setState(() => _tab = v.first),
              showSelectedIcon: false,
            ),
          ),
          const SizedBox(height: 14),
          if (ctrl.loadingRadar)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: CircularProgressIndicator(color: CosmosColors.jwstGold),
              ),
            )
          else ...[
            if (_tab == _RadarTab.asteroids) _buildAsteroids(ctrl),
            if (_tab == _RadarTab.solar) _buildSolar(ctrl),
            if (_tab == _RadarTab.earth) _buildEarthEvents(ctrl),
            if (_tab == _RadarTab.exoplanets) _buildExoplanets(ctrl),
          ],
        ],
      ),
    );
  }

  Widget _buildAsteroids(CosmosController ctrl) {
    if (ctrl.asteroidsError != null) {
      return _errorCard(ctrl.asteroidsError!, () => ctrl.loadRadarData(force: true));
    }
    final items = ctrl.todayAsteroids;
    if (items.isEmpty) {
      return _emptyCard(
        'No se registraron asteroides cercanos para hoy (NASA NeoWs).',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${items.length} asteroides pasan cerca de la Tierra hoy (NASA NeoWs):',
          style: const TextStyle(fontSize: 12, color: CosmosColors.textSecondary),
        ),
        const SizedBox(height: 10),
        ...items.map((a) {
          final hasDiameter =
              a.diameterMinMeters != null && a.diameterMaxMeters != null;
          final diameterLabel = hasDiameter
              ? 'Diámetro ~${((a.diameterMinMeters! + a.diameterMaxMeters!) * 0.5).toStringAsFixed(0)} m'
              : 'Diámetro: Sin dato';
          final velocityLabel = a.velocityKmPerHour != null
              ? '${PhysicsCalculator.formatLargeNumber(a.velocityKmPerHour!)} km/h'
              : 'Velocidad: Sin dato';
          final distanceLabel = a.missDistanceKm != null
              ? 'A ${PhysicsCalculator.formatLargeNumber(a.missDistanceKm!)} km'
              : 'Distancia: Sin dato';
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: CosmosGlassCard(
              borderColor: a.isPotentiallyHazardous
                  ? CosmosColors.redGiantRose.withValues(alpha: 0.6)
                  : CosmosColors.border,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          a.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      JwstHexBadge(
                        label: a.isPotentiallyHazardous
                            ? 'Potencialmente peligroso'
                            : 'Paso seguro',
                        color: a.isPotentiallyHazardous
                            ? CosmosColors.redGiantRose
                            : CosmosColors.habitableEmerald,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      JwstHexBadge(
                        label: diameterLabel,
                        color: CosmosColors.pulsarCyan,
                      ),
                      JwstHexBadge(
                        label: velocityLabel,
                        color: CosmosColors.jwstGold,
                      ),
                      JwstHexBadge(
                        label: distanceLabel,
                        color: CosmosColors.textSecondary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSolar(CosmosController ctrl) {
    if (ctrl.solarFlaresError != null) {
      return _errorCard(ctrl.solarFlaresError!, () => ctrl.loadRadarData(force: true));
    }
    final flares = ctrl.solarFlares;
    if (flares.isEmpty) {
      return _emptyCard(
        'No se registraron llamaradas solares recientes o no hay conexión (NASA DONKI).',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Últimas llamaradas solares detectadas (NASA DONKI):',
          style: TextStyle(fontSize: 12, color: CosmosColors.textSecondary),
        ),
        const SizedBox(height: 10),
        ...flares.map((f) {
          final isStrong = f.classType.startsWith('X') || f.classType.startsWith('M');
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: CosmosGlassCard(
              borderColor: isStrong
                  ? CosmosColors.supernovaAmber.withValues(alpha: 0.6)
                  : CosmosColors.border,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: (isStrong
                              ? CosmosColors.supernovaAmber
                              : CosmosColors.pulsarCyan)
                          .withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      f.classType,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: isStrong
                            ? CosmosColors.supernovaAmber
                            : CosmosColors.pulsarCyan,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          f.beginTime.isNotEmpty
                              ? PhysicsCalculator.formatIsoDateEs(f.beginTime)
                              : 'Reciente',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          f.classType.startsWith('X')
                              ? 'Clase X (Extrema): puede generar auroras intensas y cortes de radio.'
                              : (f.classType.startsWith('M')
                                  ? 'Clase M (Moderada): posible actividad de auroras en polos.'
                                  : 'Clase C (Leve): actividad solar normal sin riesgo.'),
                          style: const TextStyle(
                            fontSize: 12,
                            color: CosmosColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildEarthEvents(CosmosController ctrl) {
    if (ctrl.naturalEventsError != null) {
      return _errorCard(
        ctrl.naturalEventsError!,
        () => ctrl.loadRadarData(force: true),
      );
    }
    final events = ctrl.naturalEvents;
    if (events.isEmpty) {
      return _emptyCard(
        'Conectate a internet para ver volcanes, tormentas e incendios activos detectados por satélites NASA (EONET).',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Eventos naturales activos en la Tierra observados desde el espacio (NASA EONET):',
          style: TextStyle(fontSize: 12, color: CosmosColors.textSecondary),
        ),
        const SizedBox(height: 10),
        ...events.map(
          (e) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: CosmosGlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      JwstHexBadge(
                        label: e.category,
                        color: CosmosColors.habitableEmerald,
                      ),
                      if (e.dateIso.isNotEmpty)
                        Text(
                          PhysicsCalculator.formatIsoDateEs(e.dateIso),
                          style: const TextStyle(
                            fontSize: 11,
                            color: CosmosColors.textMuted,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    e.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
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

  Widget _buildExoplanets(CosmosController ctrl) {
    if (ctrl.exoplanetsError != null) {
      return _errorCard(
        ctrl.exoplanetsError!,
        () => ctrl.loadRadarData(force: true),
      );
    }
    final planets = ctrl.liveExoplanets;
    if (planets.isEmpty) {
      return _emptyCard(
        'No se encontraron exoplanetas recientes en el archivo NASA / Caltech.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Últimos exoplanetas confirmados oficialmente (NASA Exoplanet Archive):',
          style: TextStyle(fontSize: 12, color: CosmosColors.textSecondary),
        ),
        const SizedBox(height: 10),
        ...planets.map(
          (p) {
            final radiusText = p.radiusEarths != null
                ? '${p.radiusEarths!.toStringAsFixed(2)}× Tierra'
                : 'Sin dato';
            final distText = PhysicsCalculator.formatDistance(
              p.distanceLightYears,
            );
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CosmosGlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            p.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: CosmosColors.jwstGold,
                            ),
                          ),
                        ),
                        JwstHexBadge(
                          label: p.discoveryYear != null
                              ? '${p.discoveryYear}'
                              : 'Sin dato',
                          color: CosmosColors.pulsarCyan,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Estrella: ${p.hostStar} • Método: ${p.discoveryMethod}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: CosmosColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Radio: $radiusText • Distancia: $distText',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: CosmosColors.textPrimary,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _errorCard(String message, VoidCallback onRetry) {
    return CosmosGlassCard(
      borderColor: CosmosColors.redGiantRose.withValues(alpha: 0.55),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: CosmosColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _emptyCard(String text) {
    return CosmosGlassCard(
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          height: 1.4,
          color: CosmosColors.textSecondary,
        ),
      ),
    );
  }
}
