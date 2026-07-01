# schema.md

# Doc Scanner - Data Schema

**Version:** 1.0

**Platform:** Flutter

**Database:** Hive

**Storage:** Local File System

**Architecture:** Offline First

---

# 1. Overview

Doc Scanner stores all data locally on the user's device.

Storage is divided into two parts:

## Local Database (Hive)

Stores:

* Document metadata
* Folder information
* Settings
* Favorites
* Recent history
* QR history

## File Storage

Stores:

* PDF files
* Original images
* Thumbnails
* Temporary images

---

# 2. Storage Structure

```text
Android/

└── data/

    └── com.docscanner.app/

        ├── documents/

        │   ├── document_001.pdf

        │   ├── document_002.pdf

        │   └── ...

        │

        ├── thumbnails/

        │   ├── thumb_001.jpg

        │   └── ...

        │

        ├── images/

        │   ├── page_001.jpg

        │   └── ...

        │

        └── cache/

            └── temp/
```

---

# 3. Hive Boxes

The application uses the following Hive boxes.

```text
documents

folders

settings

favorites

recent

trash

qr_history

app
```

---

# 4. Document Model

Represents one scanned PDF.

```dart
Document

id : String

title : String

filePath : String

thumbnailPath : String

folderId : String?

pageCount : int

fileSize : int

createdAt : DateTime

updatedAt : DateTime

favorite : bool

isDeleted : bool
```

---

## Description

id

Unique UUID

title

User defined filename

filePath

Absolute PDF path

thumbnailPath

Preview image

folderId

Folder reference

pageCount

Number of pages

fileSize

Bytes

favorite

Favorite flag

isDeleted

Trash flag

---

# 5. Folder Model

```dart
Folder

id : String

name : String

color : int

createdAt : DateTime
```

---

## Notes

Deleting a folder does NOT delete documents.

Documents become root documents.

---

# 6. Settings Model

```dart
Settings

themeMode

imageQuality

compressionLevel

defaultPageSize

defaultFilter

cameraFlash

gridEnabled

autoCrop

firstLaunchCompleted
```

---

# 7. Favorite Model

Favorites are stored as document IDs.

```dart
Favorite

documentId
```

---

# 8. Recent Model

```dart
Recent

documentId

openedAt
```

Maximum

20 items

Old entries automatically removed.

---

# 9. Trash Model

```dart
Trash

documentId

deletedAt
```

Documents remain recoverable.

Future feature:

Auto delete after 30 days.

---

# 10. QR History

```dart
QRHistory

id

content

type

createdAt
```

Supported

QR

EAN

UPC

Code128

ISBN

---

# 11. App Model

Stores global application state.

```dart
App

appVersion

buildNumber

lastOpened

installDate
```

---

# 12. Relationships

```text
Folder

│

├────── Document

│

├────── Document

│

└────── Document
```

Favorites

```text
Document

↓

Favorite
```

Recent

```text
Document

↓

Recent
```

Trash

```text
Document

↓

Trash
```

---

# 13. File Naming

PDF

```text
DOC_20260626_143522.pdf
```

Thumbnail

```text
THUMB_20260626_143522.jpg
```

Original Image

```text
IMG_20260626_143522.jpg
```

Temporary

```text
TEMP_20260626_143522.jpg
```

---

# 14. Indexing

Indexed Fields

Documents

```text
id

title

folderId

favorite

createdAt

updatedAt
```

Folders

```text
id

name
```

QR

```text
createdAt
```

---

# 15. Search

Current

Search by

Document Name

Future

OCR Text

Tags

Metadata

---

# 16. Document Lifecycle

```text
Capture

↓

Temporary Image

↓

Crop

↓

Enhancement

↓

PDF Generation

↓

Thumbnail Generation

↓

Save Metadata

↓

Save PDF

↓

Visible in Home
```

Delete

```text
Document

↓

Trash

↓

Restore

OR

Permanent Delete
```

---

# 17. Cache

Temporary images

Temporary PDFs

Preview images

Automatically cleared after

* Successful save
* App restart
* Low storage cleanup

---

# 18. Data Validation

Document Title

Maximum

120 characters

Folder Name

Maximum

40 characters

Page Count

Minimum

1

Maximum

500

File Size

Maximum

500 MB

---

# 19. Migration Strategy

Version 1

Documents

Folders

Settings

Version 2

OCR

Tags

Cloud Sync

Version 3

Collaboration

Version 4

AI Metadata

Hive adapters should support schema versioning to allow non-destructive migrations.

---

# 20. Backup Strategy

Current Version

No automatic backup.

Users manually export PDFs.

Future

Google Drive Backup

---

# 21. Security

Documents remain local.

No uploads.

No cloud storage.

Future

Encrypted storage

PIN lock

Biometric lock

---

# 22. Data Cleanup

Remove

Temporary Images

Temporary PDFs

Unused thumbnails

Old cache

Keep

Documents

Settings

Folders

Favorites

Recent

---

# 23. Size Estimates

Metadata per document

≈ 500 bytes

Thumbnail

≈ 50 KB

PDF

Variable

Average

300 KB–5 MB

---

# 24. Example Data

## Document

```json
{
  "id": "9d4f42",
  "title": "Electricity Bill June",
  "filePath": "/documents/DOC_20260626.pdf",
  "thumbnailPath": "/thumbnails/thumb_001.jpg",
  "folderId": "folder_bills",
  "pageCount": 2,
  "fileSize": 1254000,
  "favorite": false,
  "isDeleted": false,
  "createdAt": "2026-06-26T09:30:00",
  "updatedAt": "2026-06-26T09:30:00"
}
```

## Folder

```json
{
  "id": "folder_bills",
  "name": "Bills",
  "color": 4280391411,
  "createdAt": "2026-06-01T12:00:00"
}
```

---

# 25. Future Schema Expansion

Reserved models for future versions:

```text
OCRText

Tag

CloudBackup

User

SharedDocument

Comment

AIHistory

SyncQueue
```

These models are intentionally excluded from the MVP but the schema is designed to accommodate them without major restructuring.

---

# 26. Schema Summary

| Entity    | Storage            | Purpose                                         |
| --------- | ------------------ | ----------------------------------------------- |
| Document  | Hive + File System | Stores scanned PDF metadata and file references |
| Folder    | Hive               | Organizes documents                             |
| Settings  | Hive               | Stores user preferences                         |
| Favorite  | Hive               | Quick access to starred documents               |
| Recent    | Hive               | Recently opened documents                       |
| Trash     | Hive               | Recoverable deleted documents                   |
| QRHistory | Hive               | Stores QR and barcode scan history              |
| App       | Hive               | Global application state                        |

---

# 27. Design Principles

* Offline-first architecture
* Lightweight metadata storage
* Fast document lookup
* UUID-based relationships
* Clear separation between metadata and binary files
* Future-ready schema for OCR, cloud sync, and collaboration
* Safe migrations using Hive adapters and versioning
* Minimal storage overhead while supporting thousands of documents
