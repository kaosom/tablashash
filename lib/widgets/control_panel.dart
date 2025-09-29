import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/hash_method.dart';
import 'method_selector.dart';

enum OperationType { insert, search, delete }

class ControlPanel extends StatefulWidget {
  final String keyInput;
  final String valueInput;
  final int tableSize;
  final double loadFactorThreshold;
  final bool isAnimating;
  final OperationType selectedOperation;
  final HashMethod selectedMethod;
  final Function(String) onKeyChanged;
  final Function(String) onValueChanged;
  final Function(int) onTableSizeChanged;
  final Function(double) onLoadFactorThresholdChanged;
  final Function(OperationType) onOperationChanged;
  final Function(HashMethod) onMethodChanged;
  final VoidCallback onExecuteOperation;
  final VoidCallback onRehash;
  final VoidCallback onClear;
  final VoidCallback onResetMetrics;
  final VoidCallback onReplayExamples;
  final VoidCallback onGenerateRandomData;

  const ControlPanel({
    super.key,
    required this.keyInput,
    required this.valueInput,
    required this.tableSize,
    required this.loadFactorThreshold,
    required this.isAnimating,
    required this.selectedOperation,
    required this.selectedMethod,
    required this.onKeyChanged,
    required this.onValueChanged,
    required this.onTableSizeChanged,
    required this.onLoadFactorThresholdChanged,
    required this.onOperationChanged,
    required this.onMethodChanged,
    required this.onExecuteOperation,
    required this.onRehash,
    required this.onClear,
    required this.onResetMetrics,
    required this.onReplayExamples,
    required this.onGenerateRandomData,
  });

  @override
  State<ControlPanel> createState() => _ControlPanelState();
}

class _ControlPanelState extends State<ControlPanel> {
  late TextEditingController _keyController;
  late TextEditingController _valueController;

  @override
  void initState() {
    super.initState();
    _keyController = TextEditingController(text: widget.keyInput);
    _valueController = TextEditingController(text: widget.valueInput);
  }

