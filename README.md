# microOrdination Visualization Tool

独立的排序图可视化工具，用于从坐标数据创建可定制的图表。

## 📋 工具说明

这是一个**独立的可视化工具**，与降维分析工具分离，允许你：

- ✅ 使用已有的坐标数据快速生成图表
- ✅ 尝试不同的可视化选项而无需重新运行分析
- ✅ 创建多个不同风格的图表
- ✅ 完全自定义颜色、形状、主题和尺寸
- ✅ 适合发表的高质量PDF输出

## 💡 为什么需要独立的可视化工具？

**工作流程优化**：
```
1. 运行降维分析（耗时） → 获得坐标文件（一次性）
2. 使用可视化工具（快速） → 尝试不同参数（多次）
```

**优势**：
- 降维分析只需运行一次
- 可视化可以快速调整多次
- 节省计算时间
- 便于优化图表效果

## 📂 文件结构

```
microOrdination_visualization_tool/
├── microord_plot.xml            # Galaxy工具配置
├── microord_plot.R              # R可视化脚本
├── test-data/                   # 测试数据
│   ├── test_coords.tsv          # 示例坐标文件
│   └── test_metadata.tsv        # 示例metadata
└── README.md                    # 本文件
```

## 🚀 安装到Galaxy

### 方法1：手动安装

```bash
# 1. 复制到Galaxy工具目录
cp -r microOrdination_visualization_tool /path/to/galaxy/tools/

# 2. 编辑 config/tool_conf.xml
<section id="microbiome" name="Microbiome Analysis">
    <tool file="microOrdination_visualization_tool/microord_plot.xml"/>
</section>

# 3. 重启Galaxy
sh run.sh --restart
```

## 📖 使用指南

### 输入文件

#### 1. 坐标文件 (必需)
Tab分隔的文本文件，来自降维分析结果：

```
        Axis1    Axis2    Axis3
Sample1 -0.234   0.156   -0.089
Sample2 -0.198   0.143   -0.065
Sample3 -0.245   0.178   -0.092
```

**常见列名**：
- PCA: PC1, PC2, PC3...
- PCoA: Axis1, Axis2, Axis3...
- NMDS: NMDS1, NMDS2...
- t-SNE: tSNE1, tSNE2...

#### 2. Metadata文件 (必需)
Tab分隔的文本文件，包含样本信息：

```
        Group       Treatment   Time
Sample1 Control     None        Day0
Sample2 Control     None        Day0
Sample3 Treatment1  DrugA       Day7
```

### 参数说明

#### 📊 轴选择

| 参数 | 说明 | 示例 |
|------|------|------|
| X-axis column | X轴坐标列名 | PC1, Axis1, NMDS1 |
| Y-axis column | Y轴坐标列名 | PC2, Axis2, NMDS2 |

#### 🎨 美学参数

| 参数 | 说明 | 默认值 |
|------|------|--------|
| Color by column | 按哪列着色 | 无 |
| Shape by column | 按哪列设置形状 | 无 |
| Draw ellipses | 绘制95%置信椭圆 | Yes |

#### 🖼️ 视觉选项

| 参数 | 范围 | 默认值 | 说明 |
|------|------|--------|------|
| Point size | 1-10 | 4 | 点的大小 |
| Point transparency | 0.1-1.0 | 0.7 | 透明度（0=透明，1=不透明）|

#### 🎭 主题选择

- **Black and White (bw)** - 黑白主题（推荐）
- **Classic** - 经典主题
- **Minimal** - 极简主题
- **Gray** - 灰色主题
- **Light** - 浅色主题
- **Dark** - 深色主题

#### 📐 图表尺寸

| 参数 | 范围 | 默认值 | 说明 |
|------|------|--------|------|
| Width | 5-20 | 10 | 宽度（英寸）|
| Height | 5-20 | 7 | 高度（英寸）|

#### 🏷️ 自定义标签

| 参数 | 说明 | 可选 |
|------|------|------|
| Plot title | 图表标题 | Yes |
| X-axis label | X轴标签 | Yes |
| Y-axis label | Y轴标签 | Yes |

### 使用示例

#### 示例1：基础图表

**参数**：
- X-axis: Axis1
- Y-axis: Axis2
- Color by: Group
- Ellipse: Yes

**用途**：快速查看组间差异

#### 示例2：定制图表

**参数**：
- X-axis: PC1
- Y-axis: PC2
- Color by: Treatment
- Shape by: Time
- Point size: 5
- Theme: minimal
- Width: 12
- Height: 8
- Title: "PCA of Microbiome Communities"

**用途**：创建发表级图表

#### 示例3：探索不同轴

**参数**：
- X-axis: Axis1
- Y-axis: Axis3  （尝试不同维度）
- Color by: Group
- Point size: 6
- Theme: classic

**用途**：探索其他维度的模式

#### 示例4：多时间点分析

