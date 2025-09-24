import 'package:flutter/material.dart';
import '../models/hash_method.dart';
import 'home_page.dart';

class MethodSelectionPage extends StatelessWidget {
  const MethodSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;
    if (isMobile) {
      return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.background,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Por favor de abrirlo en desktop',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 40),
              // Header
              Column(
                children: [
                  Icon(
                    Icons.table_chart_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Laboratorio de Tablas Hash',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Selecciona el método que quieres usar',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              const SizedBox(height: 48),
              // Method selection
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'Métodos disponibles',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Expanded(
                      child: GridView.count(
                        crossAxisCount: 4,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.15,
                        children: HashMethod.values
                            .map((method) => _buildMethodCard(context, method))
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMethodCard(BuildContext context, HashMethod method) {
    final colors = _getMethodColors(method);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors['border']!, width: 2),
      ),
      child: InkWell(
        onTap: () => _navigateToHome(context, method),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colors['background']!,
                colors['background']!.withOpacity(0.8),
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(_getMethodIcon(method), size: 32, color: colors['icon']),
              const SizedBox(height: 12),
              Text(
                method.shortName,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors['text'],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                method.description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors['text']?.withOpacity(0.8),
                ),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Map<String, Color> _getMethodColors(HashMethod method) {
    switch (method) {
      case HashMethod.asciiSumLinearProbing:
        return {
          'background': const Color(0xFFE3F2FD),
          'border': const Color(0xFF2196F3),
          'icon': const Color(0xFF1976D2),
          'text': const Color(0xFF0D47A1),
        };
      case HashMethod.asciiSumChaining:
        return {
          'background': const Color(0xFFE8F5E8),
          'border': const Color(0xFF4CAF50),
          'icon': const Color(0xFF388E3C),
          'text': const Color(0xFF1B5E20),
        };
      case HashMethod.positionWeightedLinearProbing:
        return {
          'background': const Color(0xFFFFF3E0),
          'border': const Color(0xFFFF9800),
          'icon': const Color(0xFFF57C00),
          'text': const Color(0xFFE65100),
        };
      case HashMethod.positionWeightedChaining:
        return {
          'background': const Color(0xFFF3E5F5),
          'border': const Color(0xFF9C27B0),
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

  void _navigateToHome(BuildContext context, HashMethod method) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => HomePage(initialMethod: method)),
    );
  }
}
