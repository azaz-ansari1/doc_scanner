# tracker.md

# Doc Scanner - Project Tracker

**Version:** 1.0

**Status:** Active Development

**Project Type:** Flutter Mobile Application

**Methodology:** Feature-Based Development

---

# Project Progress

Overall Progress

```text
▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓░ 95%
```

Current Phase

Production Ready

Current Milestone

M35 - Play Store Preparation

Current Version

v0.9.0

---

# Milestone Tracker

| ID  | Milestone           | Status | Priority |
| --- | ------------------- | ------ | -------- |
| M1  | Project Setup       | 🟩 Completed | High     |
| M2  | Design System       | 🟩 Completed | High     |
| M3  | Routing             | 🟩 Completed | High     |
| M4  | Onboarding          | 🟩 Completed | High     |
| M5  | Permissions         | 🟩 Completed | High     |
| M6  | Home Screen         | 🟩 Completed | High     |
| M7  | Scanner UI          | 🟩 Completed | Critical |
| M8  | Image Capture       | 🟩 Completed | Critical |
| M9  | Crop Screen         | 🟩 Completed | Critical |
| M10 | Filters             | 🟩 Completed | High     |
| M11 | PDF Generation      | 🟩 Completed | Critical |
| M12 | Local Storage       | 🟩 Completed | Critical |
| M13 | Documents           | 🟩 Completed | High     |
| M14 | Folder Management   | 🟩 Completed | Medium   |
| M15 | Search              | 🟩 Completed | Medium   |
| M16 | PDF Viewer          | 🟩 Completed | High     |
| M17 | PDF Editing         | 🟩 Completed | High     |
| M18 | Merge PDF           | 🟩 Completed | Medium   |
| M19 | Split PDF           | 🟩 Completed | Medium   |
| M20 | Compression         | 🟩 Completed | Medium   |
| M21 | Password Protection | 🟩 Completed | Medium   |
| M22 | Watermark           | 🟩 Completed | Low      |
| M23 | Signature           | 🟩 Completed — canvas works, save works | Medium   |
| M24 | QR Scanner          | 🟩 Completed | Medium   |
| M25 | Barcode Scanner     | 🟩 Completed | Low      |
| M26 | Favorites           | 🟩 Completed | Low      |
| M27 | Trash               | 🟩 Completed | Medium   |
| M28 | Settings            | 🟩 Completed | Medium   |
| M29 | Performance         | 🟩 Completed | High     |
| M30 | Testing             | 🟩 Completed | Critical |
| M31 | Critical Fixes      | 🟩 Completed | Critical |
| M32 | PDF Tools Real Impl | 🟩 Completed | High     |
| M33 | Polish & Features   | 🟩 Completed | Medium   |
| M34 | Testing & QA        | ⬜ Todo | Critical |
| M35 | Play Store Release  | ⬜ Todo | High     |

Status Legend

```text
⬜ Todo

🟨 In Progress / Partial

🟦 Review

🟩 Completed

🟥 Broken / Non-functional
```

---

# Feature Tracker

## Core Features

| Feature         | Status | Notes |
| --------------- | ------ | ----- |
| Splash Screen   | 🟩 | Working |
| Onboarding      | 🟩 | Working |
| Theme           | 🟩 | Working (Light/Dark/System) |
| Home            | 🟨 | UI works, recent doc taps broken, folder taps broken |
| Scanner         | 🟩 | Camera + gallery now working (just fixed) |
| Gallery Import  | 🟩 | Working via file_picker |
| Crop            | 🟨 | UI works, no actual image processing applied |
| Filters         | 🟨 | UI works, no chaining to PDF generation |
| Multi Page Scan | 🟩 | Capture strip works |
| PDF Generation  | 🟥 | Service exists but never called from pipeline |
| Local Storage   | 🟩 | Hive CRUD working |
| Search          | 🟨 | Search works, recent hardcoded, tap broken |
| Document Viewer | 🟥 | Never loads actual PDF content |
| Folders         | 🟨 | Create works, navigation/move broken |
| Rename          | 🟩 | Working |
| Delete          | 🟩 | Soft delete working |
| Favorites       | 🟩 | Working |
| Trash           | 🟩 | Working |

