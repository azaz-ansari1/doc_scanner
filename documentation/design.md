# design.md

# Doc Scanner - Design System

**Version:** 1.0

**Platform:** Android

**Design Language:** Material Design 3

**Framework:** Flutter

**Theme:** Light & Dark

---

# 1. Design Philosophy

Doc Scanner follows four principles:

* Simplicity
* Speed
* Accessibility
* Consistency

The interface should feel clean, modern, and distraction-free. Every screen should help users complete document-related tasks with as few taps as possible.

---

# 2. Design Goals

* Minimal UI
* Large touch targets
* Easy one-handed usage
* Material 3 components
* Fast visual feedback
* Consistent spacing
* Professional appearance

---

# 3. Color System

## Primary Color

```text
#2563EB
```

Blue represents trust, productivity, and documents.

---

## Secondary

```text
#38BDF8
```

---

## Success

```text
#16A34A
```

---

## Warning

```text
#F59E0B
```

---

## Error

```text
#DC2626
```

---

## Background

Light

```text
#F8FAFC
```

Dark

```text
#121212
```

---

## Surface

Light

```text
#FFFFFF
```

Dark

```text
#1E1E1E
```

---

## Text

Primary

```text
#111827
```

Secondary

```text
#6B7280
```

Dark Theme

```text
#FFFFFF
```

---

# 4. Typography

Font

**Google Sans** (preferred)

Fallback

Roboto

---

## Display Large

32

Bold

---

## Display Medium

28

Bold

---

## Headline

24

SemiBold

---

## Title

20

Medium

---

## Body

16

Regular

---

## Caption

14

Regular

---

## Small Text

12

Regular

---

# 5. Iconography

Material Symbols Rounded

Icons should be:

* Rounded
* Consistent size
* Filled only for active states

Default Sizes

20

24

28

32

---

# 6. Spacing System

Base Unit

8dp

Spacing Scale

```text
4

8

12

16

20

24

32

40

48

64
```

Never use arbitrary spacing.

---

# 7. Border Radius

Small

8dp

Medium

12dp

Large

16dp

Extra Large

24dp

Floating Button

Circular

---

# 8. Elevation

Cards

1

Bottom Navigation

2

Dialogs

3

Floating Action Button

4

Avoid excessive shadows.

---

# 9. Buttons

## Primary Button

Filled

Blue background

White text

Height

56dp

Radius

16dp

---

## Secondary Button

Outlined

Blue border

Transparent background

---

## Text Button

Used for:

Cancel

Skip

Back

---

## Floating Action Button

Large circular button

Scanner icon

Primary color

Appears on Home screen.

---

# 10. Navigation

Bottom Navigation

Items

Home

Scanner

Documents

Settings

Scanner is visually emphasized.

---

# 11. App Bar

Height

64dp

Large title

Minimal actions

Background follows surface color.

---

# 12. Cards

Rounded

16dp

Padding

16dp

Used for

* Recent documents
* Folder previews
* Settings groups
* Empty states

---

# 13. Lists

Row Height

72dp

Thumbnail Left

Title

Subtitle

Overflow Menu

Chevron

---

# 14. Inputs

Filled TextField

Rounded

12dp

Used for

Rename

Search

Folder Name

---

# 15. Bottom Sheets

Rounded top corners

24dp

Draggable

Used for

Rename

Share

Filters

Document actions

---

# 16. Dialogs

Confirmation

Delete

Permissions

Errors

Maximum Width

320dp

---

# 17. Snackbars

Used for

Saved

Deleted

Copied

Shared

Duration

3 seconds

---

# 18. Progress Indicators

Circular

Used during

PDF generation

Image processing

Compression

---

# 19. Animations

Duration

200–300ms

Transitions

Fade

Scale

Slide

Avoid flashy animations.

---

# 20. Splash Screen

Center Logo

App Name

Small loading indicator

Duration

1–2 seconds

---

# 21. Onboarding

4 pages

Large illustration

Title

Description

Progress indicator

Buttons

