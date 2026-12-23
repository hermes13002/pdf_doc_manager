/// Domain model for a saved user signature stored on disk.
class SavedSignature {
  const SavedSignature({
    required this.id,
    required this.label,
    required this.imagePath,
    this.isDefault = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String label;
  final String imagePath;
  final bool isDefault;
  final DateTime createdAt;
  final DateTime updatedAt;
}

