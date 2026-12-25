function savePanel(ax,outDir,name,L,saveSVG)
% 根目录保留标注。PPT 文件夹只有 3.5 或 4 cm 的正方形图芯
fig = ancestor(ax,'figure');
set(fig,'Name',name,'NumberTitle','off','InvertHardcopy','off');

% 长刻度（如 -0.0025）需要更宽的左边距。坐标框和色标一起右移
if isequal(ax.View,[0 90]) && any(strlength(string(ax.YTickLabel))>5)
    drawnow
    pad = max(0,ax.TightInset(1)+0.10-ax.Position(1));
    fig.Position(3) = fig.Position(3)+pad;
    fig.PaperSize(1) = fig.Position(3);
    fig.PaperPosition = [0 0 fig.PaperSize];
    ax.Position(1) = ax.Position(1)+pad;
    cb = findobj(fig,'Type','colorbar');
    if ~isempty(cb), cb.Position(1) = cb.Position(1)+pad; end
end
% 预览在此结束，跳过打印、生成 PPT 副本和文件写入
if isempty(outDir), return; end
file = fullfile(outDir,name);
print(fig,[file '.png'],'-dpng','-r1200');

% 在临时画布复制坐标框，原窗口的标注与相机位置不变
pptDir = fullfile(outDir,'PPT');
if ~isfolder(pptDir), mkdir(pptDir); end
side = round(L/2.54*1200)/1200;
tmp = figure('Visible','off','Color','w','Units','centimeters','Position',[1 1 L L], ...
    'PaperUnits','inches','PaperPosition',[0 0 side side],'PaperSize',[side side]);
cleanup = onCleanup(@() close(tmp));
a = copyobj(ax,tmp);
a.Units = 'normalized';
a.Position = [0 0 1 1];
axis(a,'off');
set(findobj(a,'Tag','BandTick'),'Visible','off');
colormap(a,colormap(ax));
print(tmp,fullfile(pptDir,[name '.png']),'-dpng','-r1200');

% 面图用 imagesc 保留为单幅图像，不输出逐个网格组成的 SVG
if saveSVG
    svg = [file '.svg'];
    % 导出时避开混合 TeX 字体，保留原生 SVG 文本
    xLabel = ax.XLabel.String; yLabel = ax.YLabel.String;
    if contains(xLabel,'k_x')
        xlabel(ax,'k_xP/(2π)'); ylabel(ax,'k_yP/(2π)');
    end
    print(fig,svg,'-dsvg','-vector');
    xlabel(ax,xLabel); ylabel(ax,yLabel);
    s = fileread(svg);
    sz = fig.PaperPosition(3:4)*10;
    sizeTag = sprintf('width="%gmm" height="%gmm" viewBox="0 0 $1 $2"',sz);
    if ~contains(s,'viewBox=')
        s = regexprep(s,'width="(\d+)" height="(\d+)"',sizeTag,'once');
    end
    fid = fopen(svg,'w','n','UTF-8'); fprintf(fid,'%s',s); fclose(fid);
end
end
