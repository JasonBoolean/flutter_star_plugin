# flutter_star_plugin
一个纯 Dart 的 Flutter 评分插件，支持多项打分、默认星形图标、可自定义图标、平滑动画。

## 功能特性
- 多项打分：通过 `RatingCriterion` 列表定义多个评分项
- 默认图标：内置星形图标，支持部分填充（半星效果）
- 自定义图标：传入 `RatingIconBuilder` 构造任意图标的部分点亮
- 平滑动画：评分变化拥有平滑插值动画
- 交互方式：支持点击与拖拽设分；可选半星 `allowHalf`

## 安装
在你的 `pubspec.yaml` 中添加依赖（本地路径示例）：
```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_star_plugin:
    path: ../flutter_star_plugin
```
若发布到 pub.dev 后，可直接：
```yaml
dependencies:
  flutter_star_plugin: ^0.1.0
```

本插件为 Dart-only 插件，`pubspec.yaml` 已声明：
```yaml
flutter:
  plugin:
    dartPluginClass: FlutterStarPlugin
```

## 快速使用
```dart
import 'package:flutter/material.dart';
import 'package:flutter_star_plugin/flutter_star_plugin.dart';

class RatingDemoPage extends StatefulWidget {
  const RatingDemoPage({super.key});
  @override
  State<RatingDemoPage> createState() => _RatingDemoPageState();
}

class _RatingDemoPageState extends State<RatingDemoPage> {
  final _criteria = const [
    RatingCriterion(id: 'ui', label: '界面', initialRating: 3.0),
    RatingCriterion(id: 'perf', label: '性能', initialRating: 4.0, allowHalf: true),
    RatingCriterion(id: 'stability', label: '稳定性', initialRating: 2.0),
  ];

  final Map<String, double> _values = {
    'ui': 3.0,
    'perf': 4.0,
    'stability': 2.0,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('评分示例')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            MultiRatingBar(
              criteria: _criteria,
              maxRating: 5,
              iconSize: 30,
              spacing: 8,
              activeColor: Colors.amber,
              inactiveColor: Colors.grey,
              animationDuration: const Duration(milliseconds: 220),
              animationCurve: Curves.easeOut,
              onChanged: (id, rating) {
                setState(() => _values[id] = rating);
              },
            ),
            const SizedBox(height: 16),
            Text('当前分数：$_values'),
          ],
        ),
      ),
    );
  }
}
```

## 默认图标
- 默认使用星形图标：空心星为底层，实心星通过 `ClipRect` 实现水平部分填充
- 相关参数：`activeColor`、`inactiveColor`
- 动画：评分变化会触发平滑插值到新的填充比例

## 自定义图标
通过传入 `RatingIconBuilder` 自定义图标：
```dart
typedef RatingIconBuilder = Widget Function(
  BuildContext context,
  int index,
  double fillPercent, // 0..1 填充比例
);

// 示例：使用爱心图标实现部分填充
iconBuilder: (ctx, index, fill) {
  return Stack(
    alignment: Alignment.center,
    children: [
      const Icon(Icons.favorite_border, color: Colors.grey),
      ClipRect(
        clipper: _HorizontalFillClipper(fill),
        child: const Icon(Icons.favorite, color: Colors.red),
      ),
    ],
  );
},
```
注：`_HorizontalFillClipper` 已在内部提供同等实现（用于默认星形），你可以复制其思路用于自定义图标的部分填充。

## 参数说明（`MultiRatingBar`）
- `criteria`：`List<RatingCriterion>` 评分项（id、label、初始分、是否半星）
- `maxRating`：最大分值（默认 5）
- `iconBuilder`：自定义图标构造器，不传则使用默认星形图标
- `iconSize`：图标尺寸（默认 28）
- `spacing`：图标间距（默认 6）
- `activeColor`：默认图标的激活颜色（默认 amber）
- `inactiveColor`：默认图标的未激活颜色（默认 grey）
- `animationDuration`：动画时长（默认 220ms）
- `animationCurve`：动画曲线（默认 `Curves.easeOut`）
- `onChanged`：评分回调 `(String id, double rating)`

## 示例工程运行
```bash
# 在根目录安装依赖
flutter pub get

# 进入示例并运行
cd example
flutter pub get
flutter run
```

