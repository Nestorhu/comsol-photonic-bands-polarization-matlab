%% 1. S3/S0。换颜色只需修改 slanCM 的编号或去掉 flipud
plotSettings
if exist('slanCM','file')
    colors = flipud(slanCM(97));            % 负蓝、零白、正红，也可试 slanCM(102)
else
    % 在未安装 slanCM 的电脑上使用蓝白红备用色表
    colors = interp1([-1 0 1],[0.02 0.19 0.38; 1 1 1; 0.40 0 0.12],linspace(-1,1,256));
end
% 接受 1 和 [-1 1] 两种写法，保证蓝白红色表的白色对应零。
limit = s3Max;
if isnumeric(limit) && numel(limit)==2 && limit(1)==-limit(2)
    limit = limit(2);
end
assert(isempty(limit) || (isnumeric(limit) && isreal(limit) && isscalar(limit) && ...
    isfinite(limit) && limit>0),'s3Max 应为 []、正数或对称递增区间，例如 [-1 1]。');
if isempty(limit)
    peak = max(abs(s3(:)));
    unit = 10^floor(log10(max(peak,eps)));
    limit = min(1,ceil(peak/unit)*unit);
    if ~isfinite(limit) || limit==0, limit=1; end
end
s3Range = [-limit limit];
ax = drawMap(X,Y,s3,colors,s3Range,'S_3/S_0',plotSize,plotFont,xRange,yRange,mapPixels);
savePanel(ax,outDir,'S3',plotSize,saveSVG);

%% 2. S1/S0。按需取消下面两行的注释
% ax = drawMap(X,Y,s1,colors,[-1 1],'S_1/S_0',plotSize,plotFont,xRange,yRange,mapPixels);
% savePanel(ax,outDir,'S1',plotSize,saveSVG);

%% 3. S2/S0
% ax = drawMap(X,Y,s2,colors,[-1 1],'S_2/S_0',plotSize,plotFont,xRange,yRange,mapPixels);
% savePanel(ax,outDir,'S2',plotSize,saveSVG);
