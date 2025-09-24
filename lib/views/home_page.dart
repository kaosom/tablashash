import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/hash_table_view_model.dart';
import '../models/hash_method.dart';
import '../widgets/table_view.dart';
import '../widgets/calculation_panel.dart';
import '../widgets/calculation_details_tile.dart';
import '../widgets/metrics_panel.dart';
import '../widgets/control_panel.dart';

class HomePage extends StatelessWidget {
  final HashMethod initialMethod;
  
  const HomePage({super.key, required this.initialMethod});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;
    if (isMobile) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Laboratorio de Tablas Hash'),
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Por favor de abrirlo en deskto',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
      );
    }

    return ChangeNotifierProvider(
      create: (context) => HashTableViewModel(initialMethod: initialMethod),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Laboratorio de Tablas Hash'),
          centerTitle: true,
          actions: [
            IconButton(
              onPressed: () {
                // Toggle theme mode
                // This would need to be implemented with a theme provider
              },
              icon: Icon(
                Theme.of(context).brightness == Brightness.dark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
              ),
              tooltip: 'Toggle theme',
            ),
          ],
        ),
        body: Consumer<HashTableViewModel>(
          builder: (context, viewModel, child) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isNarrow = constraints.maxWidth < 900;
                  if (isNarrow) {
                    return SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: 360,
                            child: TableView(
                              table: viewModel.table,
                              isAnimating: viewModel.isAnimating,
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            height: 200,
                            child: CalculationPanel(
                              calculation: viewModel.lastCalculation,
                            ),
                          ),
                          const SizedBox(height: 12),
                          CalculationDetailsTile(
                            calculation: viewModel.lastCalculation,
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 220,
                            child: MetricsPanel(
                              table: viewModel.table,
                              averageProbes: viewModel.averageProbes,
                              totalOperations: viewModel.totalOperations,
                            ),
                          ),
                          const SizedBox(height: 24),
                          ControlPanel(
                            keyInput: viewModel.keyInput,
                            valueInput: viewModel.valueInput,
                            tableSize: viewModel.table.size,
                            loadFactorThreshold: viewModel.table.loadFactorThreshold,
                            isAnimating: viewModel.isAnimating,
                            selectedOperation: viewModel.selectedOperation,
                            selectedMethod: viewModel.selectedMethod,
                            onKeyChanged: viewModel.setKeyInput,
                            onValueChanged: viewModel.setValueInput,
                            onTableSizeChanged: viewModel.setTableSize,
                            onLoadFactorThresholdChanged: (threshold) {},
                            onOperationChanged: viewModel.setSelectedOperation,
                            onMethodChanged: viewModel.setSelectedMethod,
                            onExecuteOperation: () => _executeOperation(viewModel),
                            onRehash: () => viewModel.rehash(),
                            onClear: viewModel.clearTable,
                            onResetMetrics: viewModel.resetMetrics,
                            onReplayExamples: () => _replayExamples(viewModel),
                            onGenerateRandomData: () => _generateRandomData(viewModel),
                          ),
                        ],
                      ),
                    );
                  }

                  return Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TableView(
                          table: viewModel.table,
                          isAnimating: viewModel.isAnimating,
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 1,
                        child: Column(
                          children: [
                            Expanded(
                              flex: 3,
                              child: CalculationPanel(
                                calculation: viewModel.lastCalculation,
                              ),
                            ),
                            const SizedBox(height: 12),
                            CalculationDetailsTile(
                              calculation: viewModel.lastCalculation,
                            ),
                            const SizedBox(height: 12),
                            Expanded(
                              flex: 2,
                              child: MetricsPanel(
                                table: viewModel.table,
                                averageProbes: viewModel.averageProbes,
                                totalOperations: viewModel.totalOperations,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 1,
                        child: ControlPanel(
                          keyInput: viewModel.keyInput,
                          valueInput: viewModel.valueInput,
                          tableSize: viewModel.table.size,
                          loadFactorThreshold: viewModel.table.loadFactorThreshold,
                          isAnimating: viewModel.isAnimating,
                          selectedOperation: viewModel.selectedOperation,
                          selectedMethod: viewModel.selectedMethod,
                          onKeyChanged: viewModel.setKeyInput,
                          onValueChanged: viewModel.setValueInput,
                          onTableSizeChanged: viewModel.setTableSize,
                          onLoadFactorThresholdChanged: (threshold) {},
                          onOperationChanged: viewModel.setSelectedOperation,
                          onMethodChanged: viewModel.setSelectedMethod,
                          onExecuteOperation: () => _executeOperation(viewModel),
                          onRehash: () => viewModel.rehash(),
                          onClear: viewModel.clearTable,
                          onResetMetrics: viewModel.resetMetrics,
                          onReplayExamples: () => _replayExamples(viewModel),
                          onGenerateRandomData: () => _generateRandomData(viewModel),
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  void _executeOperation(HashTableViewModel viewModel) {
    switch (viewModel.selectedOperation) {
      case OperationType.insert:
        viewModel.insert(viewModel.keyInput, viewModel.valueInput);
        break;
      case OperationType.search:
        viewModel.search(viewModel.keyInput);
        break;
      case OperationType.delete:
        viewModel.delete(viewModel.keyInput);
        break;
    }
  }

  void _replayExamples(HashTableViewModel viewModel) async {
    viewModel.setTableSize(10);
    viewModel.setSelectedMethod(HashMethod.asciiSumLinearProbing);

    await Future.delayed(const Duration(milliseconds: 500));

    await viewModel.insert('omar', '5529842106');
    await Future.delayed(const Duration(milliseconds: 1000));

    await viewModel.insert('ramo', '4400012345');
    await Future.delayed(const Duration(milliseconds: 1000));

    await viewModel.insert('arom', '3301951500');
    await Future.delayed(const Duration(milliseconds: 1000));

    viewModel.setSelectedMethod(HashMethod.positionWeightedLinearProbing);
    await Future.delayed(const Duration(milliseconds: 1000));

    viewModel.setSelectedMethod(HashMethod.positionWeightedChaining);
    await Future.delayed(const Duration(milliseconds: 1000));

    await viewModel.rehash();
  }

  void _generateRandomData(HashTableViewModel viewModel) async {
    // Limpiar la tabla primero
    viewModel.clearTable();
    
    // Generar datos aleatorios
    final randomData = [
      {'key': 'alex', 'value': '1234567890'},
      {'key': 'luis', 'value': '2345678901'},
      {'key': 'carlos', 'value': '3456789012'},
      {'key': 'maria', 'value': '4567890123'},
      {'key': 'ana', 'value': '5678901234'},
      {'key': 'jose', 'value': '6789012345'},
      {'key': 'pedro', 'value': '7890123456'},
      {'key': 'lucia', 'value': '8901234567'},
    ];

    // Insertar datos con animación
    for (final data in randomData) {
      await viewModel.insert(data['key']!, data['value']!);
      await Future.delayed(const Duration(milliseconds: 800));
    }
  }
}
