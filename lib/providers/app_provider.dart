import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/history_item.dart';

// ─── Navigation ──────────────────────────────────────────────────────────────

/// Current bottom-nav tab index (0 = Scanner, 1 = Generator, 2 = History).
final currentTabProvider = StateProvider<int>((ref) => 0);

// ─── Theme ───────────────────────────────────────────────────────────────────

/// App-wide theme mode (system / light / dark).
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

// ─── QR Generator ────────────────────────────────────────────────────────────

/// The text the user has typed into the Generate tab input field.
final qrInputProvider = StateProvider<String>((ref) => '');

/// The data string currently being rendered as a QR code (set on "Generate").
final generatedQrDataProvider = StateProvider<String?>((ref) => null);

// ─── History ─────────────────────────────────────────────────────────────────

/// Manages the persistent list of scan / generation history items.
class HistoryNotifier extends StateNotifier<List<HistoryItem>> {
  HistoryNotifier() : super([]) {
    _load();
  }

  static const _storageKey = 'qr_history';

  /// Load persisted history from shared_preferences.
  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_storageKey);
    if (raw != null) {
      state = raw
          .map((e) => HistoryItem.fromJson(
              jsonDecode(e) as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    }
  }

  /// Persist current state to shared_preferences.
  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _storageKey,
      state.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  /// Add a new history entry at the top and persist.
  Future<void> add(HistoryItem item) async {
    state = [item, ...state];
    await _save();
  }

  /// Remove a single entry by id.
  Future<void> remove(String id) async {
    state = state.where((e) => e.id != id).toList();
    await _save();
  }

  /// Clear all history.
  Future<void> clearAll() async {
    state = [];
    await _save();
  }
}

final historyProvider =
    StateNotifierProvider<HistoryNotifier, List<HistoryItem>>(
  (ref) => HistoryNotifier(),
);
