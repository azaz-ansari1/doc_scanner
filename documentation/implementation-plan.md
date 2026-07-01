# implementation-plan.md

# Doc Scanner - Implementation Plan

**Version:** 1.0

**Framework:** Flutter

**Architecture:** Clean Architecture

**State Management:** Riverpod

**Goal:** Build the application in small, manageable milestones where every phase results in a working application.

---

# Development Philosophy

Instead of building everything at once, the project will be developed feature by feature.

Each phase should:

* Be independently testable
* Be committed to Git
* Be reviewed before moving to the next phase
* Leave the app in a working state

Never start a new phase until the current one is stable.

---

# Milestone 1 - Project Foundation

## Goal

Create a clean Flutter project with the required architecture.

### Tasks

* Create Flutter project
* Configure Material 3
* Configure Riverpod
* Configure GoRouter
* Create folder structure
* Add required dependencies
* Configure themes
* Create reusable widgets folder
* Configure app icon placeholder
* Configure splash screen

### Deliverables

* Project builds successfully
* Navigation works
* Theme switching works

Estimated Time

1 Day

---

# Milestone 2 - Design System

## Goal

Create reusable UI components.

### Tasks

Create

* Primary Button
* Secondary Button
* Text Button
* App Bar
* Search Field
* Document Card
* Folder Card
* Empty State
* Loading Widget
* Dialogs
* Bottom Sheet
* Snackbar Helper

### Deliverables

Reusable UI library

Estimated Time

1 Day

---

# Milestone 3 - Routing

## Goal

Create all routes.

### Screens

* Splash
* Onboarding
* Home
* Scanner
* Documents
* Search
* Settings

Navigation only.

No business logic.

Estimated Time

1 Day

---

# Milestone 4 - Onboarding

## Goal

Build onboarding experience.

### Tasks

* Screen 1
* Screen 2
* Screen 3
* Screen 4
* Skip
* Next
* Back
* Progress Indicator
* Save onboarding completed flag

Estimated Time

1 Day

---

# Milestone 5 - Permissions

## Goal

Handle required permissions.

### Tasks

Camera Permission

Storage Permission

Media Permission

Permission Dialog

Open Settings

Retry

Estimated Time

0.5 Day

---

# Milestone 6 - Home Screen

## Goal

Build Home UI.

### Sections

Recent Documents

Folders

Quick Actions

Storage Card

Floating Scanner Button

No data yet.

Use mock data.

Estimated Time

1 Day

---

# Milestone 7 - Scanner UI

## Goal

Build camera interface.

### Tasks

Camera Preview

Capture Button

Gallery Button

Flash

Grid

Auto Capture Toggle

Multi-page Button

No document processing yet.

Estimated Time

2 Days

---

# Milestone 8 - Document Capture

## Goal

Capture images.

### Tasks

Take Photo

Select Gallery Images

Preview Images

Delete Image

Retake Image

Estimated Time

2 Days

---

# Milestone 9 - Crop Screen

## Goal

Document cropping.

### Tasks

Auto Detect

Manual Crop

Rotate

Perspective Fix

Confirm

Estimated Time

2 Days

---

# Milestone 10 - Filters

## Goal

Image enhancement.

### Filters

Original

Color

Magic Color

Black & White

Grayscale

Brightness

Contrast

Estimated Time

2 Days

---

# Milestone 11 - PDF Generation

## Goal

Generate PDFs.

### Tasks

Single Page

Multi Page

Compression

A4

Letter

Landscape

Portrait

Estimated Time

3 Days

---

# Milestone 12 - Local Storage

## Goal

Save documents.

### Tasks

Create Document Model

Save PDF

Save Thumbnail

Generate Metadata

Read Documents

Estimated Time

2 Days

---

# Milestone 13 - Documents Screen

## Goal

Display saved files.

### Tasks

Document List

Recent

Open Viewer

Delete

Rename

Estimated Time

2 Days

---

# Milestone 14 - Folder Management

## Goal

Organize documents.

### Tasks

Create Folder

Rename Folder

Delete Folder

Move Document

Folder Colors

Estimated Time

2 Days

---

# Milestone 15 - Search

## Goal

Search documents.

### Tasks

Search Bar

Real-time Search

Sort

Filter by Folder

Estimated Time

1 Day

---

# Milestone 16 - PDF Viewer

## Goal

Open PDFs.

### Features

Zoom

Scroll

Page Number

Share

Print

Estimated Time

2 Days

---

# Milestone 17 - PDF Editing

## Goal

Basic editing.

### Features

Rotate

Delete Page

Duplicate Page

Reorder Pages

Estimated Time

3 Days

---

# Milestone 18 - Merge PDF

## Goal

Merge documents.

### Tasks

Select PDFs

Arrange

Merge

Save

Estimated Time

