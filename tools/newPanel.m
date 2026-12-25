function ax = newPanel(L,fs,beside)
% L 是正方形坐标框边长 (cm)。预览时可在原窗口右侧增加一幅图
margin = fs/8;
extra = max(0,fs-8)*0.09;              % 预览字号较大，给标题多留一点位置
sz = [L L] + margin*[2.55 1.50] + [extra extra/2];
left = 1.20*margin + extra;
if nargin < 3
    fig = figure('Color','w','Units','centimeters','Position',[3 3 sz], ...
        'PaperUnits','centimeters','PaperPosition',[0 0 sz],'PaperSize',sz);
else
    fig = ancestor(beside,'figure');
    left = left + sz(1);
    fig.Position(3) = 2*sz(1);
    fig.PaperSize = [2*sz(1) sz(2)];
    fig.PaperPosition = [0 0 fig.PaperSize];
end
ax = axes(fig,'Units','centimeters','Position',[left 0.93*margin+extra/2 L L], ...
    'FontName','Arial','FontSize',fs,'LabelFontSizeMultiplier',1, ...
    'TitleFontSizeMultiplier',1,'TitleFontWeight','normal', ...
    'LineWidth',0.48,'Box','on','Layer','top','TickDir','in');
hold(ax,'on');
end
