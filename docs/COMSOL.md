# 在 COMSOL 中计算并导出 f_Q 和 surface

[返回首页](../README.md) · [MATLAB 使用说明](../使用说明.md) · [English](English.md)

以三维周期薄膜的 **Electromagnetic Waves, Frequency Domain (ewfd)** 本征频率计算为例。先求一组本征解，再对同一组解做两次派生值计算。`f_Q` 记录每个模式的频率和品质因子，`surface` 记录同一模式在指定出射侧的零级空间谐波。两张表通过 `kx2`、`ky2` 和复本征频率逐行对应。

这份说明依据 COMSOL 6.3 导出表和 [MATLAB 读取代码](../Read_COMSOL.m) 编写。仓库可复现从表格到图的过程。几何尺寸、材料、网格、积分面的绝对高度和求解器搜索区间需要按自己的模型设置。

## 1. 设置动量扫描

在 **全局定义 → 参数** 中定义无量纲扫描参数和实际波矢。表内的周期是示例值，对应 MATLAB 的 `a` 和图中标注的 `P`。

| 名称 | 表达式 | 含义 |
|---|---|---|
| `a` | `700[nm]` | 两个方向共用的归一化周期 |
| `kx2` | `0` | $k_x a/(2\pi)$，无量纲 |
| `ky2` | `0` | $k_y a/(2\pi)$，无量纲 |
| `kx` | `2*pi*kx2/a` | 实际波矢，单位 1/m |
| `ky` | `2*pi*ky2/a` | 实际波矢，单位 1/m |

