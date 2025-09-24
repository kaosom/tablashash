import 'package:flutter/material.dart';
import '../models/hash_table.dart';

class MetricsPanel extends StatelessWidget {
  final HashTable table;
  final double averageProbes;
  final int totalOperations;

  const MetricsPanel({
    super.key,
    required this.table,
    required this.averageProbes,
    required this.totalOperations,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Métricas',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMetricRow(context, 'Tamaño', '${table.size}'),
                    const SizedBox(height: 16),
                    _buildMetricRow(context, 'Elementos', '${table.itemCount}'),
                    const SizedBox(height: 16),
                    _buildMetricRow(context, 'Factor de carga', '${(table.loadFactor * 100).toStringAsFixed(1)}%'),
                    const SizedBox(height: 16),
                    _buildMetricRow(context, 'Cadena más larga', '${table.maxChainLength}'),
                    const SizedBox(height: 16),
                    _buildMetricRow(context, 'Operaciones', '$totalOperations'),
                    const SizedBox(height: 16),
                    _buildMetricRow(context, 'Promedio de pasos', averageProbes.toStringAsFixed(2)),
                    const SizedBox(height: 20),
                    _buildLoadFactorIndicator(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricRow(BuildContext context, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadFactorIndicator(BuildContext context) {
    final loadFactor = table.loadFactor;
    Color color;
    String status;

    if (loadFactor < 0.5) {
      color = const Color(0xFF10B981);
      status = 'Óptimo';
    } else if (loadFactor < 0.7) {
      color = const Color(0xFFF59E0B);
      status = 'Bueno';
    } else if (loadFactor < 0.9) {
      color = const Color(0xFFEF4444);
      status = 'Alto';
    } else {
      color = const Color(0xFF8B5CF6);
      status = 'Crítico';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Estado de carga',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: loadFactor,
            backgroundColor: Theme.of(context).colorScheme.outline.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '0%',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                '${(loadFactor * 100).toStringAsFixed(1)}%',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
              Text(
                '100%',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
