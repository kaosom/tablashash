import 'package:flutter/material.dart';
import '../models/hash_calculation.dart';
import '../models/operation_details.dart';

class CalculationDetailsTile extends StatelessWidget {
  final HashCalculation? calculation;
  final OperationDetails? operationDetails;

  const CalculationDetailsTile({
    super.key,
    required this.calculation,
    this.operationDetails,
  });

  @override
  Widget build(BuildContext context) {
    if (calculation == null) {
      return const SizedBox.shrink();
    }

    return Card(
      child: ExpansionTile(
        title: Row(
          children: [
            Icon(
              Icons.visibility_outlined,
              color: Theme.of(context).colorScheme.primary,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'Proceso detallado',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        subtitle: Text(
          operationDetails != null && operationDetails!.collisionSteps.isNotEmpty
              ? 'Ver paso a paso el cálculo y resolución de colisiones'
              : 'Ver paso a paso cómo se calculó el índice',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 400),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                _buildStepCard(
                  context,
                  stepNumber: 1,
                  title: 'Clave de entrada',
                  content: Text(
                    '"${calculation!.key}"',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  icon: Icons.key_outlined,
                  color: const Color(0xFF0A84FF),
                ),
                const SizedBox(height: 8),
                _buildStepCard(
                  context,
                  stepNumber: 2,
                  title: 'Valores ASCII',
                  content: _buildAsciiValues(context),
                  icon: Icons.numbers_outlined,
                  color: const Color(0xFF10B981),
                ),
                const SizedBox(height: 8),
                _buildStepCard(
                  context,
                  stepNumber: 3,
                  title: 'Cálculo de suma',
                  content: _buildSumCalculation(context),
                  icon: Icons.add_outlined,
                  color: const Color(0xFFF59E0B),
                ),
                const SizedBox(height: 8),
                _buildStepCard(
                  context,
                  stepNumber: 4,
                  title: 'Módulo y resultado',
                  content: _buildModuloCalculation(context),
                  icon: Icons.calculate_outlined,
                  color: const Color(0xFF8B5CF6),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFF10B981).withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        color: const Color(0xFF10B981),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Índice final: ',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: const Color(0xFF10B981),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${calculation!.index}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: const Color(0xFF10B981),
                          fontWeight: FontWeight.w700,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
                if (operationDetails != null && operationDetails!.collisionSteps.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _buildCollisionDetails(context),
                ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepCard(
    BuildContext context, {
    required int stepNumber,
    required String title,
    required Widget content,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                '$stepNumber',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      icon,
                      size: 14,
                      color: color,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                content,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAsciiValues(BuildContext context) {
    if (calculation!.hashFunction.name == 'asciiSum') {
      return Wrap(
        spacing: 4,
        runSpacing: 2,
        children: calculation!.key.split('').asMap().entries.map((entry) {
          final char = entry.value;
          final ascii = char.codeUnitAt(0);
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceVariant,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '$char=$ascii',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
                fontWeight: FontWeight.w500,
                fontSize: 10,
              ),
            ),
          );
        }).toList(),
      );
    } else {
      return Wrap(
        spacing: 4,
        runSpacing: 2,
        children: calculation!.key.split('').asMap().entries.map((entry) {
          final char = entry.value;
          final weight = calculation!.positionWeights![entry.key];
          final weighted = calculation!.weightedValues![entry.key];
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceVariant,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '$char×$weight=$weighted',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
                fontWeight: FontWeight.w500,
                fontSize: 10,
              ),
            ),
          );
        }).toList(),
      );
    }
  }

  Widget _buildSumCalculation(BuildContext context) {
    if (calculation!.hashFunction.name == 'asciiSum') {
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          '${calculation!.asciiValues.join('+')}=${calculation!.sum}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontFamily: 'monospace',
            fontWeight: FontWeight.w600,
            fontSize: 11,
          ),
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          '${calculation!.weightedValues!.join('+')}=${calculation!.sum}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontFamily: 'monospace',
            fontWeight: FontWeight.w600,
            fontSize: 11,
          ),
        ),
      );
    }
  }

  Widget _buildModuloCalculation(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '${calculation!.sum} mod T = ${calculation!.index}',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontFamily: 'monospace',
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _buildCollisionDetails(BuildContext context) {
    if (operationDetails == null || operationDetails!.collisionSteps.isEmpty) {
      return const SizedBox.shrink();
    }

    final hasCollisions = operationDetails!.collisionSteps.any((step) => step.isCollision);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              hasCollisions ? Icons.warning_outlined : Icons.check_circle_outline,
              color: hasCollisions ? const Color(0xFFF59E0B) : const Color(0xFF10B981),
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              hasCollisions ? 'Resolución de colisiones' : 'Proceso de inserción',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: hasCollisions ? const Color(0xFFF59E0B) : const Color(0xFF10B981),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (hasCollisions) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: const Color(0xFFF59E0B).withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: const Color(0xFFF59E0B),
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Se detectaron colisiones. A continuación se muestra cómo se resolvieron paso a paso:',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFFF59E0B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        ...operationDetails!.collisionSteps.map((step) => _buildCollisionStep(context, step)),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: operationDetails!.success 
                ? const Color(0xFF10B981).withOpacity(0.1)
                : const Color(0xFFEF4444).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: operationDetails!.success 
                  ? const Color(0xFF10B981).withOpacity(0.3)
                  : const Color(0xFFEF4444).withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                operationDetails!.success ? Icons.check_circle_outline : Icons.error_outline,
                color: operationDetails!.success ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Resultado final: ',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: operationDetails!.success ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                operationDetails!.success ? 'Elemento ${operationDetails!.operation.toLowerCase()}do exitosamente' : 'Error en la operación',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: operationDetails!.success ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '${operationDetails!.totalSteps} pasos totales',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCollisionStep(BuildContext context, CollisionStep step) {
    final color = step.isCollision ? const Color(0xFFF59E0B) : const Color(0xFF10B981);
    final isCollision = step.isCollision;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                '${step.stepNumber}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _getActionIcon(step.action),
                      size: 16,
                      color: color,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      step.action,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Índice ${step.index}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                if (isCollision) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: const Color(0xFFF59E0B).withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      '⚠️ COLISIÓN DETECTADA',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFFF59E0B),
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  step.description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: isCollision ? FontWeight.w500 : FontWeight.normal,
                  ),
                ),
                if (step.existingKey != null) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Elemento existente: ${step.existingKey}: ${step.existingValue}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
                if (isCollision && step.action == 'COLISIÓN') ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A84FF).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '→ Probando siguiente índice: ${(step.index + 1) % 10}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF0A84FF),
                        fontWeight: FontWeight.w500,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getActionIcon(String action) {
    switch (action) {
      case 'INSERTAR':
        return Icons.add_circle_outline;
      case 'ACTUALIZAR':
        return Icons.edit_outlined;
      case 'REUTILIZAR':
        return Icons.recycling_outlined;
      case 'COLISIÓN':
        return Icons.warning_outlined;
      case 'VACÍO':
        return Icons.space_bar_outlined;
      case 'ENCONTRADO':
        return Icons.search_outlined;
      case 'TUMBA':
        return Icons.delete_outline;
      case 'DIFERENTE':
        return Icons.keyboard_arrow_right_outlined;
      case 'ELIMINAR':
        return Icons.delete_forever_outlined;
      case 'AGREGAR':
        return Icons.add_outlined;
      case 'NO_ENCONTRADO':
        return Icons.search_off_outlined;
      default:
        return Icons.help_outline;
    }
  }
}
