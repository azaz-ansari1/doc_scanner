# appflow.md

# Doc Scanner - Application Flow

**Version:** 1.0

**Platform:** Android

**Navigation:** GoRouter

**Design System:** Material 3

---

# 1. Purpose

This document defines every user flow, screen transition, navigation rule, and interaction within the Doc Scanner application.

Goals:

* Simple navigation
* Minimum number of taps
* Fast scanning
* Easy document management
* Consistent user experience

---

# 2. Navigation Structure

```text
Splash
    │
    ▼
First Launch?
    │
 ┌──┴─────────────┐
 │                │
 ▼                ▼
Onboarding      Home
 │
 ▼
Permissions
 │
 ▼
Home
├── Scanner
├── Documents
├── Search
└── Settings
```

Bottom Navigation

```
Home

Scanner

Documents

Settings
```

The **Scanner** tab is the primary action and should always be easily accessible.

---

# 3. First Launch Flow

```
App Launch

↓

Splash Screen

↓

Check First Launch

↓

Onboarding (Only First Time)

↓

Permissions

↓

Home
```

If onboarding has already been completed:

```
App Launch

↓

Splash

↓

Home
```

The onboarding completion state should be stored locally.

---

# 4. Onboarding Flow

The onboarding is shown only once after installation.

Users may swipe between pages or use the Next button.

The Skip button immediately opens the Permissions screen.

A progress indicator (1/4, 2/4, 3/4, 4/4) is displayed at the bottom.

---

## Onboarding Screen 1

### Title

Welcome to Doc Scanner

### Description

Scan documents quickly with a fast, lightweight, and privacy-first document scanner.

### Illustration

Phone scanning a document.

Buttons

* Next
* Skip

---

## Onboarding Screen 2

### Title

Professional Quality Scans

### Description

Automatically detect edges, crop documents, and enhance every scan with professional filters.

### Illustration

Before vs After scan comparison.

Buttons

* Back
* Next
* Skip

---

## Onboarding Screen 3

### Title

Keep Everything Organized

### Description

Create folders, search documents, favorite important files, and find anything in seconds.

### Illustration

Folders containing Notes, Bills, Receipts, and Contracts.

Buttons

* Back
* Next
* Skip

---

## Onboarding Screen 4

### Title

Your Documents Stay Private

### Description

Everything stays on your device. No account required. No cloud required.

### Illustration

Phone protected with a shield.

Buttons

* Back
* Get Started

---

# 5. Permissions Flow

After tapping **Get Started**, request permissions.

```
Camera Permission

↓

Photos / Media Permission

↓

Home Screen
```

If permission is denied

```
Permission Denied

↓

Explanation Dialog

↓

Retry

OR

Open Settings

OR

Continue with Limited Features
```

---

# 6. Returning User Flow

```
Splash

↓

Load Local Data

↓

Home
```

No login.

No onboarding.

No internet dependency.

---

# 7. Home Screen Flow

Home displays:

* Recent Documents
* Favorite Documents
* Folders
* Quick Actions
* Storage Summary

Quick Actions

```
Scan Document

Import Images

Scan QR Code

Create Folder
```

Selecting a document opens the Document Viewer.

---

# 8. Scanner Flow

```
Home

↓

Scanner

↓

Live Camera Preview

↓

Capture

↓

Edge Detection

↓

Crop Screen

↓

Filter Screen

↓

Preview

↓

Save

↓

Document Viewer
```

Alternative Flow

```
Scanner

↓

Gallery Import

↓

Crop

↓

Filter

↓

Preview

↓

Save PDF
```

---

# 9. Multi-Page Scan Flow

```
Scanner

↓

Capture Page

↓

Preview

↓

Add Another Page

↓

Capture

↓

Repeat

↓

Finish

↓

Arrange Pages

↓

Save PDF
```

Users can

* Reorder pages
* Delete pages
* Rotate pages
* Add more pages

---

# 10. Crop Flow

```
Image

↓

Auto Edge Detection

↓

Manual Adjustment

↓

Confirm

↓

Filter Screen
```

If edge detection fails

* Show original image
* Allow manual adjustment

---

# 11. Filter Flow

Available Filters

* Original
* Color
* Magic Color
* Black & White
* Grayscale

Flow

```
Preview

↓

Choose Filter

↓

Adjust Brightness

↓

Adjust Contrast

↓

Apply

↓

Next
```

---

# 12. Save Document Flow

```
Preview

↓

Save

↓

Enter Name

↓

Choose Folder

↓

Generate PDF

↓

Generate Thumbnail

↓

Save Locally

↓

Document Viewer
```

