// Cross-platform release verification gate and production builder for
// FinRoute Collect (`com.finroute.collect`).
//
// Usage:
//   dart run tool/verify_release.dart
//   dart run tool/verify_release.dart --build-aab --require-release-signing
//   dart run tool/verify_release.dart --build-apk --split-per-abi
//   dart run tool/verify_release.dart --skip-tests --build-apk

import 'dart:io';

import 'package:crypto/crypto.dart';

Future<void> main(List<String> args) async {
  final options = _CliOptions.parse(args);
  if (options.showHelp) {
    _printUsage();
    return;
  }

  final stopwatch = Stopwatch()..start();
  stdout
    ..writeln('============================================================')
    ..writeln('  FinRoute Collect — Production Release Gate')
    ..writeln('============================================================');

  // 1. Parse and cross-check version metadata across codebase & release docs.
  _step('1/7 Checking version metadata & release sync');
  final pubspecFile = File('pubspec.yaml');
  if (!pubspecFile.existsSync()) {
    _fail('pubspec.yaml not found. Run this command from the repository root.');
  }
  final pubspecText = pubspecFile.readAsStringSync();
  final versionMatch = RegExp(
    r'^version:\s*(\d+\.\d+\.\d+)\+(\d+)\s*$',
    multiLine: true,
  ).firstMatch(pubspecText);
  if (versionMatch == null) {
    _fail('Could not parse "version: X.Y.Z+N" from pubspec.yaml.');
  }
  final versionName = versionMatch.group(1)!;
  final buildNumber = versionMatch.group(2)!;
  final fullVersion = '$versionName+$buildNumber';
  _ok('pubspec.yaml version: $fullVersion');

  final appEnvText = File('lib/core/config/app_env.dart').readAsStringSync();
  if (!appEnvText.contains("defaultValue: '$versionName'")) {
    _fail(
      'lib/core/config/app_env.dart APP_BUILD defaultValue is out of sync '
      'with pubspec.yaml ($versionName).',
    );
  }
  _ok('lib/core/config/app_env.dart APP_BUILD default matches $versionName');

  final envExampleText = File('.env.example').readAsStringSync();
  if (!envExampleText.contains('APP_BUILD=$versionName')) {
    _fail('.env.example APP_BUILD is out of sync with $versionName.');
  }
  _ok('.env.example APP_BUILD matches $versionName');

  final changelogText = File('CHANGELOG.md').readAsStringSync();
  if (!changelogText.contains('## [$fullVersion]')) {
    _fail('CHANGELOG.md is missing an entry header for "## [$fullVersion]".');
  }
  _ok('CHANGELOG.md contains release notes for $fullVersion');

  // 2. Verify required compliance, hardening, and store docs exist.
  _step('2/7 Checking compliance, hardening & store assets');
  const requiredFiles = <String>[
    'README.md',
    'CHANGELOG.md',
    'docs/ARCHITECTURE.md',
    'docs/DEPLOYMENT_GUIDE.md',
    'docs/PRIVACY_POLICY.md',
    'docs/ACCOUNT_DELETION.md',
    'android/app/proguard-rules.pro',
    'android/app/src/main/res/xml/data_extraction_rules.xml',
    'android/app/src/release/AndroidManifest.xml',
    'ios/Runner/Info.plist',
    'store_assets/play_store/PLAY_STORE_LISTING.md',
  ];
  for (final path in requiredFiles) {
    if (!File(path).existsSync()) {
      _fail('Required release file missing: $path');
    }
  }

  final plistText = File('ios/Runner/Info.plist').readAsStringSync();
  for (final requiredKey in const <String>[
    'NSFaceIDUsageDescription',
    'ITSAppUsesNonExemptEncryption',
    '<string>upi</string>',
  ]) {
    if (!plistText.contains(requiredKey)) {
      _fail('ios/Runner/Info.plist is missing required entry: $requiredKey');
    }
  }
  _ok(
    'All ${requiredFiles.length} release/compliance files & iOS Info.plist keys verified',
  );

  // 3. Git secret & keystore hygiene check.
  _step('3/7 Checking git secret & signing-key hygiene');
  final gitResult = await Process.run(
    'git',
    const <String>[
      'ls-files',
      '.env',
      '.env.local',
      'android/key.properties',
      'key.properties',
      '*.jks',
      '*.keystore',
    ],
    runInShell: true,
  );
  if (gitResult.exitCode == 0) {
    final trackedSecrets = (gitResult.stdout as String).trim();
    if (trackedSecrets.isNotEmpty) {
      _fail(
        'Sensitive environment or keystore file is tracked by git:\n'
        '$trackedSecrets',
      );
    }
    _ok('No .env or keystore files are tracked by git');
  } else {
    _warn('git ls-files check skipped (git not available or not a git repo)');
  }

  // 4. Environment (.env) and Android signing checks.
  _step('4/7 Checking .env & Android release signing');
  final envFile = File('.env');
  final needsBuild = options.buildAab || options.buildApk;
  if (envFile.existsSync()) {
    final envContent = envFile.readAsStringSync();
    final hasUrl = RegExp(
      r'^MASTER_SUPABASE_URL=https://\S+',
      multiLine: true,
    ).hasMatch(envContent);
    final hasKey = RegExp(
      r'^MASTER_SUPABASE_ANON_KEY=\S+',
      multiLine: true,
    ).hasMatch(envContent);
    final hasPlaceholder =
        envContent.contains('YOUR_MASTER_PROJECT') ||
        envContent.contains('YOUR_KEY');
    if (needsBuild && (!hasUrl || !hasKey || hasPlaceholder)) {
      _fail(
        '.env is missing valid MASTER_SUPABASE_URL / MASTER_SUPABASE_ANON_KEY '
        '(or still contains template placeholders).',
      );
    }
    _ok('.env present and configured');
  } else if (needsBuild) {
    _fail(
      '.env not found. Copy .env.example to .env and fill Master Supabase '
      'values before building release artifacts.',
    );
  } else {
    _warn(
      '.env not found (acceptable for CI/verification-only runs; required for release builds)',
    );
  }

  final keyPropsFile = File('android/key.properties');
  if (keyPropsFile.existsSync()) {
    final props = _parseKeyProperties(keyPropsFile.readAsStringSync());
    final storeFileRel = props['storeFile'] ?? '';
    final storeFile = File('android/$storeFileRel');
    if (storeFileRel.isEmpty || !storeFile.existsSync()) {
      final msg =
          'android/key.properties points to missing keystore: android/$storeFileRel';
      if (options.requireReleaseSigning) {
        _fail(msg);
      }
      _warn(msg);
    } else {
      _ok('Android release signing configured (android/$storeFileRel)');
    }
  } else if (options.requireReleaseSigning) {
    _fail(
      'android/key.properties not found and --require-release-signing was set. '
      'Never upload a debug-signed AAB to Google Play Console.',
    );
  } else {
    _warn(
      'android/key.properties not found — release builds will fall back to '
      'debug signing (QA only; do NOT upload to Play Store).',
    );
  }

  // 5. Formatting gate.
  _step('5/7 Verifying Dart formatting');
  await _runCommand(
    'dart',
    const <String>[
      'format',
      '--output=none',
      '--set-exit-if-changed',
      'lib',
      'test',
      'integration_test',
      'tool',
    ],
  );
  _ok('All Dart files match dart format');

  // 6. Static analysis gate.
  _step('6/7 Running flutter analyze');
  await _runCommand('flutter', const <String>['analyze']);
  _ok('flutter analyze passed with zero issues');

  // 7. Automated test suite.
  if (options.skipTests) {
    _step('7/7 Skipping automated tests (--skip-tests)');
    _warn('Test suite skipped by flag');
  } else {
    _step('7/7 Running full Flutter test suite');
    await _runCommand('flutter', const <String>['test']);
    _ok('All automated tests passed');
  }

  // Optional release builds.
  final artifacts = <File>[];
  final symbolDir = 'build/symbols/$fullVersion';

  if (options.buildAab) {
    _step('Building Release Android App Bundle (AAB)');
    final cmd = <String>[
      'build',
      'appbundle',
      '--release',
      '--dart-define-from-file=.env',
      if (options.obfuscate) ...<String>[
        '--obfuscate',
        '--split-debug-info=$symbolDir',
      ],
    ];
    await _runCommand('flutter', cmd);
    final aab = File('build/app/outputs/bundle/release/app-release.aab');
    if (aab.existsSync()) {
      artifacts.add(aab);
    }
  }

  if (options.buildApk) {
    _step(
      options.splitPerAbi
          ? 'Building Split-Per-ABI Release APKs'
          : 'Building Universal Release APK',
    );
    final cmd = <String>[
      'build',
      'apk',
      '--release',
      '--dart-define-from-file=.env',
      if (options.splitPerAbi) '--split-per-abi',
      if (options.obfuscate) ...<String>[
        '--obfuscate',
        '--split-debug-info=$symbolDir',
      ],
    ];
    await _runCommand('flutter', cmd);
    final apkDir = Directory('build/app/outputs/flutter-apk');
    if (apkDir.existsSync()) {
      for (final entity in apkDir.listSync().whereType<File>()) {
        if (entity.path.endsWith('-release.apk')) {
          artifacts.add(entity);
        }
      }
    }
  }

  if (artifacts.isNotEmpty) {
    stdout
      ..writeln()
      ..writeln('Release Artifacts & SHA-256 Checksums:');
    for (final file in artifacts) {
      final bytes = file.readAsBytesSync();
      final sizeMb = (bytes.length / (1024 * 1024)).toStringAsFixed(2);
      final digest = sha256.convert(bytes);
      stdout
        ..writeln('  - ${file.path} ($sizeMb MB)')
        ..writeln('    SHA-256: $digest');
    }
    final mappingFile = File('build/app/outputs/mapping/release/mapping.txt');
    if (mappingFile.existsSync()) {
      stdout.writeln(
        '  - R8 mapping: ${mappingFile.path} (upload to Play Console)',
      );
    }
    if (options.obfuscate) {
      stdout.writeln(
        '  - Dart symbols: $symbolDir (archive safely for crash symbolication)',
      );
    }
  }

  stopwatch.stop();
  final elapsed = (stopwatch.elapsedMilliseconds / 1000).toStringAsFixed(1);
  stdout
    ..writeln()
    ..writeln('============================================================')
    ..writeln(
      '  RELEASE GATE PASSED — FinRoute Collect v$fullVersion (${elapsed}s)',
    )
    ..writeln('============================================================');
}

