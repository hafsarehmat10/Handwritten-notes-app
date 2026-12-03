import 'dart:convert';
import 'package:flutter/material.dart';

enum NoteType { text, handwritten, image }

enum PenTool { pen, highlighter, shape, eraser }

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
  final PenTool tool;

  const DrawingStroke({
    required this.points,
    required this.colorValue,
    required this.strokeWidth,
    required this.tool,
  });

  Color get color => Color(colorValue);

  Map<String, dynamic> toJson() => {
        'points': points.map((p) => p.toJson()).toList(),
        'colorValue': colorValue,
        'strokeWidth': strokeWidth,
        'tool': tool.name,
      };

  factory DrawingStroke.fromJson(Map<String, dynamic> json) => DrawingStroke(
        points: (json['points'] as List<dynamic>)
            .map((e) => StrokePoint.fromJson(e as Map<String, dynamic>))
            .toList(),
        colorValue: json['colorValue'] as int,
        strokeWidth: (json['strokeWidth'] as num).toDouble(),
        tool: PenTool.values.firstWhere(
          (e) => e.name == json['tool'],
          orElse: () => PenTool.pen,
        ),
      );
}

class FolderModel {
  final String id;
  String name;
  int colorValue;

  FolderModel({
    required this.id,
    required this.name,
    required this.colorValue,
  });

  Color get color => Color(colorValue);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'colorValue': colorValue,
      };

  factory FolderModel.fromJson(Map<String, dynamic> json) => FolderModel(
        id: json['id'] as String,
        name: json['name'] as String,
        colorValue: json['colorValue'] as int,
      );

  static String encodeList(List<FolderModel> list) =>
      jsonEncode(list.map((e) => e.toJson()).toList());

  static List<FolderModel> decodeList(String src) =>
      (jsonDecode(src) as List<dynamic>)
          .map((e) => FolderModel.fromJson(e as Map<String, dynamic>))
          .toList();
}

class NoteItem {
  final String id;
  String title;
  String content;
  String folderName;
  NoteType type;
  int accentColorValue;
  bool isPinned;
  bool isFavorite;
  bool isDeleted;
  DateTime? deletedAt;
  DateTime updatedAt;
  List<DrawingStroke> strokes;
  String? scannedImagePath;
  bool isSampleScan;

  NoteItem({
    required this.id,
    required this.title,
    required this.content,
    this.folderName = 'Study',
    this.type = NoteType.text,
    this.accentColorValue = 0xFF6C5CE7,
    this.isPinned = false,
    this.isFavorite = false,
    this.isDeleted = false,
    this.deletedAt,
    required this.updatedAt,
    this.strokes = const [],
    this.scannedImagePath,
    this.isSampleScan = false,
  });

  Color get accentColor => Color(accentColorValue);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'folderName': folderName,
        'type': type.name,
        'accentColorValue': accentColorValue,
        'isPinned': isPinned,
        'isFavorite': isFavorite,
        'isDeleted': isDeleted,
        'deletedAt': deletedAt?.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'strokes': strokes.map((s) => s.toJson()).toList(),
        'scannedImagePath': scannedImagePath,
        'isSampleScan': isSampleScan,
      };

  factory NoteItem.fromJson(Map<String, dynamic> json) => NoteItem(
        id: json['id'] as String,
        title: json['title'] as String? ?? 'Untitled',
        content: json['content'] as String? ?? '',
        folderName: json['folderName'] as String? ?? 'Study',
        type: NoteType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => NoteType.text,
        ),
        accentColorValue: json['accentColorValue'] as int? ?? 0xFF6C5CE7,
        isPinned: json['isPinned'] as bool? ?? false,
        isFavorite: json['isFavorite'] as bool? ?? false,
        isDeleted: json['isDeleted'] as bool? ?? false,
        deletedAt: json['deletedAt'] != null
            ? DateTime.tryParse(json['deletedAt'] as String)
            : null,
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
            DateTime.now(),
        strokes: (json['strokes'] as List<dynamic>?)
                ?.map((e) => DrawingStroke.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        scannedImagePath: json['scannedImagePath'] as String?,
        isSampleScan: json['isSampleScan'] as bool? ?? false,
      );

  static String encodeList(List<NoteItem> list) =>
      jsonEncode(list.map((e) => e.toJson()).toList());

  static List<NoteItem> decodeList(String src) =>
      (jsonDecode(src) as List<dynamic>)
          .map((e) => NoteItem.fromJson(e as Map<String, dynamic>))
          .toList();
}
