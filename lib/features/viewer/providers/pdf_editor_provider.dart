import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

/// Available PDF editing tools.
enum PdfTool {
  none,
  highlight,
  underline,
  freehand,
  text,
  note,
  signature,
  eraser,
}

/// A single annotation on the PDF.
class PdfAnnotation {
  const PdfAnnotation({
    required this.tool,
    required this.position,
    this.color = 0xFF000000,
    this.text,
  });

  final PdfTool tool;
  final Offset position;
  final int color;
  final String? text;
}

/// Predefined colors for the editor.
class PdfEditorColors {
  static const colors = [
    Colors.yellow,
    Colors.orange,
    Colors.red,
    Colors.pink,
    Colors.purple,
    Colors.blue,
    Colors.teal,
    Colors.green,
    Colors.black,
    Colors.grey,
  ];
}

/// State for PDF editor.
class PdfEditorState {
  const PdfEditorState({
    this.activeTool = PdfTool.none,
    this.selectedColor = 0xFF000000,
    this.annotations = const [],
    this.undoStack = const [],
    this.redoStack = const [],
  });

  final PdfTool activeTool;
  final int selectedColor;
  final List<PdfAnnotation> annotations;
  final List<PdfAnnotation> undoStack;
  final List<PdfAnnotation> redoStack;

  bool get canUndo => undoStack.isNotEmpty;
  bool get canRedo => redoStack.isNotEmpty;

  PdfEditorState copyWith({
    PdfTool? activeTool,
    int? selectedColor,
    List<PdfAnnotation>? annotations,
    List<PdfAnnotation>? undoStack,
    List<PdfAnnotation>? redoStack,
  }) {
    return PdfEditorState(
      activeTool: activeTool ?? this.activeTool,
      selectedColor: selectedColor ?? this.selectedColor,
      annotations: annotations ?? this.annotations,
      undoStack: undoStack ?? this.undoStack,
      redoStack: redoStack ?? this.redoStack,
    );
  }
}

/// Notifier managing PDF editor state.
class PdfEditorNotifier extends StateNotifier<PdfEditorState> {
  PdfEditorNotifier() : super(const PdfEditorState());

  void setTool(PdfTool tool) {
    state = state.copyWith(activeTool: tool);
  }

  void setColor(int color) {
    state = state.copyWith(selectedColor: color);
  }

  void addAnnotation(Offset position) {
    final annotation = PdfAnnotation(
      tool: state.activeTool,
      position: position,
      color: state.selectedColor,
    );

    state = state.copyWith(
      annotations: [...state.annotations, annotation],
      undoStack: [...state.undoStack, annotation],
      redoStack: [], // Clear redo stack on new action
    );
  }

  void addTextAnnotation(Offset position, String text) {
    final annotation = PdfAnnotation(
      tool: PdfTool.text,
      position: position,
      color: state.selectedColor,
      text: text,
    );

    state = state.copyWith(
      annotations: [...state.annotations, annotation],
      undoStack: [...state.undoStack, annotation],
      redoStack: [],
    );
  }

  void addNoteAnnotation(Offset position, String note) {
    final annotation = PdfAnnotation(
      tool: PdfTool.note,
      position: position,
      color: state.selectedColor,
      text: note,
    );

    state = state.copyWith(
      annotations: [...state.annotations, annotation],
      undoStack: [...state.undoStack, annotation],
      redoStack: [],
    );
  }

  void undo() {
    if (state.undoStack.isEmpty) return;

    final lastAnnotation = state.undoStack.last;
    final newAnnotations = List<PdfAnnotation>.from(state.annotations)
      ..removeLast();

    state = state.copyWith(
      annotations: newAnnotations,
      undoStack: state.undoStack.sublist(0, state.undoStack.length - 1),
      redoStack: [...state.redoStack, lastAnnotation],
    );
  }

  void redo() {
    if (state.redoStack.isEmpty) return;

    final annotation = state.redoStack.last;

    state = state.copyWith(
      annotations: [...state.annotations, annotation],
      undoStack: [...state.undoStack, annotation],
      redoStack: state.redoStack.sublist(0, state.redoStack.length - 1),
    );
  }

  void clearAnnotations() {
    state = state.copyWith(
      annotations: [],
      undoStack: [],
      redoStack: [],
    );
  }

  void reset() {
    state = const PdfEditorState();
  }
}

/// Provider for PDF editor state.
final pdfEditorProvider =
    StateNotifierProvider<PdfEditorNotifier, PdfEditorState>((ref) {
  return PdfEditorNotifier();
});
