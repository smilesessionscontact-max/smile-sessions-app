// Spec: docs/specs/phase-4-behavior-polish.md (CF-1 to CF-5)
// Technical Spec: iOS 16+, orientations, identifying the app from the home
// screen (US-3, FR-1, FR-2). App Store icons must have no transparency.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

const iconDir = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';

int _u32(Uint8List b, int o) =>
    (b[o] << 24) | (b[o + 1] << 16) | (b[o + 2] << 8) | b[o + 3];

bool _isPng(Uint8List b) =>
    b.length > 33 && b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47;

/// True if the PNG has an alpha channel or a transparency chunk.
bool _hasTransparency(Uint8List b) {
  final colorType = b[25]; // 4 = gray + alpha, 6 = RGBA
  if (colorType == 4 || colorType == 6) return true;
  final text = String.fromCharCodes(b);
  return text.contains('tRNS');
}

List<File> _iconFiles() => Directory(iconDir)
    .listSync()
    .whereType<File>()
    .where((f) => f.path.endsWith('.png'))
    .toList()
  ..sort((a, b) => a.path.compareTo(b.path));

void main() {
  test('CF-1 the home-screen name is "Smile Sessions"', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();

    expect(
      RegExp(r'<key>CFBundleDisplayName</key>\s*<string>([^<]*)</string>')
          .firstMatch(plist)
          ?.group(1),
      'Smile Sessions',
    );
  });

  test('CF-2 the minimum iOS version is 16', () {
    final project =
        File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync();
    final targets = RegExp(r'IPHONEOS_DEPLOYMENT_TARGET = ([0-9.]+);')
        .allMatches(project)
        .map((m) => m.group(1))
        .toList();

    expect(targets, isNotEmpty);
    expect(targets.toSet(), {'16.0'});
  });

  test('CF-3 no app icon file has a transparency channel', () {
    final files = _iconFiles();
    expect(files, isNotEmpty);

    for (final file in files) {
      final bytes = file.readAsBytesSync();
      expect(_isPng(bytes), isTrue, reason: file.path);
      expect(_hasTransparency(bytes), isFalse, reason: file.path);
    }
  });

  test('CF-4 every icon file is the pixel size its name says', () {
    final namePattern = RegExp(r'Icon-App-([0-9.]+)x[0-9.]+@(\d)x\.png$');
    for (final file in _iconFiles()) {
      final match = namePattern.firstMatch(file.path);
      expect(match, isNotNull, reason: file.path);
      final expected = (double.parse(match!.group(1)!) * int.parse(match.group(2)!))
          .round();
      final bytes = file.readAsBytesSync();

      expect(_u32(bytes, 16), expected, reason: '${file.path} width');
      expect(_u32(bytes, 20), expected, reason: '${file.path} height');
    }
  });

  test('CF-5 the iPhone app supports portrait and both landscape orientations',
      () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    final block = RegExp(
      r'<key>UISupportedInterfaceOrientations</key>\s*<array>(.*?)</array>',
      dotAll: true,
    ).firstMatch(plist)?.group(1);

    expect(block, isNotNull);
    expect(block, contains('UIInterfaceOrientationPortrait'));
    expect(block, contains('UIInterfaceOrientationLandscapeLeft'));
    expect(block, contains('UIInterfaceOrientationLandscapeRight'));
  });
}
