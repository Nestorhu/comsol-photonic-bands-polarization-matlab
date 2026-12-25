function plotSphere(ax,paths,charges,outDir,L,fs,saveSVG,sphereView,showWinding)
% 同一回路在动量平面和球面用同一种颜色。实点是起点，沿线箭头指示走向。
colors = [0.89 0.31 0.04; 0.54 0.12 0.65; 0.02 0.55 0.40; 0.10 0.25 0.58];
valid = find(~cellfun(@isempty,paths)).';
colors = colors(1+mod(0:numel(paths)-1,size(colors,1)),:);
if isempty(outDir)
    % 预览里保留一张没有积分圆的偏振图
    fig = copyobj(ancestor(ax,'figure'),groot);
    ax = findobj(fig,'Type','axes');
end
for j = valid
    p = paths{j};
    drawLoop(ax,[p.kx p.ky zeros(height(p),1)],colors(j,:),false);
end
savePanel(ax,outDir,'K_Loop',L,saveSVG);

%% 庞加莱球。视角由主脚本指定，两组数据用同一视角
ax = newPanel(L,fs);
[sx,sy,sz] = sphere(80);
surf(ax,sx,sy,sz,'EdgeColor','none','FaceColor',[0.68 0.86 1.00],'FaceAlpha',0.42, ...
    'FaceLighting','gouraud','AmbientStrength',0.59,'DiffuseStrength',0.66, ...
    'SpecularStrength',0.20,'SpecularExponent',14);
axis(ax,'equal','off');
axis(ax,2*[-1 1 -1 1 -1 1]);
view(ax,sphereView);
if numel(valid) == 2
    camzoom(ax,1.61);                 % 下方多留一行给第二条回路
else
    camzoom(ax,1.80);
end
camlight(ax,-30,28);                 % 左上方柔光，保留背面的轨迹

% 三条大圆和三个坐标轴，依次对应 S1、S2、S3
t = linspace(0,2*pi,241).';
basis = eye(3);
for j = 1:3
    circle = circshift([cos(t) sin(t) zeros(size(t))],j,2);
    plot3(ax,circle(:,1),circle(:,2),circle(:,3),'Color',[0.32 0.37 0.42],'LineWidth',0.32);
    drawAxis(ax,basis(j,:),sprintf('{\\itS}_%d',j),fs);
end

% 标注沿观察平面的竖直方向放在球下，球面数据保持原值
normal = campos(ax)-camtarget(ax);
up = cross(normal,cross(camup(ax),normal));
up = up/norm(up);
for row = 1:numel(valid)
    j = valid(row);
    p = paths{j};
    drawLoop(ax,[p.s1 p.s2 p.s3],colors(j,:),true);
    if numel(valid) <= 2
        label = sprintf('N = %g     q = %.4g',charges.N(j),charges.q(j));
        position = -(1.46 + 0.36*(row-1) - 0.10*(numel(valid)-1))*up;
        text(ax,position(1),position(2),position(3),label,'VerticalAlignment','middle', ...
            'HorizontalAlignment','center','FontName','Arial','FontSize',fs, ...
            'Color',0.74*colors(j,:),'Tag','WindingLabel');
    end
end
savePanel(ax,outDir,'Poincare',L,false);

%% 累计绕数。预览时和球面并排，导出时单独保存
valid = valid(isfinite(charges.N(valid)));
if ~showWinding || isempty(valid), return; end
if isempty(outDir)
    chart = newPanel(L,fs,ax);
else
    chart = newPanel(L,fs);
end
for j = valid
    p = paths{j};
    label = sprintf('%d   N = %g   q = %.4g',j,charges.N(j),charges.q(j));
    % 标出起点、首次达到的整数圈和终点
    marks = 1;
    for k = 1:abs(charges.N(j))-1
        marks(end+1) = find(sign(charges.N(j))*p.turns >= k-1e-9,1); %#ok<AGROW>
    end
    plot(chart,p.t_rad/(2*pi),p.turns,'Color',colors(j,:),'LineWidth',1.1, ...
        'Marker','o','MarkerIndices',[marks height(p)],'MarkerSize',3, ...
        'MarkerFaceColor',colors(j,:),'DisplayName',label);
end
xlim(chart,[-0.035 1.035]); xticks(chart,[0 0.5 1]);
allPaths = vertcat(paths{valid});
limits = [min(allPaths.turns) max(allPaths.turns)];
pad = max(0.05*diff(limits),0.05);
ylim(chart,limits+[-pad pad]);
if diff(limits)>=0.9 && diff(limits)<=6
    tickStep = 1;
    if diff(limits)<1.5, tickStep = 0.5; end
    first = ceil((limits(1)-pad)/tickStep);
    last = floor((limits(2)+pad)/tickStep);
    yticks(chart,(first:last)*tickStep);
