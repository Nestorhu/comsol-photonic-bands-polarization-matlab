%% 1. 远场偏振。行是 ky，列是 kx
plotSettings
red  = [0.72 0.10 0.14];       % 右旋
blue = [0.06 0.39 0.67];       % 左旋
lineWidth = 0.64;              % pt

% 按横纵轴各自的跨度换算，非正方形网格也能保留正确的轴比
dxPlot = min(diff(kxnList(ix)))/diff(xRange);
dyPlot = min(diff(kynList(iy)))/diff(yRange);
ra = 0.40*min(dxPlot,dyPlot);          % 长半轴占相邻点最小间隔的 40%
t = [linspace(0,2*pi,81) NaN].';       % NaN 隔开相邻椭圆

% 相同颜色一起画，预览时只创建三组线
xc = X(iy,ix);
yc = Y(iy,ix);
ang = theta2(iy,ix);
e = ellip(iy,ix);
palette = [0 0 0; red; blue];
group = ones(size(e));
group(e >  ellipLimit) = 2;
group(e < -ellipLimit) = 3;

ax = newPanel(plotSize,plotFont);
for k = 1:3
    idx = find(group == k & isfinite(e));
    if isempty(idx), continue; end
    u = ra*cos(t);
    v = ra*sin(t).*abs(e(idx)).';
    c = cos(ang(idx)).';
    s = sin(ang(idx)).';
    x = xc(idx).' + (u.*c - v.*s)*diff(xRange);
    y = yc(idx).' + (u.*s + v.*c)*diff(yRange);
    if savePlots && saveSVG           % SVG 中保留可单独编辑的椭圆
        x = x(1:end-1,:);
        y = y(1:end-1,:);
    else
        x = x(:);
        y = y(:);
    end
    plot(ax,x,y,'Color',palette(k,:),'LineWidth',lineWidth,'LineJoin','round');
end
xlim(xRange); xticks(linspace(min(kxnList),max(kxnList),3));
ylim(yRange); yticks(linspace(min(kynList),max(kynList),3));
xlabel('{\itk_xP}\rm/(2\pi)');
ylabel('{\itk_yP}\rm/(2\pi)');
savePanel(ax,outDir,'Polarization',plotSize,saveSVG);

%% 2. 回路积分及庞加莱球。通常只需修改主脚本里的 loops 和 sphereView
if showLoop
    % 未指定圆时，取扫描区域的中心，半径为较短边长的 30%
    if isempty(loops)
        x0 = mean(kxnList([1 end]));
        y0 = mean(kynList([1 end]));
        radius = 0.30*min(diff(kxnList([1 end])),diff(kynList([1 end])));
        circles = [x0 y0 radius];
    else
        circles = loops;                % 每行 [kx0 ky0 半径]
    end
    assert(size(circles,2)==3 && all(isfinite(circles(:))) && all(circles(:,3)>0), ...
        '请按 [kx0 ky0 半径] 填写 loops，每行一个圆，半径为正。');

    % 默认从圆的最右端逆时针积分。N 是 S1+i*S2 绕原点的有符号净圈数
    loopPath = @(t,x,y,r) x + 1i*y + r*exp(1i*t);
    charge = [];                       % 默认 q = N/2。也可填 @(x,y,s1,s2,s3) 自定义表达式
    [charges,paths] = traceLoops(X,Y,s1,s2,s3,circles,loopPath,charge,outDir);
    if any(~cellfun(@isempty,paths))
        plotSphere(ax,paths,charges,outDir,plotSize,plotFont,saveSVG,sphereView,showWinding);
    end
end
