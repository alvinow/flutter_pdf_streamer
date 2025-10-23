/// Metadata for a PDF document
///
/// Contains information about a PDF file including its ID, filename,
/// page count, file size, and upload timestamp.
class PdfMetadata {
  final String pdfId;
  final String filename;
  final int totalPages;
  final int fileSize;
  final String uploadedAt;

  const PdfMetadata({
    required this.pdfId,
    required this.filename,
    required this.totalPages,
    required this.fileSize,
    required this.uploadedAt,
  });

  /// Create PdfMetadata from JSON data
  factory PdfMetadata.fromJson(Map<String, dynamic> json) {
    return PdfMetadata(
      pdfId: json['pdfId'] as String,
      filename: json['filename'] as String,
      totalPages: json['totalPages'] as int? ?? json['pageCount'] as int? ?? 0,
      fileSize: json['fileSize'] as int,
      uploadedAt: json['uploadedAt'] as String,
    );
  }

  /// Convert PdfMetadata to JSON
  Map<String, dynamic> toJson() {
    return {
      'pdfId': pdfId,
      'filename': filename,
      'totalPages': totalPages,
      'fileSize': fileSize,
      'uploadedAt': uploadedAt,
    };
  }

  /// Get human-readable file size
  String get formattedFileSize {
    if (fileSize < 1024) {
      return '$fileSize B';
    } else if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }

  /// Get formatted upload date
  String get formattedUploadDate {
    try {
      final date = DateTime.parse(uploadedAt);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return uploadedAt;
    }
  }

  /// Create a copy with updated values
  PdfMetadata copyWith({
    String? pdfId,
    String? filename,
    int? totalPages,
    int? fileSize,
    String? uploadedAt,
  }) {
    return PdfMetadata(
      pdfId: pdfId ?? this.pdfId,
      filename: filename ?? this.filename,
      totalPages: totalPages ?? this.totalPages,
      fileSize: fileSize ?? this.fileSize,
      uploadedAt: uploadedAt ?? this.uploadedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PdfMetadata &&
        other.pdfId == pdfId &&
        other.filename == filename &&
        other.totalPages == totalPages &&
        other.fileSize == fileSize &&
        other.uploadedAt == uploadedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      pdfId,
      filename,
      totalPages,
      fileSize,
      uploadedAt,
    );
  }

  @override
  String toString() {
    return 'PdfMetadata(pdfId: $pdfId, filename: $filename, totalPages: $totalPages, fileSize: $formattedFileSize)';
  }
}