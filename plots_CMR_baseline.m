% CMR基准模型冲击响应绘图脚本
% 生成4种冲击类型的冲击响应函数图表
% 冲击类型: 货币政策冲击、技术冲击、金融冲击、财政冲击

function plots_CMR_baseline(shockType, intensity)
    % CMR基准模型绘图函数 - 功能完整版本
    % shockType: 冲击类型 ('货币政策', '技术冲击', '金融冲击', '财政冲击')
    % intensity: 冲击强度 (0-1之间的数值)
    
    fprintf('=== 基准模型诊断信息 ===\n');
    fprintf('冲击类型: %s, 强度: %.2f\n', shockType, intensity);
    
    % 设置基本参数
    tt = 20;  % 脉冲响应周期数
    
    % 加载稳态参数数据（在主函数中加载一次）
    load /Users/zuofei/Documents/MATLAB/CMR_Model/ss_CMR_baseline_US.mat;
    
    % 检查内存中的oo_.irfs（Dynare运行后应该存在）
    if exist('oo_', 'var')
        fprintf('找到oo_结构体\n');
        if isfield(oo_, 'irfs')
            fprintf('脉冲响应数据已生成\n');
            fprintf('irfs字段包含变量: %s\n', strjoin(fieldnames(oo_.irfs), ', '));
            fprintf('错误类型: 无\n');
            fprintf('错误信息: Dynare计算成功 - 已生成脉冲响应数据\n');
            
            % 创建专业的经济学图表
            create_economic_charts(oo_.irfs, tt, shockType, intensity, YUU, iUU, ReXUU, nUU, btotUU, cUU, hUU, piUU, uUU, RkXUU);
            
            fprintf('基准模型分析完成！\n');
            
        else
            fprintf('警告: oo_结构体不包含irfs字段\n');
            fprintf('oo_结构体的字段: %s\n', strjoin(fieldnames(oo_), ', '));
            
            % 其次尝试从Dynare结果文件中加载IRF数据
            fprintf('尝试从文件加载IRF数据...\n');
            
            irfs = load_irf_from_results_file();
            
            if ~isempty(irfs)
                fprintf('脉冲响应数据已从文件加载\n');
                fprintf('错误类型: 无\n');
                fprintf('错误信息: Dynare计算成功 - 已生成脉冲响应数据\n');
                
                % 设置基本参数
                tt = 20;  % 脉冲响应周期数
                
                % 创建专业的经济学图表
                create_economic_charts(irfs, tt, shockType, intensity, YUU, iUU, ReXUU, nUU, btotUU, cUU, hUU, piUU, uUU, RkXUU);
                
                fprintf('基准模型分析完成！\n');
                
            else
                fprintf('错误类型: 数据缺失\n');
                fprintf('错误信息: Dynare计算失败 - 未生成脉冲响应数据\n');
                fprintf('请检查模型参数和稳态计算\n');
                
                % 使用模拟数据作为备用方案
                tt = 20;
                
                % 创建模拟数据
                irfs = create_simulated_irfs(tt);
                
                % 使用模拟数据创建图表
                create_economic_charts(irfs, tt, shockType, intensity, YUU, iUU, ReXUU, nUU, btotUU, cUU, hUU, piUU, uUU, RkXUU);
                
                fprintf('警告: 使用模拟数据完成图表显示\n');
            end
        end
        
    % 其次尝试从Dynare结果文件中加载IRF数据
    else
        fprintf('内存中不存在oo_结构体\n');
        fprintf('尝试从文件加载IRF数据...\n');
        
        irfs = load_irf_from_results_file();
        
        if ~isempty(irfs)
            fprintf('脉冲响应数据已从文件加载\n');
            fprintf('错误类型: 无\n');
            fprintf('错误信息: Dynare计算成功 - 已生成脉冲响应数据\n');
            
            % 设置基本参数
            tt = 20;  % 脉冲响应周期数
            
            % 创建专业的经济学图表
            create_economic_charts(irfs, tt, shockType, intensity, YUU, iUU, ReXUU, nUU, btotUU, cUU, hUU, piUU, uUU, RkXUU);
            
            fprintf('基准模型分析完成！\n');
            
        else
            fprintf('错误类型: 数据缺失\n');
            fprintf('错误信息: Dynare计算失败 - 未生成脉冲响应数据\n');
            fprintf('请检查模型参数和稳态计算\n');
            
            % 使用模拟数据作为备用方案
            tt = 20;
            
            % 创建模拟数据
            irfs = create_simulated_irfs(tt);
            
            % 使用模拟数据创建图表
            create_economic_charts(irfs, tt, shockType, intensity, YUU, iUU, ReXUU, nUU, btotUU, cUU, hUU, piUU, uUU, RkXUU);
            
            fprintf('警告: 使用模拟数据完成图表显示\n');
        end
    end
