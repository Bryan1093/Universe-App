import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../application/cosmos_controller.dart';
import '../../domain/engine/physics_calculator.dart';
import '../theme/cosmos_colors.dart';
import '../widgets/cosmos_glass_card.dart';

enum _SimMode { scale, weight, travel }

class SimulatorScreen extends StatefulWidget {
  const SimulatorScreen({
    super.key,
    required this.controller,
  });

  final CosmosController controller;

  @override
  State<SimulatorScreen> createState() => _SimulatorScreenState();
}

class _SimulatorScreenState extends State<SimulatorScreen> {
  _SimMode _mode = _SimMode.scale;
  int _scaleStep = 1; // 0..4
  double _earthWeightKg = 70;
  int _selectedDestIndex = 0;
  int _selectedSpeedIndex = 1;

  static const _scaleBodies = [
    (
      id: 'sim_earth',
      name: 'Tierra',
      radiusInEarths: 1.0,
      color: CosmosColors.pulsarCyan,
    ),
    (
      id: 'sim_jupiter',
      name: 'Júpiter',
      radiusInEarths: 11.2,
      color: CosmosColors.supernovaAmber,
    ),
    (
      id: 'sim_sun',
      name: 'El Sol',
      radiusInEarths: 109.0,
      color: CosmosColors.jwstGold,
    ),
    (
      id: 'sim_betelgeuse',
      name: 'Betelgeuse',
      radiusInEarths: 83000.0,
      color: CosmosColors.redGiantRose,
    ),
    (
      id: 'sim_ton618',
      name: 'TON 618',
      radiusInEarths: 30000000.0,
      color: CosmosColors.jwstGold,
    ),
  ];

  static const _gravityTargets = [
    (name: 'La Luna', g: 0.165),
    (name: 'Marte', g: 0.38),
    (name: 'Júpiter', g: 2.53),
    (name: '55 Cancri e', g: 2.25),
    (name: 'Púlsar PSR J1748', g: 200000000000.0),
  ];

