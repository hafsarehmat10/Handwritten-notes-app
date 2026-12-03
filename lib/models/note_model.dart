import 'dart:convert';
import 'package:flutter/material.dart';

enum PenToolType { pen, marker, highlighter, eraser }

enum PaperTemplate { blank, lined, grid, dotted }

class StrokePoint {
  final double x;
  final double y;

  const StrokePoint(this.x, this.y);

  Offset toOffset() => Offset(x, y);

  Map<String, dynamic> toJson() => {'x': x, 'y': y};

  factory StrokePoint.fromJson(Map<String, dynamic> json) => StrokePoint(
        (json['x'] as num).toDouble(),
        (json['y'] as num).toDouble(),
      );
}

class DrawingStroke {
  final List<StrokePoint> points;
  final int colorValue;
  final double strokeWidth;
  final PenToolType toolType;

  const DrawingStroke({
    required this.points,
    required this.colorValue,
    required this.strokeWidth,
    required this.toolType,
  });

  Color get color => Color(colorValue);

  Map<String, dynamic> toJson() => {
        'points': points.map((p) => p.toJson()).toList(),
        'colorValue': colorValue,
        'strokeWidth': strokeWidth,
        'toolType': toolType.name,
      };

  factory DrawingStroke.fromJson(Map<String, dynamic> json) => DrawingStroke(
        points: (json['points'] as List<dynamic>)
            .map((e) => StrokePoint.fromJson(e as Map<String, dynamic>))
            .toList(),
        colorValue: json['colorValue'] as int,
        strokeWidth: (json['strokeWidth'] as num).toDouble(),
        toolType: PenToolType.values.firstWhere(
          (e) => e.name == json['toolType'],
          orElse: () => PenToolType.pen,
        ),
      );
}

class ChecklistItem {
  String id;
  String text;
  bool isDone;

  ChecklistItem({
    required this.id,
    required this.text,
    this.isDone = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'isDone': isDone,
      };

  factory ChecklistItem.fromJson(Map<String, dynamic> json) => ChecklistItem(
        id: json['id'] as String,
        text: json['text'] as String,
        isDone: json['isDone'] as bool? ?? false,
      );
}

class NoteModel {
  final String id;
  String title;
  String content;
  String category;
  List<String> tags;
  List<ChecklistItem> checklist;
  List<DrawingStroke> strokes;
  PaperTemplate paperTemplate;
  int colorIndex;
  bool isPinned;
  DateTime createdAt;
  DateTime updatedAt;

  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    this.category = 'Personal',
    this.tags = const [],
    this.checklist = const [],
    this.strokes = const [],
    this.paperTemplate = PaperTemplate.blank,
    this.colorIndex = 0,
    this.isPinned = false,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get hasDrawing => strokes.isNotEmpty;

  NoteModel copyWith({
    String? title,
    String? content,
    String? category,
    List<String>? tags,
    List<ChecklistItem>? checklist,
    List<DrawingStroke>? strokes,
    PaperTemplate? paperTemplate,
    int? colorIndex,
    bool? isPinned,
    DateTime? updatedAt,
  }) {
    return NoteModel(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      tags: tags ?? List.from(this.tags),
      checklist: checklist ?? List.from(this.checklist),
      strokes: strokes ?? List.from(this.strokes),
      paperTemplate: paperTemplate ?? this.paperTemplate,
      colorIndex: colorIndex ?? this.colorIndex,
      isPinned: isPinned ?? this.isPinned,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'category': category,
        'tags': tags,
        'checklist': checklist.map((c) => c.toJson()).toList(),
        'strokes': strokes.map((s) => s.toJson()).toList(),
        'paperTemplate': paperTemplate.name,
        'colorIndex': colorIndex,
        'isPinned': isPinned,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory NoteModel.fromJson(Map<String, dynamic> json) => NoteModel(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        content: json['content'] as String? ?? '',
        category: json['category'] as String? ?? 'Personal',
        tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
        checklist: (json['checklist'] as List<dynamic>?)
                ?.map((e) => ChecklistItem.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        strokes: (json['strokes'] as List<dynamic>?)
                ?.map((e) => DrawingStroke.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        paperTemplate: PaperTemplate.values.firstWhere(
          (e) => e.name == json['paperTemplate'],
          orElse: () => PaperTemplate.blank,
        ),
        colorIndex: json['colorIndex'] as int? ?? 0,
        isPinned: json['isPinned'] as bool? ?? false,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
            DateTime.now(),
      );

  static String encodeList(List<NoteModel> notes) =>
      jsonEncode(notes.map((n) => n.toJson()).toList());

  static List<NoteModel> decodeList(String source) {
    final list = jsonDecode(source) as List<dynamic>;
    return list
        .map((item) => NoteModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