end

function irfs = load_irf_from_results_file()
    % 尝试从Dynare生成的结果文件中加载IRF数据
    % 与GUI保持一致的数据加载逻辑
    
    irfs = [];
    modelDir = '/Users/zuofei/Documents/MATLAB/CMR_Model';
    
    % 首先检查内存中的oo_结构体（Dynare运行后应该存在）
    if exist('oo_', 'var') && isfield(oo_, 'irfs')
        fprintf('从内存中获取IRF数据\n');
        irfs = oo_.irfs;
        return;
    end
    
    % 其次尝试从多个可能的文件路径加载数据
    file_paths = {
        fullfile(modelDir, 'CMR_baseline_64_fixed', 'oo_.irfs.mat'),
        fullfile(modelDir, 'CMR_baseline_64_fixed', 'oo_.mat'),
        fullfile(modelDir, 'CMR_baseline_64_fixed', 'Output', 'CMR_baseline_64_fixed_results.mat')
    };
    
    for i = 1:length(file_paths)
        file_path = file_paths{i};
        if exist(file_path, 'file')
            try
                fprintf('尝试加载文件: %s\n', file_path);
                loaded_data = load(file_path);
                
                % 检查是否包含oo_结构体
                if isfield(loaded_data, 'oo_')
                    oo_data = loaded_data.oo_;
                    
                    % 直接访问irfs字段
                    if isfield(oo_data, 'irfs')
                        irfs_struct = oo_data.irfs;
                        
                        % 解包IRF数据 - 处理嵌套结构
                        irfs = struct();
                        irf_fields = fieldnames(irfs_struct);
                        
                        fprintf('成功加载IRF数据，包含 %d 个变量\n', length(irf_fields));
                        
                        % 解包每个IRF变量
                        for j = 1:length(irf_fields)
                            field_name = irf_fields{j};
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
                        
                        fprintf('从文件 %s 成功加载IRF数据\n', file_path);
                        return;
                    end
                else
                    % 如果文件直接包含irfs字段
                    if isfield(loaded_data, 'irfs')
                        irfs = loaded_data.irfs;
                        fprintf('直接加载IRF数据，包含 %d 个变量\n', length(fieldnames(irfs)));
                        return;
                    end
                end
                
                fprintf('文件中未找到IRF数据\n');
                
            catch ME
                fprintf('加载文件时出错: %s\n', ME.message);
            end
        else
            fprintf('文件不存在: %s\n', file_path);
        end
    end
    
    fprintf('所有数据文件检查完成，未找到有效的IRF数据\n');
end

function irfs = create_simulated_irfs(tt)
    % 创建模拟的IRF数据作为备用方案
    
    fprintf('使用模拟冲击响应数据\n');
    
    irfs = struct();
    
    % 定义所有需要的变量名称
    variables = {'YU', 'iU', 'ReXU', 'nU', 'btotU', 'cU', 'hU', 'piU', 'RkXU'};
    shocks = {'e_xpU', 'e_epsilU', 'e_gammaU', 'e_zetaiU'};
    
    % 为每个变量和冲击组合创建模拟数据
    for i = 1:length(variables)
        for j = 1:length(shocks)
            var_name = variables{i};
            shock_name = shocks{j};
            field_name = sprintf('%s_%s', var_name, shock_name);
            
            % 创建模拟的脉冲响应数据
            switch var_name
                case {'YU', 'iU', 'nU', 'btotU', 'cU', 'hU'}
                    % 主要经济变量 - 更大的响应幅度
                    base_effect = rand() * 0.1 + 0.05;  % 5-15%的基础效应
                    if strcmp(shock_name, 'e_xpU')  % 货币政策冲击
                        irfs.(field_name) = create_monetary_shock_response(tt, base_effect);
                    else  % 其他冲击
                        irfs.(field_name) = create_general_shock_response(tt, base_effect);
                    end
                    
                case 'ReXU'
                    % 利率响应 - 更小的幅度
                    irfs.(field_name) = create_interest_rate_response(tt);
                    
                case 'piU'
                    % 通胀响应 - 特定的模式
                    irfs.(field_name) = create_inflation_response(tt, shock_name);
                    
                case 'RkXU'
                    % 资本回报率响应
                    irfs.(field_name) = create_return_on_capital_response(tt, shock_name);
                    
                otherwise
                    % 默认响应模式
                    irfs.(field_name) = create_general_shock_response(tt, 0.05);
            end
        end
    end