end
xlabel(chart,'t / (2\pi)');
ylabel(chart,'N(t)');
grid(chart,'on');
if numel(valid)>2
    legend(chart,'Location','best','Box','off','FontSize',fs);
end
if isempty(outDir)
    followPath(ax,chart,paths(valid),colors(valid,:));
else
    savePanel(chart,outDir,'Winding',L,saveSVG);
end
end

function followPath(ax,chart,paths,colors)
% 预览时在右图移动鼠标，同步标记球面和曲线上的原始采样点
ball = gobjects(numel(paths),1);
mark = gobjects(numel(paths),1);
for j = 1:numel(paths)
    style = {'MarkerSize',7,'MarkerFaceColor',colors(j,:),'MarkerEdgeColor','k', ...
        'LineWidth',0.85,'HandleVisibility','off','HitTest','off'};
    ball(j) = plot3(ax,NaN,NaN,NaN,'o',style{:});
    mark(j) = plot(chart,NaN,NaN,'o',style{:});
end
fig = ancestor(chart,'figure');
fig.WindowButtonMotionFcn = @movePoint;

    function movePoint(~,~)
        if ~isgraphics(chart) || ~isgraphics(ax), return; end
        point = chart.CurrentPoint(1,1:2);
        if point(1)<0 || point(1)>1 || point(2)<chart.YLim(1) || point(2)>chart.YLim(2)
            set([ball;mark],'Visible','off');
            return
        end
        for k = 1:numel(paths)
            p = paths{k};
            [~,i] = min(abs(p.t_rad/(2*pi)-point(1)));
            set(ball(k),'XData',p.s1(i),'YData',p.s2(i),'ZData',p.s3(i),'Visible','on');
            set(mark(k),'XData',p.t_rad(i)/(2*pi),'YData',p.turns(i),'Visible','on');
        end
    end
end

function drawAxis(ax,e,label,fs)
% 按投影后的球半径计长度，保证三个箭头都伸出球面
normal = campos(ax)-camtarget(ax);
normal = normal/norm(normal);
across = cross(normal,e);
scale = norm(across);
if scale < 1e-6, return; end             % 沿轴观察时，该轴投影为一点
u = e/scale;                              % 沿轴方向
v = across/scale;                         % 箭头横向

% 燕尾箭头的四个顶点依次为尖端、左翼、凹口和右翼
tip = 1.25*u;
back = tip - 0.16*u;
notch = tip - 0.095*u;
head = [tip; back+0.056*v; notch; back-0.056*v];
shaft = [-1.15*u; 0 0 0; notch];     % 从负端穿过球心，接到燕尾凹口
plot3(ax,shaft(:,1),shaft(:,2),shaft(:,3),'Color',[0.18 0.18 0.18], ...
    'LineWidth',0.45,'Clipping','off');
patch(ax,'Vertices',head,'Faces',[1 2 3; 1 3 4],'FaceColor','k', ...
    'FaceLighting','none','EdgeColor','none','Clipping','off');
pos = 1.49*u;
text(ax,pos(1),pos(2),pos(3),label,'FontName','Arial','FontSize',fs, ...
    'HorizontalAlignment','center','VerticalAlignment','middle');
end

function drawLoop(ax,P,color,onSphere)
weight = ax.FontSize/8;
plot3(ax,P(:,1),P(:,2),P(:,3),'-o','MarkerIndices',1,'MarkerSize',2.8*weight, ...
    'Color',color,'MarkerFaceColor',color,'LineWidth',0.95*weight);
i = round(size(P,1)/6);
d = P(i+1,:)-P(i-1,:);
r = 0.065*max(max(P)-min(P));
n = [0 0 1];
if onSphere
    % 沿投影曲线画方向箭头，避免其在球边缘缩成细线
    n = campos(ax)-camtarget(ax);
    n = n/norm(n);
    d = d-dot(d,n)*n;
    r = min(0.12,1.5*r);
end
v = cross(n,d);
d = r*d/max(norm(d),eps);
v = 0.48*r*v/max(norm(v),eps);
tip = P(i,:)+[d; -d/2+v; -d/2-v];
patch(ax,'Vertices',tip,'Faces',[1 2 3],'FaceColor',color, ...
    'FaceLighting','none','EdgeColor','none');
end
