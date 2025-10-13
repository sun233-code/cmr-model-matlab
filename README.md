# CMR金融加速器模型预测系统

[![MATLAB](https://img.shields.io/badge/MATLAB-R2020b%2B-blue.svg)](https://www.mathworks.com/products/matlab.html)
[![Dynare](https://img.shields.io/badge/Dynare-6.4%2B-green.svg)](https://www.dynare.org/)
[![License](https://img.shields.io/badge/License-Academic-blue.svg)](LICENSE)

**Christian-Motto-Rostagno (2010) 金融加速器模型的完整MATLAB实现**，包含交互式GUI界面、专业经济分析和Dynare 6.4集成。

## 🚀 核心功能

### 📊 双模型对比分析
- **金融加速器模型** (`CMR_FA_64_fixed.mod`) - 包含金融摩擦和信贷市场
- **基准模型** (`CMR_baseline_64_fixed.mod`) - 无金融摩擦对比基准

### 🎛️ 交互式GUI界面
- **实时冲击模拟** - 货币政策、技术、金融财富、风险、投资效率冲击
- **动态参数显示** - 实时计算关键金融比率
- **双Y轴图表** - 专业经济数据可视化
- **冲击强度调节** - 滑块控制冲击大小

### 📈 专业经济分析
- **脉冲响应函数** - 完整的冲击传导路径分析
- **金融加速器效应** - 信贷利差、企业净资产动态
- **稳态验证** - 参数越界检查和数值稳定性

## 🔧 技术特性

### ✅ 已修复的关键问题
- **图表刷新问题** - 彻底清除双Y轴图表数据，避免曲线叠加
- **参数显示一致性** - 动态加载MAT文件真实值，避免固定值不一致
- **冲击类型传递** - 正确设置全局变量，确保plot函数显示用户选择的冲击类型
- **Dynare 6.4兼容** - 完全支持最新版本数据结构

### 🛠️ 系统架构
```
CMR_Model/
├── 核心模型文件
│   ├── CMR_FA_64_fixed.mod              # 金融加速器模型 (Dynare 6.4)
│   ├── CMR_baseline_64_fixed.mod        # 基准模型
│   ├── CMR_FA_parameters.csv            # 金融加速器参数
│   └── CMR_baseline_parameters.csv      # 基准模型参数
├── GUI界面文件
│   ├── CMR_FA_Forecast_System.m         # 金融加速器GUI界面
│   └── CMR_Forecast_System.m            # 基准模型GUI界面
├── 绘图函数
│   ├── plots_CMR_FA.m                   # 金融加速器绘图
│   └── plots_CMR_baseline.m             # 基准模型绘图
├── 数据文件
│   ├── ss_CMR_FA_US.mat                 # 金融加速器稳态数据
│   ├── ss_CMR_baseline_US.mat           # 基准模型稳态数据
│   └── us_economic_data.mat             # 美国经济数据
└── 工具函数
    ├── run_FA_forecast.m               # 金融加速器运行脚本
    ├── run_forecast.m                  # 基准模型运行脚本
    └── load_economic_data.m            # 经济数据加载
```

## 📋 快速开始

### 环境要求
- MATLAB R2018b或更高版本
- Dynare 6.4或更高版本
- 路径配置：`/Applications/Dynare/6.4-arm64/matlab`

### 运行金融加速器模型
```matlab
% 在MATLAB中运行金融加速器模型
cd /Users/zuofei/Documents/MATLAB/CMR_Model
run_FA_forecast
```

### 运行基准模型
```matlab
% 在MATLAB中运行基准模型
cd /Users/zuofei/Documents/MATLAB/CMR_Model
run_forecast
```

## 📊 关键金融参数

### 金融加速器模型关键比率
- **企业净资产/GDP**: 0.75
- **信贷利差**: 1.50%
- **杠杆率**: 4.00

### 基准模型关键比率
- **企业净资产/GDP**: 5.39
- **信贷利差**: 1.26%
- **贷款/GDP**: 2.34

## 🎯 冲击类型支持

| 冲击类型 | 变量名 | 经济含义 |
|---------|--------|----------|
| 货币政策冲击 | `e_xpU` | 利率政策变动 |
| 技术冲击 | `e_epsilU` | 生产率变化 |
| 金融财富冲击 | `e_gammaU` | 企业存活率变化 |
| 风险冲击 | `e_sigmaU` | 风险溢价波动 |
| 投资效率冲击 | `e_zetaiU` | 投资效率变化 |

## 🔍 金融加速器机制

### 核心经济机制
- **企业净资产动态** - 影响外部融资成本和投资决策
- **信贷市场摩擦** - 违约风险和金融中介成本
- **冲击放大效应** - 金融加速器对经济冲击的放大作用
- **价格粘性** - Calvo定价机制和工资粘性
- **货币政策** - 泰勒规则反应函数

### 数值稳定性和兼容性
- **Dynare 6.4兼容** - 完全支持最新版本Dynare
- **IRF数据处理** - 修复嵌套数据结构问题
- **路径检查优化** - 正确检测Dynare输出文件
- **错误处理** - 完善的数值稳定性和错误恢复机制

## 📈 最新技术修复

### 2025年10月13日重大修复
- ✅ **图表刷新问题** - 使用`cla(forecastAxes, 'reset')`彻底清除双Y轴图表
- ✅ **参数显示一致性** - 动态加载MAT文件真实值，避免固定值不一致
- ✅ **冲击类型传递** - 通过`assignin('base', 'shockVarName', shockVarName)`正确传递
- ✅ **文档整合** - 合并所有md文档为一份完整技术文档

### 2025年10月修复历史
- ✅ **GUI路径检查修复** - 修正`irfPath`检查逻辑
- ✅ **嵌套IRF数据处理** - 新增`get_irf_data`函数
- ✅ **文件导出功能修复** - 更新所有导出函数中的文件路径检查
- ✅ **诊断信息优化** - GUI界面正确显示"Dynare计算成功"

## 📚 参考文献

Christiano, L., Motto, R., & Rostagno, M. (2010). Financial Factors in Economic Fluctuations. ECB Working Paper No. 1192.

## 📄 许可证

本项目仅供学术研究使用。

---

**开发团队**: sun233-code  
**最后更新**: 2025年10月13日  
**项目状态**: ✅ 稳定运行