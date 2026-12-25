% 各绘图脚本共用。已读入数据后，可直接切换 savePlots 并重画一组。
if savePlots
    if plotsPerRow == 3
        plotSize = 3.5;
    elseif plotsPerRow == 2
        plotSize = 4.0;
    else
        error('plotsPerRow 请选择 2 或 3。');
    end
    plotFont = fontSize;
    mapPixels = round(plotSize/2.54*1200);
    outDir = fullfile(folder,sprintf('%s_m%d_%gmm',tag,mode,10*plotSize));
    if ~isfolder(outDir), mkdir(outDir); end
else
    plotSize = previewSize;
    plotFont = 11;
    mapPixels = max(320,round(previewSize*50));   % 仅用于预览面图
    outDir = '';                                 % 空路径表示不写入任何文件
end
