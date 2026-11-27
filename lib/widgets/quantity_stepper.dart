import 'package:flutter/material.dart';

class QuantityStepper extends StatelessWidget {
  final int quantity;

  /// Pass null to disable the "-" button (e.g. when quantity is 1).
  final VoidCallback? onDecrement;
  final VoidCallback onIncrement;

  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.outlined(
          onPressed: onDecrement,
          visualDensity: VisualDensity.compact,
          tooltip: 'Decrease quantity',
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 36,
          child: Text('$quantity',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        IconButton.filledTonal(
          onPressed: onIncrement,
          visualDensity: VisualDensity.compact,
          tooltip: 'Increase quantity',
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
