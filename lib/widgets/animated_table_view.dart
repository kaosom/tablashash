import 'package:flutter/material.dart';
import '../models/hash_table.dart';
import 'bucket_widget.dart';

class AnimatedTableView extends StatefulWidget {
  final HashTable table;
  final int? highlightedIndex;
  final List<int>? probingSequence;
  final bool isAnimating;
  final Duration animationDuration;

  const AnimatedTableView({
    super.key,
    required this.table,
    this.highlightedIndex,
    this.probingSequence,
    this.isAnimating = false,
    this.animationDuration = const Duration(milliseconds: 1000),
  });

  @override
  State<AnimatedTableView> createState() => _AnimatedTableViewState();
}

class _AnimatedTableViewState extends State<AnimatedTableView>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  List<int> _currentProbingSequence = [];
  int _currentProbeIndex = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));
  }

  @override
  void didUpdateWidget(AnimatedTableView oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.probingSequence != oldWidget.probingSequence) {
      _currentProbingSequence = widget.probingSequence ?? [];
      _currentProbeIndex = 0;
      _startProbingAnimation();
    }
    
    if (widget.isAnimating != oldWidget.isAnimating) {
      if (widget.isAnimating) {
        _animationController.forward();
      } else {
        _animationController.reset();
      }
    }
  }

  void _startProbingAnimation() {
    if (_currentProbingSequence.isNotEmpty) {
      _animationController.forward().then((_) {
        if (_currentProbeIndex < _currentProbingSequence.length - 1) {
          _currentProbeIndex++;
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) {
              setState(() {});
              _startProbingAnimation();
            }
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tabla Hash (${widget.table.size} elementos)',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Elementos: ${widget.table.itemCount} | Factor de carga: ${(widget.table.loadFactor * 100).toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List.generate(
                          widget.table.size,
                          (index) => _buildAnimatedBucket(index),
                        ),
                      ),
                    ),
                  ),
                  if (widget.isAnimating)
                    Container(
                      margin: const EdgeInsets.only(top: 16),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          const SizedBox(width: 8),
                          const Text('Procesando...'),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedBucket(int index) {
    final isHighlighted = widget.highlightedIndex == index;
    final isProbing = _currentProbingSequence.contains(index) && 
                     _currentProbeIndex >= _currentProbingSequence.indexOf(index);
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: BucketWidget(
        bucket: widget.table.buckets[index],
        isHighlighted: isHighlighted,
        isProbing: isProbing,
      ),
    );
  }
}
