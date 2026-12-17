import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:sollunga/services/cloud_backup.dart';

void main() {
  test('sign-in errors show what Google said', () {
    final message = GoogleDriveBackup.signInMessage(
      const GoogleSignInException(
        code: GoogleSignInExceptionCode.unknownError,
        description: 'No credential available: [28433] Cannot find a '
            'matching credential.',
      ),
    );
    expect(message, startsWith("Couldn't sign in with Google."));
    expect(message, contains('Details: unknownError: No credential available'));
  });

  test('sign-in errors without a description still show the code', () {
    final message = GoogleDriveBackup.signInMessage(
      const GoogleSignInException(
        code: GoogleSignInExceptionCode.providerConfigurationError,
      ),
    );
    expect(message, contains('Details: providerConfigurationError'));
  });

  test('a cancelled sign-in has no details', () {
    final message = GoogleDriveBackup.signInMessage(
      const GoogleSignInException(code: GoogleSignInExceptionCode.canceled),
    );
    expect(message, 'Sign-in was cancelled.');
  });

  test('Drive errors show the status and message', () {
    final message = GoogleDriveBackup.driveMessage(
      drive.DetailedApiRequestError(403, 'Google Drive API has not been used'),
    );
    expect(
        message, contains('Details: 403: Google Drive API has not been used'));
  });
}
