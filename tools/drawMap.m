function ax = drawMap(X,Y,Z,colors,limits,label,L,fs,xRange,yRange,N)
% 在真实网格上做线性插值，二维面图只用一幅连续图像
ax = newPanel(L,fs);
x = X(1,:); y = Y(:,1);
xx = linspace(xRange(1),xRange(2),N);
yy = linspace(yRange(1),yRange(2),N);
% 半格边缘显示最外点的值，计算仍只用原始扫描区域
u = min(max(xx,x(1)),x(end));
v = min(max(yy,y(1)),y(end));
Zplot = interp2(x,y,Z,u,v','linear');
h = imagesc(xx,yy,Zplot);
h.AlphaData = isfinite(Zplot);
set(ax,'YDir','normal');
colormap(ax,colors);
if ~isempty(limits), clim(ax,limits); end
xlim(xRange); xticks(linspace(x(1),x(end),3));
ylim(yRange); yticks(linspace(y(1),y(end),3));
xlabel('{\itk_xP}\rm/(2\pi)');
ylabel('{\itk_yP}\rm/(2\pi)');

pos = ax.Position;
margin = fs/8;
barPos = [pos(1)+L+0.20*margin pos(2) 0.19*margin L-0.34*margin];
cb = colorbar(ax,'Units','centimeters','Position',barPos);
cb.FontName = 'Arial'; cb.FontSize = fs; cb.TickLength = 0;
cb.LineWidth = 0.40;
if ~isempty(limits), cb.Ticks = [limits(1) 0 limits(2)]; end
labelText = title(cb,label,'FontSize',fs,'FontWeight','normal');
labelText.Units = 'centimeters';
labelText.Position = [-0.04*margin L-0.17*margin 0];
labelText.HorizontalAlignment = 'left';
labelText.VerticalAlignment = 'bottom';
ax.Position = pos;
end
