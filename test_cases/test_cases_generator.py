#!/usr/bin/env python3
"""
Doc Scanner — Comprehensive Manual QA Test Cases
Generated for the entire application (M1–M30)
"""

import openpyxl
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.utils import get_column_letter

wb = openpyxl.Workbook()

# ── Styles ──────────────────────────────────────────────────────────────
HEADER_FONT = Font(name='Calibri', bold=True, size=11, color='FFFFFF')
HEADER_FILL = PatternFill(start_color='2B5797', end_color='2B5797', fill_type='solid')
MODULE_FILL = PatternFill(start_color='D6E4F0', end_color='D6E4F0', fill_type='solid')
MODULE_FONT = Font(name='Calibri', bold=True, size=11, color='1F3864')
BODY_FONT = Font(name='Calibri', size=10)
WRAP = Alignment(wrap_text=True, vertical='top')
CENTER_WRAP = Alignment(wrap_text=True, vertical='top', horizontal='center')
THIN_BORDER = Border(
    left=Side(style='thin', color='B4C6E7'),
    right=Side(style='thin', color='B4C6E7'),
    top=Side(style='thin', color='B4C6E7'),
    bottom=Side(style='thin', color='B4C6E7'),
)

P_CRITICAL = PatternFill(start_color='FCE4EC', end_color='FCE4EC', fill_type='solid')
P_HIGH = PatternFill(start_color='FFF3E0', end_color='FFF3E0', fill_type='solid')
P_MEDIUM = PatternFill(start_color='E8F5E9', end_color='E8F5E9', fill_type='solid')
P_LOW = PatternFill(start_color='E3F2FD', end_color='E3F2FD', fill_type='solid')

