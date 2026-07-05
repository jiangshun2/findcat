import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// SVG 图标集 — 替代所有 emoji，确保跨平台一致渲染
///
/// 使用内联 SVG 字符串，无需额外资源文件。
/// 所有图标使用 `currentColor`，通过 [colorFilter] 着色。
class AppSvgIcon extends StatelessWidget {
  final AppSvgIconData icon;
  final double size;
  final Color? color;

  const AppSvgIcon(
    this.icon, {
    super.key,
    this.size = 20,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor =
        color ?? DefaultTextStyle.of(context).style.color ?? Colors.black;
    return SvgPicture.string(
      icon._svg,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(effectiveColor, BlendMode.srcIn),
    );
  }
}

/// SVG 图标枚举
enum AppSvgIconData {
  /// 挥手 👋
  wave(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M18 11V6a2 2 0 0 0-4 0v5M14 10V4a2 2 0 0 0-4 0v6M10 10.5V6a2 2 0 0 0-4 0v8.5'
    'M18 8a2 2 0 1 1 4 0v6a8 8 0 0 1-8 8h-2c-2.8 0-4.5-.86-5.99-2.34l-3.6-3.6'
    'a2 2 0 0 1 2.83-2.82L7 15" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 箱子/包裹 📦
  box(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="m7.5 4.27 9 5.15M21 8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4'
    'A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4'
    'A2 2 0 0 0 21 16ZM3.3 7 12 12l8.7-5M12 22V12" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 时钟 🕐
  clock(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<circle cx="12" cy="12" r="10" stroke="currentColor" stroke-width="2"/>'
    '<polyline points="12 6 12 12 16 14" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 心形 ❤️
  heart(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M19 14c1.49-1.46 3-3.21 3-5.5A5.5 5.5 0 0 0 16.5 3'
    'c-1.76 0-3 .5-4.5 2-1.5-1.5-2.74-2-4.5-2A5.5 5.5 0 0 0 2 8.5'
    'c0 2.3 1.5 4.05 3 5.5l7 7Z" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 勾选圆圈 ✅
  checkCircle(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M22 11.08V12a10 10 0 1 1-5.93-9.14" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '<polyline points="22 4 12 14.01 9 11.01" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 搜索
  search(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<circle cx="11" cy="11" r="8" stroke="currentColor" stroke-width="2"/>'
    '<path d="m21 21-4.35-4.35" stroke="currentColor" stroke-width="2" '
    'stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 相机
  camera(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M14.5 4h-5L7 7H4a2 2 0 0 0-2 2v9a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V9a2 2 0 0 0-2-2h-3l-2.5-3Z" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '<circle cx="12" cy="13" r="3" stroke="currentColor" stroke-width="2"/>'
    '</svg>',
  ),

  /// 设置/齿轮
  settings(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M12.22 2h-.44a2 2 0 0 0-2 2v.18a2 2 0 0 1-1 1.73l-.43.25a2 2 0 0 1-2 0l-.15-.08'
    'a2 2 0 0 0-2.73.73l-.22.38a2 2 0 0 0 .73 2.73l.15.1a2 2 0 0 1 1 1.72v.51a2 2 0 0 1-1 1.74'
    'l-.15.09a2 2 0 0 0-.73 2.73l.22.38a2 2 0 0 0 2.73.73l.15-.08a2 2 0 0 1 2 0l.43.25'
    'a2 2 0 0 1 1 1.73V20a2 2 0 0 0 2 2h.44a2 2 0 0 0 2-2v-.18a2 2 0 0 1 1-1.73l.43-.25'
    'a2 2 0 0 1 2 0l.15.08a2 2 0 0 0 2.73-.73l.22-.39a2 2 0 0 0-.73-2.73l-.15-.08'
    'a2 2 0 0 1-1-1.74v-.5a2 2 0 0 1 1-1.74l.15-.09a2 2 0 0 0 .73-2.73l-.22-.38'
    'a2 2 0 0 0-2.73-.73l-.15.08a2 2 0 0 1-2 0l-.43-.25a2 2 0 0 1-1-1.73V4a2 2 0 0 0-2-2Z" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '<circle cx="12" cy="12" r="3" stroke="currentColor" stroke-width="2"/>'
    '</svg>',
  ),

  /// 首页
  home(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="m3 9 9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2Z" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '<polyline points="9 22 9 12 15 12 15 22" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 清理/扫帚
  broom(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="m19.36 2.64 1.5 1.5a2 2 0 0 1 0 2.83l-8.49 8.49'
    'a2 2 0 0 1-2.83 0l-1.5-1.5a2 2 0 0 1 0-2.83l8.49-8.49a2 2 0 0 1 2.83 0Z" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '<path d="m11.7 13.7-3.4 3.4M14.3 16.3c-1 1-3.5 1.7-5.3 1.7'
    's-2.5-.7-2.5-.7M5 20c-.7-.7-1-2-1-3.5 0-1.7.7-3.3 1.5-4.2" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 下载/导出
  download(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4M7 10l5 5 5-5M12 15V3" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 存储
  storage(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<ellipse cx="12" cy="5" rx="9" ry="3" stroke="currentColor" stroke-width="2"/>'
    '<path d="M3 5v14a9 3 0 0 0 18 0V5M3 12a9 3 0 0 0 18 0" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 通知/铃铛
  bell(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9M10.3 21a1.94 1.94 0 0 0 3.4 0" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 太阳（浅色模式）
  sun(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<circle cx="12" cy="12" r="4" stroke="currentColor" stroke-width="2"/>'
    '<path d="M12 2v2M12 20v2M4.93 4.93l1.41 1.41M17.66 17.66l1.41 1.41'
    'M2 12h2M20 12h2M6.34 17.66l-1.41 1.41M19.07 4.93l-1.41 1.41" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 月亮（暗色模式）
  moon(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9Z" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 显示器（跟随系统）
  monitor(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<rect x="2" y="3" width="20" height="14" rx="2" stroke="currentColor" stroke-width="2"/>'
    '<path d="M8 21h8M12 17v4" stroke="currentColor" stroke-width="2" '
    'stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 字体大小
  type(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<polyline points="4 7 4 4 20 4 20 7" stroke="currentColor" stroke-width="2" '
    'stroke-linecap="round" stroke-linejoin="round"/>'
    '<line x1="9" y1="20" x2="15" y2="20" stroke="currentColor" stroke-width="2" '
    'stroke-linecap="round"/>'
    '<line x1="12" y1="4" x2="12" y2="20" stroke="currentColor" stroke-width="2" '
    'stroke-linecap="round"/>'
    '</svg>',
  ),

  /// 信息
  info(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<circle cx="12" cy="12" r="10" stroke="currentColor" stroke-width="2"/>'
    '<line x1="12" y1="16" x2="12" y2="12" stroke="currentColor" stroke-width="2" '
    'stroke-linecap="round"/>'
    '<line x1="12" y1="8" x2="12.01" y2="8" stroke="currentColor" stroke-width="2" '
    'stroke-linecap="round"/>'
    '</svg>',
  ),

  /// 盾牌（隐私）
  shield(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M20 13c0 5-3.5 7.5-7.66 8.95a1 1 0 0 1-.67-.01C7.5 20.5 4 18 4 13V6'
    'a1 1 0 0 1 1-1c2 0 4.5-1.2 6.24-2.72a1.17 1.17 0 0 1 1.52 0C14.51 3.81 17 5 19 5'
    'a1 1 0 0 1 1 1Z" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 物品/库存
  inventory(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M21 8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8'
    'a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16Z" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '<path d="m3.3 7 8.7 5 8.7-5M12 22V12" stroke="currentColor" stroke-width="2" '
    'stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 位置
  location(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M20 10c0 6-8 12-8 12s-8-6-8-12a8 8 0 0 1 16 0Z" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '<circle cx="12" cy="10" r="3" stroke="currentColor" stroke-width="2"/>'
    '</svg>',
  ),

  /// 关闭/叉
  close(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<line x1="18" y1="6" x2="6" y2="18" stroke="currentColor" stroke-width="2" '
    'stroke-linecap="round" stroke-linejoin="round"/>'
    '<line x1="6" y1="6" x2="18" y2="18" stroke="currentColor" stroke-width="2" '
    'stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 返回
  arrowLeft(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<line x1="19" y1="12" x2="5" y2="12" stroke="currentColor" stroke-width="2" '
    'stroke-linecap="round" stroke-linejoin="round"/>'
    '<polyline points="12 19 5 12 12 5" stroke="currentColor" stroke-width="2" '
    'stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 右箭头
  chevronRight(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<polyline points="9 18 15 12 9 6" stroke="currentColor" stroke-width="2" '
    'stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 编辑
  edit(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '<path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5Z" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 删除
  trash(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<polyline points="3 6 5 6 21 6" stroke="currentColor" stroke-width="2" '
    'stroke-linecap="round" stroke-linejoin="round"/>'
    '<path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4'
    'a2 2 0 0 1 2 2v2M10 11v6M14 11v6" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 闪光灯
  flash(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 闪光灯关闭
  flashOff(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<line x1="2" y1="2" x2="22" y2="22" stroke="currentColor" stroke-width="2" '
    'stroke-linecap="round" stroke-linejoin="round"/>'
    '<path d="M12 2 9 9H4l5 5-1 6 5-3M18 9l3-3" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 刷新
  refresh(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M3 12a9 9 0 0 1 9-9 9.75 9.75 0 0 1 6.74 2.74L21 8" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '<path d="M21 3v5h-5M21 12a9 9 0 0 1-9 9 9.75 9.75 0 0 1-6.74-2.74L3 16" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '<path d="M3 21v-5h5" stroke="currentColor" stroke-width="2" '
    'stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 标签
  tag(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M12.586 2.586A2 2 0 0 0 11.172 2H4a2 2 0 0 0-2 2v7.172'
    'a2 2 0 0 0 .586 1.414l8 8a2 2 0 0 0 2.828 0l7.172-7.172'
    'a2 2 0 0 0 0-2.828l-8-8Z" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '<circle cx="7.5" cy="7.5" r="1.5" fill="currentColor"/>'
    '</svg>',
  ),

  /// 描述/文档
  doc(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8Z" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '<polyline points="14 2 14 8 20 8" stroke="currentColor" stroke-width="2" '
    'stroke-linecap="round" stroke-linejoin="round"/>'
    '<line x1="8" y1="13" x2="16" y2="13" stroke="currentColor" stroke-width="2" '
    'stroke-linecap="round"/>'
    '<line x1="8" y1="17" x2="16" y2="17" stroke="currentColor" stroke-width="2" '
    'stroke-linecap="round"/>'
    '</svg>',
  ),

  /// 时间
  time(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<circle cx="12" cy="12" r="10" stroke="currentColor" stroke-width="2"/>'
    '<polyline points="12 6 12 12 16 14" stroke="currentColor" stroke-width="2" '
    'stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 加号
  plus(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<line x1="12" y1="5" x2="12" y2="19" stroke="currentColor" stroke-width="2" '
    'stroke-linecap="round"/>'
    '<line x1="5" y1="12" x2="19" y2="12" stroke="currentColor" stroke-width="2" '
    'stroke-linecap="round"/>'
    '</svg>',
  ),

  /// 保存/勾
  check(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<polyline points="20 6 9 17 4 12" stroke="currentColor" stroke-width="2.5" '
    'stroke-linecap="round" stroke-linejoin="round"/>'
    '</svg>',
  ),

  /// 人/用户
  person(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2" '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
    '<circle cx="12" cy="7" r="4" stroke="currentColor" stroke-width="2"/>'
    '</svg>',
  ),

  /// 搜索无结果
  searchOff(
    '<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">'
    '<path d="m13 13 6 6M2 2 22 22" stroke="currentColor" stroke-width="2" '
    'stroke-linecap="round"/>'
    '<path d="M9.5 4.5a7 7 0 0 1 8 8M5.5 5.5a7 7 0 0 0 5 12' '
    'stroke="currentColor" stroke-width="2" stroke-linecap="round"/>'
    '</svg>',
  );

  final String _svg;
  const AppSvgIconData(this._svg);
}
