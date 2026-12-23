# VeloLeaf

VeloLeaf is an Android-first Flutter application for importing, viewing, editing, signing, downloading, and sharing PDF documents offline.

## Features

- Import and store PDF documents locally without overwriting originals.
- View multi-page PDFs with scrolling, zoom, page navigation, and go-to-page support.
- Edit PDFs non-destructively using PDFium:
  - Add, edit, move, resize, nudge, and duplicate multiline text with word-wrapping.
  - Draw signatures with a touch canvas or import PNG/JPEG signature images.
  - Save and reuse signatures across documents.
  - Insert dates and checkmarks.
  - Alignment snap guides, undo/redo history, and automatic draft autosave.
- Export edited copies separately while preserving the original PDF.
- Download original or edited PDFs to the device via Android's native Save As dialog.
- Share PDFs through the Android share sheet with saved recipients, optional notes, and local sharing history (`Prepared`, `User confirmed`, `Cancelled`).
- Manage saved contacts with search, sorting, validation, and email/phone copy support.
- Light, dark, and system theme preferences.

## Tech Stack

- Flutter and Dart
- Riverpod (state management and dependency injection)
- GoRouter (navigation)
- Drift / SQLite (local metadata, recipients, signatures, sharing history, and editor drafts)
- Path Provider and File Picker (local storage and native document picker)
- `pdfrx` and `pdfium_dart` (PDF rendering and non-destructive PDF modification)
- `share_plus` (native Android sharing)
- `image` (signature image decoding, trimming, and alpha preservation)

## Project Structure

```text
lib/
  app/        App entry, theming setup, and GoRouter configuration
  core/       Design tokens, Drift database, local storage, logging, utilities
  shared/     Reusable UI widgets and formatting extensions
  features/   home, documents, recipients, settings,
              pdf_viewer, pdf_editor, signatures, sharing
test/         Unit and widget tests
```

## Getting Started

1. Install dependencies:

   ```bash
   flutter pub get
   ```

2. Generate Drift database code (if modifying database tables):

   ```bash
   dart run build_runner build
   ```

3. Run static analysis and tests:

   ```bash
   flutter analyze
   flutter test
   ```

4. Run on an Android device or emulator:

   ```bash
   flutter run
   ```