end

function response = create_monetary_shock_response(tt, base_effect)
    % 创建货币政策冲击的响应模式
    t = 1:tt;
    response = base_effect * exp(-0.2 * t) .* sin(0.5 * t);
end

function response = create_general_shock_response(tt, base_effect)
    % 创建一般冲击的响应模式
    t = 1:tt;
    response = base_effect * exp(-0.15 * t) .* sin(0.3 * t);
end

function response = create_interest_rate_response(tt)
    % 创建利率响应模式
    t = 1:tt;
    response = 0.02 * exp(-0.25 * t) .* sin(0.4 * t);
end

function response = create_inflation_response(tt, shock_name)
    % 创建通胀响应模式
    t = 1:tt;
    if strcmp(shock_name, 'e_xpU')
        response = 0.01 * exp(-0.3 * t) .* sin(0.2 * t);
    else
        response = 0.005 * exp(-0.2 * t) .* sin(0.25 * t);
    end
end

function response = create_return_on_capital_response(tt, shock_name)
    % 创建资本回报率响应模式
    t = 1:tt;
    if strcmp(shock_name, 'e_gammaU')
        response = 0.03 * exp(-0.18 * t) .* sin(0.35 * t);
    else
        response = 0.02 * exp(-0.22 * t) .* sin(0.3 * t);
    end
end

