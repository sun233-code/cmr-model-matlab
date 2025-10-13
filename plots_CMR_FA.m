%% CMR金融加速器模型绘图函数 - 修正版本
% 只生成用户选择的冲击类型的图表

function plots_CMR_FA()
    % CMR金融加速器模型绘图函数 - 修正版本
    
    % 关闭之前生成的CMR金融加速器模型图表窗口，避免窗口叠加
    allFigHandles = findobj('Type', 'figure');
    for i = 1:length(allFigHandles)
        figName = allFigHandles(i).Name;
        if contains(figName, 'CMR金融加速器模型') && ~strcmp(figName, 'CMR金融加速器模型预测系统')
            close(allFigHandles(i));
        end
    end
    
    fprintf('=== 金融加速器模型诊断信息 ===\n');
    
    % 首先尝试从Dynare结果文件中加载IRF数据
    irfs = load_irf_from_results_file();
    
    if ~isempty(irfs)
        fprintf('脉冲响应数据已从文件加载\n');
        fprintf('错误类型: 无\n');
        fprintf('错误信息: Dynare计算成功 - 已生成脉冲响应数据\n');
        
        % 设置基本参数
        tt = 20;  % 脉冲响应周期数
        
        % 只生成用户选择的冲击类型的图表
        create_selected_shock_chart(irfs, tt);
        
        fprintf('金融加速器模型分析完成！\n');
        
    % 其次检查内存中的oo_.irfs
    elseif exist('oo_', 'var') && isfield(oo_, 'irfs')
        fprintf('脉冲响应数据已生成\n');
        fprintf('错误类型: 无\n');
        fprintf('错误信息: Dynare计算成功 - 已生成脉冲响应数据\n');
        
        % 设置基本参数
        tt = 20;  % 脉冲响应周期数
        
        % 只生成用户选择的冲击类型的图表
        create_selected_shock_chart(oo_.irfs, tt);
        
        fprintf('金融加速器模型分析完成！\n');
        
    else
        fprintf('错误类型: 数据缺失\n');
        fprintf('错误信息: Dynare计算失败 - 未生成脉冲响应数据\n');
        fprintf('请检查模型参数和稳态计算\n');
    end
    
end

% 从结果文件加载IRF数据
function irfs = load_irf_from_results_file()
    % 尝试从Dynare生成的结果文件中加载IRF数据
    
    irfs = [];
    
    % 主要结果文件路径（使用绝对路径，与FA模型GUI一致）
    modelDir = '/Users/zuofei/Documents/MATLAB/CMR_Model';
    result_file = fullfile(modelDir, 'CMR_FA_64_fixed', 'Output', 'CMR_FA_64_fixed_results.mat');
    
    if exist(result_file, 'file')
        try
            fprintf('加载结果文件: %s', result_file);
            loaded_data = load(result_file);
            
            % 检查是否包含oo_结构体
            if isfield(loaded_data, 'oo_')
                oo_data = loaded_data.oo_;
                
                % 直接访问irfs字段
                if isfield(oo_data, 'irfs')
                    irfs_struct = oo_data.irfs;
                    
                    % 解包IRF数据 - 处理嵌套结构
                    irfs = struct();
                    irf_fields = fieldnames(irfs_struct);
                    
                    fprintf('成功加载IRF数据，包含 %d 个变量', length(irf_fields));
                    
                    % 解包每个IRF变量
                    for i = 1:length(irf_fields)
                        field_name = irf_fields{i};
                        field_data = irfs_struct.(field_name);
                        
                        % 如果数据是1x1数组，提取实际数据
                        if isequal(size(field_data), [1, 1])
                            % 尝试提取内部数据
                            if isnumeric(field_data)
                                irfs.(field_name) = field_data(:);  % 转换为列向量
                            else
                                irfs.(field_name) = field_data;
                            end
                        else
                            irfs.(field_name) = field_data;
                        end
                    end
                    
                    % 显示可用的IRF变量
                    fprintf('可用的IRF变量: %s', strjoin(irf_fields(1:min(5, length(irf_fields))),','));
                    if length(irf_fields) > 5
                        fprintf('... 还有 %d 个变量', length(irf_fields) - 5);
                    end
                    
                    return;
                else
                    fprintf('oo_结构体中未找到irfs字段');
                end
            else
                fprintf('文件中未找到oo_结构体');
            end
            
        catch ME
            fprintf('加载文件失败: %s', ME.message);
        end
    else
        fprintf('结果文件不存在: %s', result_file);
    end
    
    % 如果主要文件失败，尝试其他路径
    alternative_files = {
        fullfile(modelDir, 'CMR_FA_64_fixed_results.mat'),
        fullfile(modelDir, 'Output', 'CMR_FA_64_fixed_results.mat'),
        fullfile(modelDir, 'CMR_FA_64_fixed_results.mat')
    };
    
    for i = 1:length(alternative_files)
        file_path = alternative_files{i};
        if exist(file_path, 'file')
            try
                fprintf('尝试替代文件: %s', file_path);
                loaded_data = load(file_path);
                
                if isfield(loaded_data, 'oo_') && isfield(loaded_data.oo_, 'irfs')
                    irfs_struct = loaded_data.oo_.irfs;
                    
                    % 解包IRF数据
                    irfs = struct();
                    irf_fields = fieldnames(irfs_struct);
                    
                    for i = 1:length(irf_fields)
                        field_name = irf_fields{i};
                        field_data = irfs_struct.(field_name);
                        
                        if isequal(size(field_data), [1, 1])
                            irfs.(field_name) = field_data(:);
                        else
                            irfs.(field_name) = field_data;
                        end
                    end
                    
                    fprintf('从替代文件成功加载IRF数据');
                    return;
                end
            catch ME
                fprintf('加载替代文件失败: %s', ME.message);
            end
        end
    end
    
    if isempty(irfs)
        fprintf('未找到可用的IRF数据文件');
    end
