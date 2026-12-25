%% 1. 二维能带。每个选中模式画一张 kx-ky 频率面图
plotSettings
for m = bands
    name = sprintf('Band_2D_m%d',m);
    ax = drawMap(X,Y,F(:,:,m),parula(256),[],'f (THz)',plotSize,plotFont,xRange,yRange,mapPixels);
    savePanel(ax,outDir,name,plotSize,saveSVG);
end

%% 2. 三维能带。颜色按所选解序号从大到小依次为朱红、靛蓝、棕红、浅绿
bandColor = [0.78 0.19 0.13
             0.29 0.32 0.56
             0.56 0.29 0.27
             0.66 0.79 0.48];
alpha = [0.88 0.84 0.72 0.64];
azimuth = -43;
elevation = 14;

ax = newPanel(plotSize,plotFont);
hold on
for j = 1:numel(bands)
    m = bands(j);
    Z = F(:,:,m);
    if cutCorner, Z(X<0 & Y<0) = NaN; end
    k = 1+mod(numel(bands)-j,size(bandColor,1));
    surf(X,Y,Z,'FaceColor',bandColor(k,:),'FaceAlpha',alpha(k), ...
        'EdgeColor','w','EdgeAlpha',0.48,'LineWidth',0.22);
end
bandAxes(ax,X,Y,'Frequency (THz)',azimuth,elevation);
savePanel(ax,outDir,'Bands_3D',plotSize,false);

%% 3. 二维 Q 因子
ax = drawMap(X,Y,q,hot(256),[],'log_{10}Q',plotSize,plotFont,xRange,yRange,mapPixels);
savePanel(ax,outDir,'Q_2D',plotSize,saveSVG);

%% 4. 三维 Q 因子。在入口用 showQ3D 开关
if showQ3D
    ax = newPanel(plotSize,plotFont);
    surf(X,Y,q,'EdgeColor','none','FaceColor','interp');
    colormap(hot(256));
    bandAxes(ax,X,Y,'log_{10} Q',azimuth,elevation);
    savePanel(ax,outDir,'Q_3D',plotSize,false);
end

function bandAxes(ax,X,Y,zname,az,el)
view(az,el);
pbaspect([1 1 1.12]);
box off
grid off
xlim([min(X(:)) max(X(:))]); xticks(linspace(min(X(:)),max(X(:)),3));
ylim([min(Y(:)) max(Y(:))]); yticks(linspace(min(Y(:)),max(Y(:)),3));
% 留出两条倾斜坐标轴的刻度和标题空间
% 缩至 3.5 cm 后，默认刻度会在靠前顶点重叠。把两排数字放到轴线下方
ax.XTickLabel = []; ax.YTickLabel = [];
z = ax.ZLim(1) - 0.115*diff(ax.ZLim);
alignX = {'left','center','center'};
alignY = {'right','center','center'};
for i = 1:3
    text(ax,ax.XTick(i),ax.YLim(1),z,sprintf(' %.4g',ax.XTick(i)), ...
        'Rotation',12,'HorizontalAlignment',alignX{i},'Tag','BandTick', ...
        'FontName','Arial','FontSize',ax.FontSize);
    text(ax,ax.XLim(1),ax.YTick(i),z,sprintf('%.4g ',ax.YTick(i)), ...
        'Rotation',-12,'HorizontalAlignment',alignY{i},'Tag','BandTick', ...
        'FontName','Arial','FontSize',ax.FontSize);
end
ax.Position(2) = max(1.20,0.155*ax.Position(4) + 0.059*ax.FontSize);
xlabel('{\itk_xP}\rm/(2\pi)','Units','normalized','Position',[0.76 -0.155 0],'Rotation',12);
ylabel('{\itk_yP}\rm/(2\pi)','Units','normalized','Position',[0.24 -0.155 0],'Rotation',-12);
zlabel(zname);
ax.TickDir = 'out';
end
