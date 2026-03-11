# Lens Protective OS

Lens is a Flutter codebase designed for high-trust safety workflows and a calming Zen-Modern interface.

## Complete file manifest

### Root Directory

- `README.md`  
  Project blueprint, architecture map, and setup instructions.
- `pubspec.yaml`  
  Flutter package config (AI networking, encryption, biometrics, UI dependencies).
- `.env`  
  Private environment values for model/API credentials.
- `main.dart`  
  Primary app entrypoint: bootstraps env, runs startup security check, and launches biometric gate.

### `lib/features/analyzer` (Intelligence Engine)

- `analyzer_screen.dart`  
  Analyzer UI with glass-like cards, context controls, and rendered AI results.
- `ai_service.dart`  
  AI transport client for sending text context and receiving analysis.
- `tactic_logic.dart`  
  Tag parser that normalizes model output into tactic tags (`#Gaslighting`, `#Projection`, etc.).
- `response_architect.dart`  
  Vibe-based reply strategy engine (`Gray Rock`, `Neutral`, `Firm`).
- `ocr_engine.dart`  
  Screenshot intake and OCR placeholder pipeline.

### `lib/features/archive` (The Vault)

- `archive_timeline.dart`  
  Log timeline UI for secure incident journaling and trend visibility.
- `encryption_helper.dart`  
  AES-256 encryption/decryption utility backed by secure key storage.
- `media_sequester.dart`  
  Private media storage policy facade (keeps evidence out of public gallery flows).
- `heat_map_painter.dart`  
  Canvas painter for conflict-frequency heat map visuals.
- `pdf_bundle_generator.dart`  
  Time-stamped evidence bundle PDF generation for legal/therapeutic export workflows.

### `lib/features/buffer` (The Shield)

- `buffer_dashboard.dart`  
  Communication safety dashboard.
- `script_repository.dart`  
  Categorized copy/paste boundary scripts (co-parenting/work/general).
- `jade_validator.dart`  
  Draft analysis to flag JADE patterns (Justify/Argue/Defend/Explain).
- `peace_streak_logic.dart`  
  Peace streak logic for boundary consistency tracking.

### `lib/features/horizon` (The Rebuild)

- `horizon_hub.dart`  
  Recovery hub UI for regulation and resilience tools.
- `somatic_engine.dart`  
  Haptic-guided breathing/reset sequences.
- `intuition_trainer.dart`  
  Red-flag scenario logic and scoring.
- `boundary_tracker.dart`  
  Non-negotiable boundary tracking and adherence scoring.

### `lib/features/safety` (Protection & Stealth)

- `panic_redirect.dart`  
  Decoy redirect launcher (banana bread search).
- `icon_mask_service.dart`  
  App-icon disguise service facade (for native channel integration).
- `auth_manager.dart`  
  Biometric lock and re-auth lifecycle policy.
- `stealth_billing_info.dart`  
  In-app stealth billing disclosure widget.

### `lib/theme` (Visual Identity)

- `zen_palette.dart`  
  Canonical palette constants (Cream, Sage, Slate).
- `typography_engine.dart`  
  Lora + Inter typography mapping across theme layers.
- `glass_styles.dart`  
  Shared blur/opacity/shadow glass card styling helpers.

### `assets/`

- `assets/lottie/focus_animation.json`  
  Calm loading animation placeholder for AI analysis flow.

## Quick start

```bash
flutter pub get
flutter run -t main.dart
```