  static const _speeds = [
    (name: 'Avión comercial (900 km/h)', kmh: 900.0),
    (name: 'Cohete Starship (28 mil km/h)', kmh: 28000.0),
    (name: 'Sonda Parker (692 mil km/h)', kmh: 692000.0),
    (name: 'Velocidad de la Luz', kmh: 1079252848.8),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        const Text(
          'Experimentos físicos interactivos con datos reales del universo:',
          style: TextStyle(fontSize: 12, color: CosmosColors.textSecondary),
        ),
        const SizedBox(height: 10),
        SegmentedButton<_SimMode>(
          segments: const [
            ButtonSegment(value: _SimMode.scale, label: Text('Escala')),
            ButtonSegment(value: _SimMode.weight, label: Text('Tu Peso')),
            ButtonSegment(value: _SimMode.travel, label: Text('Viaje')),
          ],
          selected: {_mode},
          onSelectionChanged: (v) => setState(() => _mode = v.first),
          showSelectedIcon: false,
        ),
        const SizedBox(height: 16),
        if (_mode == _SimMode.scale) _buildScaleSim(),
        if (_mode == _SimMode.weight) _buildWeightSim(),
        if (_mode == _SimMode.travel) _buildTravelSim(),
      ],
    );
  }

  Widget _buildScaleSim() {
    final target = _scaleBodies[_scaleStep];
    final earthUrl = widget.controller.imageUrlForObject('sim_earth');
    final targetUrl = widget.controller.imageUrlForObject(target.id);
    final volumeEarths = pow(target.radiusInEarths, 3).toDouble();

    return CosmosGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ESCALA CÓSMICA',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
              color: CosmosColors.jwstGold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tierra vs ${target.name}',
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 186,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final targetDia =
                    min(constraints.maxWidth * 0.44, 152.0);
                final ratio = 1.0 / target.radiusInEarths;
                final earthDia = (targetDia * ratio).clamp(12.0, targetDia);

                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _PlanetSphere(
                          diameter: earthDia,
                          imageUrl: earthUrl,
                          fallbackColor: CosmosColors.pulsarCyan,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Tierra',
                          style: TextStyle(
                            fontSize: 12,
                            color: CosmosColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _PlanetSphere(
                          diameter: targetDia,
                          imageUrl: targetUrl,
                          fallbackColor: target.color,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          target.name,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: target.color,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Text(
            target.radiusInEarths <= 1
                ? 'Nuestro planeta hogar: 12,742 km de diámetro.'
                : 'Caben ~${PhysicsCalculator.formatLargeNumber(volumeEarths)} Tierras dentro de ${target.name} (radio ${PhysicsCalculator.formatLargeNumber(target.radiusInEarths)}× mayor).',
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: CosmosColors.textPrimary,
            ),
          ),
          Slider(
            value: _scaleStep.toDouble(),
            min: 0,
            max: (_scaleBodies.length - 1).toDouble(),
            divisions: _scaleBodies.length - 1,
            label: target.name,
            onChanged: (v) => setState(() => _scaleStep = v.round()),
          ),
        ],
      ),
    );
  }

  Widget _buildWeightSim() {
    return CosmosGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TU PESO EN EL UNIVERSO',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
              color: CosmosColors.pulsarCyan,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Peso en la Tierra: ${_earthWeightKg.toStringAsFixed(0)} kg',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          Slider(
            value: _earthWeightKg,
            min: 30,
            max: 150,
            divisions: 24,
            onChanged: (v) => setState(() => _earthWeightKg = v),
          ),
          const SizedBox(height: 8),
          ..._gravityTargets.map((t) {
            final w = PhysicsCalculator.weightOnObject(_earthWeightKg, t.g);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(t.name, style: const TextStyle(fontSize: 14)),
                  Text(
                    '${PhysicsCalculator.formatLargeNumber(w)} kg',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: CosmosColors.jwstGold,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTravelSim() {
    final objs = widget.controller.objects;
    final dest = objs[_selectedDestIndex.clamp(0, objs.length - 1)];
    final speed = _speeds[_selectedSpeedIndex];
    final years = PhysicsCalculator.travelTimeYears(
      dest.distanceLightYears,
      speed.kmh,
    );

    return CosmosGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CALCULADORA DE VIAJE INTERESTELAR',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
              color: CosmosColors.habitableEmerald,
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _selectedDestIndex,
            dropdownColor: CosmosColors.observatorySurface,
            decoration: const InputDecoration(labelText: 'Destino cósmico'),
            items: List.generate(
              objs.length,
              (i) => DropdownMenuItem(value: i, child: Text(objs[i].name)),
            ),
            onChanged: (v) {
              if (v != null) setState(() => _selectedDestIndex = v);
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _selectedSpeedIndex,
            dropdownColor: CosmosColors.observatorySurface,
            decoration: const InputDecoration(labelText: 'Velocidad de tu nave'),
            items: List.generate(
              _speeds.length,
              (i) => DropdownMenuItem(
                value: i,
                child: Text(_speeds[i].name),
              ),
            ),
            onChanged: (v) {
              if (v != null) setState(() => _selectedSpeedIndex = v);
            },
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: CosmosColors.deepVoid,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: CosmosColors.habitableEmerald.withValues(alpha: 0.45),
              ),
            ),
            child: Column(
              children: [
                const Text(
                  'TIEMPO ESTIMADO DE LLEGADA',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: CosmosColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  PhysicsCalculator.formatDurationYears(years),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: CosmosColors.habitableEmerald,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanetSphere extends StatelessWidget {
  const _PlanetSphere({
    required this.diameter,
    required this.imageUrl,
    required this.fallbackColor,
  });

  final double diameter;
  final String? imageUrl;
  final Color fallbackColor;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: [
            fallbackColor,
            fallbackColor.withValues(alpha: 0.45),
            Colors.black,
          ],
        ),
      ),
    );

    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: fallbackColor.withValues(alpha: 0.28),
            blurRadius: 18,
          ),
        ],
      ),
      child: ClipOval(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (imageUrl != null && imageUrl!.isNotEmpty)
              CachedNetworkImage(
                imageUrl: imageUrl!,
                fit: BoxFit.cover,
                placeholder: (_, _) => fallback,
                errorWidget: (_, _, _) => fallback,
              )
            else
              fallback,
            // Spherical 3D shadow overlay
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-0.4, -0.4),
                  radius: 1.05,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.55),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
