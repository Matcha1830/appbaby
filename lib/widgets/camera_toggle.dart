import 'package:flutter/material.dart';

class CameraToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  const CameraToggle({
    super.key,
    required this.value,
    required this.onChanged,
    this.label = 'Camera',
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('$label: ', style: const TextStyle(fontSize: 18)),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: Colors.green,
        ),
        Text(value ? 'ON' : 'OFF', style: const TextStyle(fontSize: 18)),
      ],
    );
  }
}