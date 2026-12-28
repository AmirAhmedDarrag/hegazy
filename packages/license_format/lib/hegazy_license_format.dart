/// Reading a licence and checking who signed it. Signing is not here: only the
/// licence app can do it.
library;

export 'src/device_fingerprint.dart';
export 'src/license.dart' hide unsignedPayload, verifiedPayload;
export 'src/reset.dart';