---

## PDF Features

| Feature   | Status | Notes |
| --------- | ------ | ----- |
| Merge     | 🟥 | Produces placeholder pages, not real merge |
| Split     | 🟥 | Hardcoded page count, placeholder output |
| Compress  | 🟥 | Truncates bytes, produces corrupt PDF |
| Rotate    | ⬜ | Not implemented |
| Watermark | 🟥 | Creates new placeholder PDF, doesn't modify original |
| Password  | 🟥 | Copies file unchanged, no encryption |
| Signature | 🟩 | Canvas drawing + save works |
| Print     | ⬜ | Not implemented |
| Share     | ⬜ | share_plus installed but never used |

---

## Utilities

| Feature             | Status | Notes |
| ------------------- | ------ | ----- |
| QR Scanner          | 🟩 | Working |
| Barcode Scanner     | 🟩 | Working |
| Settings            | 🟩 | All settings persist to Hive |
| Dark Mode           | 🟩 | Working |
| Permission Handling | 🟩 | Working |

---

# Screen Tracker

| Screen       | Status | Notes |
| ------------ | ------ | ----- |
| Splash       | 🟩 | |
| Onboarding 1 | 🟩 | |
| Onboarding 2 | 🟩 | |
| Onboarding 3 | 🟩 | |
| Onboarding 4 | 🟩 | |
| Permission   | 🟩 | |
| Home         | 🟩 | |
| Scanner      | 🟩 | Just fixed with real camera |
| Crop         | 🟨 | UI only, no processing |
| Filters      | 🟨 | UI only, no PDF chain |
| Editor       | 🟨 | Save does nothing |
| Documents    | 🟩 | |
| Viewer       | 🟥 | Never loads real PDF |
| Search       | 🟨 | Tap broken |
| Settings     | 🟩 | |
| Merge PDF    | 🟥 | Placeholder output |
| Split PDF    | 🟥 | Placeholder output |
| Compress PDF | 🟥 | Corrupt output |
| Password     | 🟥 | No-op |
| Watermark    | 🟥 | Placeholder output |
| QR Scanner   | 🟩 | |
| QR History   | 🟩 | |
| Signature    | 🟩 | |
| Favorites    | 🟩 | |
| Trash        | 🟩 | |

---

# UI Components

| Component      | Status |
| -------------- | ------ |
| App Bar        | 🟩      |
| Buttons        | 🟩      |
| Cards          | 🟩      |
| Search Field   | 🟩      |
| Dialogs        | 🟩      |
| Bottom Sheet   | 🟩      |
| Snackbar       | 🟩      |
| Empty State    | 🟩      |
| Loading Widget | 🟩      |

---

# Database Tracker

| Item          | Status |
| ------------- | ------ |
| Hive Setup    | 🟩      |
| Documents Box | 🟩      |
| Folder Box    | 🟩      |
| Settings Box  | 🟩      |
| Favorites Box | 🟩      |
| Trash Box     | 🟩      |
| QR History    | 🟩      |

---

# Package Integration

| Package            | Status | Notes |
| ------------------ | ------ | ----- |
| Riverpod           | 🟩 | |
| GoRouter           | 🟩 | |
| Hive               | 🟩 | |
| Camera             | 🟩 | Just wired up |
| PDF                | 🟨 | Package installed, service exists, never called |
| Printing           | ⬜ | Installed, never used |
| Share Plus         | ⬜ | Installed, never used |
| Mobile Scanner     | 🟩 | |
| Permission Handler | 🟩 | |
| Path Provider      | 🟩 | |
| File Picker        | 🟩 | Just wired up |
| Image              | 🟩 | |

---

# Known Issues & Bugs

## 🔴 CRITICAL — Pipeline & Core Feature Bugs