Map<String, String> _parseKeyProperties(String raw) {
  final result = <String, String>{};
  for (final line in raw.split(RegExp(r'\r?\n'))) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
    final idx = trimmed.indexOf('=');
    if (idx <= 0) continue;
    result[trimmed.substring(0, idx).trim()] = trimmed
        .substring(idx + 1)
        .trim();
  }
  return result;
}

Future<void> _runCommand(String executable, List<String> arguments) async {
  stdout.writeln('  > $executable ${arguments.join(' ')}');
  final process = await Process.start(
    executable,
    arguments,
    runInShell: true,
    mode: ProcessStartMode.inheritStdio,
  );
  final code = await process.exitCode;
  if (code != 0) {
    _fail('Command failed (exit $code): $executable ${arguments.join(' ')}');
  }
}

void _step(String title) {
  stdout.writeln('\n[$title]');
}

void _ok(String message) {
  stdout.writeln('  [OK] $message');
}

void _warn(String message) {
  stdout.writeln('  [WARN] $message');
}

Never _fail(String message) {
  stderr.writeln('\n[ERROR] $message');
  exit(1);
}

void _printUsage() {
  stdout.writeln('''
FinRoute Collect — Cross-Platform Release Verification & Build Gate

Usage:
  dart run tool/verify_release.dart [options]

Options:
  --build-aab                Build release Android App Bundle (.aab)
  --build-apk                Build release Android APK (.apk)
  --split-per-abi            Build smaller per-ABI APKs (use with --build-apk)
  --require-release-signing  Fail if android/key.properties or keystore is missing
  --no-obfuscate             Disable --obfuscate / --split-debug-info on builds
  --skip-tests               Skip flutter test (not recommended for release builds)
  -h, --help                 Show this help message
''');
}

