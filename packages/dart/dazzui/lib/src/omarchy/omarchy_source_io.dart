import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:nativeapi/nativeapi.dart' as na;

import 'omarchy_palette.dart';
import 'shell_style.dart';

const int _maxConfigBytes = 256 * 1024;

/// The palette the machine is wearing now, or null when this is not an
/// Omarchy machine or its current theme has no `colors.toml`.
///
/// Omarchy keeps its current theme in a directory it swaps whole on
/// `omarchy theme set`: `$XDG_STATE_HOME/omarchy/current/` (by default
/// `~/.local/state`), holding the staged `theme/` and a `theme.name`; before
/// that it was `~/.config/omarchy/current/`, whose `theme` is a symlink into
/// the theme itself. The first of those that holds a readable palette is the
/// one read. [directory] reads that one directory instead.
///
/// The type scale is read the way the shell reads it: the theme's
/// `shell.toml`, then the user's own in `~/.config/omarchy/` — or in
/// [config], when [directory] is given — whose keys win.
Future<OmarchyPalette?> readOmarchyPalette({
  String? directory,
  String? config,
}) async {
  final String? user = _config(directory, config);
  for (final current in _candidates(directory)) {
    final palette = await _read(current, user);
    if (palette != null) return palette;
  }
  return null;
}

/// The current palette, and again every time the machine changes theme.
///
/// Omarchy replaces `current/theme` outright and then writes
/// `current/theme.name`, so what is watched is `current/` itself, beside the
/// user's config directory for their own `shell.toml`; a burst of events is
/// read once, after it settles, and a palette the same as the last one is
/// not emitted twice.
Stream<OmarchyPalette?> watchOmarchyPalette({
  String? directory,
  String? config,
}) {
  final subscriptions = <StreamSubscription<FileSystemEvent>>[];
  final nativeWatchIds = <na.FileWatchId>{};
  na.ListenerId? nativeListenerId;
  Timer? settle;
  OmarchyPalette? last;
  var emitted = false;
  var cancelled = false;
  var generation = 0;
  late final StreamController<OmarchyPalette?> controller;

  void cleanupNativeWatches() {
    if (nativeListenerId == null && nativeWatchIds.isEmpty) return;
    try {
      final fm = na.FileManager.instance;
      if (nativeListenerId != null) {
        fm.removeListener(nativeListenerId!);
        nativeListenerId = null;
      }
      for (final watchId in nativeWatchIds) {
        fm.unwatchDirectory(watchId);
      }
    } on Object {
      // Ignore cleanup errors if native runtime is unavailable.
    } finally {
      nativeListenerId = null;
      nativeWatchIds.clear();
    }
  }

  Future<void> refresh() async {
    final current = ++generation;
    final palette = await readOmarchyPalette(
      directory: directory,
      config: config,
    );
    if (cancelled || controller.isClosed || current != generation) return;
    if (emitted && palette == last) return;
    emitted = true;
    last = palette;
    controller.add(palette);
  }

  void scheduleRefresh() {
    if (cancelled || controller.isClosed) return;
    settle?.cancel();
    settle = Timer(const Duration(milliseconds: 150), refresh);
  }

  controller = StreamController<OmarchyPalette?>(
    onListen: () {
      final paths = [
        ..._candidates(directory),
        ?_config(directory, config),
      ];

      if (Platform.isLinux) {
        try {
          final fm = na.FileManager.instance;
          if (fm.isDirectoryWatchingSupported()) {
            nativeListenerId = fm.addListener((event) {
              if (cancelled || !nativeWatchIds.contains(event.watchId)) return;
              scheduleRefresh();
            });
            for (final path in paths) {
              final watchId = fm.watchDirectory(path);
              if (watchId != 0) nativeWatchIds.add(watchId);
            }
            if (nativeWatchIds.isEmpty) {
              cleanupNativeWatches();
            }
          }
        } on Object {
          cleanupNativeWatches();
        }
      }

      for (final path in paths) {
        final watched = Directory(path);
        if (!watched.existsSync()) continue;
        subscriptions.add(
          watched.watch().listen(
            (_) => scheduleRefresh(),
            // A directory that goes away is no longer an Omarchy to follow;
            // the others still are.
            onError: (Object _) {},
          ),
        );
      }

      refresh();
    },
    onCancel: () async {
      cancelled = true;
      settle?.cancel();
      settle = null;
      cleanupNativeWatches();
      for (final subscription in subscriptions) {
        await subscription.cancel();
      }
      subscriptions.clear();
    },
  );
  return controller.stream;
}

Iterable<String> _candidates(String? directory) sync* {
  if (directory != null) {
    yield directory;
    return;
  }
  if (!Platform.isLinux) return;
  final env = Platform.environment;
  final home = env['HOME'];
  final state =
      env['XDG_STATE_HOME'] ?? (home == null ? null : '$home/.local/state');
  if (state != null) yield '$state/omarchy/current';
  if (home != null) yield '$home/.config/omarchy/current';
}

String? _config(String? directory, String? config) {
  if (config != null || directory != null) return config;
  if (!Platform.isLinux) return null;
  final home = Platform.environment['HOME'];
  return home == null ? null : '$home/.config/omarchy';
}

Future<OmarchyPalette?> _read(String current, String? config) async {
  try {
    final colors = await _readUtf8TextFile('$current/theme/colors.toml');
    if (colors == null) return null;
    final lightMode = await File('$current/theme/light.mode').exists();
    return OmarchyPalette.tryParse(
      colors,
      name: await _name(current),
      brightness: lightMode ? Brightness.light : null,
      shellStyle: OmarchyShellStyle.fromShellToml([
        for (final shell in [
          '$current/theme/shell.toml',
          if (config != null) '$config/shell.toml',
        ])
          if (await _readUtf8TextFile(shell) case final text?) text,
      ]),
    );
  } on FileSystemException {
    // Caught mid-swap: the next event reads it whole.
    return null;
  }
}

Future<String?> _name(String current) async {
  final raw = await _readUtf8TextFile('$current/theme.name');
  if (raw != null) {
    final name = raw.trim();
    if (name.isNotEmpty) return name;
  }
  final link = Link('$current/theme');
  if (await link.exists()) {
    final target = await link.target();
    return target.split('/').lastWhere((part) => part.isNotEmpty);
  }
  return null;
}

Future<String?> _readUtf8TextFile(String path) async {
  if (Platform.isLinux) {
    try {
      final result = na.FileManager.instance.readUtf8TextFile(
        path,
        _maxConfigBytes,
      );
      if (result.status == na.FileReadTextStatus.ok) {
        return result.content ?? '';
      }
      if (result.status != na.FileReadTextStatus.unsupported) {
        return null;
      }
    } on Object {
      // Native runtime unavailable or unsupported; fall back to dart:io.
    }
  }
  try {
    final file = File(path);
    if (!await file.exists()) return null;
    return await file.readAsString();
  } on FileSystemException {
    return null;
  }
}
