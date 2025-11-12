// lib/widgets/document_preview.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart';

class DocumentPreview extends StatelessWidget {
  final String fileName;
  final String filePath;

  const DocumentPreview({
    super.key,
    required this.fileName,
    required this.filePath,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => OpenFile.open(filePath),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.description, color: Colors.white70, size: 16),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                fileName,
                style: const TextStyle(color: Colors.white, fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}