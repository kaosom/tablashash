import 'package:flutter/material.dart';
import '../models/hash_method.dart';

class MethodSelector extends StatelessWidget {
  final HashMethod selectedMethod;
  final Function(HashMethod) onMethodChanged;

  const MethodSelector({
    super.key,
    required this.selectedMethod,
    required this.onMethodChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Método actual',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Theme.of(context).colorScheme.outline),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: HashMethod.values.map((method) {
              return _buildMethodOption(context, method);
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildMethodOption(BuildContext context, HashMethod method) {
    final isSelected = selectedMethod == method;
    final colors = _getMethodColors(method);
    
    return InkWell(
      onTap: () => onMethodChanged(method),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? colors['background'] : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              _getMethodIcon(method),
              size: 20,
              color: isSelected ? colors['icon'] : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method.shortName,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected ? colors['text'] : Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    method.description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle_outline,
                size: 20,
                color: colors['icon'],
              ),
          ],
        ),
      ),
    );
  }

  Map<String, Color> _getMethodColors(HashMethod method) {
    switch (method) {
      case HashMethod.asciiSumLinearProbing:
        return {
          'background': const Color(0xFFE3F2FD),
          'icon': const Color(0xFF1976D2),
          'text': const Color(0xFF0D47A1),
        };
      case HashMethod.asciiSumChaining:
        return {
          'background': const Color(0xFFE8F5E8),
          'icon': const Color(0xFF388E3C),
          'text': const Color(0xFF1B5E20),
        };
      case HashMethod.positionWeightedLinearProbing:
        return {
          'background': const Color(0xFFFFF3E0),
          'icon': const Color(0xFFF57C00),
          'text': const Color(0xFFE65100),
        };
      case HashMethod.positionWeightedChaining:
        return {
          'background': const Color(0xFFF3E5F5),
          'icon': const Color(0xFF7B1FA2),
          'text': const Color(0xFF4A148C),
        };
    }
  }

  IconData _getMethodIcon(HashMethod method) {
    switch (method) {
      case HashMethod.asciiSumLinearProbing:
        return Icons.calculate_outlined;
      case HashMethod.asciiSumChaining:
        return Icons.link_outlined;
      case HashMethod.positionWeightedLinearProbing:
        return Icons.trending_up_outlined;
      case HashMethod.positionWeightedChaining:
        return Icons.account_tree_outlined;
    }
  }
}