final class _CliOptions {
  const _CliOptions({
    required this.buildAab,
    required this.buildApk,
    required this.splitPerAbi,
    required this.requireReleaseSigning,
    required this.obfuscate,
    required this.skipTests,
    required this.showHelp,
  });

  factory _CliOptions.parse(List<String> args) {
    var buildAab = false;
    var buildApk = false;
    var splitPerAbi = false;
    var requireReleaseSigning = false;
    var obfuscate = true;
    var skipTests = false;
    var showHelp = false;

    for (final arg in args) {
      switch (arg) {
        case '--build-aab':
          buildAab = true;
        case '--build-apk':
          buildApk = true;
        case '--split-per-abi':
          splitPerAbi = true;
        case '--require-release-signing':
          requireReleaseSigning = true;
        case '--no-obfuscate':
          obfuscate = false;
        case '--skip-tests':
          skipTests = true;
        case '-h':
        case '--help':
          showHelp = true;
        default:
          _fail('Unknown argument: $arg (use --help for usage)');
      }
    }

    return _CliOptions(
      buildAab: buildAab,
      buildApk: buildApk,
      splitPerAbi: splitPerAbi,
      requireReleaseSigning: requireReleaseSigning,
      obfuscate: obfuscate,
      skipTests: skipTests,
      showHelp: showHelp,
    );
  }

  final bool buildAab;
  final bool buildApk;
  final bool splitPerAbi;
  final bool requireReleaseSigning;
  final bool obfuscate;
  final bool skipTests;
  final bool showHelp;
}