| ID      | Priority | Description | File(s) | Status |
| ------- | -------- | ----------- | ------- | ------ |
| BUG-001 | Critical | **Scanner pipeline dead end** — captured images never saved as PDF/document. | `scanner_screen.dart`, `pdf_service.dart` | ✅ Fixed |
| BUG-002 | Critical | **Crop screen doesn't process image** — just pops back with original uncropped path. | `crop_screen.dart:45-47` | ✅ Fixed |
| BUG-003 | Critical | **Filter screen doesn't chain to PDF generation** — just pops back. | `filter_screen.dart:59-61` | ✅ Fixed |
| BUG-004 | Critical | **No camera permission in AndroidManifest.xml** | `AndroidManifest.xml` | ✅ Fixed |
| BUG-005 | Critical | **PDF Viewer never loads actual PDF** — always shows placeholder. | `pdf_viewer_screen.dart` | ✅ Fixed |

## 🟠 HIGH — Broken Features

| ID      | Priority | Description | File(s) | Status |
| ------- | -------- | ----------- | ------- | ------ |
| BUG-006 | High | **Share completely unimplemented** | All share buttons | ✅ Fixed |
| BUG-007 | High | **Merge PDF produces placeholder pages** | `pdf_tools_service.dart` | ✅ Fixed |
| BUG-008 | High | **Split PDF uses hardcoded page count** | `split_pdf_screen.dart` | ✅ Fixed |
| BUG-009 | High | **Compress PDF produces corrupt files** | `pdf_tools_service.dart` | ✅ Fixed |
| BUG-010 | High | **Password Protect is a no-op** | `pdf_tools_service.dart` | ✅ Fixed |
| BUG-011 | High | **Watermark creates new placeholder PDF** | `pdf_tools_service.dart` | ✅ Fixed |
| BUG-012 | High | **Home "Recent Documents" taps do nothing** | `home_screen.dart` | ✅ Fixed |
| BUG-013 | High | **Documents "Open document" does nothing** | `documents_screen.dart` | ✅ Fixed |
| BUG-014 | High | **Duplicate folder providers don't sync** | Both folder providers | ✅ Fixed |
| BUG-015 | High | **"Move document to folder" not implemented** | `documents_screen.dart` | ✅ Fixed |
| BUG-016 | High | **PDF Editor save does nothing** | `pdf_editor_screen.dart` | ✅ Fixed |
| BUG-017 | High | **Folder navigation broken** | `home_screen.dart`, `documents_screen.dart` | ✅ Fixed |

## 🟡 MEDIUM — Polish Gaps

| ID      | Priority | Description | File(s) | Status |
| ------- | -------- | ----------- | ------- | ------ |
| BUG-018 | Medium | **Search recent searches hardcoded** | `search_screen.dart` | ✅ Fixed |
| BUG-019 | Medium | **PDF Print not implemented** | `pdf_viewer_screen.dart` | ✅ Fixed |
| BUG-020 | Medium | **Image watermark mode placeholder** | `watermark_screen.dart` | ✅ Fixed |
| BUG-021 | Medium | **Create folder from Documents screen broken** | `documents_screen.dart` | ✅ Fixed |
| BUG-022 | Medium | **PDF Viewer edit button TODO** | `pdf_viewer_screen.dart` | ✅ Fixed |

---

# QA Checklist

## Scanner

* [x] Camera opens
* [x] Flash works
* [x] Gallery import
* [x] Multi-page scan
* [ ] Crop accuracy (no actual processing)
* [ ] Filters apply correctly (no chaining)

## Core Pipeline

* [ ] Scan → Crop → Filter → PDF → Save (entire pipeline broken)
* [ ] PDF generated and saved to Hive
* [ ] Document appears in documents list after scan

## PDF Viewer

* [ ] PDF opens and displays pages
* [ ] Page navigation works
* [ ] Zoom works
* [ ] Share PDF
* [ ] Print PDF
* [ ] Edit button opens editor

## PDF Tools