  @override
  void didUpdateWidget(ControlPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.keyInput != widget.keyInput &&
        _keyController.text != widget.keyInput) {
      _keyController.text = widget.keyInput;
    }
    if (oldWidget.valueInput != widget.valueInput &&
        _valueController.text != widget.valueInput) {
      _valueController.text = widget.valueInput;
    }
  }

  @override
  void dispose() {
    _keyController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Controles',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 24),
            Flexible(
              fit: FlexFit.loose,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInputSection(context),
                    const SizedBox(height: 24),
                    _buildOperationSelector(context),
                    const SizedBox(height: 24),
                    MethodSelector(
                      selectedMethod: widget.selectedMethod,
                      onMethodChanged: widget.onMethodChanged,
                    ),
                    const SizedBox(height: 24),
                    _buildTableSizeSlider(context),
                    const SizedBox(height: 24),
                    _buildActionButtons(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Entrada de datos',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _keyController,
                maxLength: 10,
                onChanged: widget.onKeyChanged,
                decoration: const InputDecoration(
                  labelText: 'Clave',
                  hintText: 'ej: omar, ramo, arom',
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                  LengthLimitingTextInputFormatter(10),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextField(
                controller: _valueController,
                maxLength: 10,
                onChanged: widget.onValueChanged,
                decoration: const InputDecoration(
                  labelText: 'Valor',
                  hintText: 'ej: 5529842106',
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildExampleButtons(context),
      ],
    );
  }

  Widget _buildExampleButtons(BuildContext context) {
    final examples = [
      {'key': 'omar', 'value': '5529842106'},
      {'key': 'ramo', 'value': '4400012345'},
      {'key': 'arom', 'value': '3301951500'},
      {'key': 'mora', 'value': '1234567890'},
      {'key': 'test', 'value': '9999999999'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ejemplos rápidos',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: examples.map((example) {
            return ActionChip(
              onPressed: () {
                widget.onKeyChanged(example['key']!);
                widget.onValueChanged(example['value']!);
              },
              label: Text(
                '${example['key']} → ${example['value']}',
                style: Theme.of(context).textTheme.labelSmall,
              ),
              avatar: Icon(
                Icons.arrow_forward_ios,
                size: 12,
                color: Theme.of(context).colorScheme.primary,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildOperationSelector(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Operación',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Theme.of(context).colorScheme.outline),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              _buildOperationOption(
                context: context,
                title: 'Insertar',
                description: 'Agregar elemento',
                isSelected: widget.selectedOperation == OperationType.insert,
                onTap: () => widget.onOperationChanged(OperationType.insert),
                icon: Icons.add_outlined,
                color: const Color(0xFF10B981),
              ),
              _buildOperationOption(
                context: context,
                title: 'Buscar',
                description: 'Encontrar elemento',
                isSelected: widget.selectedOperation == OperationType.search,
                onTap: () => widget.onOperationChanged(OperationType.search),
                icon: Icons.search_outlined,
                color: const Color(0xFF0A84FF),
              ),
              _buildOperationOption(
                context: context,
                title: 'Eliminar',
                description: 'Quitar elemento',
                isSelected: widget.selectedOperation == OperationType.delete,
                onTap: () => widget.onOperationChanged(OperationType.delete),
                icon: Icons.delete_outline,
                color: const Color(0xFFEF4444),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: widget.isAnimating ? null : widget.onExecuteOperation,
            icon: Icon(_getOperationIcon(widget.selectedOperation)),
            label: Text(
              'Ejecutar ${_getOperationName(widget.selectedOperation)}',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _getOperationColor(widget.selectedOperation),
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOperationOption({
    required BuildContext context,
    required String title,
    required String description,
    required bool isSelected,
    required VoidCallback onTap,
    required IconData icon,
    required Color color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected
                  ? color
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: isSelected
                          ? color
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle_outline, size: 20, color: color),
          ],
        ),
      ),
    );
  }

  IconData _getOperationIcon(OperationType operation) {
    switch (operation) {
      case OperationType.insert:
        return Icons.add_outlined;
      case OperationType.search:
        return Icons.search_outlined;
      case OperationType.delete:
        return Icons.delete_outline;
    }
  }

  String _getOperationName(OperationType operation) {
    switch (operation) {
      case OperationType.insert:
        return 'Inserción';
      case OperationType.search:
        return 'Búsqueda';
      case OperationType.delete:
        return 'Eliminación';
    }
  }

  Color _getOperationColor(OperationType operation) {
    switch (operation) {
      case OperationType.insert:
        return const Color(0xFF10B981);
      case OperationType.search:
        return const Color(0xFF0A84FF);
      case OperationType.delete:
        return const Color(0xFFEF4444);
    }
  }

  Widget _buildTableSizeSlider(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Tamaño de tabla',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${widget.tableSize}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Slider(
          value: widget.tableSize.toDouble(),
          min: 5,
          max: 50,
          divisions: 45,
          onChanged: (value) => widget.onTableSizeChanged(value.round()),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Acciones',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth > 350) {
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: widget.isAnimating
                              ? null
                              : widget.onRehash,
                          icon: const Icon(Icons.refresh_outlined),
                          label: const Text('Rehash'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: widget.isAnimating ? null : widget.onClear,
                          icon: const Icon(Icons.clear_outlined),
                          label: const Text('Limpiar'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: widget.isAnimating
                              ? null
                              : widget.onResetMetrics,
                          icon: const Icon(Icons.analytics_outlined),
                          label: const Text('Reset métricas'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: widget.isAnimating
                              ? null
                              : widget.onGenerateRandomData,
                          icon: const Icon(Icons.shuffle_outlined),
                          label: const Text('Datos aleatorios'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: widget.isAnimating
                          ? null
                          : widget.onReplayExamples,
                      icon: const Icon(Icons.play_arrow_outlined),
                      label: const Text('Ejemplos demo'),
                    ),
                  ),
                ],
              );
            } else {
              return Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: widget.isAnimating ? null : widget.onRehash,
                      icon: const Icon(Icons.refresh_outlined),
                      label: const Text('Rehash'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: widget.isAnimating ? null : widget.onClear,
                      icon: const Icon(Icons.clear_outlined),
                      label: const Text('Clear'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: widget.isAnimating
                          ? null
                          : widget.onResetMetrics,
                      icon: const Icon(Icons.analytics_outlined),
                      label: const Text('Reset Metrics'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: widget.isAnimating
                          ? null
                          : widget.onGenerateRandomData,
                      icon: const Icon(Icons.shuffle_outlined),
                      label: const Text('Random Data'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: widget.isAnimating
                          ? null
                          : widget.onReplayExamples,
                      icon: const Icon(Icons.play_arrow_outlined),
                      label: const Text('Ejemplos demo'),
                    ),
                  ),
                ],
              );
            }
          },
        ),
      ],
    );
  }
}