Default Filename

```
DOC_YYYYMMDD_HHMMSS.pdf
```

---

# 13. Documents Flow

```
Documents

↓

Document List

↓

Open Document

↓

Viewer
```

Long Press Options

* Rename
* Move
* Favorite
* Delete
* Share
* Info

---

# 14. Folder Flow

```
Documents

↓

Folders

↓

Select Folder

↓

View Documents
```

Folder Actions

* Create
* Rename
* Delete
* Change Color

Deleting a folder does not delete its documents.

---

# 15. Search Flow

```
Search

↓

Type Keyword

↓

Instant Results

↓

Open Document
```

Search by

* File Name

---

# 16. Document Viewer Flow

```
Open PDF

↓

Zoom

↓

Scroll Pages

↓

Share

↓

Print

↓

Rename

↓

Delete

↓

Edit PDF
```

Toolbar

* Share
* Print
* Favorite
* Rename
* More

---

# 17. Edit PDF Flow

```
Viewer

↓

Edit

↓

Choose Tool
```

Tools

* Rotate
* Reorder Pages
* Delete Page
* Duplicate Page
* Compress
* Watermark
* Password Protect
* Add Signature

---

# 18. Merge PDF Flow

```
Documents

↓

Select PDFs

↓

Merge

↓

Arrange Pages

↓

Save

↓

Viewer
```

---

# 19. Split PDF Flow

```
Open PDF

↓

Split

↓

Select Pages

↓

Save

↓

Viewer
```

---

# 20. QR Scanner Flow

```
Scanner

↓

QR Mode

↓

Scan

↓

Result
```

Available Actions

* Open Link
* Copy
* Share
* Save History

---

# 21. Barcode Scanner Flow

```
Scanner

↓

Barcode Mode

↓

Scan

↓

Display Result

↓

Copy
```

---

# 22. Share Flow

```
Document

↓

Share

↓

Android Share Sheet

↓

Selected Application
```

---

# 23. Print Flow

```
Viewer

↓

Print

↓

Android Print Service

↓

Printer

↓

Done
```

---

# 24. Delete Flow

```
Long Press

↓

Delete

↓

Confirmation

↓

Move to Trash
```

---

# 25. Trash Flow

```
Trash

↓

Deleted Documents
```

Available Actions

* Restore
* Delete Permanently
* Empty Trash

---

# 26. Favorites Flow

```
Long Press

↓

Favorite

↓

Home

↓

Favorites Section
```

---

# 27. Settings Flow

Settings

* Theme
* Image Quality
* PDF Quality
* Compression
* Default Page Size
* Rate App
* Feedback
* About
* Privacy Policy

---

# 28. Error Flows

### Camera Permission Denied

```
Scanner

↓

Permission Denied

↓

Retry

↓

Open Settings
```

### Low Storage

```
Save PDF

↓

Storage Full

↓

Warning

↓

Cancel
```

### Invalid PDF

```
Open PDF

↓

Error

↓

Close
```

---

# 29. Navigation Rules

* Scanner is always accessible from Bottom Navigation.
* Back returns to the previous screen.
* Unsaved changes require confirmation.
* Saved documents open automatically after saving.
* Bottom navigation state is preserved.

---

# 30. Empty States

Home

"No documents yet."

Primary Action

**Scan Your First Document**

---

Search

"No matching documents."

---

Folder

"This folder is empty."

---

Favorites

"No favorite documents."

---

Trash

"Trash is empty."

---

# 31. Complete Navigation Map

```text
Splash
│
├── Onboarding (First Launch Only)
│   ├── Welcome
│   ├── Professional Scans
│   ├── Organize Documents
│   ├── Privacy
│   └── Permissions
│
└── Home
    ├── Scanner
    │   ├── Camera
    │   ├── Gallery
    │   ├── Crop
    │   ├── Filters
    │   ├── Preview
    │   └── Save
    │
    ├── Documents
    │   ├── Viewer
    │   ├── Edit PDF
    │   ├── Merge PDF
    │   ├── Split PDF
    │   ├── Trash
    │   └── Favorites
    │
    ├── Search
    │
    └── Settings
```

---

# 32. UX Principles

* Scanner should always be one tap away.
* Most actions should require no more than three taps.
* Use smooth Material 3 transitions.
* Preserve user progress whenever possible.
* Confirm only destructive actions.
* Keep interactions fast and predictable.
* Prioritize scanning speed over unnecessary animations.
* Maintain a consistent visual language across all screens.
