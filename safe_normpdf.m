function y = safe_normpdf(x)
% SAFE_NORMPDF 安全的正态概率密度函数
% 避免数值溢出问题，处理极端值

% 设置数值安全边界
x_lower_bound = -6;  % 低于此值近似为0
x_upper_bound = 6;   % 高于此值近似为0

% 处理极端值
if x <= x_lower_bound || x >= x_upper_bound
    y = 0;
else
    % 使用MATLAB内置的normpdf函数
    y = normpdf(x);
end
end