Skip

Next

Back

Get Started

---

# 22. Home Screen

Sections

Recent Documents

Folders

Quick Actions

Storage Summary

Floating Scan Button

Clean layout with generous spacing.

---

# 23. Scanner Screen

Full-screen camera

Top Bar

Flash

Grid

Settings

Bottom

Gallery

Capture

Multi-page

Large centered capture button.

---

# 24. Crop Screen

Dark background

Document preview

Resizable crop corners

Rotate

Confirm

Cancel

---

# 25. Filter Screen

Large preview

Horizontal filter selector

Brightness slider

Contrast slider

Apply button

---

# 26. Preview Screen

Document preview

Page thumbnails

Add page

Delete page

Save

---

# 27. Documents Screen

Search bar

Folders

Recent

All Documents

Sort

Grid/List toggle (future)

---

# 28. Document Viewer

PDF preview

Top App Bar

Share

Print

Edit

Favorite

More

Bottom page indicator

Pinch to zoom

---

# 29. Edit PDF Screen

Tools displayed as horizontal chips

Rotate

Delete

Duplicate

Watermark

Compress

Password

Signature

---

# 30. Search Screen

Large search bar

Instant filtering

Recent searches (future)

Empty state when no results.

---

# 31. Settings Screen

Grouped cards

Appearance

Scanning

PDF

Storage

About

Simple list layout.

---

# 32. Empty States

Illustration

Title

Description

Primary Action

Example

"No documents yet."

Button

Scan Document

---

# 33. Error States

Friendly language

Illustration

Retry button

Examples

Camera unavailable

Permission denied

Storage full

---

# 34. Loading States

Skeleton loaders

Circular indicators

No blocking UI unless necessary.

---

# 35. Dark Theme

Dark surfaces

High contrast text

Blue accent remains primary

Avoid pure black backgrounds.

---

# 36. Accessibility

Minimum touch target

48 × 48dp

Contrast ratio

WCAG AA

Supports

Large fonts

Screen readers

Keyboard navigation where applicable

---

# 37. Responsive Design

Supports

Phones

Small phones

Large phones

Tablets

Landscape for viewer only.

---

# 38. Icons

Home

home_rounded

Scanner

document_scanner

Documents

folder

Settings

settings

Search

search

Favorite

favorite

Delete

delete

Share

share

Print

print

QR

qr_code_scanner

PDF

picture_as_pdf

---

# 39. Illustrations

Style

Flat

Modern

Minimal

Consistent color palette

Rounded corners

No gradients.

---

# 40. Design Principles Checklist

✓ Material 3 compliant

✓ Consistent spacing

✓ Rounded corners

✓ Large touch targets

✓ Minimal animations

✓ High contrast

✓ Fast interactions

✓ Accessibility support

✓ Offline-first experience

✓ Clean document-focused interface

---

# 41. UI Component Inventory

## Navigation

* Splash Screen
* Onboarding
* Bottom Navigation
* App Bar
* Navigation Drawer (Future)

## Buttons

* Primary Button
* Secondary Button
* Text Button
* Floating Action Button
* Icon Button

## Inputs

* Search Field
* Rename Field
* Folder Name Field

## Cards

* Document Card
* Folder Card
* Recent Card
* Settings Card

## Lists

* Document List Item
* Folder List Item
* Settings Item

## Dialogs

* Confirmation Dialog
* Delete Dialog
* Error Dialog
* Permission Dialog

## Bottom Sheets

* Document Actions
* Share Options
* Filter Selection
* Sort Options

## Indicators

* Progress Indicator
* Loading Spinner
* Page Indicator
* Empty State

---

# 42. Design Handoff Notes

* Follow Material Design 3 specifications.
* Use an 8dp spacing grid throughout the app.
* Reuse components whenever possible.
* Keep screens visually lightweight.
* Ensure every primary action is easy to discover.
* Maintain consistency across all features.
* Design every screen with one-handed usability in mind.
* Optimize for fast scanning workflows over decorative visuals.