2 Days

---

# Milestone 19 - Split PDF

## Goal

Split PDFs.

### Tasks

Select Pages

Create PDF

Save

Estimated Time

2 Days

---

# Milestone 20 - Compression

## Goal

Compress PDFs.

### Options

Low

Medium

High

Estimated Time

1 Day

---

# Milestone 21 - Password Protection

## Goal

Protect PDFs.

### Tasks

Add Password

Remove Password

Validation

Estimated Time

2 Days

---

# Milestone 22 - Watermark

## Goal

Add watermarks.

### Tasks

Text

Opacity

Position

Estimated Time

1 Day

---

# Milestone 23 - Digital Signature

## Goal

Sign PDFs.

### Tasks

Draw Signature

Save Signature

Insert

Resize

Estimated Time

2 Days

---

# Milestone 24 - QR Scanner

## Goal

QR scanning.

### Tasks

Scan

History

Copy

Open Link

Estimated Time

1 Day

---

# Milestone 25 - Barcode Scanner

## Goal

Barcode support.

Estimated Time

1 Day

---

# Milestone 26 - Favorites

## Goal

Favorite documents.

Estimated Time

0.5 Day

---

# Milestone 27 - Trash

## Goal

Recover deleted documents.

### Tasks

Move to Trash

Restore

Permanent Delete

Estimated Time

1 Day

---

# Milestone 28 - Settings

## Goal

User preferences.

### Features

Theme

Compression

Image Quality

Default Page Size

About

Privacy Policy



---

# Milestone 29 - Animations

## Goal

Improve UX.

### Tasks

Page Transitions

Hero Animation

Loading

Fade



---

# Milestone 30 - Performance

## Goal

Optimize.

### Tasks

Lazy Loading

Thumbnail Cache

Reduce Memory

Image Compression



---

# Milestone 31 - Critical Fixes & Pipeline Completion

## Goal

Fix all critical bugs and complete the broken scanner-to-PDF pipeline so the app is production-ready.

### Priority 1 — Scanner Pipeline (BUG-001 to BUG-003)

The core value loop is broken. Scanned images are never saved as documents.

Tasks:

* Crop screen: apply actual image cropping using the `image` package
* Crop screen: navigate to Filter screen after crop confirm (chain the pipeline)
* Filter screen: navigate to PDF generation after filter confirm
* Wire PdfService.generatePdf() into the pipeline
* Create Document object from generated PDF and save to Hive
* Handle multi-page PDF generation (all captured images → single PDF)
* Navigate to Documents screen or show success after save

### Priority 2 — Android Manifest (BUG-004)

* Add `<uses-permission android:name="android.permission.CAMERA"/>` to AndroidManifest.xml
* Add `<uses-feature android:name="android.hardware.camera" android:required="false"/>`
* Add storage permissions if needed for Android < 13

### Priority 3 — PDF Viewer (BUG-005)

* Load actual PDF file using `pdf` or `printing` package
* Display real page count
* Render PDF pages with zoom/scroll support
* Wire page navigation (slider, swipe)
* Wire edit button to navigate to PDF Editor

### Priority 4 — Share & Print (BUG-006, BUG-019)

* Import `share_plus` in viewer and documents screens
* Implement real share: `Share.shareXFiles()` with the PDF file path
* Implement print: use `Printing.layoutPdf()` from the `printing` package
* Wire share button in PDF viewer
* Wire share button in documents bottom sheet
* Wire share button in home screen document card menu

### Priority 5 — Document Navigation (BUG-012, BUG-013, BUG-017)

* Home screen: wire "Recent Documents" tap → navigate to PDF Viewer
* Home screen: wire folder tap → navigate to folder contents
* Documents screen: wire document tap → navigate to PDF Viewer
* Documents screen: wire folder tap → navigate to folder contents
* Search screen: wire search result tap → navigate to PDF Viewer

### Priority 6 — Folder System (BUG-014, BUG-015, BUG-021)

* Consolidate duplicate folder providers into a single source of truth
* Implement "Move document to folder" — update document's folderId in Hive
* Implement create folder from Documents screen
* Implement folder contents view (filter documents by folderId)

### Priority 7 — PDF Editor Save (BUG-016)

* Save annotations to the PDF file using the `pdf` package
* Persist edited PDF back to disk

Estimated Time

3 Days

---

# Milestone 32 - PDF Tools Real Implementation

## Goal

Replace all placeholder/broken PDF tool implementations with real functionality.

### Tasks

* Merge PDF: read actual PDF pages from multiple files and combine into one using `pdf` package
* Split PDF: read actual page count from PDF, split into separate PDF files
* Compress PDF: re-encode PDF with lower resolution images instead of truncating bytes
* Password Protect: use `pdf` package encryption or a PDF library that supports encryption
* Password Remove: verify password and strip encryption
* Watermark: read original PDF pages and overlay watermark text/image on each page
* Rotate: add rotate functionality to PDF viewer/editor

