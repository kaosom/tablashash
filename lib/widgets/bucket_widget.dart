import 'package:flutter/material.dart';
import '../models/bucket.dart';

class BucketWidget extends StatelessWidget {
  final Bucket bucket;
  final bool isHighlighted;
  final bool isProbing;
  final VoidCallback? onTap;

  const BucketWidget({
    super.key,
    required this.bucket,
    this.isHighlighted = false,
    this.isProbing = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        height: 120,
        decoration: BoxDecoration(
          border: Border.all(
            color: isHighlighted 
                ? const Color(0xFFEF4444)
                : isProbing 
                    ? const Color(0xFFF59E0B)
                    : Theme.of(context).colorScheme.outline,
            width: isHighlighted || isProbing ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isHighlighted 
              ? const Color(0xFFEF4444).withOpacity(0.1)
              : isProbing 
                  ? const Color(0xFFF59E0B).withOpacity(0.1)
                  : Theme.of(context).colorScheme.surface,
        ),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(11),
                  topRight: Radius.circular(11),
                ),
              ),
              child: Text(
                '${bucket.index}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            Expanded(
              child: bucket.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.circle_outlined,
                            size: 16,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Vacío',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    )
                  : _buildBucketContent(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBucketContent(BuildContext context) {
    if (bucket.entries.length == 1) {
      final entry = bucket.entries.first;
      return Container(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: entry.isTombstone 
                    ? const Color(0xFFEF4444).withOpacity(0.1)
                    : const Color(0xFF10B981).withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: entry.isTombstone 
                      ? const Color(0xFFEF4444).withOpacity(0.3)
                      : const Color(0xFF10B981).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Text(
                entry.key,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: entry.isTombstone 
                      ? const Color(0xFFEF4444)
                      : Theme.of(context).colorScheme.onSurface,
                  decoration: entry.isTombstone ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              entry.value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: entry.isTombstone 
                    ? const Color(0xFFEF4444)
                    : Theme.of(context).colorScheme.onSurfaceVariant,
                decoration: entry.isTombstone ? TextDecoration.lineThrough : null,
              ),
            ),
            if (entry.isTombstone)
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'TOMBSTONE',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: const Color(0xFFEF4444),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      );
    } else {
      return ListView.builder(
        shrinkWrap: true,
        padding: const EdgeInsets.all(4),
        itemCount: bucket.entries.length,
        itemBuilder: (context, index) {
          final entry = bucket.entries[index];
          return Container(
            margin: const EdgeInsets.symmetric(vertical: 2),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
            decoration: BoxDecoration(
              color: entry.isTombstone 
                  ? const Color(0xFFEF4444).withOpacity(0.1)
                  : const Color(0xFF10B981).withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: entry.isTombstone 
                    ? const Color(0xFFEF4444).withOpacity(0.3)
                    : const Color(0xFF10B981).withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Text(
                  entry.key,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: entry.isTombstone 
                        ? const Color(0xFFEF4444)
                        : Theme.of(context).colorScheme.onSurface,
                    decoration: entry.isTombstone ? TextDecoration.lineThrough : null,
                  ),
                ),
                Text(
                  entry.value,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: entry.isTombstone 
                        ? const Color(0xFFEF4444)
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                    decoration: entry.isTombstone ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (entry.isTombstone)
                  Text(
                    'T',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: const Color(0xFFEF4444),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          );
        },
      );
    }
  }
}