modules = []

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 1. SPLASH SCREEN
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("Splash Screen", [
    ("TC-SPL-001", "App launch shows splash screen",
     "1. Kill the app completely.\n2. Tap the app icon to launch.",
     "Splash screen appears with Doc Scanner icon and app name centered on screen.",
     "Critical"),
    ("TC-SPL-002", "Splash screen displays app branding",
     "1. Launch the app.",
     "Splash shows: scanner icon (size 72), 'Doc Scanner' text in primary color with bold font.",
     "High"),
    ("TC-SPL-003", "Splash auto-navigates after delay",
     "1. Launch the app.\n2. Wait.",
     "After 2 seconds, the app automatically navigates away from splash.",
     "High"),
    ("TC-SPL-004", "First launch routes to Onboarding",
     "1. Clear app data or uninstall/reinstall.\n2. Launch the app.",
     "After splash, the app navigates to the Onboarding screen (page 1 of 4).",
     "Critical"),
    ("TC-SPL-005", "Subsequent launches route to Home",
     "1. Complete onboarding once.\n2. Close and relaunch the app.",
     "After splash, the app navigates directly to the Home screen.",
     "High"),
    ("TC-SPL-006", "Splash screen orientation",
     "1. Launch the app in portrait mode.",
     "Splash renders correctly in portrait with no layout overflow.",
     "Medium"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 2. ONBOARDING
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("Onboarding", [
    ("TC-OBD-001", "Onboarding shows 4 pages",
     "1. Launch app for the first time.",
     "4 onboarding pages are available, each with unique title, description and illustration.",
     "High"),
    ("TC-OBD-002", "Swipe left advances to next page",
     "1. On page 1, swipe left.",
     "Page 2 appears with a smooth PageView transition.",
     "High"),
    ("TC-OBD-003", "Swipe right goes back to previous page",
     "1. On page 2, swipe right.",
     "Page 1 appears again.",
     "High"),
    ("TC-OBD-004", "Next button advances page",
     "1. On page 1, tap the 'Next' button.",
     "Advances to page 2.",
     "High"),
    ("TC-OBD-005", "Back button on pages 2-4",
     "1. Navigate to page 2.\n2. Tap 'Back'.",
     "Returns to page 1.",
     "High"),
    ("TC-OBD-006", "Skip button present on all pages",
     "1. Check each onboarding page.",
     "A 'Skip' button/label is visible on every page.",
     "Medium"),
    ("TC-OBD-007", "Skip navigates to Permissions",
     "1. Tap 'Skip' on page 1.",
     "App navigates directly to the Permissions screen.",
     "High"),
    ("TC-OBD-008", "Progress indicator shows current page",
     "1. Navigate between pages.",
     "A dot/progress indicator updates to reflect the current page index.",
     "Medium"),
    ("TC-OBD-009", "Last page shows 'Get Started' button",
     "1. Navigate to page 4.",
     "The 'Next' button is replaced by a 'Get Started' button.",
     "High"),
    ("TC-OBD-010", "Get Started completes onboarding",
     "1. Tap 'Get Started' on page 4.",
     "Onboarding is marked complete. App navigates to Permissions screen. Onboarding will not show again.",
     "Critical"),
    ("TC-OBD-011", "Back button hidden on page 1",
     "1. On page 1, look for a Back button.",
     "No Back button is visible on the first page.",
     "Low"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 3. PERMISSIONS
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("Permissions", [
    ("TC-PER-001", "Permission screen displays",
     "1. Complete onboarding or launch app fresh.",
     "A dedicated permissions screen appears with a list of required permissions (Camera, Storage).",
     "High"),
    ("TC-PER-002", "Grant camera permission",
     "1. Tap the 'Grant' or 'Allow' button for Camera.\n2. Accept the system dialog.",
     "Camera permission is granted. UI updates to show granted status.",
     "Critical"),
    ("TC-PER-003", "Deny camera permission",
     "1. Tap 'Grant' for Camera.\n2. Deny in the system dialog.",
     "Permission denied. UI shows denied status. A message explains why the permission is needed.",
     "High"),
    ("TC-PER-004", "All permissions granted navigates to Home",
     "1. Grant all required permissions.",
     "App navigates to the Home screen.",
     "Critical"),
    ("TC-PER-005", "Already granted permissions show correct status",
     "1. Grant permissions.\n2. Relaunch app.",
     "Permissions screen shows all permissions as already granted.",
     "Medium"),
    ("TC-PER-006", "Open settings link when permanently denied",
     "1. Deny permission and check 'Don't ask again'.\n2. Try to grant again.",
     "A button/link appears to open system settings for the app.",
     "Medium"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 4. HOME SCREEN
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("Home Screen", [
    ("TC-HOM-001", "Home screen loads correctly",
     "1. Navigate to Home.",
     "Storage card, quick actions, folders section, recent documents section, and FAB are visible.",
     "High"),
    ("TC-HOM-002", "Storage card shows document count and size",
     "1. Have some documents saved.\n2. Check storage card.",
     "Card displays 'X Documents' and the total storage used (e.g., '2.5 MB').",
     "Medium"),
    ("TC-HOM-003", "Empty state when no documents",
     "1. Delete all documents.\n2. Go to Home.",
     "Empty state shows: scanner icon, 'No Documents Yet' title, description, and 'Start Scanning' button.",
     "High"),
    ("TC-HOM-004", "Scan quick action navigates to Scanner",
     "1. Tap the 'Scan' button in quick actions.",
     "App navigates to the Scanner screen.",
     "High"),
    ("TC-HOM-005", "Import quick action navigates to Scanner",
     "1. Tap the 'Import' button in quick actions.",
     "App navigates to the Scanner screen (gallery mode).",
     "High"),
    ("TC-HOM-006", "QR Scan quick action navigates to QR Scanner",
     "1. Tap the 'QR Scan' button in quick actions.",
     "App navigates to the QR/Barcode Scanner screen.",
     "High"),
    ("TC-HOM-007", "Folders section shows folders",
     "1. Create at least one folder.\n2. Go to Home.",
     "Folders section appears with folder cards showing name and color.",
     "Medium"),
    ("TC-HOM-008", "Recent Documents section shows up to 10 items",
     "1. Have 15+ documents.\n2. Go to Home.",
     "Recent Documents section shows exactly 10 document cards.",
     "Medium"),
    ("TC-HOM-009", "Document card tap opens viewer",
     "1. Tap on a document card.",
     "App navigates to the PDF Viewer showing the selected document.",
     "High"),
    ("TC-HOM-010", "Favorite toggle works on document card",
     "1. Tap the heart/star icon on a document card.",
     "Favorite state toggles. The icon changes to filled/unfilled.",
     "High"),
    ("TC-HOM-011", "More options bottom sheet opens",
     "1. Tap the 'more' (three dots) icon on a document card.",
     "A bottom sheet appears with options: Open, Rename, Move to Folder, Share, Delete.",
     "High"),
    ("TC-HOM-012", "Rename from bottom sheet",
     "1. Tap 'more' > 'Rename'.\n2. Enter new name.\n3. Tap 'Rename'.",
     "Document title updates in the list.",
     "Medium"),
    ("TC-HOM-013", "Delete from bottom sheet",
     "1. Tap 'more' > 'Delete'.",
     "Document is moved to trash. Card disappears from the list.",
     "High"),
    ("TC-HOM-014", "Favorites section with View All",
     "1. Mark 1+ documents as favorite.\n2. Go to Home.",
     "Favorites section appears with a 'View All' button. Shows favorited documents.",
     "Medium"),
    ("TC-HOM-015", "View All navigates to Favorites screen",
     "1. In Favorites section, tap 'View All'.",
     "App navigates to the dedicated Favorites screen.",
     "Medium"),
    ("TC-HOM-016", "FAB navigates to Scanner",
     "1. Tap the floating action button (scanner icon).",
     "App navigates to the Scanner screen.",
     "High"),
    ("TC-HOM-017", "Search icon in app bar",
     "1. Tap the search icon in the top-right of the app bar.",
     "App navigates to the Search screen.",
     "High"),
    ("TC-HOM-018", "Pull to refresh works",
     "1. Swipe down on the Home screen.",
     "A refresh indicator appears and the document list reloads.",
     "Medium"),
    ("TC-HOM-019", "Share from bottom sheet",
     "1. Tap 'more' > 'Share' on a document.",
     "System share sheet appears (or placeholder snackbar).",
     "Medium"),
    ("TC-HOM-020", "App bar shows 'Doc Scanner' title",
     "1. Go to Home.",
     "App bar displays 'Doc Scanner' as the title.",
     "Low"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 5. SCANNER
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("Scanner", [
    ("TC-SCR-001", "Camera preview opens",
     "1. Navigate to Scanner screen.",
     "Camera preview fills the screen with live feed.",
     "Critical"),
    ("TC-SCR-002", "Capture button works",
     "1. Point at a document.\n2. Tap the capture button.",
     "Image is captured. A thumbnail appears in the preview strip at the bottom.",
     "Critical"),
    ("TC-SCR-003", "Flash toggle - Auto",
     "1. Tap the flash icon.\n2. Select 'Auto'.",
     "Flash icon shows 'Auto'. Camera adjusts exposure automatically.",
     "High"),
    ("TC-SCR-004", "Flash toggle - On",
     "1. Tap the flash icon.\n2. Select 'On'.",
     "Flash icon shows 'On'. Flash fires on next capture.",
     "High"),
    ("TC-SCR-005", "Flash toggle - Off",
     "1. Tap the flash icon.\n2. Select 'Off'.",
     "Flash icon shows 'Off'. No flash fires.",
     "High"),
    ("TC-SCR-006", "Grid overlay toggle",
     "1. Tap the grid icon.",
     "A rule-of-thirds grid overlay appears/disappears on the camera preview.",
     "Medium"),
    ("TC-SCR-007", "Multi-page mode toggle",
     "1. Toggle multi-page mode ON.",
     "Capture button shows a multi-page indicator. Captured images accumulate in the strip.",
     "Medium"),
    ("TC-SCR-008", "Gallery import",
     "1. Tap the gallery/import icon.\n2. Select an image from gallery.",
     "Image is imported and appears in the preview strip alongside captured images.",
     "High"),
    ("TC-SCR-009", "Preview strip shows captured images",
     "1. Capture 3 images.",
     "3 thumbnails appear in the horizontal preview strip at the bottom.",
     "High"),
    ("TC-SCR-010", "Remove image from preview strip",
     "1. Capture an image.\n2. Tap the X on the thumbnail.",
     "Image is removed from the strip.",
     "Medium"),
    ("TC-SCR-011", "Done button generates PDF",
     "1. Capture 1+ images.\n2. Tap 'Done'.",
     "App processes images and generates a PDF. Navigates to Crop or next step.",
     "Critical"),
    ("TC-SCR-012", "Cancel discards all captures",
     "1. Capture images.\n2. Tap the back/close button.",
     "All captures are discarded. App returns to Home.",
     "High"),
    ("TC-SCR-013", "Image count badge on multi-page",
     "1. Enable multi-page.\n2. Capture 3 images.",
     "A badge shows '3' indicating the number of captured images.",
     "Low"),
    ("TC-SCR-014", "Camera permission required",
     "1. Revoke camera permission.\n2. Open Scanner.",
     "A permission dialog or error message appears explaining camera permission is needed.",
     "High"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 6. CROP SCREEN
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("Crop Screen", [
    ("TC-CRP-001", "Image displays with crop overlay",
     "1. Capture an image and proceed to Crop.",
     "Captured image displays with crop handles at corners/edges.",
     "Critical"),
    ("TC-CRP-002", "Drag corners adjusts crop area",
     "1. Drag the top-left corner handle.",
     "The crop boundary adjusts to follow the drag. Visual feedback is smooth.",
     "Critical"),
    ("TC-CRP-003", "Drag edges adjusts crop area",
     "1. Drag the bottom edge handle.",
     "The crop boundary adjusts along that edge only.",
     "High"),
    ("TC-CRP-004", "Auto detect edges",
     "1. Tap the 'Auto' or magic wand button.",
     "The app detects document edges and snaps the crop boundary to them.",
     "High"),
    ("TC-CRP-005", "Rotate left",
     "1. Tap the rotate-left button.",
     "Image rotates 90 degrees counter-clockwise. Crop area resets.",
     "High"),
    ("TC-CRP-006", "Rotate right",
     "1. Tap the rotate-right button.",
     "Image rotates 90 degrees clockwise. Crop area resets.",
     "High"),
    ("TC-CRP-007", "Apply crop saves result",
     "1. Adjust crop area.\n2. Tap 'Apply' or checkmark.",
     "Image is cropped to the selected area. Navigates to Filters screen.",
     "Critical"),
    ("TC-CRP-008", "Cancel discards crop changes",
     "1. Adjust crop area.\n2. Tap 'Cancel' or back arrow.",
     "Changes are discarded. Returns to previous screen.",
     "High"),
    ("TC-CRP-009", "Crop preview updates in real-time",
     "1. Drag crop handles.",
     "The preview inside the crop area updates in real-time to show what will be saved.",
     "Medium"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 7. FILTERS
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("Filters", [
    ("TC-FLT-001", "Filter screen loads with image preview",
     "1. Complete crop and proceed to Filters.",
     "Cropped image is displayed with a row of filter options below.",
     "High"),
    ("TC-FLT-002", "Original filter (default)",
     "1. Check filter selection on load.",
     "'Original' filter is selected by default. Image shows unfiltered.",
     "High"),
    ("TC-FLT-003", "Color filter applies correctly",
     "1. Tap the 'Color' filter thumbnail.",
     "Image preview updates to show enhanced color version.",
     "High"),
    ("TC-FLT-004", "Magic Color filter",
     "1. Tap 'Magic Color' filter.",
     "Image preview updates with auto-enhanced colors.",
     "High"),
    ("TC-FLT-005", "Black and White filter",
     "1. Tap 'B&W' filter.",
     "Image preview changes to black and white.",
     "High"),
    ("TC-FLT-006", "Grayscale filter",
     "1. Tap 'Grayscale' filter.",
     "Image preview changes to grayscale.",
     "High"),
    ("TC-FLT-007", "Brightness slider adjusts image",
     "1. Drag the brightness slider right.",
     "Image preview becomes brighter in real-time.",
     "Medium"),
    ("TC-FLT-008", "Contrast slider adjusts image",
     "1. Drag the contrast slider right.",
     "Image preview shows higher contrast in real-time.",
     "Medium"),
    ("TC-FLT-009", "Apply filter saves result",
     "1. Select a filter.\n2. Tap 'Apply' or 'Done'.",
     "Filter is applied to the image. App proceeds to PDF generation.",
     "Critical"),
    ("TC-FLT-010", "Cancel discards filter changes",
     "1. Apply a filter.\n2. Tap 'Cancel'.",
     "Filter changes are discarded. Returns to Crop screen.",
     "High"),
    ("TC-FLT-011", "Multiple pages - filter applies to selected page",
     "1. Have 3 captured pages.\n2. Navigate between pages.\n3. Apply filter to page 2.",
     "Only page 2 has the filter applied. Other pages remain unchanged.",
     "Medium"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 8. PDF GENERATION
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("PDF Generation", [
    ("TC-PDF-001", "Single-page PDF generated",
     "1. Capture 1 image.\n2. Complete crop/filter.\n3. Tap 'Save as PDF'.",
     "A PDF file is created with 1 page. File is saved to local storage.",
     "Critical"),
    ("TC-PDF-002", "Multi-page PDF generated",
     "1. Capture 5 images.\n2. Complete crop/filter for each.\n3. Save as PDF.",
     "A PDF file is created with 5 pages in order.",
     "Critical"),
    ("TC-PDF-003", "PDF uses selected page size",
     "1. Set default page size to 'Letter' in Settings.\n2. Generate a PDF.",
     "PDF pages are in Letter size (8.5 x 11 inches).",
     "Medium"),
    ("TC-PDF-004", "PDF uses selected compression",
     "1. Set compression to 'High' in Settings.\n2. Generate a PDF.",
     "PDF file size is smaller than 'Low' compression for the same images.",
     "Medium"),
    ("TC-PDF-005", "PDF has correct filename format",
     "1. Generate a PDF.",
     "Filename follows pattern: DOC_yyyyMMdd_HHmmss.pdf.",
     "Low"),
    ("TC-PDF-006", "PDF thumbnail is generated",
     "1. Generate a PDF.\n2. Check documents list.",
     "A thumbnail image of the first page is visible in the documents list.",
     "Medium"),
    ("TC-PDF-007", "Document saved to Hive",
     "1. Generate a PDF.\n2. Check documents list.",
     "Document entry appears in the documents list with correct metadata (title, pages, size).",
     "High"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 9. PDF VIEWER
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("PDF Viewer", [
    ("TC-VWR-001", "PDF opens and displays first page",
     "1. Tap a document in the list.",
     "PDF Viewer opens showing the first page of the document.",
     "Critical"),
    ("TC-VWR-002", "Zoom in with pinch gesture",
     "1. Pinch out on the PDF page.",
     "Page zooms in smoothly.",
     "High"),
    ("TC-VWR-003", "Zoom out with pinch gesture",
     "1. Pinch in on a zoomed PDF page.",
     "Page zooms out smoothly.",
     "High"),
    ("TC-VWR-004", "Swipe to navigate pages",
     "1. Swipe up/down to change pages.",
     "Page changes to next/previous page with smooth transition.",
     "High"),
    ("TC-VWR-005", "Page slider navigates to specific page",
     "1. Drag the page slider to page 5.",
     "Viewer jumps to page 5. Page indicator updates.",
     "High"),
    ("TC-VWR-006", "Page indicator shows current/total",
     "1. Navigate through pages.",
     "Indicator shows 'X / Y' where X is current page and Y is total pages.",
     "Medium"),
    ("TC-VWR-007", "Document title in app bar",
     "1. Open a PDF.",
     "App bar shows the document title.",
     "Low"),
    ("TC-VWR-008", "Edit button navigates to Editor",
     "1. Tap the edit/pencil icon in the viewer.",
     "App navigates to the PDF Editor screen with the same document.",
     "High"),
    ("TC-VWR-009", "Back button returns to document list",
     "1. Tap the back arrow.",
     "Returns to the Documents screen or previous screen.",
     "High"),
    ("TC-VWR-010", "Zoom resets on page change",
     "1. Zoom in on page 1.\n2. Navigate to page 2.",
     "Page 2 displays at default zoom level.",
     "Medium"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 10. PDF EDITOR
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("PDF Editor", [
    ("TC-EDT-001", "Editor loads with toolbar",
     "1. Open PDF > tap Edit.",
     "PDF page displays with a toolbar showing 7 tools: Highlight, Underline, Freehand, Text, Note, Signature, Eraser.",
     "Critical"),
    ("TC-EDT-002", "Highlight tool draws annotation",
     "1. Select Highlight tool.\n2. Draw over text on the PDF.",
     "A semi-transparent yellow highlight appears over the drawn area.",
     "High"),
    ("TC-EDT-003", "Underline tool draws annotation",
     "1. Select Underline tool.\n2. Draw under text.",
     "An underline appears under the drawn area.",
     "High"),
    ("TC-EDT-004", "Freehand drawing tool",
     "1. Select Freehand tool.\n2. Draw on the PDF.",
     "A freehand line follows the finger/stylus path.",
     "High"),
    ("TC-EDT-005", "Text annotation tool",
     "1. Select Text tool.\n2. Tap on the PDF page.\n3. Type text.\n4. Confirm.",
     "A text box appears on the PDF at the tapped location.",
     "High"),
    ("TC-EDT-006", "Note annotation tool",
     "1. Select Note tool.\n2. Tap on the PDF page.\n3. Type note content.",
     "A note icon/marker appears on the page at the tapped location.",
     "High"),
    ("TC-EDT-007", "Signature tool opens signature screen",
     "1. Select Signature tool.",
     "App navigates to the Signature drawing screen.",
     "High"),
    ("TC-EDT-008", "Eraser tool removes annotations",
     "1. Add some annotations.\n2. Select Eraser tool.\n3. Tap an annotation.",
     "The tapped annotation is removed from the page.",
     "High"),
    ("TC-EDT-009", "Color picker for tools",
     "1. Select Highlight or Freehand tool.\n2. Tap the color picker.",
     "A color picker dialog appears. Selecting a color changes the tool color.",
     "Medium"),
    ("TC-EDT-010", "Undo removes last annotation",
     "1. Add 3 annotations.\n2. Tap Undo.",
     "The last annotation is removed. The other 2 remain.",
     "High"),
    ("TC-EDT-011", "Clear all removes all annotations",
     "1. Add annotations.\n2. Tap 'Clear All'.",
     "All annotations are removed from the current page.",
     "Medium"),
    ("TC-EDT-012", "Save edits persists changes",
     "1. Add annotations.\n2. Tap Save.",
     "Annotations are saved to the PDF file. Changes are visible when reopening.",
     "Critical"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 11. DOCUMENTS SCREEN
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("Documents Screen", [
    ("TC-DOC-001", "Documents list view displays",
     "1. Navigate to Documents tab.",
     "Documents are shown as a vertical list with title, subtitle, and file size.",
     "High"),
    ("TC-DOC-002", "Grid view displays",
     "1. Tap the grid view toggle icon.",
     "Documents switch to a grid layout with thumbnail previews.",
     "High"),
    ("TC-DOC-003", "View toggle between list and grid",
     "1. Tap toggle icon multiple times.",
     "View switches between list and grid each time. Icon updates.",
     "High"),
    ("TC-DOC-004", "Sort by Date",
     "1. Tap sort menu > 'Sort by Date'.",
     "Documents reorder by creation date.",
     "Medium"),
    ("TC-DOC-005", "Sort by Name",
     "1. Tap sort menu > 'Sort by Name'.",
     "Documents reorder alphabetically.",
     "Medium"),
    ("TC-DOC-006", "Sort by Size",
     "1. Tap sort menu > 'Sort by Size'.",
     "Documents reorder by file size.",
     "Medium"),
    ("TC-DOC-007", "Ascending/Descending toggle",
     "1. Tap sort menu > 'Ascending'.",
     "Sort order reverses. Toggle between Ascending/Descending.",
     "Medium"),
    ("TC-DOC-008", "Long press enters selection mode",
     "1. Long press on a document.",
     "Selection mode activates. A checkbox appears on items. App bar changes to show selection count.",
     "High"),
    ("TC-DOC-009", "Select/Deselect individual items",
     "1. Enter selection mode.\n2. Tap another document.",
     "Document is selected (checkbox checked). Count updates.",
     "High"),
    ("TC-DOC-010", "Select all",
     "1. Enter selection mode.\n2. Tap 'Select All' icon.",
     "All documents are selected.",
     "Medium"),
    ("TC-DOC-011", "Deselect all",
     "1. Select all.\n2. Tap 'Deselect All'.",
     "All selections are cleared.",
     "Medium"),
    ("TC-DOC-012", "Delete selected documents",
     "1. Select 2+ documents.\n2. Tap Delete icon.\n3. Confirm.",
     "Selected documents are moved to trash.",
     "High"),
    ("TC-DOC-013", "Share selected documents",
     "1. Select documents.\n2. Tap Share icon.",
     "System share dialog appears (or snackbar placeholder).",
     "Medium"),
    ("TC-DOC-014", "Close selection mode",
     "1. Enter selection mode.\n2. Tap close (X) icon.",
     "Selection mode exits. All selections cleared.",
     "High"),
    ("TC-DOC-015", "Documents tab and Folders tab",
     "1. Check tab bar.",
     "Two tabs visible: 'Documents (N)' and 'Folders (N)' with correct counts.",
     "Medium"),
    ("TC-DOC-016", "Empty state for documents",
     "1. Delete all documents.\n2. View Documents tab.",
     "Empty state: 'No Documents' with description.",
     "Medium"),
    ("TC-DOC-017", "Empty state for folders",
     "1. Delete all folders.\n2. View Folders tab.",
     "Empty state: 'No Folders' with 'Create Folder' button.",
     "Medium"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 12. FOLDER MANAGEMENT
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("Folder Management", [
    ("TC-FLD-001", "Folders tab shows folder list",
     "1. Go to Documents > Folders tab.",
     "List of folders is displayed with name, color icon, and document count.",
     "High"),
    ("TC-FLD-002", "Create folder button visible",
     "1. Go to Folders tab.",
     "'Create Folder' button is visible at the top.",
     "Medium"),
    ("TC-FLD-003", "Create folder dialog opens",
     "1. Tap 'Create Folder'.",
     "Dialog appears with a text field for folder name and Create/Cancel buttons.",
     "High"),
    ("TC-FLD-004", "Create folder with valid name",
     "1. Tap 'Create Folder'.\n2. Enter 'Work'.\n3. Tap 'Create'.",
     "Folder 'Work' appears in the folder list.",
     "High"),
    ("TC-FLD-005", "Create folder with empty name fails",
     "1. Tap 'Create Folder'.\n2. Leave name empty.\n3. Tap 'Create'.",
     "Nothing happens or error message appears. Folder is not created.",
     "Medium"),
    ("TC-FLD-006", "Cancel folder creation",
     "1. Tap 'Create Folder'.\n2. Enter a name.\n3. Tap 'Cancel'.",
     "Dialog closes. No folder is created.",
     "Medium"),
    ("TC-FLD-007", "Long press opens folder menu",
     "1. Long press on a folder.",
     "Bottom sheet appears with Rename, Change Color, Delete options.",
     "High"),
    ("TC-FLD-008", "Rename folder",
     "1. Long press folder > 'Rename'.\n2. Enter new name.\n3. Tap 'Rename'.",
     "Folder name updates in the list.",
     "High"),
    ("TC-FLD-009", "Change folder color",
     "1. Long press folder > 'Change Color'.\n2. Select a color.\n3. Confirm.",
     "Folder color updates. Color picker shows 12 color options.",
     "Medium"),
    ("TC-FLD-010", "Delete folder",
     "1. Long press folder > 'Delete'.\n2. Confirm.",
     "Folder is removed from the list.",
     "High"),
    ("TC-FLD-011", "Folder navigation",
     "1. Tap on a folder.",
     "Navigates to show documents within that folder.",
     "Medium"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 13. SEARCH
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("Search", [
    ("TC-SRC-001", "Search screen loads",
     "1. Tap the search icon on Home.",
     "Search screen opens with a text input field and cursor focused.",
     "High"),
    ("TC-SRC-002", "Type to search filters documents",
     "1. Type 'report' in the search field.",
     "After a brief debounce (~400ms), documents matching 'report' appear in results.",
     "High"),
    ("TC-SRC-003", "400ms debounce",
     "1. Type quickly in the search field.\n2. Observe.",
     "Search does not trigger on every keystroke. Results appear ~400ms after the user stops typing.",
     "Medium"),
    ("TC-SRC-004", "Empty results shown",
     "1. Type 'zzzznonexistent'.",
     "An empty state or 'No results found' message appears.",
     "Medium"),
    ("TC-SRC-005", "Recent searches shown",
     "1. Open search screen.",
     "A list of recent/past searches is shown below the search field.",
     "Medium"),
    ("TC-SRC-006", "Tap recent search fills search field",
     "1. Tap a recent search item.",
     "The search field is filled with that query and results appear.",
     "Medium"),
    ("TC-SRC-007", "Clear recent searches",
     "1. Tap 'Clear' next to recent searches.",
     "All recent searches are removed.",
     "Low"),
    ("TC-SRC-008", "Tap search result opens document",
     "1. Search and tap a result.",
     "App navigates to the PDF Viewer showing the selected document.",
     "High"),
    ("TC-SRC-009", "Clear search field",
     "1. Type a query.\n2. Tap the X in the search field.",
     "Search field is cleared. Results disappear or show all documents.",
     "Medium"),
    ("TC-SRC-010", "Back returns to previous screen",
     "1. Tap back from search.",
     "Returns to the Home screen.",
     "High"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 14. SETTINGS
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("Settings", [
    ("TC-SET-001", "Settings screen loads",
     "1. Tap Settings tab in bottom nav.",
     "Settings screen appears with sections: Appearance, Scanner, Export, File Management, Performance, About.",
     "High"),
    ("TC-SET-002", "Theme - Light mode",
     "1. Tap Theme > select 'Light'.",
     "App theme changes to light colors. All screens use light backgrounds.",
     "High"),
    ("TC-SET-003", "Theme - Dark mode",
     "1. Tap Theme > select 'Dark'.",
     "App theme changes to dark colors. All screens use dark backgrounds.",
     "High"),
    ("TC-SET-004", "Theme - System Default",
     "1. Tap Theme > select 'System Default'.",
     "App follows the device's system theme setting.",
     "Medium"),
    ("TC-SET-005", "Auto Crop toggle",
     "1. Toggle Auto Crop ON/OFF.",
     "Toggle state updates. When ON, scanner auto-crops; when OFF, manual crop only.",
     "Medium"),
    ("TC-SET-006", "Show Grid toggle",
     "1. Toggle Show Grid ON/OFF.",
     "Toggle state updates. Grid overlay appears/disappears in Scanner.",
     "Medium"),
    ("TC-SET-007", "Camera Flash selection",
     "1. Tap Camera Flash.\n2. Select 'On'.",
     "Dialog closes. Flash setting updates to 'ON'.",
     "Medium"),
    ("TC-SET-008", "Image Quality selection",
     "1. Tap Image Quality.\n2. Select 'Low'.",
     "Quality setting updates to 'LOW'.",
     "Medium"),
    ("TC-SET-009", "Compression level selection",
     "1. Tap Compression.\n2. Select 'Max'.",
     "Compression setting updates to 'MAX'.",
     "Medium"),
    ("TC-SET-010", "Default Page Size selection",
     "1. Tap Default Page Size.\n2. Select 'Letter'.",
     "Page size setting updates to 'Letter'.",
     "Medium"),
    ("TC-SET-011", "Favorites navigation",
     "1. Tap 'Favorites' in File Management.",
     "App navigates to the Favorites screen.",
     "High"),
    ("TC-SET-012", "Trash navigation",
     "1. Tap 'Trash' in File Management.",
     "App navigates to the Trash screen.",
     "High"),
    ("TC-SET-013", "QR Scanner navigation",
     "1. Tap 'QR / Barcode Scanner'.",
     "App navigates to the QR Scanner screen.",
     "High"),
    ("TC-SET-014", "Performance Dashboard navigation",
     "1. Tap 'Performance Dashboard'.",
     "App navigates to the Performance Dashboard screen.",
     "Medium"),
    ("TC-SET-015", "Version display",
     "1. Check About section.",
     "Version number is displayed (e.g., '1.0.0').",
     "Low"),
    ("TC-SET-016", "Privacy Policy link",
     "1. Tap 'Privacy Policy'.",
     "Privacy policy page opens (or placeholder action).",
     "Low"),
    ("TC-SET-017", "Terms of Service link",
     "1. Tap 'Terms of Service'.",
     "Terms page opens (or placeholder action).",
     "Low"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 15. MERGE PDF
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("Merge PDF", [
    ("TC-MRG-001", "Merge screen displays document list",
     "1. Navigate to Merge PDF screen.",
     "A list of available documents with checkboxes is displayed.",
     "High"),
    ("TC-MRG-002", "Select documents to merge",
     "1. Tap checkboxes on 3 documents.",
     "Checkboxes are checked. Selected count updates.",
     "High"),
    ("TC-MRG-003", "Minimum 2 documents required",
     "1. Select only 1 document.\n2. Check Merge button state.",
     "Merge button is disabled or shows error when fewer than 2 are selected.",
     "High"),
    ("TC-MRG-004", "Merge button enabled with 2+ selected",
     "1. Select 2+ documents.",
     "Merge button becomes enabled/clickable.",
     "High"),
    ("TC-MRG-005", "Merge produces combined PDF",
     "1. Select 3 documents.\n2. Tap Merge.",
     "A new PDF is created containing all pages from the 3 documents in selection order.",
     "Critical"),
    ("TC-MRG-006", "Cancel returns to previous screen",
     "1. Tap Cancel/Back.",
     "Returns to the previous screen without merging.",
     "Medium"),
    ("TC-MRG-007", "Deselect documents",
     "1. Select 3 documents.\n2. Tap one again to deselect.",
     "Checkbox is unchecked. Selection count decreases.",
     "Medium"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 16. SPLIT PDF
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("Split PDF", [
    ("TC-SPL-001", "Split screen shows page preview",
     "1. Open a multi-page PDF in Split screen.",
     "Grid or list of page thumbnails is displayed.",
     "High"),
    ("TC-SPL-002", "Select Pages mode",
     "1. Select 'Select Pages' mode.\n2. Tap individual pages.",
     "Tapped pages are selected/highlighted. Selected page count updates.",
     "High"),
    ("TC-SPL-003", "Page Range mode",
     "1. Select 'Page Range' mode.\n2. Enter start and end page numbers.",
     "Pages within the range are selected.",
     "High"),
    ("TC-SPL-004", "Grid page selector",
     "1. View pages in grid mode.\n2. Tap pages to select.",
     "Pages toggle selection state. Visual feedback on selected pages.",
     "Medium"),
    ("TC-SPL-005", "Split produces separate files",
     "1. Select pages 1, 3, 5.\n2. Tap Split.",
     "New PDF files are created with the selected pages.",
     "Critical"),
    ("TC-SPL-006", "Select all pages",
     "1. Tap 'Select All'.",
     "All pages are selected.",
     "Medium"),
    ("TC-SPL-007", "Cancel returns to previous screen",
     "1. Tap Cancel/Back.",
     "Returns without splitting.",
     "Medium"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 17. COMPRESS PDF
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("Compress PDF", [
    ("TC-CMP-001", "Compress screen shows file info",
     "1. Open a PDF in Compress screen.",
     "Original file name and file size are displayed.",
     "High"),
    ("TC-CMP-002", "Low compression selected by default",
     "1. Open Compress screen.",
     "'Low' compression is pre-selected via radio button.",
     "Medium"),
    ("TC-CMP-003", "Select Medium compression",
     "1. Tap 'Medium' radio button.",
     "Medium is selected. Estimated compressed size updates.",
     "High"),
    ("TC-CMP-004", "Select High compression",
     "1. Tap 'High' radio button.",
     "High is selected. Estimated size is smaller than Medium.",
     "High"),
    ("TC-CMP-005", "Select Max compression",
     "1. Tap 'Max' radio button.",
     "Max is selected. Estimated size is the smallest.",
     "High"),
    ("TC-CMP-006", "Estimated size preview updates",
     "1. Switch between compression levels.",
     "The estimated output size changes with each selection.",
     "Medium"),
    ("TC-CMP-007", "Compress button produces smaller PDF",
     "1. Select 'High' compression.\n2. Tap 'Compress'.",
     "A new PDF is created with reduced file size. Success message shown.",
     "Critical"),
    ("TC-CMP-008", "Cancel returns to previous screen",
     "1. Tap Cancel/Back.",
     "Returns without compressing.",
     "Medium"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 18. PASSWORD PROTECT
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("Password Protect", [
    ("TC-PWD-001", "Add Password mode displayed",
     "1. Open Password Protect screen.",
     "'Add Password' mode is shown with password input fields.",
     "High"),
    ("TC-PWD-002", "Remove Password mode displayed",
     "1. Open Password Protect for a locked PDF.",
     "'Remove Password' mode is shown with a single password field.",
     "High"),
    ("TC-PWD-003", "Enter password in Add mode",
     "1. Tap 'Add Password'.\n2. Enter a password in the field.",
     "Password characters are shown as dots by default.",
     "High"),
    ("TC-PWD-004", "Password visibility toggle",
     "1. Enter a password.\n2. Tap the eye icon.",
     "Password text is revealed. Tap again to hide.",
     "Medium"),
    ("TC-PWD-005", "Confirm password field",
     "1. Enter password.\n2. Enter a different confirm password.",
     "A mismatch error or warning is shown.",
     "High"),
    ("TC-PWD-006", "Password strength indicator",
     "1. Enter a weak password ('abc').\n2. Observe indicator.",
     "Strength indicator shows 'Weak'.",
     "Medium"),
    ("TC-PWD-007", "Password strength - Strong",
     "1. Enter a strong password ('MyP@ssw0rd!').\n2. Observe indicator.",
     "Strength indicator shows 'Strong' with green color.",
     "Medium"),
    ("TC-PWD-008", "Apply password to PDF",
     "1. Enter matching passwords.\n2. Tap 'Apply' or 'Protect'.",
     "PDF is encrypted with the given password. Success message shown.",
     "Critical"),
    ("TC-PWD-009", "Remove password from PDF",
     "1. Enter current password.\n2. Tap 'Remove'.",
     "PDF encryption is removed. Success message shown.",
     "High"),
    ("TC-PWD-010", "Wrong password shows error",
     "1. Enter wrong password.\n2. Tap 'Remove'.",
     "Error message: 'Incorrect password' or similar.",
     "High"),
    ("TC-PWD-011", "Cancel returns to previous screen",
     "1. Tap Cancel/Back.",
     "Returns without applying changes.",
     "Medium"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 19. WATERMARK
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("Watermark", [
    ("TC-WTM-001", "Text watermark mode",
     "1. Open Watermark screen.\n2. Ensure 'Text' mode is selected.",
     "Text watermark options are displayed: preset texts, custom input, opacity, font size, position.",
     "High"),
    ("TC-WTM-002", "Image watermark mode",
     "1. Switch to 'Image' mode.",
     "Image watermark options appear: image picker, opacity, position.",
     "High"),
    ("TC-WTM-003", "Preset text options",
     "1. Tap a preset text chip (e.g., 'CONFIDENTIAL').",
     "The text field is filled with the preset text.",
     "Medium"),
    ("TC-WTM-004", "Custom text input",
     "1. Type 'My Watermark' in the text field.",
     "Custom text is entered. Preview updates.",
     "High"),
    ("TC-WTM-005", "Opacity slider",
     "1. Drag opacity slider to 50%.",
     "Watermark opacity changes in the live preview.",
     "Medium"),
    ("TC-WTM-006", "Font size slider",
     "1. Drag font size slider to maximum.",
     "Watermark text becomes larger in the preview.",
     "Medium"),
    ("TC-WTM-007", "Position chips",
     "1. Tap 'Center' position chip.\n2. Tap 'Top-Left'.",
     "Watermark position changes in the preview to match selection.",
     "Medium"),
    ("TC-WTM-008", "Live preview updates",
     "1. Change any setting (text, opacity, size, position).",
     "The preview image updates immediately to reflect the change.",
     "High"),
    ("TC-WTM-009", "Apply watermark to PDF",
     "1. Configure watermark settings.\n2. Tap 'Apply'.",
     "Watermark is added to all pages of the PDF. Success message shown.",
     "Critical"),
    ("TC-WTM-010", "Cancel returns to previous screen",
     "1. Tap Cancel/Back.",
     "Returns without applying watermark.",
     "Medium"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 20. SIGNATURE
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("Signature", [
    ("TC-SIG-001", "Signature drawing canvas displays",
     "1. Navigate to Signature screen.",
     "A white canvas area is displayed with a border, plus color picker and stroke width controls.",
     "High"),
    ("TC-SIG-002", "Draw signature on canvas",
     "1. Touch and drag on the canvas.",
     "A black stroke follows the finger path. Smooth rendering at 60fps.",
     "Critical"),
    ("TC-SIG-003", "Color picker changes stroke color",
     "1. Tap the blue color dot.\n2. Draw again.",
     "New strokes are blue. Previous strokes remain black.",
     "Medium"),
    ("TC-SIG-004", "Stroke width slider",
     "1. Drag the stroke width slider to maximum.\n2. Draw.",
     "New strokes are thicker than before.",
     "Medium"),
    ("TC-SIG-005", "Undo removes last stroke",
     "1. Draw 3 strokes.\n2. Tap Undo icon.",
     "The last stroke is removed. Previous 2 strokes remain.",
     "High"),
    ("TC-SIG-006", "Clear all removes all strokes",
     "1. Draw several strokes.\n2. Tap Clear/Delete icon.",
     "All strokes are removed. Canvas is blank.",
     "High"),
    ("TC-SIG-007", "Save signature as image file",
     "1. Draw a signature.\n2. Tap 'Save Signature'.",
     "Signature is saved as a PNG file. Screen closes and returns the file path.",
     "Critical"),
    ("TC-SIG-008", "Save button disabled on empty canvas",
     "1. Open Signature screen.\n2. Check Save button.",
     "Save button is disabled when no strokes exist.",
     "Medium"),
    ("TC-SIG-009", "Cancel returns without saving",
     "1. Draw a signature.\n2. Tap 'Cancel'.",
     "Signature is discarded. Returns to previous screen.",
     "Medium"),
    ("TC-SIG-010", "Multiple color strokes in saved image",
     "1. Draw with black, then blue.\n2. Save.",
     "Saved PNG contains both black and blue strokes.",
     "Medium"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 21. QR SCANNER
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("QR Scanner", [
    ("TC-QRS-001", "QR scanner screen opens",
     "1. Navigate to QR Scanner.",
     "Camera preview opens with a scanning overlay and a 'QR Code' mode selected by default.",
     "High"),
    ("TC-QRS-002", "QR code detection",
     "1. Point camera at a QR code.",
     "QR code is detected. A result bottom sheet appears with the content and type.",
     "Critical"),
    ("TC-QRS-003", "Barcode detection",
     "1. Switch to 'Barcode' mode.\n2. Point at a barcode.",
     "Barcode is detected. Result bottom sheet shows the barcode content and type (EAN-13, UPC, etc.).",
     "Critical"),
    ("TC-QRS-004", "Mode toggle between QR and Barcode",
     "1. Tap SegmentedButton to switch between QR Code and Barcode.",
     "Mode switches. Scanner hint text updates ('Point camera at QR code' / 'Point camera at barcode').",
     "High"),
    ("TC-QRS-005", "Copy content to clipboard",
     "1. Scan a QR code.\n2. In the result sheet, tap 'Copy'.",
     "Content is copied to clipboard. Snackbar shows 'Copied to clipboard'.",
     "High"),
    ("TC-QRS-006", "Open URL in browser",
     "1. Scan a QR code containing a URL.\n2. Tap 'Open'.",
     "URL opens in the device's default browser.",
     "High"),
    ("TC-QRS-007", "Pause/Resume scanner",
     "1. Tap the pause icon in the app bar.\n2. Tap play icon.",
     "Scanner pauses (frozen preview). Tapping play resumes live scanning.",
     "Medium"),
    ("TC-QRS-008", "History button navigates to History",
     "1. Tap the history icon in the app bar.",
     "App navigates to the QR History screen.",
     "High"),
    ("TC-QRS-009", "Recent scans strip shows latest scans",
     "1. Scan 3 codes.\n2. Return to scanner.",
     "A horizontal strip at the bottom shows the 3 most recent scans as chips.",
     "Medium"),
    ("TC-QRS-010", "Result sheet shows content type",
     "1. Scan a QR code.",
     "Bottom sheet shows 'QR' as the type badge.",
     "Low"),
    ("TC-QRS-011", "Result sheet shows content text",
     "1. Scan a QR code with text 'Hello World'.",
     "Bottom sheet displays 'Hello World' as selectable text.",
     "Medium"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 22. QR HISTORY
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("QR History", [
    ("TC-QRH-001", "History list displays all scans",
     "1. Scan 5 codes.\n2. Open History.",
     "5 entries are listed, newest first, each showing content, type badge, and relative timestamp.",
     "High"),
    ("TC-QRH-002", "Type badge shown",
     "1. Scan a QR code and a barcode.\n2. Check history.",
     "QR entry shows 'QR' badge. Barcode entry shows its type (e.g., 'EAN-13').",
     "Medium"),
    ("TC-QRH-003", "Relative timestamps",
     "1. Scan a code.\n2. Wait 5 minutes.\n3. Check history.",
     "Timestamp shows '5m ago'. After 1 hour: '1h ago'. After 2 days: '2d ago'.",
     "Medium"),
    ("TC-QRH-004", "Copy from popup menu",
     "1. Tap the three-dot menu on a history entry.\n2. Tap 'Copy'.",
     "Content is copied to clipboard. Snackbar confirms.",
     "High"),
    ("TC-QRH-005", "Open link from popup menu",
     "1. Scan a URL QR code.\n2. Tap menu > 'Open Link'.",
     "URL opens in the device browser.",
     "High"),
    ("TC-QRH-006", "Delete single entry",
     "1. Tap menu > 'Delete' on an entry.",
     "Entry is removed from the list.",
     "High"),
    ("TC-QRH-007", "Clear all history",
     "1. Tap the 'Clear All' (broom) icon.\n2. Confirm in dialog.",
     "All history entries are removed. Empty state appears.",
     "High"),
    ("TC-QRH-008", "Empty state when no history",
     "1. Clear all history.\n2. Open History.",
     "Empty state: 'No Scan History' with description.",
     "Medium"),
    ("TC-QRH-009", "Back returns to Scanner",
     "1. Tap back from History.",
     "Returns to the QR Scanner screen.",
     "High"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 23. FAVORITES
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("Favorites", [
    ("TC-FAV-001", "Favorites screen shows only favorited documents",
     "1. Mark 3 documents as favorites.\n2. Open Favorites.",
     "Only the 3 favorited documents are displayed.",
     "High"),
    ("TC-FAV-002", "Empty state when no favorites",
     "1. Unfavorite all documents.\n2. Open Favorites.",
     "Empty state: 'No Favorites' with description.",
     "High"),
    ("TC-FAV-003", "App bar shows count",
     "1. Have 2 favorites.\n2. Open Favorites.",
     "App bar title shows 'Favorites (2)'.",
     "Medium"),
    ("TC-FAV-004", "Tap opens document viewer",
     "1. Tap a favorite document card.",
     "App navigates to PDF Viewer with that document.",
     "High"),
    ("TC-FAV-005", "Remove from favorites",
     "1. Tap favorite (heart) icon on a document.",
     "Document is removed from the favorites list. Icon becomes unfilled.",
     "High"),
    ("TC-FAV-006", "More options bottom sheet",
     "1. Tap 'more' on a favorite document.",
     "Bottom sheet with: Open, Rename, Remove from Favorites, Delete.",
     "Medium"),
    ("TC-FAV-007", "Rename from options",
     "1. Tap 'more' > 'Rename'.\n2. Enter new name.\n3. Confirm.",
     "Document title updates.",
     "Medium"),
    ("TC-FAV-008", "Delete from options",
     "1. Tap 'more' > 'Delete'.\n2. Confirm.",
     "Document is moved to trash and removed from favorites.",
     "High"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 24. TRASH
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("Trash", [
    ("TC-TRH-001", "Trash shows deleted documents",
     "1. Delete 3 documents.\n2. Open Trash.",
     "The 3 deleted documents are listed with strikethrough title and countdown.",
     "High"),
    ("TC-TRH-002", "App bar shows count",
     "1. Have 3 items in trash.\n2. Open Trash.",
     "App bar title shows 'Trash (3)'.",
     "Medium"),
    ("TC-TRH-003", "Restore document",
     "1. Tap a document in trash.\n2. Tap 'Restore'.\n3. Go to Documents.",
     "Document reappears in the Documents list. Removed from Trash.",
     "Critical"),
    ("TC-TRH-004", "Permanent delete",
     "1. Tap 'more' on a trash item.\n2. Tap 'Delete Permanently'.\n3. Confirm.",
     "Document is permanently removed. Does not appear in Documents or Trash.",
     "Critical"),
    ("TC-TRH-005", "30-day countdown display",
     "1. Delete a document.\n2. Check trash item subtitle.",
     "Shows 'Deletes in 29 days' (or appropriate countdown).",
     "Medium"),
    ("TC-TRH-006", "Long press enters selection mode",
     "1. Long press a trash item.",
     "Selection mode activates with checkboxes. App bar shows selection count.",
     "High"),
    ("TC-TRH-007", "Restore selected",
     "1. Select 3 items.\n2. Tap Restore icon.",
     "All 3 items are restored to Documents list.",
     "High"),
    ("TC-TRH-008", "Delete selected permanently",
     "1. Select 2 items.\n2. Tap Delete Forever icon.\n3. Confirm.",
     "Both items are permanently deleted.",
     "High"),
    ("TC-TRH-009", "Empty trash",
     "1. Have 5 items in trash.\n2. Tap broom icon.\n3. Confirm.",
     "All trash items are permanently deleted. Empty state appears.",
     "High"),
    ("TC-TRH-010", "Empty state when no trash",
     "1. Empty the trash.\n2. Open Trash.",
     "Empty state: 'Trash is Empty' with description.",
     "Medium"),
    ("TC-TRH-011", "Close selection mode",
     "1. Enter selection mode.\n2. Tap close (X).",
     "Selection mode exits. All selections cleared.",
     "Medium"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 25. PERFORMANCE DASHBOARD
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("Performance Dashboard", [
    ("TC-PRF-001", "Dashboard loads with metrics",
     "1. Open Performance Dashboard from Settings.",
     "Three metric cards appear: Frame Rate, Memory, Frame Health.",
     "High"),
    ("TC-PRF-002", "Frame rate displays live FPS",
     "1. Observe the Frame Rate card.",
     "Shows a numeric FPS value (e.g., '60.0 FPS') that updates every second.",
     "Medium"),
    ("TC-PRF-003", "Frame Health indicator",
     "1. Observe the Frame Health card.",
     "Shows 'Smooth' with green color if no jank, or 'Jank Detected' with orange.",
     "Medium"),
    ("TC-PRF-004", "Memory cache size displayed",
     "1. Observe the Memory card.",
     "Shows thumbnail cache size (e.g., '128.5 KB cached').",
     "Medium"),
    ("TC-PRF-005", "Clear thumbnail cache",
     "1. Tap 'Clear Thumbnail Cache'.\n2. Confirm.",
     "Cache size resets to 'No cache'. Snackbar confirms 'Cache cleared'.",
     "High"),
    ("TC-PRF-006", "Refresh button updates stats",
     "1. Tap the refresh icon.",
     "All metric cards update with current values.",
     "Medium"),
    ("TC-PRF-007", "Performance tips section",
     "1. Scroll down on dashboard.",
     "Tips section lists: Lazy Loading, Thumbnail Cache, Image Compression, Const Constructors.",
     "Low"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 26. BOTTOM NAVIGATION
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("Bottom Navigation", [
    ("TC-BNV-001", "Bottom nav shows 4 destinations",
     "1. Be on the Home screen.",
     "Bottom nav bar shows 4 tabs: Home, Scanner, Documents, Settings.",
     "High"),
    ("TC-BNV-002", "Home tab selected by default",
     "1. Launch the app.",
     "Home tab is highlighted/selected.",
     "High"),
    ("TC-BNV-003", "Tap Scanner tab",
     "1. Tap the Scanner tab.",
     "Scanner screen opens. Scanner tab is highlighted.",
     "High"),
    ("TC-BNV-004", "Tap Documents tab",
     "1. Tap the Documents tab.",
     "Documents screen opens. Documents tab is highlighted.",
     "High"),
    ("TC-BNV-005", "Tap Settings tab",
     "1. Tap the Settings tab.",
     "Settings screen opens. Settings tab is highlighted.",
     "High"),
    ("TC-BNV-006", "Active tab icon style changes",
     "1. Switch between tabs.",
     "Active tab shows filled icon + label. Inactive tabs show outlined icon.",
     "Medium"),
    ("TC-BNV-007", "Bottom nav persists across tabs",
     "1. Switch from Home to Documents.",
     "Bottom nav bar remains visible and consistent.",
     "Medium"),
    ("TC-BNV-008", "Bottom nav hidden on push screens",
     "1. Tap a document to open Viewer.",
     "Bottom nav is hidden on the Viewer (push) screen. Back returns to show it.",
     "Medium"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 27. GENERAL / CROSS-CUTTING
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
modules.append(("General / Cross-Cutting", [
    ("TC-GEN-001", "App works in portrait mode",
     "1. Use all screens in portrait.",
     "All screens render correctly in portrait without overflow or clipping.",
     "High"),
    ("TC-GEN-002", "Back navigation consistent",
     "1. Navigate: Home > Documents > Viewer.\n2. Press back at each level.",
     "Back button consistently returns to the previous screen in the stack.",
     "High"),
    ("TC-GEN-003", "Error messages are user-friendly",
     "1. Trigger an error (e.g., wrong password, empty input).",
     "A clear, non-technical error message is shown (Snackbar or Dialog).",
     "Medium"),
    ("TC-GEN-004", "Loading indicators shown during async ops",
     "1. Generate a large PDF.\n2. Observe.",
     "A loading spinner or progress indicator is shown while processing.",
     "Medium"),
    ("TC-GEN-005", "App handles screen rotation",
     "1. Rotate the device while on Home screen.",
     "Screen re-renders correctly. State is preserved.",
     "Medium"),
    ("TC-GEN-006", "App handles low memory gracefully",
     "1. Open many documents in rapid succession.",
     "App does not crash. Loading indicators appear as needed.",
     "High"),
    ("TC-GEN-007", "Snackbar feedback for user actions",
     "1. Perform actions that give feedback (copy, restore, save).",
     "A snackbar appears at the bottom confirming the action.",
     "Medium"),
    ("TC-GEN-008", "Dialogs have Cancel option",
     "1. Open any dialog (create folder, delete, etc.).",
     "Every dialog has a Cancel/No option to dismiss without action.",
     "Medium"),
    ("TC-GEN-009", "No duplicate screens in navigation stack",
     "1. Navigate deeply: Home > Documents > Viewer > Editor.\n2. Press back.",
     "Each back press goes to the previous screen without duplicates.",
     "Medium"),
    ("TC-GEN-010", "App handles no internet gracefully",
     "1. Turn off internet.\n2. Use all offline features.",
     "Offline features (scan, crop, PDF, viewer) work normally. No crashes.",
     "High"),
    ("TC-GEN-011", "Consistent typography across screens",
     "1. Navigate through all screens.",
     "Text styles follow the design system (headlineSmall, titleMedium, bodyLarge, etc.).",
     "Low"),
    ("TC-GEN-012", "Consistent color scheme across screens",
     "1. Switch between Light and Dark themes.\n2. Navigate all screens.",
     "All screens respect the active theme. No hardcoded colors that clash.",
     "Low"),
]))

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# BUILD THE EXCEL
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
ws = wb.active
ws.title = "Test Cases"

headers = ["#", "Module", "Test Case ID", "Test Case Title", "Steps to Reproduce", "Expected Result", "Priority", "Status"]
col_widths = [5, 22, 16, 35, 55, 55, 12, 14]

for col_idx, (header, width) in enumerate(zip(headers, col_widths), 1):
    cell = ws.cell(row=1, column=col_idx, value=header)
    cell.font = HEADER_FONT
    cell.fill = HEADER_FILL
    cell.alignment = CENTER_WRAP
    cell.border = THIN_BORDER
    ws.column_dimensions[get_column_letter(col_idx)].width = width

ws.freeze_panes = "A2"

row_num = 2
tc_counter = 0

for module_name, test_cases in modules:
    ws.merge_cells(start_row=row_num, start_column=1, end_row=row_num, end_column=len(headers))
    cell = ws.cell(row=row_num, column=1, value=module_name.upper())
    cell.font = MODULE_FONT
    cell.fill = MODULE_FILL
    cell.alignment = Alignment(vertical='center')
    cell.border = THIN_BORDER
    for c in range(2, len(headers) + 1):
        ws.cell(row=row_num, column=c).fill = MODULE_FILL
        ws.cell(row=row_num, column=c).border = THIN_BORDER
    row_num += 1

    for tc_id, title, steps, expected, priority in test_cases:
        tc_counter += 1
        row_data = [tc_counter, module_name, tc_id, title, steps, expected, priority, "Not Executed"]
        for col_idx, value in enumerate(row_data, 1):
            cell = ws.cell(row=row_num, column=col_idx, value=value)
            cell.font = BODY_FONT
            cell.alignment = WRAP if col_idx in (4, 5, 6) else CENTER_WRAP
            cell.border = THIN_BORDER

        prio_col = ws.cell(row=row_num, column=7)
        if priority == "Critical":
            prio_col.fill = P_CRITICAL
        elif priority == "High":
            prio_col.fill = P_HIGH
        elif priority == "Medium":
            prio_col.fill = P_MEDIUM
        elif priority == "Low":
            prio_col.fill = P_LOW

        ws.cell(row=row_num, column=8).fill = PatternFill(start_color='F5F5F5', end_color='F5F5F5', fill_type='solid')

        row_num += 1

ws.auto_filter.ref = f"A1:H{row_num - 1}"

# ── Summary Sheet ───────────────────────────────────────────────────────
ws2 = wb.create_sheet("Summary")
ws2.column_dimensions['A'].width = 35
ws2.column_dimensions['B'].width = 15

summary_data = [
    ("Doc Scanner - Test Case Summary", ""),
    ("", ""),
    ("Total Test Cases", tc_counter),
    ("", ""),
    ("By Module:", ""),
]
for mod_name, tcs in modules:
    summary_data.append((f"  {mod_name}", len(tcs)))
summary_data += [
    ("", ""),
    ("By Priority:", ""),
]
prio_counts = {"Critical": 0, "High": 0, "Medium": 0, "Low": 0}
for _, tcs in modules:
    for tc in tcs:
        prio_counts[tc[4]] = prio_counts.get(tc[4], 0) + 1
for p, c in prio_counts.items():
    summary_data.append((f"  {p}", c))
summary_data += [
    ("", ""),
    ("Generated", "2026-06-30"),
    ("App Version", "v0.9.0"),
    ("Tester", "Manual QA Engineer"),
]
for row_idx, (label, value) in enumerate(summary_data, 1):
    cell_a = ws2.cell(row=row_idx, column=1, value=label)
    cell_b = ws2.cell(row=row_idx, column=2, value=value)
    if row_idx == 1:
        cell_a.font = Font(name='Calibri', bold=True, size=14, color='1F3864')
    elif label.startswith("  "):
        cell_a.font = BODY_FONT
    else:
        cell_a.font = Font(name='Calibri', bold=True, size=11)
    cell_b.font = BODY_FONT

# ── Save ────────────────────────────────────────────────────────────────
output_path = "D:/Azaz/Projects/Doc Scanner/Documentation/doc_scanner/test_cases/Doc_Scanner_Test_Cases.xlsx"
wb.save(output_path)
print(f"Generated {tc_counter} test cases across {len(modules)} modules")
print(f"Saved to: {output_path}")
