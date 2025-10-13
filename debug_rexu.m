% 调试ReXU数据
modelDir = '/Users/zuofei/Documents/MATLAB/CMR_Model';
irfPath = fullfile(modelDir, 'CMR_FA_64_fixed', 'Output', 'CMR_FA_64_fixed_results.mat');
loaded_data = load(irfPath);
oo_ = loaded_data.oo_;

% 获取ReXU原始数据
rexu_raw = oo_.irfs.ReXU_e_xpU(1:5);
fprintf('ReXU原始数据前5个值: [%.6f %.6f %.6f %.6f %.6f]\n', rexu_raw(1:5));

% 测试简单转换
simple = rexu_raw * 10000;
fprintf('简单转换: [%.4f %.4f %.4f %.4f %.4f]\n', simple(1:5));

% 测试年化转换
yearly = ((1+rexu_raw).^4-1)*10000;
fprintf('年化转换: [%.4f %.4f %.4f %.4f %.4f]\n', yearly(1:5));

fprintf('调试完成\n');