function varargout = safe_normcdf(varargin)
% SAFE_NORMCDF 安全的正态累积分布函数
% 处理Dynare生成的硬编码normcdf调用，避免数值溢出

% 解析输入参数
if nargin == 1
    % normcdf(x)格式
    x = varargin{1};
    mu = 0;
    sigma = 1;
elseif nargin == 3
    % normcdf(x, mu, sigma)格式  
    x = varargin{1};
    mu = varargin{2};
    sigma = varargin{3};
else
    error('safe_normcdf: 不支持的参数数量');
end

% 标准化输入
z = (x - mu) / sigma;

% 设置数值安全边界
z_lower_bound = -38;  % 大幅扩展安全边界
z_upper_bound = 38;   % 大幅扩展安全边界

% 处理极端值
if z <= z_lower_bound
    y = 0;
elseif z >= z_upper_bound
    y = 1;
else
    % 使用MATLAB内置的normcdf函数
    y = normcdf(z);
end

varargout{1} = y;
end