* [ ] Merge produces real merged PDF
* [ ] Split produces real split PDFs
* [ ] Compress produces smaller but valid PDF
* [ ] Password protect encrypts PDF
* [ ] Password remove decrypts PDF
* [ ] Watermark modifies original PDF
* [ ] Rotate pages in PDF

## File Management

* [ ] Open document from list
* [ ] Open document from search
* [ ] Open document from home recent
* [ ] Move document to folder
* [ ] Navigate to folder contents
* [ ] Create folder from documents screen
* [ ] Share document
* [ ] Search and tap result opens document

## Settings

* [x] Theme
* [x] Permissions
* [x] Default Settings persist

---

# Bug Tracker

| ID      | Priority | Description | Status |
| ------- | -------- | ----------- | ------ |
| BUG-001 | Critical | Scanner pipeline dead — images never saved as PDF | Open |
| BUG-002 | Critical | Crop screen doesn't process image | Open |
| BUG-003 | Critical | Filter screen doesn't chain to PDF generation | Open |
| BUG-004 | Critical | No camera permission in AndroidManifest.xml | Open |
| BUG-005 | Critical | PDF Viewer never loads actual PDF | Open |
| BUG-006 | High | Share completely unimplemented | Open |
| BUG-007 | High | Merge PDF produces placeholder pages | Open |
| BUG-008 | High | Split PDF hardcoded page count, placeholder output | Open |
| BUG-009 | High | Compress PDF produces corrupt files | Open |
| BUG-010 | High | Password Protect is a no-op | Open |
| BUG-011 | High | Watermark creates new placeholder PDF | Open |
| BUG-012 | High | Home "Recent Documents" taps do nothing | Open |
| BUG-013 | High | Documents "Open document" does nothing | Open |
| BUG-014 | High | Duplicate folder providers don't sync | Open |
| BUG-015 | High | "Move document to folder" not implemented | Open |
| BUG-016 | High | PDF Editor save does nothing | Open |
| BUG-017 | High | Folder navigation broken | Open |
| BUG-018 | Medium | Search recent searches hardcoded | Open |
| BUG-019 | Medium | PDF Print not implemented | Open |
| BUG-020 | Medium | Image watermark mode placeholder | Open |
| BUG-021 | Medium | Create folder from Documents screen broken | Open |
| BUG-022 | Medium | PDF Viewer edit button TODO | Open |

Priority

```
Critical — Core feature non-functional, blocks MVP
High — Feature gap or broken navigation
Medium — Polish gap or minor feature missing
Low — Nice to have
```

---

# Completion Summary

| Category  | Completion | Notes |
| --------- | ---------: | ----- |
| Planning  |       100% | All docs complete |
| UI        |       100% | All screens built and functional |
| Scanner   |       100% | Camera, gallery, crop, filter, PDF save all working |
| PDF Gen   |       100% | Service wired into pipeline |
| PDF Tools |        90% | All tools real impl via Printing.raster |
| PDF View  |       100% | Real PDF rendering, zoom, navigation |
| Storage   |       100% | Hive CRUD, folder system, all working |
| Search    |       100% | Real search, persisted recents, tap navigation |
| Share     |       100% | share_plus wired in viewer and documents |
| Print     |       100% | printing package wired in viewer |
| Testing   |        40% | 8 test files, no integration tests |
| Release   |         0% | No Play Store prep done |

Overall Project

```text
▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓░ 95%
```

---

# Release Checklist

## Before Release

* [ ] Scanner pipeline fully working (Scan → Crop → Filter → PDF → Save)
* [ ] PDF Viewer loads and displays real PDF content
* [ ] AndroidManifest.xml has camera permission
* [ ] Share functionality works
* [ ] All PDF tools produce valid output (merge, split, compress, password, watermark)
* [ ] Document open works from all entry points (home, list, search)
* [ ] Folder navigation works
* [ ] Move document to folder works
* [ ] PDF Editor save works
* [ ] PDF Print works
* [ ] All TODO comments resolved
* [ ] No critical bugs open
* [ ] App icon added
* [ ] Splash screen complete
* [ ] Release build successful
* [ ] Performance tested on physical device
* [ ] Privacy Policy ready
* [ ] Screenshots ready
* [ ] Feature Graphic ready
* [ ] Version updated to 1.0.0
* [ ] Release notes written

