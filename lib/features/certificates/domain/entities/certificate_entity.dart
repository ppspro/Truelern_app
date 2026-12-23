/// Domain entity representing an issued student certificate.
class CertificateEntity {
  const CertificateEntity({
    required this.certificateId,
    required this.certificateNumber,
    this.issueDate,
    required this.status,
    this.downloadUrl,
    this.previewUrl,
    this.title,
    this.programName,
    this.childStudentId,
  });

  /// Unique certificate identifier from the backend.
  final String certificateId;

  /// Human-readable certificate code/number (e.g. `CRT-000001`).
  final String certificateNumber;

  /// Official issuance date timestamp.
  final DateTime? issueDate;

  /// Status of the certificate (e.g. `issued`, `approved`, `pending`).
  final String status;

  /// Direct URL to download/view the certificate file/PDF if available.
  final String? downloadUrl;
  final String? previewUrl;

  /// Optional course or certificate title if provided.
  final String? title;

  /// Program or batch name associated with the certificate.
  final String? programName;

  /// Target child / student ID this certificate belongs to.
  final String? childStudentId;

  /// Formatted display title.
  String get displayTitle {
    if (title != null && title!.trim().isNotEmpty) {
      return title!.trim();
    }
    if (programName != null && programName!.trim().isNotEmpty) {
      return '$programName Certificate';
    }
    return 'Course Completion Certificate';
  }

  /// Uppercase status text for badges (e.g. `ISSUED`).
  String get statusLabel => status.trim().toUpperCase();

  /// Whether the certificate can expose a download action. The client has a
  /// canonical authenticated fallback endpoint, so a missing URL must not
  /// hide the download action for an issued certificate.
  bool get hasDownloadUrl =>
      certificateId.trim().isNotEmpty &&
      status.trim().toLowerCase() != 'revoked';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CertificateEntity &&
          runtimeType == other.runtimeType &&
          certificateId == other.certificateId &&
          certificateNumber == other.certificateNumber &&
          issueDate == other.issueDate &&
          status == other.status &&
          downloadUrl == other.downloadUrl &&
          previewUrl == other.previewUrl &&
          title == other.title &&
          programName == other.programName &&
          childStudentId == other.childStudentId;

  @override
  int get hashCode =>
      certificateId.hashCode ^
      certificateNumber.hashCode ^
      issueDate.hashCode ^
      status.hashCode ^
      downloadUrl.hashCode ^
      previewUrl.hashCode ^
      title.hashCode ^
      programName.hashCode ^
      childStudentId.hashCode;
}
