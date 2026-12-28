import 'dart:ffi';
import 'dart:typed_data';

import 'package:fonkhana_license_format/fonkhana_license_format.dart';
import 'package:ffi/ffi.dart';

import 'smbios.dart';

/// The Win32 calls that name a computer for its licence. Every function here is only
/// called on Windows; the library handles are opened lazily.

final DynamicLibrary _kernel32 = DynamicLibrary.open('kernel32.dll');
final DynamicLibrary _advapi32 = DynamicLibrary.open('advapi32.dll');

// UINT GetSystemFirmwareTable(DWORD, DWORD, PVOID, DWORD)
final _getSystemFirmwareTable = _kernel32
    .lookupFunction<
      Uint32 Function(Uint32, Uint32, Pointer<Uint8>, Uint32),
      int Function(int, int, Pointer<Uint8>, int)
    >('GetSystemFirmwareTable');

// LSTATUS RegGetValueW(HKEY, LPCWSTR, LPCWSTR, DWORD, LPDWORD, PVOID, LPDWORD)
final _regGetValue = _advapi32
    .lookupFunction<
      Int32 Function(
        IntPtr,
        Pointer<Utf16>,
        Pointer<Utf16>,
        Uint32,
        Pointer<Uint32>,
        Pointer<Void>,
        Pointer<Uint32>,
      ),
      int Function(
        int,
        Pointer<Utf16>,
        Pointer<Utf16>,
        int,
        Pointer<Uint32>,
        Pointer<Void>,
        Pointer<Uint32>,
      )
    >('RegGetValueW');

const _rsmb = 0x52534D42; // 'RSMB'
const _hkeyLocalMachine =
    0xFFFFFFFF80000002; // (HKEY)(ULONG_PTR)(LONG)0x80000002
const _rrfRtRegSz = 0x00000002;
const _rrfSubkeyWow6464Key = 0x00010000;

/// Raw identifiers of this Windows device (never shown to the user).
Map<String, String?> readWindowsDeviceIdentifiers() {
  final identifiers = <String, String?>{};
  try {
    identifiers.addAll(SmbiosParser.parseRawSmbiosData(_readSmbios()));
  } catch (_) {
    // Some virtual machines expose no SMBIOS table; MachineGuid is the fallback.
  }
  identifiers[HardwareIdentifierKeys.machineGuid] = _readMachineGuid();
  return identifiers;
}

Uint8List _readSmbios() {
  final size = _getSystemFirmwareTable(_rsmb, 0, nullptr, 0);
  if (size == 0) return Uint8List(0);
  final buffer = calloc<Uint8>(size);
  try {
    final written = _getSystemFirmwareTable(_rsmb, 0, buffer, size);
    if (written == 0 || written > size) return Uint8List(0);
    return Uint8List.fromList(buffer.asTypedList(written));
  } finally {
    calloc.free(buffer);
  }
}

String? _readMachineGuid() {
  return using((arena) {
    final subKey = r'SOFTWARE\Microsoft\Cryptography'.toNativeUtf16(
      allocator: arena,
    );
    final valueName = 'MachineGuid'.toNativeUtf16(allocator: arena);
    final size = arena<Uint32>()..value = 0;
    final flags = _rrfRtRegSz | _rrfSubkeyWow6464Key;
    var status = _regGetValue(
      _hkeyLocalMachine,
      subKey,
      valueName,
      flags,
      nullptr,
      nullptr,
      size,
    );
    if (status != 0 || size.value == 0) return null;
    final data = arena<Uint8>(size.value);
    status = _regGetValue(
      _hkeyLocalMachine,
      subKey,
      valueName,
      flags,
      nullptr,
      data.cast(),
      size,
    );
    if (status != 0) return null;
    return data.cast<Utf16>().toDartString();
  });
}

// LSTATUS RegSetKeyValueW(HKEY, LPCWSTR, LPCWSTR, DWORD, LPCVOID, DWORD)
final _regSetKeyValue = _advapi32
    .lookupFunction<
      Int32 Function(
        IntPtr,
        Pointer<Utf16>,
        Pointer<Utf16>,
        Uint32,
        Pointer<Void>,
        Uint32,
      ),
      int Function(int, Pointer<Utf16>, Pointer<Utf16>, int, Pointer<Void>, int)
    >('RegSetKeyValueW');

const _hkeyCurrentUser = 0xFFFFFFFF80000001;
const _regSz = 1;

/// A text this user keeps in the registry, or null.
String? readUserValue(String key, String name) => using((arena) {
  final subKey = key.toNativeUtf16(allocator: arena);
  final value = name.toNativeUtf16(allocator: arena);
  final size = arena<Uint32>()..value = 0;
  var status = _regGetValue(
    _hkeyCurrentUser,
    subKey,
    value,
    _rrfRtRegSz,
    nullptr,
    nullptr,
    size,
  );
  if (status != 0 || size.value == 0) return null;
  final data = arena<Uint8>(size.value);
  status = _regGetValue(
    _hkeyCurrentUser,
    subKey,
    value,
    _rrfRtRegSz,
    nullptr,
    data.cast(),
    size,
  );
  return status == 0 ? data.cast<Utf16>().toDartString() : null;
});

void writeUserValue(String key, String name, String text) => using((arena) {
  final status = _regSetKeyValue(
    _hkeyCurrentUser,
    key.toNativeUtf16(allocator: arena),
    name.toNativeUtf16(allocator: arena),
    _regSz,
    text.toNativeUtf16(allocator: arena).cast(),
    // Two bytes a letter, and the zero at the end.
    (text.length + 1) * 2,
  );
  if (status != 0) throw StateError('The registry refused it: $status');
});
