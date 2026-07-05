import '../../domain/entities/item.dart';

/// Web 预览用的演示数据
/// 原生平台（Android）使用真实 Drift 数据库，不走这里
final List<Item> demoItems = [
  Item(
    id: 'demo-1',
    name: '备用钥匙',
    location: '书房抽屉第二层',
    note: '出门备用，红色钥匙扣标记',
    tags: '重要,常用',
    createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    updatedAt: DateTime.now().subtract(const Duration(hours: 3)),
  ),
  Item(
    id: 'demo-2',
    name: '护照',
    location: '卧室衣柜保险盒',
    note: '有效期到2030年，出国前记得带',
    tags: '重要,证件',
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
    updatedAt: DateTime.now().subtract(const Duration(days: 2)),
  ),
  Item(
    id: 'demo-3',
    name: '充电器',
    location: '客厅电视柜抽屉',
    tags: '常用',
    createdAt: DateTime.now().subtract(const Duration(days: 5)),
    updatedAt: DateTime.now().subtract(const Duration(days: 5)),
  ),
  Item(
    id: 'demo-4',
    name: '蓝牙耳机',
    location: '玄关鞋柜上方收纳盒',
    note: '左边盒子，不是右边那个',
    tags: '电子产品,常用',
    createdAt: DateTime.now().subtract(const Duration(days: 10)),
    updatedAt: DateTime.now().subtract(const Duration(days: 10)),
  ),
  Item(
    id: 'demo-5',
    name: '工具箱',
    location: '阳台储物柜最下层',
    note: '螺丝刀、扳手、胶带都在里面',
    tags: '工具',
    createdAt: DateTime.now().subtract(const Duration(days: 20)),
    updatedAt: DateTime.now().subtract(const Duration(days: 20)),
  ),
];