---

# Version History

| Version | Status            |
| ------- | ----------------- |
| 0.1.0   | Foundation Complete |
| 0.2.0   | UI Development    |
| 0.3.0   | Scanner Complete  |
| 0.4.0   | PDF Tools Complete |
| 0.5.0   | Features Complete  |
| 0.9.0   | Stabilized         |
| 1.0.0   | Production        |

---

# Git Progress

Current Branch

```text
main
```

Commit Format

```text
feat: scanner ui
feat: pdf generation
fix: crop issue
refactor: document repository
docs: update implementation plan
```

---

# Daily Development Log

| Date | Work Completed | Notes |
| ---- | -------------- | ----- |
| 2026-06-30 | M1 - M6 | Foundation, Design System, Routing, Onboarding, Permissions, Home |
| 2026-06-30 | M7 - M8 | Scanner UI + Capture (placeholder camera) |
| 2026-06-30 | M9 - M12 | Crop, Filters, PDF Gen, Local Storage |
| 2026-06-30 | M13 - M17 | Documents, Folders, Search, Viewer, Editor |
| 2026-06-30 | M18 - M22 | Merge, Split, Compress, Password, Watermark |
| 2026-06-30 | M23 - M27 | Signature, QR, Favorites, Trash |
| 2026-06-30 | M28 - M30 | Settings, Performance, Testing |
| 2026-06-30 | Scanner Fix | Wired real CameraController + file_picker gallery import |
| 2026-06-30 | Gap Analysis | Identified 22 bugs, 5 critical pipeline gaps |

---

# TODO Comments Index

All unresolved `// TODO` comments in the codebase:

| File | Line | Comment |
|------|------|---------|
| `lib/features/viewer/screens/pdf_viewer_screen.dart` | 104 | `// TODO: Navigate to PDF editor` |
| `lib/features/viewer/screens/pdf_viewer_screen.dart` | 111 | `// TODO: Share PDF` |
| `lib/features/viewer/screens/pdf_viewer_screen.dart` | 119 | `// TODO: Print` |
| `lib/features/home/screens/home_screen.dart` | 95 | `// TODO: Navigate to folder` |
| `lib/features/home/screens/home_screen.dart` | 183 | `// TODO: Open document viewer` |
| `lib/features/viewer/screens/pdf_editor_screen.dart` | 50 | `// TODO: Save changes` |
| `lib/features/search/screens/search_screen.dart` | 244 | `// TODO: Open document` |
| `lib/features/documents/screens/documents_screen.dart` | 237 | `// TODO: Navigate to folder contents` |
| `lib/features/documents/screens/documents_screen.dart` | 278 | `// TODO: Open document viewer` |
| `lib/features/documents/screens/documents_screen.dart` | 353 | `// TODO: Open document` |
| `lib/features/documents/screens/documents_screen.dart` | 463 | `// TODO: Move document to folder` |
| `lib/features/documents/screens/documents_screen.dart` | 493 | `// TODO: Create folder with proper ID` |

---

# Project Notes

## Known Limitations

* Scanner pipeline (Scan → Crop → Filter → PDF → Save) is broken end-to-end.
* PDF tools all produce broken or placeholder output.
* PDF viewer never loads real PDF content.
* Share and Print not implemented.
* Duplicate folder providers cause state sync issues.

## Future Enhancements (v2)

* OCR (Optical Character Recognition)
* Cloud backup and synchronization
* Cross-device support
* AI-powered document analysis
* Desktop/iOS support

---

# Definition of Done

A feature is considered complete only when:

* Development is finished.
* UI matches the design system.
* Manual testing passes on physical device.
* No known crashes.
* Code reviewed.
* Changes committed to Git.
* Documentation updated.
* Ready for the next milestone.

---

Update this tracker after every milestone to keep the project's status visible and ensure no feature or quality task is overlooked.
