function [charges,paths] = traceLoops(X,Y,s1,s2,s3,loops,loopPath,charge,outDir)
% 只插值 Stokes 分量，避免不同本征解的任意相位影响闭路积分
t = linspace(0,2*pi,361).';
q = nan(size(loops,1),1);
N = nan(size(q));
paths = cell(size(q));
spacing = max(median(diff(X(1,:))),median(diff(Y(:,1))));

for j = 1:size(loops,1)
    z = loopPath(t,loops(j,1),loops(j,2),loops(j,3));
    z = z(:);
    if abs(z(end)-z(1))>1e-10 || numel(z)~=numel(t) || sum(abs(diff(z)))<8*spacing
        warning('回路 %d 未闭合或原始网格采样不足。',j); continue
    end
    z(end) = z(1);
    x = real(z); y = imag(z);
    S1 = interp2(X,Y,s1,x,y,'linear',NaN);
    S2 = interp2(X,Y,s2,x,y,'linear',NaN);
    S3 = interp2(X,Y,s3,x,y,'linear',NaN);
    rho = sqrt(S1.^2 + S2.^2 + S3.^2);
    if any(~isfinite(rho) | rho<1e-8)
        warning('回路 %d 超出数据范围或经过偏振未定义的点。',j); continue
    end

    % 将插值后的向量归一到单位球，保留归一前的长度 rho 供核查
    S1 = S1./rho; S2 = S2./rho; S3 = S3./rho;

    % 逐段累加相位。即使球面轨迹重合，也保留每次绕行
    zeta = S1 + 1i*S2;
    dphi = angle(conj(zeta(1:end-1)).*zeta(2:end));
    turns = [0; cumsum(dphi)]/(2*pi);
    if min(abs(zeta))<1e-5 || any(abs(dphi)>0.8*pi)
        warning('第 %d 条回路靠近圆偏振极点或相位跳变过大，无法可靠计圈。',j);
        turns(:) = NaN;
    else
        N(j) = round(turns(end));      % 闭合回路的绕数为整数，去除浮点尾差
        if N(j)==0, N(j)=0; end          % 负的浮点尾差也显示成 0
    end
    if isempty(charge)
        q(j) = N(j)/2;
    else
        q(j) = charge(x,y,S1,S2,S3);
    end

    paths{j} = table(t,x,y,S1,S2,S3,rho,turns,'VariableNames', ...
        {'t_rad','kx','ky','s1','s2','s3','norm_before_projection','turns'});
    if ~isempty(outDir)
        writetable(paths{j},fullfile(outDir,sprintf('Path_%02d.csv',j)));
    end
end
charges = array2table([loops q N],'VariableNames',{'kx0','ky0','radius','q','N'});
disp(charges);
if ~isempty(outDir)
    writetable(charges,fullfile(outDir,'Charge.csv'));
end
end
