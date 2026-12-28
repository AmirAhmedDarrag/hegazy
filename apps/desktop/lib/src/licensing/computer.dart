import 'dart:io';

import 'package:fonkhana_license_format/fonkhana_license_format.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'licensing.dart';
import 'windows_hardware.dart';

/// The public half of the licence app's key. It can check a licence and cannot
/// make one, so it is safe in the open.
const licenseKeys = 'kH9Rw4TJW:H9Rw4TJW92EqEeRY_GsVfUZuUNZxTu4tXQrZnwtF4VY';

Map<String, List<int>> trustedKeys([String keys = licenseKeys]) => {
  for (final entry in keys.split(','))
    if (entry.split(':') case [final id, final key]) id: decodePart(key),
};

/// Names this computer by its main board, so a licence outlives reinstalling
/// the system. Only a digest leaves this function.
Future<DeviceFingerprint> computerFingerprint() async =>
    DeviceFingerprint.fromIdentifiers(
      Platform.isWindows
          ? readWindowsDeviceIdentifiers()
          : await _macIdentifiers(),
    );

Future<Map<String, String?>> _macIdentifiers() async {
  final result = await Process.run('/usr/sbin/ioreg', const [
    '-rd1',
    '-c',
    'IOPlatformExpertDevice',
  ]);
  String? find(String name) =>
      RegExp('"$name" = "([^"]+)"').firstMatch('${result.stdout}')?.group(1);
  return {
    HardwareIdentifierKeys.systemUuid: find('IOPlatformUUID'),
    HardwareIdentifierKeys.systemSerial: find('IOPlatformSerialNumber'),
  };
}

/// Two places, so that deleting one of them does not lose the licence or the
/// time it has seen.
Future<List<KeptPlace>> keptPlaces(Directory data) async => [
  filePlace(File(p.join(data.path, 'license.dat'))),
  if (Platform.isWindows)
    (
      read: () async => readUserValue(r'Software\Fonkhana', 'License'),
      write: (text) async =>
          writeUserValue(r'Software\Fonkhana', 'License', text),
    )
  else
    filePlace(
      File(p.join((await getLibraryDirectory()).path, '.hegazy-license')),
    ),
];

KeptPlace filePlace(File file) => (
  read: () async => await file.exists() ? file.readAsString() : null,
  write: (text) async {
    // Never half a file, even if the power goes.
    final part = File('${file.path}.part');
    await part.writeAsString(text, flush: true);
    await part.rename(file.path);
  },
);
