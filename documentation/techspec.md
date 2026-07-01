# techspec.md

# Doc Scanner - Technical Specification

**Version:** 1.0

**Platform:** Android

**Framework:** Flutter

**Architecture:** Clean Architecture (Feature First)

**State Management:** Riverpod

**Routing:** GoRouter

**Storage:** Hive + Local File System

**Target SDK:** Android 8.0+ (API 26)

---

# 1. Technical Overview

Doc Scanner is an offline-first document scanning application designed using Clean Architecture principles. The application separates business logic, presentation, and data access to improve maintainability and scalability.

The application stores all user data locally and does not require network connectivity for core features.

---

# 2. Technology Stack

## Framework

Flutter Stable

## Programming Language

Dart

## State Management

Riverpod

Reason:

* Compile-safe
* Testable
* Scalable
* Dependency Injection support

---

## Routing

GoRouter

Reason:

* Deep linking support
* Nested navigation
* Declarative routing

---

## Local Database

Hive

Used For

* Settings
* Metadata
* Favorites
* Folder structure
* Tags
* Recent history

---

## File Storage

Application Documents Directory

Stores

* PDFs
* Images
* Thumbnails

---

## Camera

camera

Purpose

* Live camera preview
* Capture images
* Flash support

---

## Document Scanner

cunning_document_scanner

or

flutter_document_scanner

Purpose

* Edge detection
* Perspective correction

---

## Image Processing

image

Purpose

* Resize
* Crop
* Rotate
* Compress
* Filters

---

## PDF Generation

pdf

printing

Purpose

* Create PDFs
* Print
* Export

---

## QR Scanner

mobile_scanner

Purpose

QR

Barcode

---

## File Picker

file_picker

Purpose

Import PDFs

Import Images

---

## Share

share_plus

Purpose

Native Android sharing

---

## Permissions

permission_handler

Purpose

Camera

Storage

---

## Path

path_provider

Purpose

Store local documents

---

# 3. Architecture

Clean Architecture

```text
Presentation

↓

Application

↓

Domain

↓

Data

↓

Device / Storage
```

---

# 4. Folder Structure

```text
lib/

core/

config/

constants/

extensions/

helpers/

services/

widgets/

features/

home/

scanner/

pdf/

folders/

settings/

search/

qr/

models/

repositories/

screens/

controllers/

providers/

widgets/

main.dart
```

---

# 5. Feature Modules

## Scanner

Responsibilities

* Camera
* Auto crop
* Manual crop
* Filters
* Image enhancement

Independent Module

Yes

---

## PDF

Responsibilities

Create PDF

Merge

Split

Compress

Rotate

Watermark

Password

---

## Documents

Responsibilities

Store metadata

Rename

Delete

Favorite

Recent

Folder

---

## Search

Responsibilities

Search

Sort

Filter

---

## QR

Responsibilities

QR

Barcode

History

---

## Settings

Responsibilities

Theme

Language

Image Quality

Compression

---

# 6. State Management

Each feature has its own

Provider

Controller

Repository

Example

ScannerProvider

↓

ScannerController

↓

ScannerRepository

↓

ScannerService

---

# 7. Dependency Flow

UI

↓

Controller

↓

Repository

↓

Service

↓

Storage

No feature accesses storage directly.

---

# 8. Local Storage

Documents

```text
/storage/emulated/0/Android/data/

doc_scanner/

documents/

```

Thumbnails

```text
thumbnails/

```

Temporary Images

```text
cache/

```

---

# 9. Data Models

## Document

```dart
id

title

path

thumbnailPath

folderId

pageCount

size

createdAt

updatedAt

favorite
```

---

## Folder

```dart
id

name

color

createdAt
```

---

## Recent

```dart
documentId

openedAt
```

---

## Settings

```dart
theme

compression

imageQuality

defaultPageSize

defaultFilter
```

---

# 10. File Naming

Generated Format

```text
DOC_20260626_143500.pdf
```

Custom Rename Supported

---

# 11. PDF Generation Pipeline

Capture

↓

Crop

↓

Filter

↓

Resize

↓

Compress

↓

Generate PDF

↓

Create Thumbnail

↓

Save Metadata

↓

Store PDF

---

# 12. Scanner Pipeline

Camera

↓

Capture

↓

Auto Edge Detection

↓

Manual Adjustment

↓

Perspective Correction

↓

Enhancement

↓

Preview

↓

Save

---

# 13. Search Pipeline

Keyword

↓

Hive

↓

Filter

↓

Sort

↓

Return Results

---

# 14. Error Handling

Camera unavailable

↓

Show dialog

Permission denied

↓

Open settings

Low storage

↓

Show warning

Invalid PDF

↓

Show snackbar

---

# 15. Performance Targets

App Launch

<2 seconds

Camera

<1 second

Generate PDF

<5 seconds

Search

<100 ms

Memory

<200 MB

---

# 16. Security

No internet required

No analytics required

No account required

No cloud storage

All files remain on device

---

# 17. Logging

Development

debugPrint()

Production

Minimal logging

No sensitive information

---

# 18. Theme

Material 3

Light Theme

Dark Theme

Dynamic Color (Android 12+)

---

# 19. Responsive Support

Phones

Tablets

Portrait

Landscape (Viewer only)

---

# 20. Accessibility

Large Text

TalkBack

High Contrast

Material Guidelines

---

# 21. Build Variants

Debug

Release

Profile

---

# 22. Testing Strategy

Unit Tests

Repository

Controller

Widget Tests

Buttons

Forms

Navigation

Integration Tests

Scanner

PDF

Sharing

Manual QA

Regression

Performance

---

# 23. Third-Party Packages

camera

go_router

flutter_riverpod

permission_handler

path_provider

path

share_plus

printing

pdf

image

mobile_scanner

hive

hive_flutter

file_picker

uuid

intl

flutter_native_splash

flutter_launcher_icons

package_info_plus

device_info_plus

---

# 24. Coding Standards

Maximum widget length

200 lines

Maximum file length

400 lines

Use const constructors

Avoid business logic inside widgets

One class per file

Feature-first organization

Meaningful naming

Null safety everywhere

Prefer immutable models

---

# 25. Future Scalability

The architecture should support adding the following without major refactoring:

* OCR module
* Cloud synchronization
* User authentication
* AI document analysis
* Cross-device sync
* iOS support
* Desktop support
* Web support
* Plugin-based document processors

The separation of Presentation, Domain, and Data layers ensures that these future capabilities can be integrated with minimal impact on existing features.
