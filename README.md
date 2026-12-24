# VeloLeaf

VeloLeaf is an Android-first Flutter application for importing, viewing, editing, signing, downloading, and sharing PDF documents offline.

## Features

- Import and store PDF documents locally without overwriting originals.
- View multi-page PDFs with scrolling, zoom, page navigation, and go-to-page support.
- Form detection & guided filling (100% offline):
  - Automatically scans opened PDFs in the background across three engines: native interactive AcroForm fields (`pdfium_dart`), non-interactive digital PDF layouts (blank lines, drawn input lines, checkbox glyphs/boxes, and signature lines), and scanned/image-only pages via on-device OCR (`google_mlkit_text_recognition` + dark-pixel horizontal line detection).
  - Step-by-step guided checklist with progress bar, filters (`All`, `Remaining`, `Completed`, `Skipped`), tap-to-scroll field highlights, keyboard-friendly stepper bar (`Prev` / `Skip` / `Next`), manual field addition, box position/size adjustment, field renaming, and a completion prompt when finished.
  - Flattens AcroForm widgets on export so filled values stay clearly visible while preserving the original PDF.
- Local **My Info** profile & autofill:
  - Save name, email, phone, address, optional date of birth, and custom user-defined fields locally in Drift/SQLite.
  - Conservative label matching suggests saved details (never guesses on ambiguous or third-party fields like referee/emergency contact) with explicit user confirmation before applying.
  - One-tap **My Info** quick-insert inside the manual PDF editor works on every PDF.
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
- `pdfrx` and `pdfium_dart` (PDF rendering, form inspection, and non-destructive PDF modification)
- `google_mlkit_text_recognition` (on-device Latin OCR for scanned PDFs, offline)
- `share_plus` (native Android sharing)
- `image` (signature image decoding, trimming, and alpha preservation)

## Project Structure

```text
lib/
  app/        App entry, theming setup, and GoRouter configuration
  core/       Design tokens, Drift database, local storage, logging, utilities
  shared/     Reusable UI widgets and formatting extensions
  features/   home, documents, recipients, settings, personal_profile,
              pdf_viewer, pdf_editor, smart_forms, signatures, sharing
test/         Unit, widget, and PDFium integration tests (with sample form fixtures)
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
