import 'package:flutter/material.dart';

import '../../application/cosmos_controller.dart';
import 'simulator_screen.dart';
import 'sky_map_screen.dart';

enum _LabMode { simulator, sky }

class LabScreen extends StatefulWidget {
  const LabScreen({
    super.key,
    required this.controller,
  });

  final CosmosController controller;

  @override
  State<LabScreen> createState() => _LabScreenState();
}

class _LabScreenState extends State<LabScreen> {
  _LabMode _mode = _LabMode.simulator;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<_LabMode>(
              segments: const [
                ButtonSegment(
                  value: _LabMode.simulator,
                  icon: Icon(Icons.science_outlined, size: 16),
                  label: Text('Simulador'),
                ),
                ButtonSegment(
                  value: _LabMode.sky,
                  icon: Icon(Icons.nights_stay_outlined, size: 16),
                  label: Text('Cielo 360°'),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (v) => setState(() => _mode = v.first),
              showSelectedIcon: false,
            ),
          ),
        ),
        Expanded(
          child: _mode == _LabMode.simulator
              ? SimulatorScreen(controller: widget.controller)
              : SkyMapScreen(controller: widget.controller),
        ),
      ],
    );
  }
}