Estimated Time

3 Days

---

# Milestone 33 - Polish & Remaining Features

## Goal

Complete all remaining medium/low priority gaps.

### Tasks

* Search: persist recent searches to Hive, load on screen open
* PDF Print: wire printing package in viewer
* Image watermark mode: pick image and overlay on PDF pages
* PDF Editor: full annotation persistence
* Resolve all remaining TODO comments (12 total, see tracker)
* Verify all bottom sheet actions work end-to-end

Estimated Time

2 Days

---

# Milestone 34 - Testing & QA

## Goal

Full manual and automated testing.

### Tasks

* Manual testing of complete scanner pipeline on physical device
* Manual testing of all PDF tools
* Manual testing of document management (CRUD, folders, search)
* Manual testing of settings persistence
* Manual testing on low-end device
* Fix any bugs found during testing
* Add integration tests for scanner pipeline

Estimated Time

2 Days

---

# Milestone 35 - Play Store Preparation

## Goal

Prepare for Play Store release.

### Tasks

* App Icon (adaptive icon for Android)
* Feature Graphic (1024x500)
* Screenshots (at least 4 phone screenshots)
* Privacy Policy (hosted URL)
* Store Listing (title, short description, full description)
* Version Number (1.0.0)
* Release Notes
* Signed release build (AAB)
* Play Store console setup

Estimated Time

2 Days


---

# Git Workflow

Every milestone should be committed separately.

Example:

```text
feat: project setup

feat: onboarding

feat: scanner ui

feat: pdf generation

feat: document viewer

fix: crop issue

refactor: document repository
```

Never mix multiple features in one commit.

---

# Definition of Done

A milestone is complete when:

* Feature works as expected
* UI matches the design system
* No known crashes
* Code follows project rules
* Reviewed and committed
* Tested on at least one physical Android device

---

# Suggested Development Order

```text
Foundation ✅
        ↓
Design System ✅
        ↓
Routing ✅
        ↓
Onboarding ✅
        ↓
Permissions ✅
        ↓
Home ✅
        ↓
Scanner UI ✅ (camera + gallery just wired)
        ↓
Capture Images ✅
        ↓
Crop ← NEEDS FIX: apply real processing, chain to filter
        ↓
Filters ← NEEDS FIX: chain to PDF generation
        ↓
PDF Generation ← NEEDS FIX: wire into pipeline, save to Hive
        ↓
Storage ✅
        ↓
Documents ← NEEDS FIX: open/rename navigation
        ↓
Folders ← NEEDS FIX: navigation, move, sync providers
        ↓
Search ← NEEDS FIX: tap result, persist recents
        ↓
Viewer ← NEEDS FIX: load real PDF
        ↓
PDF Editing ← NEEDS FIX: save annotations
        ↓
Merge ← NEEDS FIX: real PDF merge
        ↓
Split ← NEEDS FIX: real PDF split
        ↓
Compression ← NEEDS FIX: real compression
        ↓
Password ← NEEDS FIX: real encryption
        ↓
Watermark ← NEEDS FIX: modify original PDF
        ↓
Signature ✅
        ↓
QR ✅
        ↓
Barcode ✅
        ↓
Favorites ✅
        ↓
Trash ✅
        ↓
Settings ✅
        ↓
Share ← NEEDS IMPLEMENTATION
        ↓
Print ← NEEDS IMPLEMENTATION
        ↓
Android Manifest ← NEEDS FIX: camera permission
        ↓
Testing
        ↓
Release
```

---

# Estimated Timeline

| Phase                        | Duration | Status     |
| ---------------------------- | -------: | ---------- |
| Foundation (M1-M5)           |    1 Day | 🟩 Done    |
| Core UI (M6-M8)              |   5 Days | 🟩 Done    |
| Scanner & PDF (M9-M12)       |  11 Days | 🟨 Partial |
| Document Management (M13-M15)|   7 Days | 🟨 Partial |
| PDF Viewer & Editor (M16-M17)|   5 Days | 🟥 Broken  |
| PDF Tools (M18-M22)          |   9 Days | 🟥 Broken  |
| Utilities (M23-M27)          |   3 Days | 🟩 Done    |
| Settings & Performance (M28-M30)| 3 Days | 🟩 Done    |
| Critical Fixes (M31)         |   3 Days | ⬜ Todo    |
| PDF Tools Real Impl (M32)    |   3 Days | ⬜ Todo    |
| Polish (M33)                 |   2 Days | ⬜ Todo    |
| Testing & QA (M34)           |   2 Days | ⬜ Todo    |
| Play Store (M35)             |   2 Days | ⬜ Todo    |

