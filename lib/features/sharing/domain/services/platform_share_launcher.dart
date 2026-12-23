/// Outcome reported by the OS share sheet invocation.
enum PlatformShareOutcome {
  /// The user picked a target app or returned after launching it.
  launchedOrCompleted,

  /// The user explicitly backed out of the OS share sheet without picking an app.
  dismissed,

  /// Sharing is unavailable on this platform/environment.
  unavailable,
}

/// Parameters handed to the native OS share sheet.
class PlatformShareRequest {
  const PlatformShareRequest({
    required this.filePath,
    required this.fileName,
    this.mimeType = 'application/pdf',
    this.subject,
    this.text,
  });

  final String filePath;
  final String fileName;
  final String mimeType;
  final String? subject;
  final String? text;
}

/// Mockable abstraction over the native OS share sheet (`share_plus`).
abstract class PlatformShareLauncher {
  Future<PlatformShareOutcome> sharePdf(PlatformShareRequest request);
}

