import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io' if (dart.library.io) 'dart:io';
import '../../../theme/app_theme.dart';

// Proof attachment types
enum ProofType { photo, screenshot, pdf, link, note }

class ProofAttachment {
  final ProofType type;
  final String value; // file path, URL, or note text
  final String? label; // display label

  const ProofAttachment({required this.type, required this.value, this.label});

  IconData get icon {
    switch (type) {
      case ProofType.photo:
        return Icons.photo_rounded;
      case ProofType.screenshot:
        return Icons.screenshot_monitor_rounded;
      case ProofType.pdf:
        return Icons.picture_as_pdf_rounded;
      case ProofType.link:
        return Icons.link_rounded;
      case ProofType.note:
        return Icons.edit_note_rounded;
    }
  }

  Color get color {
    switch (type) {
      case ProofType.photo:
        return AppTheme.primary;
      case ProofType.screenshot:
        return AppTheme.petrolColor;
      case ProofType.pdf:
        return const Color(0xFFE53935);
      case ProofType.link:
        return const Color(0xFF1E88E5);
      case ProofType.note:
        return const Color(0xFF43A047);
    }
  }

  String get typeLabel {
    switch (type) {
      case ProofType.photo:
        return 'Photo';
      case ProofType.screenshot:
        return 'Screenshot';
      case ProofType.pdf:
        return 'PDF';
      case ProofType.link:
        return 'Link';
      case ProofType.note:
        return 'Note';
    }
  }

  bool get isImage => type == ProofType.photo || type == ProofType.screenshot;
}

class PhotoProofWidget extends StatefulWidget {
  final List<String> photos;
  final ValueChanged<List<String>> onPhotosChanged;

  const PhotoProofWidget({
    super.key,
    required this.photos,
    required this.onPhotosChanged,
  });

  @override
  State<PhotoProofWidget> createState() => _PhotoProofWidgetState();
}

class _PhotoProofWidgetState extends State<PhotoProofWidget> {
  final ImagePicker _picker = ImagePicker();
  final List<ProofAttachment> _attachments = [];

  @override
  void initState() {
    super.initState();
    // Convert existing photo paths to ProofAttachment
    for (final p in widget.photos) {
      _attachments.add(ProofAttachment(type: ProofType.photo, value: p));
    }
  }

  void _syncToParent() {
    // Pass image paths back for backward compatibility
    final imagePaths = _attachments
        .where((a) => a.isImage)
        .map((a) => a.value)
        .toList();
    widget.onPhotosChanged(imagePaths);
  }

