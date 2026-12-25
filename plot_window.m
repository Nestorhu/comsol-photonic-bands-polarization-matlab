%% 1. 任意窗口。直接画仿真范围，适合局部放大和对称破缺结构
% 默认只预览。确认后将 savePlots 改为 true。也可以先运行第 1、2 节，再运行指定的绘图节。
% 换数据时，把 f_Q_标签.txt 和 surface_标签.txt 放入 data 文件夹。列顺序见「使用说明.md」。

clc;        % 清空命令行
clearvars;  % 清空工作区变量
close all;  % 关闭所有图形窗口

% 预览和导出
savePlots   = false;          % false 只预览，true 导出 PNG、积分表及选中的 SVG
previewSize = 9;              % 预览坐标框边长 (cm)，与导出尺寸无关

% 选数据和模式
tag   = 'delta10nm';          % 两张表共用的标签，不写前缀和 .txt
mode  = 3;                    % Q、偏振、积分和 Stokes 用第几个解
bands = mode;                 % 默认只画选中的模式。比较多条能带时可改为 [1 2 3]

% 与 COMSOL 模型一致
a    = 700e-9;                % 周期，单位 m
n1   = 1;                     % 积分面所在介质的折射率
side = 1;                     % 上方出射用 +1，下方出射用 -1

% 偏振和积分。回路坐标与两张表的前两列同单位
step       = 1;               % 1 画每个点，2 隔一个点画一次
ellipLimit = 0.01;            % |ellip| 不超过此值时画黑色
showLoop   = true;            % false 只画偏振椭圆，不积分
loops      = [];              % [] 自动取中心圆，也可每行给出 [kx0 ky0 半径]
% loops    = [0.22 0 0.018];  % 用这一行替换上面的 [] 设置
sphereView = [128 32];        % [方位角 仰角]，单位度。S1 左下，S2 右下，S3 向上
showWinding = true;           % 附加累计绕数曲线。关闭后球面图仍标注绕数和电荷

% 其他绘图选项
showQ3D     = false;          % true 同时画三维 Q
cutCorner   = false;          % true 切去三维能带的第三象限
s3Max       = 1;              % 1 固定到 [-1,1]，[] 自动取对称色限
plotsPerRow = 2;              % 导出时 3 对应 3.5 cm，2 对应 4 cm
fontSize    = 8;              % 导出字号 (pt)
saveSVG     = true;           % 导出时，二维图在 1200 dpi PNG 之外另存 SVG

%% 2. 读取数据。上面换了数据、模式或取点间隔时，重新运行第 1、2 节
folder = fileparts(mfilename('fullpath'));
addpath(fullfile(folder,'tools'));
dataDir = fullfile(folder,'data');
mirrorXY = false;             % 保留原始扫描窗口

Read_COMSOL

%% 3. 能带和 Q 因子
Plot_Bands_Q

%% 4. 偏振椭圆、回路积分和庞加莱球
Plot_Polarization

%% 5. 归一化 Stokes 参数
Plot_Stokes
