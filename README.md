# 光子晶体能带与远场偏振分析

**Photonic bands and far-field polarization in MATLAB**

[English quick start & COMSOL export](docs/English.md) · [COMSOL 计算与导出](docs/COMSOL.md) · [MATLAB 参数说明](使用说明.md) · [下载 ZIP](https://github.com/Nestorhu/comsol-photonic-bands-polarization-matlab/archive/refs/heads/main.zip)

用 COMSOL 的两张本征模结果表，绘制二维频率面图、三维能带、Q 因子、远场偏振椭圆和归一化 Stokes 参数。在动量空间选一条闭合回路，就能在庞加莱球上查看偏振演化，并通过累计绕数区分重叠的轨迹。

## 第一次运行

下载并解压仓库，把 MATLAB 当前文件夹切到 `make_gallery.m` 所在目录。运行一条命令即可用[随附的四张表](examples/)生成下面两张图，输出在 `gallery/`。

```matlab
make_gallery
```

已在 MATLAB R2024a 测试。运行示例无需安装 COMSOL 或 LiveLink。`slanCM` 可选，未安装时自动使用蓝白红色表。两组数据均来自 COMSOL 的数值计算，保留了导出精度，移除了模型名和导出时间等信息。

若要交互看图，选下表中的一个命令运行。两个入口会清空命令窗口、工作区变量并关闭已有图窗，默认只预览。在右侧绕数曲线上移动鼠标，左侧球面会标出对应位置。

| MATLAB 命令 | 适用数据 | 解序 | 逆时针积分圆 [中心 x, 中心 y, 半径] | 净绕数 N | 电荷 q |
|---|---|---:|---|---:|---:|
| [`plot_quadrant`](plot_quadrant.m) | 含零轴的第一象限，按双镜面对称补全 | 1 | `[0 0 0.09]` | −2 | −1 |
| [`plot_window`](plot_window.m) | 任意矩形窗口，保留实际仿真范围 | 3 | `[0.22 0 0.018]` | −1 | −½ |

## δ = 0 nm · 第一象限补全

![δ = 0 nm，第 1 个解。能带、Q、S3/S0、偏振及积分圆、庞加莱球与累计绕数。](docs/figures/delta0nm.png)

原始网格为 16 × 16，镜像后为 31 × 31。图 (c) 把色限收窄到 ±0.03，显示微弱的圆偏振分量。图 (d) 的椭圆都低于近线偏振阈值，因而显示为黑色。沿橙色圆走一圈，球面轨迹在赤道附近重叠，图 (f) 的累计绕数从 0 经过 −1 到达 −2。

## δ = 10 nm · 局部动量窗口

![δ = 10 nm，第 3 个解。局部能带、Q、S3/S0、偏振及积分圆、庞加莱球与累计绕数。](docs/figures/delta10nm.png)

保留 13 × 13 个实际仿真点。图 (c) 的色限为 ±1，中心点 `(0.22, 0)` 的 S₃/S₀ 约为 −0.9998。球面轨迹靠近南极，累计绕数为 −1。两张图的色限不同，比较圆偏振强度时请先将两个入口中的 `s3Max` 都设为 `1`。

## 换成自己的 COMSOL 数据

1. 按[计算与导出步骤](docs/COMSOL.md)在同一本征解数据集上计算两张表。`f_Q` 含实频率和 Q，`surface` 含同一出射侧的三个复场积分。两表的前 3 列必须逐行一致。
2. 在根目录新建 `data/`，例如放入 `f_Q_sample.txt` 与 `surface_sample.txt`。自己的数据优先，默认目录缺少其中一张表时程序会报错。请把个人数据留在 `data/`，不要覆盖公开的 `examples/`。
3. 通常打开 `plot_window.m`，修改第 1 节的参数，再运行整个脚本。仅在已确认模式满足两条镜面对称关系时选用 `plot_quadrant.m`。

```matlab
tag   = 'sample';    % 两个文件的共同标签
mode  = 1;           % 每个动量点中第几个解
bands = mode;        % 比较多条能带时改为 [1 2 3]
a     = 700e-9;      % 模型周期，单位 m
n1    = 1;           % 出射侧介质折射率
side  = 1;           % 上方 +1，下方 -1
loops = [];          % 自动圆，或每行 [kx2 ky2 半径]
```

**保存单图**　将入口中的 `savePlots` 设为 `true` 后重跑。程序导出 1200 dpi PNG、可选二维 SVG、回路 CSV 和适合 PPT 排版的无坐标图。`plotsPerRow = 3` 和 `2` 分别对应 3.5 cm 和 4 cm 的图芯。完整选项见[使用说明](使用说明.md)。

**解释电荷**　默认 $N=\Delta\arg(s_1+i s_2)/(2\pi)$，$q=N/2$，其中 $s_j=S_j/S_0$。以上结果对应表中的模式和指定回路。代码按每个动量点内的导出序号取解，在交叉处需另行核对物理分支。回路应避开零辐射点和圆偏振极点。
