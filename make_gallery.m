function make_gallery
% 在 gallery 生成两张六面板示例图。只读 examples，不修改用户的 data 或已有图窗。
folder = fileparts(mfilename('fullpath'));
addpath(fullfile(folder,'tools'));
dest = fullfile(folder,'gallery');
if ~isfolder(dest), mkdir(dest); end
old = get(groot,'DefaultFigureVisible');
restore = onCleanup(@() set(groot,'DefaultFigureVisible',old));
set(groot,'DefaultFigureVisible','off');

%               数据标签       解序   镜像   取点   黑线阈值  S3 色限
drawCase(folder,'delta0nm',    1,    true,    2,    0.10,    []);
drawCase(folder,'delta10nm',   3,    false,   1,    0.01,     1);
fprintf('Saved to %s\n',dest);
end

function drawCase(folder,tag,mode,mirrorXY,step,ellipLimit,s3Max)
% 复用两个入口的读取和绘图代码。示例固定从上方出射，周期 700 nm。
dataDir = fullfile(folder,'examples');
a = 700e-9;
n1 = 1;
side = 1;
bands = mode;
showQ3D = false;
cutCorner = false;
showLoop = true;
loops = [];
sphereView = [128 32];
showWinding = true;
savePlots = false;
saveSVG = false;
previewSize = 9;

existing = findall(groot,'Type','figure');
Read_COMSOL
Plot_Bands_Q
Plot_Polarization
Plot_Stokes
figs = setdiff(findall(groot,'Type','figure'),existing);
cleanup = onCleanup(@() close(figs));
compose(figs,fullfile(folder,'gallery',[tag '.png']));
end

function compose(figs,file)
% 直接复制原始 MATLAB 坐标轴，保证插值、色限、回路和箭头与预览一致。
page = [38.7 25.6];
fig = figure('Color','w','Units','centimeters','Position',[1 1 page], ...
    'PaperUnits','centimeters','PaperSize',page,'PaperPosition',[0 0 page]);
cleanup = onCleanup(@() close(fig));
names = {'Bands_3D','Q_2D','S3','K_Loop','Poincare','Poincare'};
titles = {'(a)  Band surface','(b)  Quality factor','(c)  Circular polarization', ...
          '(d)  Polarization ellipses','(e)  Poincaré sphere','(f)  Accumulated winding'};
for j = 1:6
    src = findobj(figs,'Name',names{j});
    ax = findobj(src,'Type','axes');
    if j==5, ax = ax(arrayfun(@(h) h.Position(1)<10,ax)); end
    if j==6, ax = ax(arrayfun(@(h) h.Position(1)>10,ax)); end
    x = 0.52 + 12.5*mod(j-1,3);
    y = 0.20 + 12.65*(j<=3);
    h = copyobj(ax,fig);
    h.Position = [x+1.7 y+1.60 9 9];
    colormap(h,colormap(ax));
    if j==1
        h.XLabel.Position(2) = -0.112;
        h.YLabel.Position(2) = -0.112;
    elseif j==2 || j==3
        bar = findobj(src,'Type','colorbar');
        cb = colorbar(h,'Units','centimeters','Position',[x+10.93 y+1.60 0.23 8.53]);
        cb.FontName = 'Arial'; cb.FontSize = 11; cb.TickLength = 0;
        cb.Ticks = bar.Ticks(1:ceil(numel(bar.Ticks)/5):end);
        label = title(cb,bar.Title.String,'FontSize',11,'FontWeight','normal');
        label.Units = 'centimeters';
        label.Position = [0.24 9.17 0];
        label.VerticalAlignment = 'bottom';
    elseif j==5
        h.Position = [x+0.57 y+0.05 11.3 11.3];
        set(findobj(h,'Type','line','Marker','o'),'LineWidth',1.9,'MarkerSize',4.5);
    elseif j==6
        set(findobj(h,'Type','line'),'LineWidth',1.6,'MarkerSize',4.5);
    end
    annotation(fig,'textbox','Units','centimeters','Position',[x+0.50 y+11.44 11 0.82], ...
        'String',titles{j},'EdgeColor','none','FontName','Arial','FontSize',15, ...
        'FontWeight','bold','Color',[0.08 0.15 0.22],'Margin',0,'VerticalAlignment','middle');
end
print(fig,file,'-dpng','-r150');
end