**参数**：
- X-axis: NMDS1
- Y-axis: NMDS2
- Color by: Time
- Shape by: Treatment
- Ellipse: Yes
- Point size: 5

**用途**：时间序列分析

## 🔬 测试工具

使用提供的测试数据：

```bash
cd microOrdination_visualization_tool

Rscript microord_plot.R \
    --coords test-data/test_coords.tsv \
    --metadata test-data/test_metadata.tsv \
    --axis_x Axis1 \
    --axis_y Axis2 \
    --color_by Group \
    --ellipse TRUE \
    --point_size 4 \
    --theme bw \
    --output_plot test_plot.pdf
```

## 📊 典型工作流程

### 方案A：单次分析，多次可视化

```
1. 运行降维分析工具（microord_ordination）
   ↓
2. 获得坐标文件（保存）
   ↓
3. 使用可视化工具多次：
   - 尝试不同颜色分组
   - 调整点大小和透明度
   - 更换主题
   - 创建不同维度组合的图
   - 生成发表用高分辨率图
```

### 方案B：批量生成图表

```
1. 一次降维分析
   ↓
2. 对同一坐标数据：
   - 按治疗组着色 → 图1
   - 按时间点着色 → 图2
   - 按批次着色 → 图3
   - 不同维度组合 → 图4-10
```

## 💡 最佳实践

### 1. 颜色和形状的使用

**单一分类变量**：
```
Color by: Treatment
Shape by: (不设置)
```

**两个分类变量**：
```
Color by: Treatment
Shape by: Time
```

**连续变量**：
```
Color by: Temperature
Shape by: (不设置)
```

### 2. 主题选择

| 用途 | 推荐主题 |
|------|---------|
| 发表论文 | bw (Black and White) |
| 演示文稿 | minimal |
| 内部报告 | classic |
| 海报 | 根据背景选择 light/dark |

### 3. 尺寸设置

| 用途 | 推荐尺寸 |
|------|---------|
| 单栏论文图 | 7 x 5 |
| 双栏论文图 | 10 x 7 |
| 幻灯片 | 10 x 7 或 12 x 8 |
| 海报 | 15 x 12 或更大 |

### 4. 点大小和透明度

| 样本数 | 点大小 | 透明度 |
|--------|--------|--------|
| < 50 | 4-5 | 0.8 |
| 50-200 | 3-4 | 0.7 |
| > 200 | 2-3 | 0.5-0.6 |

## 🐛 故障排除

### 问题1：找不到指定的轴列

**错误**: `Column 'PC1' not found`

**解决**：
- 检查坐标文件的列名
- 确认使用正确的列名（区分大小写）

### 问题2：样本ID不匹配

**错误**: `Samples don't match`

**解决**：
- 确保坐标文件和metadata的样本ID一致
- 检查是否有空格或特殊字符

### 问题3：颜色/形状列不存在

**警告**: `Column not found in metadata`

**解决**：
- 检查metadata文件是否包含该列
- 确认列名拼写正确

## 📦 依赖包

- `ggplot2` (>= 3.3): 数据可视化
- `optparse`: 命令行参数解析

Galaxy会自动通过conda安装这些依赖。

## 🔄 与分析工具的配合

### 完整工作流程

```
[降维分析工具]
  microord_ordination
    ↓
  生成三个输出：
  1. 排序图 (PDF)
  2. 坐标文件 (TSV) ← 用这个
  3. 分析报告 (TXT)
    ↓
[可视化工具]
  microord_plot
    ↓
  使用坐标文件 + metadata
    ↓
  生成定制图表 (PDF)
```

### 输入文件来源

| 文件 | 来源 |
|------|------|
| 坐标文件 | 降维分析工具的输出 |
| Metadata | 原始分析时使用的同一文件 |

## 🎨 可视化技巧

### 技巧1：突出特定样本

使用颜色和形状组合：
- Color by: 主要分组
- Shape by: 关注的特殊样本

### 技巧2：查看批次效应

创建两个图：
- 图1: Color by: Treatment
- 图2: Color by: Batch

比较两图，查看批次影响

### 技巧3：时间序列可视化

- Color by: Time (渐变色显示时间)
- Shape by: Treatment (区分不同处理)

### 技巧4：发表图准备

```
1. 确定主题: bw
2. 适当尺寸: 10 x 7
3. 清晰标题: 描述性标题
4. 自定义轴标签: 包含解释方差
5. 合适点大小: 根据样本数调整
```

## 📞 支持

遇到问题？
- 检查输入文件格式
- 查看Galaxy日志
- 参考测试数据示例

## 🔄 更新日志

### v1.0.0 (2026-02-02)
- ✅ 初始版本发布
- ✅ 支持多种可视化选项
- ✅ 6种主题可选
- ✅ 完全可定制的参数

---

**开发者**: microOrdination Team  
**版本**: 1.0.0  
**更新日期**: 2026-02-02
