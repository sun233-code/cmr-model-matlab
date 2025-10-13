%% CMR金融加速器模型预测系统启动脚本
% 运行交互式图形界面 - 专注于金融加速器效应

% 清空工作区
clear; clc; close all;

% 只在程序启动时清理旧文件，避免干扰当前运行
cleanupOldFolders();

% 添加必要路径
addpath('/Applications/Dynare/6.4-arm64/matlab');
addpath('/Users/zuofei/Documents/MATLAB/CMR_Model');

% 检查必要文件是否存在
if ~exist('/Users/zuofei/Documents/MATLAB/CMR_Model/CMR_FA_64_fixed.mod', 'file')
    error('找不到CMR金融加速器模型文件！请确保CMR_FA_64_fixed.mod在正确位置');
end

if ~exist('/Users/zuofei/Documents/MATLAB/CMR_Model/ss_CMR_FA_US.mat', 'file')
    error('找不到金融加速器稳态数据文件！请确保ss_CMR_FA_US.mat在正确位置');
end

fprintf('=== CMR金融加速器模型预测系统 ===\n');
fprintf('模型文件: %s\n', '/Users/zuofei/Documents/MATLAB/CMR_Model/CMR_FA_64_fixed.mod');
fprintf('数据文件: %s\n', '/Users/zuofei/Documents/MATLAB/CMR_Model/ss_CMR_FA_US.mat');
fprintf('\n启动金融加速器图形界面...\n');

% 启动交互界面
fprintf('金融加速器系统已启动！\n');
fprintf('请在图形界面中选择冲击类型和强度，然后点击"运行金融预测"\n');
fprintf('特别注意观察金融加速器效应对经济波动的放大作用\n');
fprintf('关闭GUI窗口后程序将自动清理临时文件\n\n');

% 启动GUI并等待其关闭
fig = CMR_FA_Forecast_System();
waitfor(fig);

% GUI关闭后清理临时文件
fprintf('GUI已关闭，清理临时文件...\n');
cleanupOldFolders();
fprintf('清理完成\n');

%% 清理旧临时文件夹函数
function cleanupOldFolders()
    % 删除旧的Dynare临时文件夹
    tempFolders = {'CMR_FA_forecast_temp', 'CMR_FA_64_fixed', '+CMR_FA_64_fixed'};
    
    for i = 1:length(tempFolders)
        folderPath = fullfile(pwd, tempFolders{i});
        if exist(folderPath, 'dir')
            fprintf('删除旧临时文件夹: %s\n', folderPath);
            rmdir(folderPath, 's');
        end
    end
    
    % 删除临时mod文件
    tempFiles = {'CMR_FA_forecast_temp.mod', 'CMR_FA_forecast_temp.log'};
    for i = 1:length(tempFiles)
        filePath = fullfile(pwd, tempFiles{i});
        if exist(filePath, 'file')
            fprintf('删除临时文件: %s\n', filePath);
            delete(filePath);
        end
    end
    
    fprintf('清理完成！\n');
end