  Future<void> _pickImage(ImageSource source, ProofType type) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (file != null) {
        setState(() {
          _attachments.add(ProofAttachment(type: type, value: file.path));
        });
        _syncToParent();
      }
    } catch (_) {}
  }

  void _addLink() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.link_rounded, color: const Color(0xFF1E88E5), size: 22),
            const SizedBox(width: 8),
            const Text('Add Link'),
          ],
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(
            hintText: 'https://example.com/receipt',
            prefixIcon: const Icon(Icons.link_rounded, size: 18),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final url = controller.text.trim();
              if (url.isNotEmpty) {
                Navigator.pop(ctx);
                setState(() {
                  _attachments.add(
                    ProofAttachment(
                      type: ProofType.link,
                      value: url,
                      label: url.length > 30 ? '${url.substring(0, 30)}…' : url,
                    ),
                  );
                });
                _syncToParent();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E88E5),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _addNote() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              Icons.edit_note_rounded,
              color: const Color(0xFF43A047),
              size: 22,
            ),
            const SizedBox(width: 8),
            const Text('Handwritten Note'),
          ],
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Write your note here…\ne.g. Paid ₹500 for oil change',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final note = controller.text.trim();
              if (note.isNotEmpty) {
                Navigator.pop(ctx);
                setState(() {
                  _attachments.add(
                    ProofAttachment(
                      type: ProofType.note,
                      value: note,
                      label: note.length > 40
                          ? '${note.substring(0, 40)}…'
                          : note,
                    ),
                  );
                });
                _syncToParent();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF43A047),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _addPdf() {
    // Simulate PDF attachment with a label input (file_picker not in base deps)
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              Icons.picture_as_pdf_rounded,
              color: const Color(0xFFE53935),
              size: 22,
            ),
            const SizedBox(width: 8),
            const Text('Add PDF Reference'),
          ],
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'PDF name or description\ne.g. Invoice_Aug2026.pdf',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                Navigator.pop(ctx);
                setState(() {
                  _attachments.add(
                    ProofAttachment(
                      type: ProofType.pdf,
                      value: name,
                      label: name,
                    ),
                  );
                });
                _syncToParent();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _removeAttachment(int index) {
    setState(() => _attachments.removeAt(index));
    _syncToParent();
  }

  void _showProofTypePicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.outlineLight,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Add Proof Attachment',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Choose the type of proof to attach',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              // Row 1: Photo, Screenshot, PDF
              Row(
                children: [
                  Expanded(
                    child: _ProofTypeOption(
                      icon: Icons.photo_camera_rounded,
                      label: 'Camera\nPhoto',
                      color: AppTheme.primary,
                      onTap: () {
                        Navigator.pop(ctx);
                        _pickImage(ImageSource.camera, ProofType.photo);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ProofTypeOption(
                      icon: Icons.photo_library_rounded,
                      label: 'Gallery\nPhoto',
                      color: AppTheme.petrolColor,
                      onTap: () {
                        Navigator.pop(ctx);
                        _pickImage(ImageSource.gallery, ProofType.photo);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ProofTypeOption(
                      icon: Icons.screenshot_monitor_rounded,
                      label: 'Screenshot',
                      color: const Color(0xFF8E24AA),
                      onTap: () {
                        Navigator.pop(ctx);
                        _pickImage(ImageSource.gallery, ProofType.screenshot);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Row 2: PDF, Link, Note
              Row(
                children: [
                  Expanded(
                    child: _ProofTypeOption(
                      icon: Icons.picture_as_pdf_rounded,
                      label: 'PDF\nDocument',
                      color: const Color(0xFFE53935),
                      onTap: () {
                        Navigator.pop(ctx);
                        _addPdf();
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ProofTypeOption(
                      icon: Icons.link_rounded,
                      label: 'Web\nLink',
                      color: const Color(0xFF1E88E5),
                      onTap: () {
                        Navigator.pop(ctx);
                        _addLink();
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ProofTypeOption(
                      icon: Icons.edit_note_rounded,
                      label: 'Hand-\nwritten Note',
                      color: const Color(0xFF43A047),
                      onTap: () {
                        Navigator.pop(ctx);
                        _addNote();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Attached items list
          if (_attachments.isNotEmpty) ...[
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _attachments.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final att = _attachments[index];
                return _AttachmentTile(
                  attachment: att,
                  onRemove: () => _removeAttachment(index),
                );
              },
            ),
            const SizedBox(height: 12),
          ],
          // Add button
          GestureDetector(
            onTap: _showProofTypePicker,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: AppTheme.primary.withAlpha(15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.primary.withAlpha(77),
                  width: 1.5,
                  strokeAlign: BorderSide.strokeAlignInside,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_circle_outline_rounded,
                    size: 20,
                    color: AppTheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _attachments.isEmpty
                        ? 'Add Proof Attachment'
                        : 'Add Another Proof',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_attachments.isEmpty) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ProofTypeChip(
                  icon: Icons.photo_camera_rounded,
                  label: 'Photo',
                ),
                _ProofTypeChip(
                  icon: Icons.picture_as_pdf_rounded,
                  label: 'PDF',
                ),
                _ProofTypeChip(icon: Icons.link_rounded, label: 'Link'),
                _ProofTypeChip(icon: Icons.edit_note_rounded, label: 'Note'),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Attach receipts, bills, PDFs, links, or notes as proof',
              style: TextStyle(
                fontSize: 11,
                color: theme.colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Attachment Tile ──────────────────────────────────────────────────────────

class _AttachmentTile extends StatelessWidget {
  final ProofAttachment attachment;
  final VoidCallback onRemove;

  const _AttachmentTile({required this.attachment, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final color = attachment.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withAlpha(18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(51)),
      ),
      child: Row(
        children: [
          // Thumbnail or icon
          if (attachment.isImage && !kIsWeb)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(attachment.value),
                width: 48,
                height: 48,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _iconBox(color),
              ),
            )
          else
            _iconBox(color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: color.withAlpha(30),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    attachment.typeLabel.toUpperCase(),
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: color,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  attachment.label ?? attachment.value,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onRemove,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close_rounded,
                size: 15,
                color: Colors.black54,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconBox(Color color) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(attachment.icon, size: 24, color: color),
    );
  }
}

// ─── Proof Type Option (bottom sheet) ────────────────────────────────────────

class _ProofTypeOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ProofTypeOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withAlpha(51)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 28, color: color),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Proof Type Chip (empty state hint) ──────────────────────────────────────

class _ProofTypeChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ProofTypeChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppTheme.primary.withAlpha(180)),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: AppTheme.primary.withAlpha(180),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
