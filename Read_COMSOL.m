%% 1. 两张表用同一组 kx2、ky2 和复本征频率。导出顺序见「使用说明.md」
% 优先读取自己的数据。仅当默认目录中两张表都不存在时，才尝试随附示例。
nameF = ['f_Q_' tag '.txt'];
nameC = ['surface_' tag '.txt'];
if strcmp(dataDir,fullfile(folder,'data')) && ~isfile(fullfile(dataDir,nameF)) && ...
        ~isfile(fullfile(dataDir,nameC)) && isfile(fullfile(folder,'examples',nameF))
    dataDir = fullfile(folder,'examples');
end
fprintf('数据目录  %s\n',dataDir);
fileF = fullfile(dataDir,nameF);
fileC = fullfile(dataDir,nameC);
assert(isfile(fileF),'找不到频率表，请检查 tag 和 dataDir。预期文件为 %s',fileF);
assert(isfile(fileC),'找不到表面积分表，请检查 tag 和 dataDir。预期文件为 %s',fileC);
% readmatrix 保留第 3 列的虚部，用于核对两张表中的同一个复本征频率
dataF = readmatrix(fileF,'FileType','text','CommentStyle','%');
dataC = readmatrix(fileC,'FileType','text','CommentStyle','%');

assert(size(dataF,2)>=5,'f_Q 表需要 5 列，最后两列应为频率 (THz) 和 Q。');
assert(size(dataC,2)>=9,'surface 表需要 9 列，第 4 至 9 列是 x、y、z 分量的实部和虚部。');
assert(isequal(dataF(:,1:3),dataC(:,1:3)), ...
    '两张表的前三列未逐行对应。请按相同的扫描点和解顺序导出。');

%% 2. 自动识别网格。按 kx 排列，同一列内 ky 由小到大，保留各点原解序
kxnList = unique(real(dataF(:,1)));
kynList = unique(real(dataF(:,2)));
Nkx = length(kxnList);
Nky = length(kynList);
Nsol = size(dataF,1)/(Nkx*Nky);

[~,~,group] = unique(real(dataF(:,1:2)),'rows');
assert(Nkx>1 && Nky>1 && all(accumarray(group,1)==Nsol), ...
    '需要完整二维网格，每个坐标点的解数应相同。');
if isempty(bands), bands = 1:Nsol; end
bands = unique(bands(:).','stable');
assert(isscalar(mode) && ismember(mode,1:Nsol),'每点有 %d 个解，mode 应为其中一个序号。',Nsol);
assert(all(ismember(bands,1:Nsol)),'每点有 %d 个解，请修改 bands 或设为 []。',Nsol);
[~,order] = sort(group);
dataF = dataF(order,:);
dataC = dataC(order,:);

%% 3. 提取各能带频率及指定模式的 Q、复场
F = zeros(Nky,Nkx,Nsol);
for m = 1:Nsol
    F(:,:,m) = reshape(real(dataF(m:Nsol:end,4)),Nky,Nkx);  % THz
end
sol = mode:Nsol:size(dataF,1);
Q  = reshape(real(dataF(sol,5)),Nky,Nkx);
cx = reshape(dataC(sol,4)+1i*dataC(sol,5),Nky,Nkx);
cy = reshape(dataC(sol,6)+1i*dataC(sol,7),Nky,Nkx);
cz = reshape(dataC(sol,8)+1i*dataC(sol,9),Nky,Nkx);

%% 4. 只有第一象限模板才执行镜像
if mirrorXY
    assert(kxnList(1)==0 && kynList(1)==0,'第一象限必须包含两条零轴。');
    kxnList = [-flip(kxnList(2:end)); kxnList];
    kynList = [-flip(kynList(2:end)); kynList];
    ix = [Nkx:-1:2 1:Nkx];
    iy = [Nky:-1:2 1:Nky];
    F = F(iy,ix,:);
    Q = Q(iy,ix);
    cx = cx(iy,ix);  cx(:,kxnList<0) = -cx(:,kxnList<0);
    cy = cy(iy,ix);  cy(kynList<0,:) = -cy(kynList<0,:);
    cz = cz(iy,ix);
end
[X,Y] = meshgrid(kxnList,kynList);     % X 对应列，Y 对应行
f = F(:,:,mode);
q = Q;
q(q<=0 | ~isfinite(q)) = NaN;
q = log10(q);

%% 5. 将三个复场分量投影到出射波的局部 TE、TM 方向
assert(a>0 && n1>0 && ismember(side,[-1 1]),'请核对 a（米）、n1（正折射率）和 side（+1 或 -1）。');
G = 2*pi/a;
kx = G*X;
ky = G*Y;
kk = 2*pi*n1*f*1e12/299792458;         % THz 转 Hz
kp = hypot(kx,ky);
kz = side*sqrt(max(kk.^2-kp.^2,0));
phi = atan2(ky,kx);
phi(kp==0) = 0;
bTE = -sin(phi).*cx + cos(phi).*cy;
bTM = -(kz./kk).*(cos(phi).*cx+sin(phi).*cy) + (kp./kk).*cz;

%% 6. 转回图中的固定坐标轴。原表已对 E 取共轭
Ex = -sin(phi).*bTE - side*cos(phi).*bTM;
Ey =  cos(phi).*bTE - side*sin(phi).*bTM;
S0 = abs(Ex).^2 + abs(Ey).^2;
S0(kp>=kk | ~isfinite(S0)) = NaN;      % 光锥外不画偏振
S0(S0<=1e-12*max(S0(:))) = NaN;        % 屏蔽近零辐射，避免除以零

% 归一化 Stokes。e^(-iωt)、+z 出射时，(1,-i) 为右旋，S3 = I_R - I_L
s1 = (abs(Ex).^2-abs(Ey).^2)./S0;
s2 = 2*real(conj(Ex).*Ey)./S0;
s3 = -2*side*imag(conj(Ex).*Ey)./S0;
theta2 = atan2(s2,s1)/2;               % 长轴相对 +x 的夹角
ellip = s3./(1+hypot(s1,s2));          % 带旋向的短长轴比

%% 7. 面图和椭圆共用范围。最外点有椭圆时，向外多留半格
assert(step>=1 && mod(step,1)==0 && step<min(size(X)),'请检查椭圆取点间隔 step。');
ix = sampleIndex(size(X,2),step);
iy = sampleIndex(size(Y,1),step);
dx = min(diff(kxnList));
dy = min(diff(kynList));
xRange = [min(kxnList) max(kxnList)];
yRange = [min(kynList) max(kynList)];
if ix(1)==1 || ix(end)==size(X,2), xRange = xRange + [-dx dx]/2; end
if iy(1)==1 || iy(end)==size(Y,1), yRange = yRange + [-dy dy]/2; end

fprintf('%s   原始网格 %d × %d    绘图网格 %d × %d    共 %d 个解，选第 %d 个\n', ...
    tag,Nkx,Nky,size(X,2),size(X,1),Nsol,mode);
plotSettings                         % 允许随后直接运行单个绘图节
if savePlots
    fprintf('输出文件夹  %s\n',outDir);
else
    fprintf('预览模式。导出时请将 savePlots 设为 true。\n');
end

function idx = sampleIndex(n,d)
mid = ceil(n/2);
idx = [fliplr(mid:-d:1),mid+d:d:n];
if isscalar(idx), idx = [1 n]; end
end
