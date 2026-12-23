import 'package:share_plus/share_plus.dart';

import '../../domain/services/platform_share_launcher.dart';

/// [PlatformShareLauncher] backed by `share_plus` using Android's native
/// `FileProvider` and `ACTION_SEND` chooser (`application/pdf`).
class SharePlusLauncher implements PlatformShareLauncher {
  const SharePlusLauncher();

  @override
  Future<PlatformShareOutcome> sharePdf(PlatformShareRequest request) async {
    final trimmedText = request.text?.trim();
    final trimmedSubject = request.subject?.trim();

    final result = await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile(
            request.filePath,
            name: request.fileName,
            mimeType: request.mimeType,
          ),
        ],
        fileNameOverrides: [request.fileName],
        subject:
            (trimmedSubject != null && trimmedSubject.isNotEmpty) ? trimmedSubject : null,
        text: (trimmedText != null && trimmedText.isNotEmpty) ? trimmedText : null,
      ),
    );

    return switch (result.status) {
      ShareResultStatus.success => PlatformShareOutcome.launchedOrCompleted,
      ShareResultStatus.dismissed => PlatformShareOutcome.dismissed,
      ShareResultStatus.unavailable => PlatformShareOutcome.unavailable,
    };
  }
}

