# rules.md

# Doc Scanner - Development Rules & Standards

**Version:** 1.0

**Framework:** Flutter

**Architecture:** Clean Architecture

**State Management:** Riverpod

**Language:** Dart

---

# 1. Purpose

This document defines the coding standards, project conventions, Git workflow, architecture rules, UI rules, testing standards, and best practices for Doc Scanner.

Every contributor should follow these rules to maintain a clean, scalable, and maintainable codebase.

---

# 2. General Principles

Always write code that is:

* Readable
* Reusable
* Testable
* Maintainable
* Scalable
* Simple

Prefer simple solutions over clever solutions.

Follow the **KISS** (Keep It Simple, Stupid) and **DRY** (Don't Repeat Yourself) principles.

---

# 3. Architecture Rules

The project follows **Clean Architecture**.

```text
Presentation
    ↓
Application
    ↓
Domain
    ↓
Data
    ↓
Local Storage
```

Rules:

* UI must never access Hive directly.
* UI must never manipulate files directly.
* Business logic belongs in Controllers/Services.
* Data access belongs in Repositories.
* Repositories communicate with local storage.

Dependencies always point downward.

---

# 4. Folder Structure

Every feature follows the same structure.

```text
features/

scanner/

documents/

search/

settings/

folders/

Each feature contains:

controllers/

models/

repositories/

services/

providers/

screens/

widgets/
```

Do not place feature-specific code in the global `core` folder.

---

# 5. Naming Conventions

## Files

Use **snake_case**

Examples

```text
document_viewer_screen.dart

scanner_controller.dart

pdf_repository.dart
```

---

## Classes

Use **PascalCase**

```dart
DocumentRepository

ScannerController

HomeScreen
```

---

## Variables

Use **camelCase**

```dart
documentList

selectedFolder

currentPage
```

---

## Constants

Use **camelCase** with `const`.

```dart
const defaultPadding = 16.0;
```

---

## Enums

```dart
enum ThemeModeType

enum PdfFilter

enum CompressionLevel
```

---

# 6. Widget Rules

Every widget should have one responsibility.

Good

```text
DocumentCard
```

Bad

```text
DocumentCardWithDeleteRenameAndShareEverything
```

Maximum widget length

200 lines

Extract reusable widgets whenever possible.

---

# 7. Screen Rules

One screen

=

One file

Maximum screen size

400 lines

If exceeded

Extract widgets.

---

# 8. Controller Rules

Controllers should

* Manage state
* Validate input
* Coordinate repositories
* Expose UI state

Controllers should NOT

* Build widgets
* Access Hive directly
* Manipulate UI

---

# 9. Repository Rules

Repositories are responsible for:

* Reading data
* Writing data
* Updating data
* Deleting data

Repositories must never contain UI code.

---

# 10. Model Rules

Models must be immutable whenever possible.

Include:

* copyWith()
* fromJson() (if needed later)
* toJson() (future compatibility)

Implement equality for reliable comparisons.

---

# 11. Riverpod Rules

* Use `Provider` for services.
* Use `StateNotifierProvider` or `NotifierProvider` for mutable state.
* Keep providers close to the feature they belong to.
* Avoid global providers unless truly shared.

---

# 12. Routing Rules

Navigation must use **GoRouter** only.

Do not use:

```dart
Navigator.push()
```

except in isolated cases where GoRouter cannot satisfy the requirement.

Keep route names centralized.

---

# 13. Theme Rules

Never hardcode colors.

Always use:

```dart
Theme.of(context).colorScheme
```

Spacing

```dart
AppSpacing.md
```

Radius

```dart
AppRadius.md
```

Typography

```dart
Theme.of(context).textTheme
```

---

# 14. UI Rules

* Material 3 only
* Rounded corners
* 8dp spacing grid
* Minimum touch target: 48 × 48dp
* Consistent padding
* Responsive layouts
* Dark mode supported

Avoid inconsistent spacing and random font sizes.

---

# 15. State Management Rules

UI should react to state.

Do not:

* Call business logic directly from widgets.
* Store business data inside widgets.

Keep state centralized in controllers.

---

# 16. Error Handling

Never silently ignore errors.

Handle:

* Camera unavailable
* Permission denied
* Invalid file
* Storage full
* PDF generation failure

Display user-friendly messages.

Log errors in debug mode.

---

# 17. File Management Rules

All generated files should be stored inside the application directory.

Never write outside the app's managed storage without explicit user action.

Delete temporary files after successful processing.

---

# 18. Performance Rules

* Lazy load document lists.
* Cache thumbnails.
* Avoid rebuilding entire screens.
* Use `const` constructors where possible.
* Dispose controllers when no longer needed.
* Compress images before PDF generation.

Target 60 FPS on supported devices.

---

# 19. Code Style

Use:

* `final` whenever possible.
* `const` constructors.
* Null safety.
* Meaningful variable names.
* Small methods.

Avoid deeply nested code.

One method should ideally perform one task.

---

# 20. Comments

Comment **why**, not **what**.

Good

```dart
// Delay added to ensure camera is fully initialized.
```

Bad

```dart
// Increment counter.
counter++;
```

Use Dart documentation (`///`) for public APIs.

---

# 21. Git Workflow

Main branches

```text
main

develop
```

Feature branches

```text
feature/scanner

feature/pdf

feature/search

feature/settings
```

Bug fixes

```text
fix/crop-bug

fix/pdf-export
```

Hotfixes

```text
hotfix/v1.0.1
```

---

# 22. Commit Messages

Use Conventional Commits.

Examples

```text
feat: add scanner screen

feat: implement PDF generation

fix: resolve crop alignment issue

refactor: simplify document repository

docs: update implementation plan

style: format scanner widgets

test: add document repository tests

chore: upgrade dependencies
```

One feature per commit.

---

# 23. Pull Request Checklist

Before merging:

* Code builds successfully.
* Analyzer reports no errors.
* No critical warnings.
* Feature tested.
* Documentation updated.
* Screenshots added if UI changed.

---

# 24. Testing Rules

Every feature should include:

### Manual Testing

* Happy path
* Error path
* Edge cases

### Unit Tests

Repositories

Controllers

Utilities

### Widget Tests

Buttons

Forms

Navigation

Future:

Integration tests.

---

# 25. Dependencies

Only add packages when:

* They solve a real problem.
* They are actively maintained.
* They have good documentation.
* They have acceptable community adoption.

Remove unused packages promptly.

---

# 26. Security Rules

* Do not log sensitive file paths in production.
* Keep all documents local.
* Never upload files without explicit user action.
* Validate imported files before processing.

---

# 27. Accessibility

* Support large text.
* Provide semantic labels for interactive elements.
* Maintain sufficient color contrast.
* Ensure controls are reachable with one hand where practical.

---

# 28. Definition of Done

A task is complete only when:

* Functionality works.
* UI matches the design.
* No known crashes.
* Code follows project rules.
* Manual testing passes.
* Code reviewed.
* Documentation updated.
* Changes committed.

---

# 29. Code Review Checklist

Reviewers should verify:

* Architecture is respected.
* Naming conventions are followed.
* No duplicated logic.
* No unnecessary complexity.
* Performance considerations addressed.
* Error handling implemented.
* UI consistency maintained.
* Documentation updated if needed.

---

# 30. Future-Proofing

Write code that can accommodate:

* OCR support
* Cloud synchronization
* User accounts
* AI features
* Desktop platform
* iOS platform

Avoid tightly coupling features to today's requirements.

---

# 31. Documentation Rules

Whenever a new feature is added:

Update:

* `PRD.md` (if requirements change)
* `techspec.md` (if architecture changes)
* `appflow.md` (if navigation changes)
* `design.md` (if UI changes)
* `schema.md` (if models change)
* `implementation-plan.md` (if roadmap changes)
* `tracker.md` (update progress)

Documentation should evolve alongside the codebase.

---

# 32. Non-Negotiable Rules

* No business logic inside widgets.
* No direct database access from the UI.
* No hardcoded colors, spacing, or strings.
* No duplicated code.
* No dead or commented-out code in production.
* No force-unwrapping nullable values without validation.
* No skipping error handling.
* No feature is complete without testing.
* Every commit must leave the project in a buildable state.
* Prioritize maintainability over shortcuts.

---

# 33. Project Philosophy

Doc Scanner should remain:

* Fast
* Lightweight
* Offline-first
* Privacy-focused
* Easy to maintain
* Easy to extend
* Pleasant to use

Every technical decision should reinforce these principles. When in doubt, choose the approach that keeps the codebase simpler, more consistent, and easier to evolve.