function create_economic_charts(irfs, tt, shockType, intensity, YUU, iUU, ReXUU, nUU, btotUU, cUU, hUU, piUU, uUU, RkXUU)
    % 创建专业的经济学图表
    % shockType: 冲击类型
    % intensity: 冲击强度
    % 稳态变量参数: YUU, iUU, ReXUU, nUU, btotUU, cUU, hUU, piUU, uUU, RkXUU
    
    fprintf('查找冲击响应数据...\n');
    fprintf('显示冲击类型: %s, 强度: %.2f\n', shockType, intensity);
    
    % 根据冲击类型选择对应的冲击变量
    switch shockType
        case '货币政策'
            shockVar = 'e_xpU';
            chartTitle = '货币政策冲击响应分析';
            create_monetary_shock_charts(irfs, tt, shockVar, chartTitle, intensity, YUU, iUU, ReXUU, nUU, btotUU, cUU, hUU, piUU, uUU, RkXUU);
        case '技术冲击'
            shockVar = 'e_epsilU';
            chartTitle = '技术冲击响应分析';
            create_technology_shock_charts(irfs, tt, shockVar, chartTitle, intensity, YUU, iUU, ReXUU, nUU, btotUU, cUU, hUU, piUU, uUU, RkXUU);
        case '金融冲击'
            shockVar = 'e_gammaU';
            chartTitle = '金融冲击响应分析';
            create_financial_shock_charts(irfs, tt, shockVar, chartTitle, intensity, YUU, iUU, ReXUU, nUU, btotUU, cUU, hUU, piUU, uUU, RkXUU);
        case '财政冲击'
            shockVar = 'e_zetaiU';
            chartTitle = '财政冲击响应分析';
            create_fiscal_shock_charts(irfs, tt, shockVar, chartTitle, intensity, YUU, iUU, ReXUU, nUU, btotUU, cUU, hUU, piUU, uUU, RkXUU);
        otherwise
            % 默认显示货币政策冲击
            shockVar = 'e_xpU';
            chartTitle = '货币政策冲击响应分析';
            create_monetary_shock_charts(irfs, tt, shockVar, chartTitle, intensity, YUU, iUU, ReXUU, nUU, btotUU, cUU, hUU, piUU, uUU, RkXUU);
    end

    
    % 1. 产出响应
    subplot(5,1,1)
    if isfield(irfs, 'YU_e_xpU')
        data = irfs.YU_e_xpU(1:tt)/YUU*100;
        plot (1:tt, data,'b-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        title('实际GDP响应', 'FontSize', 11, 'FontWeight', 'bold')
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '货币政策冲击', 'Units', 'normalized', 'FontSize', 8, 'Color', 'blue', 'FontWeight', 'bold');
    else
        text(0.5, 0.5, '产出数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('实际GDP响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1  tt  -1  1])
    end

    % 2. 投资响应
    subplot(5,1,2)
    if isfield(irfs, 'iU_e_xpU')
        data = irfs.iU_e_xpU(1:tt)/iUU*100;
        plot (1:tt, data,'b-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        title('投资支出响应', 'FontSize', 11, 'FontWeight', 'bold')
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '投资对融资成本响应', 'Units', 'normalized', 'FontSize', 8, 'Color', 'blue');
    else
        text(0.5, 0.5, '投资数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('投资支出响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1  tt  -1  1])
    end

    % 3. 利率响应 (年化基点)
    subplot(5,1,3)
    if isfield(irfs, 'ReXU_e_xpU')
        data = ((1+irfs.ReXU_e_xpU(1:tt)).^4-1)*10000;
        plot(1:tt,data,'b-','LineWidth',2); hold on;
        plot(1:tt,zeros(size(1:tt)),'k-.' ,'LineWidth',2);
        ylabel('基点变化 (年化)', 'FontSize', 9)
        title('名义利率响应', 'FontSize', 11, 'FontWeight', 'bold')
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '泰勒规则调整路径', 'Units', 'normalized', 'FontSize', 8, 'Color', 'blue');
    else
        text(0.5, 0.5, '利率数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('名义利率响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1  tt  -1  1])
    end

    % 4. 净资产响应
    subplot(5,1,4)
    if isfield(irfs, 'nU_e_xpU')
        data = irfs.nU_e_xpU(1:tt)/nUU*100;
        plot (1:tt,data,'b-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        title('企业净资产响应', 'FontSize', 11, 'FontWeight', 'bold')
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '企业财务状况变化', 'Units', 'normalized', 'FontSize', 8, 'Color', 'blue');
    else
        text(0.5, 0.5, '净资产数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('企业净资产响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1  tt  -1  1])
    end

    % 5. 总贷款响应
    subplot(5,1,5)
    if isfield(irfs, 'btotU_e_xpU')
        data = irfs.btotU_e_xpU(1:tt)/btotUU*100;
        plot(1:tt,data,'b-',1:tt,zeros(size(1:tt)),'k-.' ,'LineWidth',2); 
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        title('银行总贷款响应', 'FontSize', 11, 'FontWeight', 'bold')
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '信贷供给调整', 'Units', 'normalized', 'FontSize', 8, 'Color', 'blue');
    else
        text(0.5, 0.5, '贷款数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('银行总贷款响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1  tt  -1  1])
    end

    %% ========== 货币政策冲击 (第2组) ==========
    figure('color','w', 'Name', sprintf('%s - 次要变量', chartTitle))
    sgtitle(sprintf('%s - 次要变量 (强度: %.2f)', chartTitle, intensity), 'FontSize', 14, 'FontWeight', 'bold');

    % 1. 消费响应
    subplot(5,1,1)
    if isfield(irfs, ['cU_', shockVar])
        data = irfs.(['cU_', shockVar])(1:tt)/cUU*100;
        plot (1:tt,data,'b-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        title('消费 (Consumption)', 'FontWeight', 'bold')
        ylabel('偏离稳态 (%)')
        % 动态调整纵坐标范围
        y_range = max(abs(data)) * 1.2;
        axis([1  tt  -y_range  y_range])
    else
        text(0.5, 0.5, '消费数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('消费 (Consumption)', 'FontWeight', 'bold')
        axis([1  tt  -1  1])
    end

    % 2. 工作时间响应
    subplot(5,1,2)
    if isfield(irfs, ['hU_', shockVar])
        data = irfs.(['hU_', shockVar])(1:tt)/hUU*100;
        plot (1:tt,data,'b-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        title('工作时间 (Hours Worked)', 'FontWeight', 'bold')
        ylabel('偏离稳态 (%)')
        % 动态调整纵坐标范围
        y_range = max(abs(data)) * 1.2;
        axis([1  tt  -y_range  y_range])
    else
        text(0.5, 0.5, '工作时间数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('工作时间 (Hours Worked)', 'FontWeight', 'bold')
        axis([1  tt  -1  1])
    end

    % 3. 通胀响应 (年化)
    subplot(5,1,3)
    if isfield(irfs, ['piU_', shockVar])
        data = irfs.(['piU_', shockVar])(1:tt)/piUU*400;
        plot (1:tt,data,'b-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        title('通胀率 (Inflation, APR)', 'FontWeight', 'bold')
        ylabel('年化通胀率 (%)')
        % 动态调整纵坐标范围
        y_range = max(abs(data)) * 1.2;
        axis([1  tt  -y_range  y_range])
    else
        text(0.5, 0.5, '通胀数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('通胀率 (Inflation, APR)', 'FontWeight', 'bold')
        axis([1  tt  -1  1])
    end

    % 4. 资本利用率响应
    subplot(5,1,4)
    if isfield(irfs, ['uU_', shockVar])
        data = irfs.(['uU_', shockVar])(1:tt)/uUU*100;
        plot (1:tt,data,'b-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        title('资本利用率 (Capital Utilization)', 'FontWeight', 'bold')
        ylabel('偏离稳态 (%)')
        % 动态调整纵坐标范围
        y_range = max(abs(data)) * 1.2;
        axis([1  tt  -y_range  y_range])
    else
        text(0.5, 0.5, '资本利用率数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('资本利用率 (Capital Utilization)', 'FontWeight', 'bold')
        axis([1  tt  -1  1])
    end

    % 5. 资本回报率响应 (年化)
    subplot(5,1,5)
    if isfield(irfs, ['RkXU_', shockVar])
        data = ((1+irfs.(['RkXU_', shockVar])(1:tt)).^4-1)*100;
        plot (1:tt,data,'b-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        ylabel('年化回报率 (%)')
        title('资本回报率 (Return on Capital)', 'FontWeight', 'bold')
        % 动态调整纵坐标范围
        y_range = max(abs(data)) * 1.2;
        axis([1  tt  -y_range  y_range])
    else
        text(0.5, 0.5, '资本回报率数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('资本回报率 (Return on Capital)', 'FontWeight', 'bold')
        axis([1  tt  -1  1])
    end

    xlabel('季度 (Quarters)')

    % 其他冲击类型的图表可以继续添加...

    fprintf('CMR基准模型冲击响应图表生成完成！\n');
    fprintf('显示冲击类型: %s, 强度: %.2f\n', shockType, intensity);
end

function create_monetary_shock_charts(irfs, tt, shockVar, chartTitle, intensity, YUU, iUU, ReXUU, nUU, btotUU, cUU, hUU, piUU, uUU, RkXUU)
    % 创建货币政策冲击图表
    figure('color','w', 'Name', sprintf('CMR基准模型 - %s', chartTitle))
    sgtitle(sprintf('%s (强度: %.2f)', chartTitle, intensity), 'FontSize', 14, 'FontWeight', 'bold', 'Color', 'blue');
    
    % 主要变量图表
    subplot(3,2,1)
    if isfield(irfs, ['YU_', shockVar])
        data = irfs.(['YU_', shockVar])(1:tt)/YUU*100;
        plot(1:tt, data,'b-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        title('实际GDP响应', 'FontSize', 11, 'FontWeight', 'bold')
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '货币政策冲击', 'Units', 'normalized', 'FontSize', 8, 'Color', 'blue', 'FontWeight', 'bold');
    else
        text(0.5, 0.5, '产出数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('实际GDP响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end

    subplot(3,2,2)
    if isfield(irfs, ['iU_', shockVar])
        data = irfs.(['iU_', shockVar])(1:tt)/iUU*100;
        plot(1:tt, data,'r-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        title('投资支出响应', 'FontSize', 11, 'FontWeight', 'bold')
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '投资对融资成本响应', 'Units', 'normalized', 'FontSize', 8, 'Color', 'red');
    else
        text(0.5, 0.5, '投资数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('投资支出响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end

    subplot(3,2,3)
    if isfield(irfs, ['ReXU_', shockVar])
        data = ((1+irfs.(['ReXU_', shockVar])(1:tt)).^4-1)*10000;
        plot(1:tt,data,'g-','LineWidth',2); hold on;
        plot(1:tt,zeros(size(1:tt)),'k-.','LineWidth',2);
        ylabel('基点变化 (年化)', 'FontSize', 9)
        title('名义利率响应', 'FontSize', 11, 'FontWeight', 'bold')
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '泰勒规则调整路径', 'Units', 'normalized', 'FontSize', 8, 'Color', 'green');
    else
        text(0.5, 0.5, '利率数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('名义利率响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end

    subplot(3,2,4)
    if isfield(irfs, ['nU_', shockVar])
        data = irfs.(['nU_', shockVar])(1:tt)/nUU*100;
        plot(1:tt,data,'m-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        title('企业净资产响应', 'FontSize', 11, 'FontWeight', 'bold')
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '企业财务状况变化', 'Units', 'normalized', 'FontSize', 8, 'Color', 'magenta');
    else
        text(0.5, 0.5, '净资产数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('企业净资产响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end

    subplot(3,2,5)
    if isfield(irfs, ['btotU_', shockVar])
        data = irfs.(['btotU_', shockVar])(1:tt)/btotUU*100;
        plot(1:tt,data,'c-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        title('银行总贷款响应', 'FontSize', 11, 'FontWeight', 'bold')
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '信贷供给调整', 'Units', 'normalized', 'FontSize', 8, 'Color', 'cyan');
    else
        text(0.5, 0.5, '贷款数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('银行总贷款响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end

    subplot(3,2,6)
    if isfield(irfs, ['piU_', shockVar])
        data = irfs.(['piU_', shockVar])(1:tt)/piUU*400;
        plot(1:tt,data,'k-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        title('通胀率响应 (年化)', 'FontSize', 11, 'FontWeight', 'bold')
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '价格粘性调整', 'Units', 'normalized', 'FontSize', 8, 'Color', 'black');
    else
        text(0.5, 0.5, '通胀数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('通胀率响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end
end

function create_technology_shock_charts(irfs, tt, shockVar, chartTitle, intensity, YUU, iUU, ReXUU, nUU, btotUU, cUU, hUU, piUU, uUU, RkXUU)
    % 创建技术冲击图表
    figure('color','w', 'Name', sprintf('CMR基准模型 - %s', chartTitle))
    sgtitle(sprintf('%s (强度: %.2f)', chartTitle, intensity), 'FontSize', 14, 'FontWeight', 'bold', 'Color', 'green');
    
    subplot(3,2,1)
    if isfield(irfs, ['YU_', shockVar])
        data = irfs.(['YU_', shockVar])(1:tt)/YUU*100;
        plot(1:tt, data,'g-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        title('实际GDP响应', 'FontSize', 11, 'FontWeight', 'bold')
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '技术冲击', 'Units', 'normalized', 'FontSize', 8, 'Color', 'green', 'FontWeight', 'bold');
    else
        text(0.5, 0.5, '产出数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('实际GDP响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end

    subplot(3,2,2)
    if isfield(irfs, ['hU_', shockVar])
        data = irfs.(['hU_', shockVar])(1:tt)/hUU*100;
        plot(1:tt, data,'g-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        title('工作时间响应', 'FontSize', 11, 'FontWeight', 'bold')
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '劳动供给调整', 'Units', 'normalized', 'FontSize', 8, 'Color', 'green');
    else
        text(0.5, 0.5, '工作时间数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('工作时间响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end

    subplot(3,2,3)
    if isfield(irfs, ['cU_', shockVar])
        data = irfs.(['cU_', shockVar])(1:tt)/cUU*100;
        plot(1:tt,data,'g-','LineWidth',2); hold on;
        plot(1:tt,zeros(size(1:tt)),'k-.','LineWidth',2);
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        title('消费响应', 'FontSize', 11, 'FontWeight', 'bold')
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '消费平滑效应', 'Units', 'normalized', 'FontSize', 8, 'Color', 'green');
    else
        text(0.5, 0.5, '消费数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('消费响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end

    subplot(3,2,4)
    if isfield(irfs, ['iU_', shockVar])
        data = irfs.(['iU_', shockVar])(1:tt)/iUU*100;
        plot(1:tt,data,'g-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        title('投资响应', 'FontSize', 11, 'FontWeight', 'bold')
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '资本积累调整', 'Units', 'normalized', 'FontSize', 8, 'Color', 'green');
    else
        text(0.5, 0.5, '投资数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('投资响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end

    subplot(3,2,5)
    if isfield(irfs, ['ReXU_', shockVar])
        data = ((1+irfs.(['ReXU_', shockVar])(1:tt)).^4-1)*10000;
        plot(1:tt,data,'g-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        ylabel('基点变化 (年化)', 'FontSize', 9)
        title('利率响应', 'FontSize', 11, 'FontWeight', 'bold')
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '货币政策反应', 'Units', 'normalized', 'FontSize', 8, 'Color', 'green');
    else
        text(0.5, 0.5, '利率数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('利率响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end

    subplot(3,2,6)
    if isfield(irfs, ['RkXU_', shockVar])
        data = ((1+irfs.(['RkXU_', shockVar])(1:tt)).^4-1)*100;
        plot(1:tt,data,'g-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        title('资本回报率响应 (年化)', 'FontSize', 11, 'FontWeight', 'bold')
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '资本回报率调整', 'Units', 'normalized', 'FontSize', 8, 'Color', 'green');
    else
        text(0.5, 0.5, '资本回报率数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('资本回报率响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end
end

function create_financial_shock_charts(irfs, tt, shockVar, chartTitle, intensity, YUU, iUU, ReXUU, nUU, btotUU, cUU, hUU, piUU, uUU, RkXUU)
    % 创建金融冲击图表
    figure('color','w', 'Name', sprintf('CMR基准模型 - %s', chartTitle))
    sgtitle(sprintf('%s (强度: %.2f)', chartTitle, intensity), 'FontSize', 14, 'FontWeight', 'bold', 'Color', 'red');
    
    subplot(3,2,1)
    if isfield(irfs, ['YU_', shockVar])
        data = irfs.(['YU_', shockVar])(1:tt)/YUU*100;
        plot(1:tt, data,'r-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        title('实际GDP响应', 'FontSize', 11, 'FontWeight', 'bold')
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '金融冲击', 'Units', 'normalized', 'FontSize', 8, 'Color', 'red', 'FontWeight', 'bold');
    else
        text(0.5, 0.5, '产出数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('实际GDP响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end

    subplot(3,2,2)
    if isfield(irfs, ['nU_', shockVar])
        data = irfs.(['nU_', shockVar])(1:tt)/nUU*100;
        plot(1:tt, data,'r-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        title('企业净资产响应', 'FontSize', 11, 'FontWeight', 'bold')
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '金融加速器效应', 'Units', 'normalized', 'FontSize', 8, 'Color', 'red');
    else
        text(0.5, 0.5, '净资产数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('企业净资产响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end

    subplot(3,2,3)
    if isfield(irfs, ['btotU_', shockVar])
        data = irfs.(['btotU_', shockVar])(1:tt)/btotUU*100;
        plot(1:tt,data,'r-','LineWidth',2); hold on;
        plot(1:tt,zeros(size(1:tt)),'k-.','LineWidth',2);
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        title('银行总贷款响应', 'FontSize', 11, 'FontWeight', 'bold')
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '信贷供给变化', 'Units', 'normalized', 'FontSize', 8, 'Color', 'red');
    else
        text(0.5, 0.5, '贷款数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('银行总贷款响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end

    subplot(3,2,4)
    if isfield(irfs, ['RkXU_', shockVar])
        data = ((1+irfs.(['RkXU_', shockVar])(1:tt)).^4-1)*100;
        plot(1:tt,data,'r-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        title('资本回报率响应', 'FontSize', 11, 'FontWeight', 'bold')
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '投资回报调整', 'Units', 'normalized', 'FontSize', 8, 'Color', 'red');
    else
        text(0.5, 0.5, '资本回报率数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('资本回报率响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end

    subplot(3,2,5)
    if isfield(irfs, ['ReXU_', shockVar])
        data = ((1+irfs.(['ReXU_', shockVar])(1:tt)).^4-1)*10000;
        plot(1:tt,data,'r-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        ylabel('基点变化 (年化)', 'FontSize', 9)
        title('利率响应', 'FontSize', 11, 'FontWeight', 'bold')
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '融资成本变化', 'Units', 'normalized', 'FontSize', 8, 'Color', 'red');
    else
        text(0.5, 0.5, '利率数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('利率响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end

    subplot(3,2,6)
    if isfield(irfs, ['iU_', shockVar])
        data = irfs.(['iU_', shockVar])(1:tt)/iUU*100;
        plot(1:tt,data,'r-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        title('投资响应', 'FontSize', 11, 'FontWeight', 'bold')
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '投资决策调整', 'Units', 'normalized', 'FontSize', 8, 'Color', 'red');
    else
        text(0.5, 0.5, '投资数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('投资响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end
end

function create_fiscal_shock_charts(irfs, tt, shockVar, chartTitle, intensity, YUU, iUU, ReXUU, nUU, btotUU, cUU, hUU, piUU, uUU, RkXUU)
    % 创建财政冲击图表
    figure('color','w', 'Name', sprintf('CMR基准模型 - %s', chartTitle))
    sgtitle(sprintf('%s (强度: %.2f)', chartTitle, intensity), 'FontSize', 14, 'FontWeight', 'bold', 'Color', 'magenta');
    
    subplot(3,2,1)
    if isfield(irfs, ['YU_', shockVar])
        data = irfs.(['YU_', shockVar])(1:tt)/YUU*100;
        plot(1:tt, data,'m-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        title('实际GDP响应', 'FontSize', 11, 'FontWeight', 'bold')
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '财政冲击', 'Units', 'normalized', 'FontSize', 8, 'Color', 'magenta', 'FontWeight', 'bold');
    else
        text(0.5, 0.5, '产出数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('实际GDP响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end

    subplot(3,2,2)
    if isfield(irfs, ['iU_', shockVar])
        data = irfs.(['iU_', shockVar])(1:tt)/iUU*100;
        plot(1:tt, data,'m-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        title('投资支出响应', 'FontSize', 11, 'FontWeight', 'bold')
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '投资挤出效应', 'Units', 'normalized', 'FontSize', 8, 'Color', 'magenta');
    else
        text(0.5, 0.5, '投资数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('投资支出响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end

    subplot(3,2,3)
    if isfield(irfs, ['hU_', shockVar])
        data = irfs.(['hU_', shockVar])(1:tt)/hUU*100;
        plot(1:tt,data,'m-','LineWidth',2); hold on;
        plot(1:tt,zeros(size(1:tt)),'k-.','LineWidth',2);
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        title('工作时间响应', 'FontSize', 11, 'FontWeight', 'bold')
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '劳动市场调整', 'Units', 'normalized', 'FontSize', 8, 'Color', 'magenta');
    else
        text(0.5, 0.5, '工作时间数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('工作时间响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end

    subplot(3,2,4)
    if isfield(irfs, ['cU_', shockVar])
        data = irfs.(['cU_', shockVar])(1:tt)/cUU*100;
        plot(1:tt,data,'m-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        title('消费响应', 'FontSize', 11, 'FontWeight', 'bold')
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '居民消费调整', 'Units', 'normalized', 'FontSize', 8, 'Color', 'magenta');
    else
        text(0.5, 0.5, '消费数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('消费响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end

    subplot(3,2,5)
    if isfield(irfs, ['ReXU_', shockVar])
        data = ((1+irfs.(['ReXU_', shockVar])(1:tt)).^4-1)*10000;
        plot(1:tt,data,'m-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        ylabel('基点变化 (年化)', 'FontSize', 9)
        title('利率响应', 'FontSize', 11, 'FontWeight', 'bold')
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '货币政策反应', 'Units', 'normalized', 'FontSize', 8, 'Color', 'magenta');
    else
        text(0.5, 0.5, '利率数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('利率响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end

    subplot(3,2,6)
    if isfield(irfs, ['piU_', shockVar])
        data = irfs.(['piU_', shockVar])(1:tt)/piUU*400;
        plot(1:tt,data,'m-',1:tt,zeros(size(1:tt)),'k-.','LineWidth',2); 
        title('通胀率响应 (年化)', 'FontSize', 11, 'FontWeight', 'bold')
        ylabel('偏离稳态 (%)', 'FontSize', 9)
        xlabel('时间 (季度)', 'FontSize', 9)
        grid on;
        text(0.05, 0.9, '价格水平调整', 'Units', 'normalized', 'FontSize', 8, 'Color', 'magenta');
    else
        text(0.5, 0.5, '通胀数据不可用', 'HorizontalAlignment', 'center', 'FontSize', 12);
        title('通胀率响应', 'FontSize', 11, 'FontWeight', 'bold')
        axis([1 tt -1 1])
    end
end