在横向的两对相对边界上设置 [Floquet 周期条件](https://doc.comsol.com/6.3/doc/com.comsol.help.woptics/woptics_ug_modeling.5.09.html)，面内波矢用 `kx`、`ky`，三分量形式可填 `(kx, ky, 0)`。出射方向采用与模型相适应的开放边界处理。下面的表面积分采用与这一波矢一致的相位约定。

在 **研究 → 特征频率** 中设置搜索中心和解数。添加 **参数化扫描**，按 `kx2`、`ky2` 的顺序填入参数，选择 **所有组合**。下表列出两个示例的实际扫描点，每个点各有 4 个解。

| 标签 | `kx2` | `ky2` | 每张表的行数 |
|---|---|---|---|
| `delta0nm` | `range(0,0.01,0.15)` | `range(0,0.01,0.15)` | 16 × 16 × 4 = 1,024 |
| `delta10nm` | `range(0.19,0.005,0.25)` | `range(-0.03,0.005,0.03)` | 13 × 13 × 4 = 676 |

多组结构参数请分别导出，例如每个 δ 对应一对文件。脚本按每个动量点内的导出顺序选 `mode`。遇到简并、交叉或换序时，应结合场分布检查是否仍在同一物理分支上。

## 2. 由全局计算得到 f_Q

1. 打开 **结果 → 派生值 → 特征频率 (ewfd)**。若模型中没有预设节点，可新建 **全局计算（Global Evaluation）**。
2. 选择参数扫描对应的本征解数据集，选中全部扫描点和全部特征频率。将解按行排列，保留参数列和复本征频率列。
3. 核对下表的两个表达式，点击 **计算**，写入一张新表。已有预设表达式时不再重复添加。[COMSOL 官方算例中的全局计算变量](https://doc.comsol.com/6.3/doc/com.comsol.help.models.woptics.vertical_cavity_surface_emitting_laser/vertical_cavity_surface_emitting_laser.html)

| 表达式 | 输出单位 | 目标列 |
|---|---|---|
| `ewfd.freq` | `THz` | 4，实频率 |
| `ewfd.Qfactor` | `1` | 5，原始 Q 值 |

前三列由参数化本征解提供。导出前确认第三列为 **复特征频率，单位 THz**，实部与第 4 列相同。第 5 列保存 Q 本身，MATLAB 会在绘图时取一次 `log10`。

对正频率模，令复本征频率为 $\tilde f=f_r+i f_i$。按 [COMSOL 特征频率与阻尼的定义](https://doc.comsol.com/6.3/doc/com.comsol.help.woptics/woptics_ug_modeling.5.38.html)，这两列可由第三列核算。

$$
f=f_r,\qquad Q=\frac{f_r}{2|f_i|}.
$$

例如 [δ = 0 nm 的频率表](../examples/f_Q_delta0nm.txt) 中，原点第一个解为 $229.38206466+0.11149295i$ THz，得到 $Q\approx1028.68$。若虚部接近数值精度，需检查网格、开放边界与求解器收敛性。存在材料吸收时，复频率给出的 Q 包含相应损耗，不能单凭该列分离辐射损耗。

## 3. 由表面积分得到 surface

在 **结果 → 派生值 → 积分 → 表面积分（Surface Integration）** 新建节点。[COMSOL 表面积分设置](https://doc.comsol.com/6.3/doc/com.comsol.help.comsol/comsol_ref_results.37.089.html)

- **数据集**与全局计算一致，扫描点、解数及排序一致。
- **积分面**取出射侧均匀介质中平行于 xy 平面的一个完整周期，位于结构与 PML 之间。可以选择已有水平边界，或使用对应的切平面数据集。若一个周期被划成多个面，应合并这些部分的积分。上下出射面分别导出。
- **出射侧**在上方时设 `side = 1`，在下方时设 `side = -1`。`n1` 是该侧均匀介质的折射率。两个示例按 `side = 1`、`n1 = 1` 处理。

在表达式栏中按下列顺序输入六行，每行一个表达式，每个表面积分结果的单位为 V·m。若接口名称为 `ewfd2` 或 `emw`，请替换对应前缀。

```text
real(exp(-i*(kx*x+ky*y))*conj(ewfd.Ex))
imag(exp(-i*(kx*x+ky*y))*conj(ewfd.Ex))
real(exp(-i*(kx*x+ky*y))*conj(ewfd.Ey))
imag(exp(-i*(kx*x+ky*y))*conj(ewfd.Ey))
real(exp(-i*(kx*x+ky*y))*conj(ewfd.Ez))
imag(exp(-i*(kx*x+ky*y))*conj(ewfd.Ez))
```

这六列分别是三个复数的实部和虚部。积分由该节点执行，表达式中无须再套一个积分算子。

$$
c_j=\int_A e^{-i(k_x x+k_y y)}E_j^*(x,y,z_0)\,\mathrm d A,\quad j=x,y,z.
$$

[COMSOL 的时谐约定](https://doc.comsol.com/6.3/doc/com.comsol.help.woptics/WaveOpticsModuleUsersGuide.pdf#page=57)采用 $e^{+i\omega t}$。这组导出式先用 `conj` 切换到脚本的 $e^{-i\omega t}$ 约定，再用相位因子去除面内 Bloch 相位。对完整单胞积分，提取的是零级出射分量。若有高阶衍射通道，当前图只描述这一阶。更换 Floquet 符号约定时，需一起核对相位因子。

MATLAB 按 `cx = C(:,4) + 1i*C(:,5)` 重建复场，`cy`、`cz` 同理。请保留相位，避免改用 `abs(E)`、场强或再次共轭。代码先投影到局部 TE/TM 基，再转到固定绘图坐标。本仓库按下式定义归一化圆偏振分量。

$$
s_3=\frac{-2\,\mathrm{side}\,\mathrm{Im}(E_x^* E_y)}{|E_x|^2+|E_y|^2}.
$$

上方出射时，投影后的 $(E_x,E_y)=(1,-i)$ 对应 $s_3=+1$。近零辐射或零级光锥外的偏振按未定义处理。

## 4. 导出并检查两张表

在 **结果 → 表格** 下，右键对应表格添加到 **导出**，选择文本文件和 **完整精度（Full）**。[COMSOL 表格导出选项](https://doc.comsol.com/6.3/doc/com.comsol.help.comsol/comsol_ref_results.37.218.html)。使用空格或制表符分隔，注释行以 `%` 开头，复数按 `a+bi` 写在同一列。把文件放在仓库根目录下自行新建的 `data/` 中。

| 文件 | 1–3 列 | 4–5 列 | 6–7 列 | 8–9 列 |
|---|---|---|---|---|
| `f_Q_标签.txt` | `kx2 ky2 f_complex_THz` | `f_real_THz Q` | — | — |
| `surface_标签.txt` | `kx2 ky2 f_complex_THz` | `Re(cx) Im(cx)` | `Re(cy) Im(cy)` | `Re(cz) Im(cz)` |

**快速自检**　将 MATLAB 当前目录设为仓库根目录，运行以下代码。示例应有 676 行，Q 的最大相对误差小于 $10^{-12}$。若实际数据输出精度较低，误差会增大。

```matlab
folder = 'examples';              % 换成自己的数据时填 'data'
tag = 'delta10nm';
F = readmatrix(fullfile(folder,['f_Q_' tag '.txt']),'CommentStyle','%');
C = readmatrix(fullfile(folder,['surface_' tag '.txt']),'CommentStyle','%');
assert(size(F,2)==5 && size(C,2)==9)
assert(isequal(F(:,1:3),C(:,1:3)))
assert(all(abs(real(F(:,3))-F(:,4)) < 1e-9))
idx = imag(F(:,3))~=0 & isfinite(F(:,5)) & F(:,5)>0;
assert(any(idx),'No finite Q with a nonzero imaginary frequency.')
Qcalc = real(F(idx,3))./(2*abs(imag(F(idx,3))));
fprintf('Rows = %d, checked Q = %d, max relative error = %.3g\n', ...
    size(F,1),nnz(idx),max(abs(Qcalc./F(idx,5)-1)))
```

若列数异常，检查是否重复添加了扫描参数、频率或额外结构参数。若前三列不一致，请按同一解序重新导出两表。即使独立排序后频率接近，简并模式也可能对应不同的复场。