end

% 只生成用户选择的冲击类型的图表
function create_selected_shock_chart(irfs, tt)
    % 只生成用户选择的冲击类型的图表
    
    try
        % 检查IRF数据的有效性
        if isempty(irfs)
            fprintf('IRF数据为空，无法生成图表\n');
            return;
        end
        
        % 获取可用的IRF变量
        if isstruct(irfs)
            irf_fields = fieldnames(irfs);
            fprintf('开始生成图表，可用IRF变量数量: %d\n', length(irf_fields));
        else
            fprintf('IRF数据格式不支持\n');
            return;
        end
        
        % 获取GUI选择的冲击类型
        shock_type = get_gui_selected_shock();
        shock_name = get_shock_name(shock_type);
        
        % 检查该冲击类型是否有数据
        test_var = ['YU_', shock_type];
        if ~isfield(irfs, test_var)
            fprintf('冲击类型 %s 无可用数据，跳过\n', shock_name);
            return;
        end
        
        % 创建该冲击类型的图表
        figure('color','w', 'Name', sprintf('CMR金融加速器模型 - %s响应分析', shock_name), 'NumberTitle', 'off', 'Position', [100, 100, 1200, 800]);
        
        % 添加总标题
        sgtitle(sprintf('CMR金融加速器模型 - %s (20季度脉冲响应)', shock_name), 'FontSize', 14, 'FontWeight', 'bold', 'Color', 'blue');
        
        % 添加模型说明
        annotation('textbox', [0.02, 0.98, 0.96, 0.02], 'String', sprintf('模型: Christiano-Motto-Rostagno (2010) 金融加速器模型 | 冲击类型: %s | 数据: 偏离稳态百分比变化', shock_name), 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', 'FontSize', 9, 'EdgeColor', 'none', 'BackgroundColor', [0.9, 0.9, 0.9]);
        
        % 检查并绘制每个变量
        plot_count = 0;
        
        % 关键经济变量列表 - 根据冲击类型调整描述
        key_vars = get_key_vars_with_shock_context(shock_name);
        
        for var_idx = 1:size(key_vars, 1)
            var_base = key_vars{var_idx, 1};
            var_name = key_vars{var_idx, 2};
            var_desc = key_vars{var_idx, 3};
            var_color = key_vars{var_idx, 4};
            
            var_full = [var_base, '_', shock_type];
            
            if isfield(irfs, var_full)
                plot_count = plot_count + 1;
                subplot(3,2,plot_count)
                irf_data = irfs.(var_full);
                
                % 确保数据是向量格式
                if size(irf_data, 1) == 1 && size(irf_data, 2) > 1
                    irf_data = irf_data';  % 转置为列向量
                end
                
                % 根据变量类型调整显示比例
                if strcmp(var_base, 'ReXU')
                    % 利率变量转换为年化基点（经济学标准转换）
                    temp_data = irf_data(1:min(tt, length(irf_data)));
                    data = ((1 + temp_data).^4 - 1) * 10000;
                    ylabel_text = '基点变化 (年化)';
                else
                    % 其他变量转换为百分比偏离稳态
                    data = irf_data(1:min(tt, length(irf_data)))*100;
                    ylabel_text = '偏离稳态 (%)';
                end
                
                % 调试信息：显示提取的数据
                fprintf('Plot提取 %s_%s: 长度=%d, 前5个值: [', var_base, shock_type, length(data));
                fprintf('%.4f ', data(1:min(5, length(data))));
                fprintf(']\n');
                
                plot(1:min(tt, length(irf_data)), data, 'Color', var_color, 'LineWidth', 2);
                hold on; plot(1:tt, zeros(size(1:tt)), 'k--', 'LineWidth', 1);
                title(var_name, 'FontSize', 12, 'FontWeight', 'bold');
                ylabel(ylabel_text, 'FontSize', 10);
                xlabel('时间 (季度)', 'FontSize', 10);
                grid on;
                
                % 添加经济学标注
                text(0.05, 0.95, shock_name, 'Units', 'normalized', 'FontSize', 9, 'Color', var_color, 'FontWeight', 'bold');
                text(0.05, 0.85, var_desc, 'Units', 'normalized', 'FontSize', 8, 'Color', 'black');
            end
        end
        
        % 如果任何变量缺失，显示空白图表
        if plot_count == 0
            for i = 1:6
                subplot(3,2,i)
                text(0.5, 0.5, sprintf('无%s数据', shock_name), 'HorizontalAlignment', 'center', 'FontSize', 12);
                axis off;
            end
        end
        
        fprintf('生成%s响应图表，绘制了 %d 个变量\n', shock_name, plot_count);
        
    catch ME
        fprintf('图表生成失败: %s\n', ME.message);
        fprintf('请查看Dynare自动生成的图表\n');
    end
end

% 获取GUI选择的冲击类型
function shock_type = get_gui_selected_shock()
    % 检查基础工作空间中是否有冲击信息
    try
        shockVarValue = evalin('base', 'shockVarName');
        shock_type = shockVarValue;
        fprintf('使用GUI选择的冲击类型: %s\n', shock_type);
        return;
    catch
        % 如果基础工作空间中没有，检查当前工作空间
        if exist('shockVarName', 'var')
            shock_type = shockVarName;
            fprintf('使用GUI选择的冲击类型: %s\n', shock_type);
            return;
        end
    end
    
    % 如果没有GUI信息，使用默认值
    shock_type = 'e_xpU';
    fprintf('使用默认冲击类型: %s\n', shock_type);
end

% 获取冲击类型名称
function shock_name = get_shock_name(shock_type)
    switch shock_type
        case 'e_xpU'
            shock_name = '货币政策冲击';
        case 'e_gammaU'
            shock_name = '金融财富冲击';
        case 'e_epsilU'
            shock_name = '技术冲击';
        case 'e_zetaiU'
            shock_name = '投资效率冲击';
        otherwise
            shock_name = '未知冲击';
    end
end

% 根据冲击类型获取变量描述
function key_vars = get_key_vars_with_shock_context(shock_name)
    % 根据冲击类型调整变量描述
    switch shock_name
        case '货币政策冲击'
            key_vars = {
                'YU', '实际GDP', '产出对利率冲击的响应', 'blue';
                'iU', '投资支出', '投资对融资成本变化的响应', 'red';
                'ReXU', '名义利率', '泰勒规则下的利率调整路径', 'green';
                'nU', '企业净资产', '企业净资产对利率冲击的响应', 'magenta';
                'btotU', '银行总贷款', '银行信贷供给对利率冲击的调整', 'cyan';
                'piU', '通货膨胀率', '通胀对利率冲击的调整过程', 'black'
            };
        case '金融财富冲击'
            key_vars = {
                'YU', '实际GDP', '产出对财富冲击的响应', 'blue';
                'iU', '投资支出', '投资对财富变化的响应', 'red';
                'ReXU', '名义利率', '利率对财富冲击的调整', 'green';
                'nU', '企业净资产', '企业净资产对财富冲击的响应', 'magenta';
                'btotU', '银行总贷款', '银行信贷对财富冲击的调整', 'cyan';
                'piU', '通货膨胀率', '通胀对财富冲击的调整过程', 'black'
            };
        case '技术冲击'
            key_vars = {
                'YU', '实际GDP', '产出对技术冲击的响应', 'blue';
                'iU', '投资支出', '投资对生产率变化的响应', 'red';
                'ReXU', '名义利率', '利率对技术冲击的调整', 'green';
                'nU', '企业净资产', '企业净资产对技术冲击的响应', 'magenta';
                'btotU', '银行总贷款', '银行信贷对技术冲击的调整', 'cyan';
                'piU', '通货膨胀率', '通胀对技术冲击的调整过程', 'black'
            };
        case '投资效率冲击'
            key_vars = {
                'YU', '实际GDP', '产出对投资效率冲击的响应', 'blue';
                'iU', '投资支出', '投资对效率变化的响应', 'red';
                'ReXU', '名义利率', '利率对投资效率冲击的调整', 'green';
                'nU', '企业净资产', '企业净资产对效率冲击的响应', 'magenta';
                'btotU', '银行总贷款', '银行信贷对效率冲击的调整', 'cyan';
                'piU', '通货膨胀率', '通胀对效率冲击的调整过程', 'black'
            };
        otherwise
            % 默认描述
            key_vars = {
                'YU', '实际GDP', '产出对冲击的响应', 'blue';
                'iU', '投资支出', '投资对冲击的响应', 'red';
                'ReXU', '名义利率', '利率对冲击的调整', 'green';
                'nU', '企业净资产', '企业净资产对冲击的响应', 'magenta';
                'btotU', '银行总贷款', '银行信贷对冲击的调整', 'cyan';
                'piU', '通货膨胀率', '通胀对冲击的调整过程', 'black'
            };
    end
end