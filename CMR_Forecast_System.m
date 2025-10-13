%% CMR模型交互式预测系统
% Christiano-Motto-Rostagno (2010) 金融因素经济波动模型

function fig = CMR_Forecast_System()
    % 添加Dynare路径
    addpath('/Applications/Dynare/6.4-arm64/matlab');
    
    % 创建主界面
    fig = uifigure('Name', 'CMR模型预测系统', 'Position', [100, 100, 1000, 700]);
    
    % 设置关闭回调函数
    fig.CloseRequestFcn = @(src, event) closeGUI(fig);
    
    % 使用网格布局组织界面
    mainGrid = uigridlayout(fig, [3, 2]);
    mainGrid.RowHeight = {'fit', '1x', 'fit'};
    mainGrid.ColumnWidth = {'1x', '1x'};
    mainGrid.RowSpacing = 10;
    mainGrid.ColumnSpacing = 10;
    mainGrid.Padding = [20, 20, 20, 20];
    
    % 1. 第一行：冲击设置面板
    shockPanel = uipanel(mainGrid, 'Title', '冲击设置');
    shockPanel.Layout.Row = 1;
    shockPanel.Layout.Column = 1;
    
    % 2. 第一行：参数面板
    paramPanel = uipanel(mainGrid, 'Title', '关键参数');
    paramPanel.Layout.Row = 1;
    paramPanel.Layout.Column = 2;
    
    % 3. 第二行：图表面板
    chartPanel = uipanel(mainGrid, 'Title', '模型预测结果');
    chartPanel.Layout.Row = 2;
    chartPanel.Layout.Column = [1, 2];
    
    % 4. 第三行：控制面板
    controlPanel = uipanel(mainGrid, 'Title', '控制');
    controlPanel.Layout.Row = 3;
    controlPanel.Layout.Column = [1, 2];
    
    % 冲击设置面板内容
    shockGrid = uigridlayout(shockPanel, [4, 3]);
    shockGrid.RowHeight = {'fit', 'fit', 'fit', 'fit'};
    shockGrid.ColumnWidth = {'fit', '1x', 'fit'};
    shockGrid.Padding = [20, 20, 20, 20];
    
    % 冲击类型选择
    shockTypeLabel = uilabel(shockGrid, 'Text', '冲击类型:');
    shockTypeLabel.Layout.Row = 1;
    shockTypeLabel.Layout.Column = 1;
    
    shockTypeDropdown = uidropdown(shockGrid);
    shockTypeDropdown.Layout.Row = 1;
    shockTypeDropdown.Layout.Column = 2;
    shockTypeDropdown.Items = {'货币政策', '技术冲击', '金融冲击', '财政冲击'};
    shockTypeDropdown.Value = '货币政策';
    
    % 冲击强度滑块
    shockIntensityLabel = uilabel(shockGrid, 'Text', '冲击强度:');
    shockIntensityLabel.Layout.Row = 2;
    shockIntensityLabel.Layout.Column = 1;
    
    shockSlider = uislider(shockGrid);
    shockSlider.Layout.Row = 2;
    shockSlider.Layout.Column = 2;
    shockSlider.Limits = [0.1, 1.0];
    shockSlider.Value = 0.5;
    
    % 冲击强度显示
    shockValueLabel = uilabel(shockGrid, 'Text', '强度: 0.5');
    shockValueLabel.Layout.Row = 2;
    shockValueLabel.Layout.Column = 3;
    
    % 经济意义标识
    economicLabel = uilabel(shockGrid, 'Text', '经济意义:');
    economicLabel.Layout.Row = 3;
    economicLabel.Layout.Column = 1;
    economicLabel.FontWeight = 'bold';
    
    economicValueLabel = uilabel(shockGrid, 'Text', '中等强度冲击');
    economicValueLabel.Layout.Row = 3;
    economicValueLabel.Layout.Column = [2, 3];
    economicValueLabel.FontColor = [0, 0.5, 0];
    
    % 参数面板内容
    paramGrid = uigridlayout(paramPanel, [4, 2]);
    paramGrid.RowHeight = {'fit', 'fit', 'fit', 'fit'};
    paramGrid.ColumnWidth = {'1x', '1x'};
    paramGrid.Padding = [20, 20, 20, 20];
    
    % 关键参数显示
    paramLabel1 = uilabel(paramGrid, 'Text', '风险标准差 (σ):');
    paramLabel1.Layout.Row = 1;
    paramLabel1.Layout.Column = 1;
    
    paramValue1 = uilabel(paramGrid, 'Text', '0.35');
    paramValue1.Layout.Row = 1;
    paramValue1.Layout.Column = 2;
    
    paramLabel2 = uilabel(paramGrid, 'Text', '外部注资比例 (we):');
    paramLabel2.Layout.Row = 2;
    paramLabel2.Layout.Column = 1;
    
    paramValue2 = uilabel(paramGrid, 'Text', '0.015');
    paramValue2.Layout.Row = 2;
    paramValue2.Layout.Column = 2;
    
    paramLabel3 = uilabel(paramGrid, 'Text', '投资调整成本 (S''):');
    paramLabel3.Layout.Row = 3;
    paramLabel3.Layout.Column = 1;
    
    paramValue3 = uilabel(paramGrid, 'Text', '8.0');
    paramValue3.Layout.Row = 3;
    paramValue3.Layout.Column = 2;
    
    paramLabel4 = uilabel(paramGrid, 'Text', '资本利用率弹性 (σa):');
    paramLabel4.Layout.Row = 4;
    paramLabel4.Layout.Column = 1;
    
    paramValue4 = uilabel(paramGrid, 'Text', '0.1');
    paramValue4.Layout.Row = 4;
    paramValue4.Layout.Column = 2;
    
    % 图表面板内容
    chartGrid = uigridlayout(chartPanel, [1, 1]);
    chartGrid.Padding = [20, 20, 20, 20];
    
    forecastAxes = uiaxes(chartGrid);
    title(forecastAxes, 'CMR模型脉冲响应');
    xlabel(forecastAxes, '季度');
    ylabel(forecastAxes, '偏离稳态 (%)');
    grid(forecastAxes, 'on');
    
    % 控制面板内容
    controlGrid = uigridlayout(controlPanel, [1, 4]);
    controlGrid.ColumnWidth = {'1x', 'fit', 'fit', 'fit'};
    controlGrid.Padding = [10, 10, 10, 10];
    
    % 状态显示
    statusText = uilabel(controlGrid, 'Text', '系统就绪，请设置冲击参数并运行预测');
    statusText.Layout.Row = 1;
    statusText.Layout.Column = 1;
    statusText.FontColor = [0, 0.5, 0];
    
    % 运行预测按钮
    runButton = uibutton(controlGrid, 'push', 'Text', '运行预测');
    runButton.Layout.Row = 1;
    runButton.Layout.Column = 2;
    
    % 参数检查按钮
    checkButton = uibutton(controlGrid, 'push', 'Text', '检查参数');
    checkButton.Layout.Row = 1;
    checkButton.Layout.Column = 3;
    
    % 退出按钮
    exitButton = uibutton(controlGrid, 'push', 'Text', '退出系统');
    exitButton.Layout.Row = 1;
    exitButton.Layout.Column = 4;
    
    % 设置回调函数
    shockSlider.ValueChangedFcn = @(sld,event) updateShockValueDisplay(shockValueLabel, shockSlider, economicValueLabel);
    shockTypeDropdown.ValueChangedFcn = @(dd,event) updateEconomicLabel(shockTypeDropdown, shockSlider, economicValueLabel);
    runButton.ButtonPushedFcn = @(btn,event) runForecast(shockTypeDropdown, shockSlider, forecastAxes, statusText);
    checkButton.ButtonPushedFcn = @(btn,event) checkParameterBounds(statusText);
    exitButton.ButtonPushedFcn = @(btn,event) exitSystem(fig);
    
    % 初始更新显示
    updateShockValueDisplay(shockValueLabel, shockSlider, economicValueLabel);
    updateEconomicLabel(shockTypeDropdown, shockSlider, economicValueLabel);
    
    fprintf('CMR模型预测系统初始化完成\n');
end

% 更新冲击强度显示
function updateShockValueDisplay(shockValueLabel, shockSlider, economicValueLabel)
    intensity = shockSlider.Value;
    shockValueLabel.Text = sprintf('强度: %.2f', intensity);
    
    % 更新经济意义标识
    updateEconomicLabel([], shockSlider, economicValueLabel);
end

% 更新经济意义标识
function updateEconomicLabel(shockTypeDropdown, shockSlider, economicValueLabel)
    if isempty(shockTypeDropdown)
        % 如果没有冲击类型下拉框，使用默认标识
        intensity = shockSlider.Value;
        if intensity > 0.8
            economicValueLabel.Text = '高强度冲击（近似1个标准差）';
            economicValueLabel.FontColor = [0.8, 0.2, 0.2];
        elseif intensity > 0.6
            economicValueLabel.Text = '中等偏强冲击';
            economicValueLabel.FontColor = [0.8, 0.5, 0.2];
        elseif intensity > 0.4
            economicValueLabel.Text = '中等强度冲击';
            economicValueLabel.FontColor = [0.2, 0.6, 0.2];
        elseif intensity > 0.2
            economicValueLabel.Text = '中等偏弱冲击';
            economicValueLabel.FontColor = [0.2, 0.8, 0.2];
        else
            economicValueLabel.Text = '弱强度冲击';
            economicValueLabel.FontColor = [0.6, 0.8, 0.2];
        end
    else
        % 如果有冲击类型下拉框，使用更精确的标识
        selectedShock = shockTypeDropdown.Value;
        intensity = shockSlider.Value;
        
        switch selectedShock
            case '货币政策'
                if intensity > 0.8
                    economicValueLabel.Text = '强烈紧缩性政策（约2次加息）';
                    economicValueLabel.FontColor = [0.8, 0.2, 0.2];
                elseif intensity > 0.6
                    economicValueLabel.Text = '中等紧缩政策（约1次加息）';
                    economicValueLabel.FontColor = [0.8, 0.5, 0.2];
                elseif intensity > 0.4
                    economicValueLabel.Text = '温和紧缩政策';
                    economicValueLabel.FontColor = [0.2, 0.6, 0.2];
                else
                    economicValueLabel.Text = '轻微政策调整';
                    economicValueLabel.FontColor = [0.2, 0.8, 0.2];
                end
                
            case '技术冲击'
                if intensity > 0.8
                    economicValueLabel.Text = '重大技术突破（生产率大幅提升）';
                    economicValueLabel.FontColor = [0.2, 0.6, 0.2];
                elseif intensity > 0.6
                    economicValueLabel.Text = '显著技术进步';
                    economicValueLabel.FontColor = [0.2, 0.8, 0.2];
                else
                    economicValueLabel.Text = '正常技术波动';
                    economicValueLabel.FontColor = [0.3, 0.3, 0.3];
                end
                
            case '金融冲击'
                if intensity > 0.8
                    economicValueLabel.Text = '严重金融冲击（类似金融危机）';
                    economicValueLabel.FontColor = [0.8, 0.2, 0.2];
                elseif intensity > 0.6
                    economicValueLabel.Text = '显著金融压力';
                    economicValueLabel.FontColor = [0.8, 0.5, 0.2];
                else
                    economicValueLabel.Text = '正常金融波动';
                    economicValueLabel.FontColor = [0.3, 0.3, 0.3];
                end
                
            case '财政冲击'
                if intensity > 0.8
                    economicValueLabel.Text = '大规模财政刺激/紧缩';
                    economicValueLabel.FontColor = [0.2, 0.6, 0.2];
                elseif intensity > 0.6
                    economicValueLabel.Text = '显著财政政策调整';
                    economicValueLabel.FontColor = [0.2, 0.8, 0.2];
                else
                    economicValueLabel.Text = '正常财政波动';
                    economicValueLabel.FontColor = [0.3, 0.3, 0.3];
                end
        end
    end
end

% 运行预测函数
function runForecast(shockTypeDropdown, shockSlider, forecastAxes, statusText)
    try
        statusText.Text = '正在运行预测...';
        statusText.FontColor = [0.8, 0.5, 0];
        drawnow;
        
        fprintf('开始运行CMR模型预测...\n');
        
        % 获取冲击参数
        shockType = shockTypeDropdown.Value;
        intensity = shockSlider.Value;
        
        fprintf('冲击类型: %s, 强度: %.2f\n', shockType, intensity);
        
        % 运行Dynare预测
        fprintf('调用runDynareForecastBaseline函数，参数: %s, %.2f', shockType, intensity);
        runDynareForecastBaseline(shockType, intensity);
        
        % 更新图表
        updateForecastCharts(forecastAxes, shockType, intensity);
        
        statusText.Text = sprintf('预测完成！冲击类型: %s, 强度: %.2f', shockType, intensity);
        statusText.FontColor = [0, 0.5, 0];
        
        fprintf('预测完成！\n');
        
    catch e
        if contains(e.message, 'Dynare计算失败') || contains(e.message, '脉冲响应数据加载失败')
            errorMsg = sprintf('模型计算失败: %s\n\n可能的原因:\n• Dynare稳态计算未成功\n• 冲击强度超出模型稳定范围\n• 模型参数设置问题\n\n建议:\n• 尝试更小的冲击强度\n• 检查模型文件完整性\n• 验证参数校准', e.message);
            uialert(gcf, errorMsg, '模型计算错误', 'Icon', 'error');
            statusText.Text = '模型计算失败，请检查设置'; 
        else
            errorMsg = sprintf('预测错误: %s', e.message);
            uialert(gcf, errorMsg, '预测错误', 'Icon', 'error');
            statusText.Text = sprintf('预测错误: %s', e.message);
        end
        statusText.FontColor = [0.8, 0, 0];
        fprintf('预测错误: %s\n', e.message);
    end
end

% Dynare预测函数
function runDynareForecastBaseline(shockType, intensity)
    % 根据冲击类型设置冲击变量和标准差
    switch shockType
        case '货币政策'
            shockVar = 'e_xpU';
            shockStd = intensity * 0.01;  % 增大冲击强度
        case '技术冲击'
            shockVar = 'e_epsilU';
            shockStd = intensity * 0.02;  % 增大冲击强度
        case '金融冲击'
            % e_sigmaU在当前模型中未激活，使用e_gammaU作为替代
            shockVar = 'e_gammaU';
            shockStd = intensity * 0.015;  % 增大冲击强度
        case '财政冲击'
            % e_gU在当前模型中未激活，使用e_zetaiU作为替代
            shockVar = 'e_zetaiU';
            shockStd = intensity * 0.02;  % 增大冲击强度
    end
    
    fprintf('运行Dynare预测，冲击变量: %s, 标准差: %.4f\\n', shockVar, shockStd);
    
    % 直接使用原始模型文件，避免临时文件问题
    % 设置冲击标准差到工作空间，然后在模型中使用
    switch shockVar
        case 'e_xpU'
            assignin('base', 'std1_xpU', shockStd);
        case 'e_epsilU'
            assignin('base', 'std1_epsilU', shockStd);
        case 'e_gammaU'
            assignin('base', 'std1_gammaU', shockStd);
        case 'e_zetaiU'
            assignin('base', 'std1_zetaiU', shockStd);
    end
    
    % 运行原始Dynare模型
    % 切换到模型目录并使用相对路径
    currentDir = pwd;
    modelDir = '/Users/zuofei/Documents/MATLAB/CMR_Model';
    if ~strcmp(currentDir, modelDir)
        cd(modelDir);
    end
    
    % 使用相对路径调用Dynare
    % 显示完整输出以便调试
    try
        dynare('CMR_baseline_64_fixed.mod');
        fprintf('Dynare运行完成\n');
        
        % 检查Dynare输出结构 - 检查多个可能的文件路径
        modelDir = '/Users/zuofei/Documents/MATLAB/CMR_Model';
        
        % Dynare可能生成的不同文件路径
        file_paths = {
            fullfile(modelDir, 'CMR_baseline_64_fixed', 'oo_.irfs.mat'),
            fullfile(modelDir, 'CMR_baseline_64_fixed', 'oo_.mat'),
            fullfile(modelDir, 'CMR_baseline_64_fixed', 'Output', 'CMR_baseline_64_fixed_results.mat')
        };
        
        oo_loaded = false;
        
        for i = 1:length(file_paths)
            file_path = file_paths{i};
            if exist(file_path, 'file')
                fprintf('找到Dynare输出文件: %s\n', file_path);
                try
                    loaded_data = load(file_path);
                    
                    % 检查是否包含oo_结构体
                    if isfield(loaded_data, 'oo_')
                        oo_ = loaded_data.oo_;
                        fprintf('成功加载oo_结构体\n');
                        oo_loaded = true;
                        break;
                    else
                        fprintf('文件中不包含oo_结构体\n');
                    end
                catch e
                    fprintf('加载文件失败: %s\n', e.message);
                end
            else
                fprintf('文件不存在: %s\n', file_path);
            end
        end
        
        if ~oo_loaded
            fprintf('警告: 未找到有效的Dynare输出文件\n');
        end
        
        % 调试：检查内存中的oo_结构体
        if exist('oo_', 'var')
            fprintf('内存中存在oo_结构体\n');
            if isfield(oo_, 'irfs')
                fprintf('oo_.irfs包含字段: %s\n', strjoin(fieldnames(oo_.irfs), ', '));
            else
                fprintf('oo_结构体不包含irfs字段\n');
            end
        else
            fprintf('内存中不存在oo_结构体\n');
        end
        
    catch e
        fprintf('Dynare运行错误: %s\n', e.message);
        % 恢复原目录
        if ~strcmp(currentDir, modelDir)
            cd(currentDir);
        end
        rethrow(e);
    end
    
    % 恢复原目录
    if ~strcmp(currentDir, modelDir)
        cd(currentDir);
    end
    
    fprintf('Dynare计算完成\n');
end

% 创建预测模型文件
function updateForecastCharts(forecastAxes, shockType, shockValue)
    try
        % 清除之前的图表数据，避免曲线叠加 - 使用更彻底的清除方法
        cla(forecastAxes, 'reset');  % 'reset'参数会清除所有轴属性
        hold(forecastAxes, 'off');   % 确保hold状态为off
        % 重置双Y轴状态
        yyaxis(forecastAxes, 'left');
        cla(forecastAxes);
        yyaxis(forecastAxes, 'right');
        cla(forecastAxes);
        yyaxis(forecastAxes, 'left');  % 恢复到左轴状态
        
        % 尝试使用内存中的Dynare输出数据
        fprintf('查找冲击响应数据...\n');
        
        % 检查内存中是否存在oo_结构体
        if exist('oo_', 'var')
            fprintf('找到oo_结构体\n');
            if isfield(oo_, 'irfs')
                fprintf('找到irfs字段，包含变量: %s\n', strjoin(fieldnames(oo_.irfs), ', '));
                irfDataFound = true;
            else
                fprintf('警告: oo_结构体不包含irfs字段\n');
                fprintf('oo_结构体的字段: %s\n', strjoin(fieldnames(oo_), ', '));
                irfDataFound = false;
            end
        else
            % 尝试从Dynare输出文件夹加载数据
            modelDir = '/Users/zuofei/Documents/MATLAB/CMR_Model';
            resultPath = fullfile(modelDir, 'CMR_baseline_64_fixed', 'Output', 'CMR_baseline_64_fixed_results.mat');
            irfPath = fullfile(modelDir, 'CMR_baseline_64_fixed', 'oo_.irfs.mat');
            ooPath = fullfile(modelDir, 'CMR_baseline_64_fixed', 'oo_.mat');
            
            if exist(resultPath, 'file')
                fprintf('从结果文件加载数据: %s\n', resultPath);
                try
                    loaded_data = load(resultPath);
                    if isfield(loaded_data, 'oo_')
                        oo_ = loaded_data.oo_;
                        fprintf('成功从结果文件加载oo_结构体\n');
                        irfDataFound = isfield(oo_, 'irfs');
                    else
                        fprintf('结果文件中不包含oo_结构体\n');
                        irfDataFound = false;
                    end
                catch e
                    fprintf('加载结果文件失败: %s\n', e.message);
                    irfDataFound = false;
                end
            elseif exist(irfPath, 'file')
                fprintf('从文件加载IRF数据: %s\n', irfPath);
                load(irfPath, 'oo_');
                irfDataFound = true;
            elseif exist(ooPath, 'file')
                fprintf('从文件加载oo_数据: %s\n', ooPath);
                load(ooPath, 'oo_');
                irfDataFound = isfield(oo_, 'irfs');
            else
                error('Dynare计算失败 - 未生成脉冲响应数据，请检查模型运行状态');
            end
        end
        
        if irfDataFound
            time = 1:20;
            
            % 根据冲击类型选择要显示的关键变量（与plot函数保持一致）
            switch shockType
                case '货币政策'
                    shockVar = 'e_xpU';
                    baseVars = {'YU', 'iU', 'ReXU', 'nU', 'btotU', 'piU'};
                    varNames = {'产出(Y)', '投资(I)', '利率(Re)', '净资产(N)', '总贷款(B)', '通胀(π)'};
                    chartTitle = '货币政策冲击响应';
                case '技术冲击'
                    shockVar = 'e_epsilU';
                    baseVars = {'YU', 'hU', 'cU', 'iU', 'ReXU', 'RkXU'};
                    varNames = {'产出(Y)', '工时(H)', '消费(C)', '投资(I)', '利率(Re)', '资本回报(Rk)'};
                    chartTitle = '技术冲击响应';
                case '金融冲击'
                    shockVar = 'e_gammaU';
                    baseVars = {'YU', 'nU', 'btotU', 'RkXU', 'ReXU', 'iU'};
                    varNames = {'产出(Y)', '净资产(N)', '总贷款(B)', '资本回报(Rk)', '利率(Re)', '投资(I)'};
                    chartTitle = '金融冲击响应';
                case '财政冲击'
                    shockVar = 'e_zetaiU';
                    baseVars = {'YU', 'iU', 'hU', 'cU', 'ReXU', 'piU'};
                    varNames = {'产出(Y)', '投资(I)', '工时(H)', '消费(C)', '利率(Re)', '通胀(π)'};
                    chartTitle = '财政冲击响应';
            end
            
            % 动态生成变量名
            displayVars = cellfun(@(x) [x, '_', shockVar], baseVars, 'UniformOutput', false);
            
            % 使用双Y轴方式显示多条线
            numVars = length(displayVars);
            
            % 加载稳态参数数据以进行正确缩放
            load /Users/zuofei/Documents/MATLAB/CMR_Model/ss_CMR_baseline_US.mat;
            
            % 分类变量到左右Y轴
            leftAxisVars = {};
            leftAxisData = {};
            leftAxisNames = {};
            rightAxisVars = {};
            rightAxisData = {};
            rightAxisNames = {};
            
            % 根据变量类型自动分类
            for i = 1:numVars
                varName = displayVars{i};
                if isfield(oo_.irfs, varName)
                    try
                        irfData = oo_.irfs.(varName);
                        % 根据变量类型调整显示比例，与plot函数保持一致
                        if contains(varName, 'ReXU') || contains(varName, 'RkXU')
                            % 利率变量转换为年化基点 - 右轴
                            data = ((1+irfData(1:20)).^4-1)*10000;
                            rightAxisVars{end+1} = varName;
                            rightAxisData{end+1} = data;
                            rightAxisNames{end+1} = varNames{i};
                        else
                            % 其他变量转换为百分比偏离稳态 - 左轴
                            % 提取基础变量名（去除冲击后缀）
                            baseVar = strrep(varName, ['_', shockVar], '');
                            % 获取对应的稳态值
                            switch baseVar
                                case 'YU'
                                    steadyState = YUU;
                                case 'iU'
                                    steadyState = iUU;
                                case 'nU'
                                    steadyState = nUU;
                                case 'btotU'
                                    steadyState = btotUU;
                                case 'cU'
                                    steadyState = cUU;
                                case 'hU'
                                    steadyState = hUU;
                                case 'piU'
                                    steadyState = piUU;
                                case 'uU'
                                    steadyState = uUU;
                                otherwise
                                    steadyState = 1; % 默认值
                            end
                            data = irfData(1:20)/steadyState*100;
                            leftAxisVars{end+1} = varName;
                            leftAxisData{end+1} = data;
                            leftAxisNames{end+1} = varNames{i};
                        end
                        
                    catch e
                        fprintf('警告: 变量%s处理失败: %s\n', varName, e.message);
                    end
                else
                    fprintf('警告: 变量%s不存在于oo_.irfs中\n', varName);
                end
            end
            
            % 设置颜色和线型
            colors = lines(numVars);
            lineStyles = {'-', '--', '-.', ':', '-', '--'};
            
            % 绘制左Y轴变量
            if ~isempty(leftAxisVars)
                yyaxis(forecastAxes, 'left');
                hold(forecastAxes, 'on');
                
                for i = 1:length(leftAxisVars)
                    plot(forecastAxes, time, leftAxisData{i}, 'Color', colors(i,:), 'LineStyle', lineStyles{i}, 'LineWidth', 2, 'DisplayName', leftAxisNames{i});
                end
                
                hold(forecastAxes, 'off');
                ylabel(forecastAxes, '偏离稳态 (%)', 'FontSize', 11);
                forecastAxes.YColor = 'blue';
            end
            
            % 绘制右Y轴变量
            if ~isempty(rightAxisVars)
                yyaxis(forecastAxes, 'right');
                hold(forecastAxes, 'on');
                
                for i = 1:length(rightAxisVars)
                    colorIdx = length(leftAxisVars) + i;
                    plot(forecastAxes, time, rightAxisData{i}, 'Color', colors(colorIdx,:), 'LineStyle', lineStyles{colorIdx}, 'LineWidth', 2, 'DisplayName', rightAxisNames{i});
                end
                
                hold(forecastAxes, 'off');
                ylabel(forecastAxes, '基点变化 (年化)', 'FontSize', 11);
                forecastAxes.YColor = 'red';
            end
            
            % 添加零基准线
            yyaxis(forecastAxes, 'left');
            hold(forecastAxes, 'on');
            plot(forecastAxes, time, zeros(size(time)), 'k-', 'LineWidth', 1, 'DisplayName', '基准线');
            hold(forecastAxes, 'off');
            
            % 设置图例和标题
            legend(forecastAxes, 'show', 'Location', 'northeast', 'FontSize', 8);
            title(forecastAxes, sprintf('%s (强度: %.2f)', chartTitle, shockValue), 'FontSize', 12, 'FontWeight', 'bold');
            xlabel(forecastAxes, '时间 (季度)', 'FontSize', 11);
            grid(forecastAxes, 'on');
            
            % 自动调整Y轴范围
            if ~isempty(leftAxisData)
                leftData = cell2mat(leftAxisData');
                leftMaxAbs = max(abs(leftData(:)));
                if leftMaxAbs > 0
                    yyaxis(forecastAxes, 'left');
                    forecastAxes.YLim = [-1, 1] * leftMaxAbs * 1.2;
                end
            end
            
            if ~isempty(rightAxisData)
                rightData = cell2mat(rightAxisData');
                rightMaxAbs = max(abs(rightData(:)));
                if rightMaxAbs > 0
                    yyaxis(forecastAxes, 'right');
                    forecastAxes.YLim = [-1, 1] * rightMaxAbs * 1.2;
                end
            end
            
            forecastAxes.XLim = [1, 20];
            
            fprintf('成功加载%s冲击响应数据并更新图表\n', shockType);
            
            % 在GUI图表更新完成后，调用绘图函数生成完整的plot图表
            fprintf('开始生成完整的plot图表...\n');
            plots_CMR_baseline(shockType, shockValue);
            
        else
            error('Dynare脉冲响应数据加载失败，请检查模型计算状态');
        end
        
    catch e
        fprintf('图表更新错误: %s\n', e.message);
        % 确保在错误时也彻底清除图表
        cla(forecastAxes, 'reset');
        hold(forecastAxes, 'off');
        text(forecastAxes, 0.5, 0.5, sprintf('图表错误:\n%s', e.message), 'HorizontalAlignment', 'center', 'FontSize', 10);
        axis(forecastAxes, 'off');
    end
end

% 参数边界检查函数
function checkParameterBounds(statusText)
    try
        statusText.Text = '正在检查参数边界...';
        statusText.FontColor = [0.8, 0.5, 0];
        drawnow;
        
        isValid = true;
        
        % 加载当前参数
        paramFile = '/Users/zuofei/Documents/MATLAB/CMR_Model/CMR_baseline_parameters.csv';
        params = readtable(paramFile, 'VariableNamingRule', 'preserve');
        
        % 定义关键参数合理范围
        paramRanges = {
            'sigmaUU',  0.1,   0.5;    % 风险标准差
            'weUU',     0.01,  0.1;    % 外部注资比例
            'SdouprXUU', 2.0,  30.0;   % 投资调整成本
            'sigmaaUU', 0.001, 0.1;    % 资本利用率弹性
        };
        
        fprintf('正在进行参数边界检查...\n');
        
        % 确定列名
        if ismember('变量名称', params.Properties.VariableNames)
            colName = '变量名称';
            colValue = '赋值';
        else
            colName = params.Properties.VariableNames{1};
            colValue = params.Properties.VariableNames{2};
        end
        
        for i = 1:size(paramRanges, 1)
                paramName = paramRanges{i, 1};
                minVal = paramRanges{i, 2};
                maxVal = paramRanges{i, 3};
                
                % 查找参数值
                idx = find(strcmp(params.(colName), paramName), 1);
                if ~isempty(idx)
                    paramValue = params.(colValue)(idx);
                    if paramValue < minVal || paramValue > maxVal
                        fprintf('参数越界: %s = %.4f (合理范围: %.3f - %.3f)\n', ...
                            paramName, paramValue, minVal, maxVal);
                        isValid = false;
                    else
                        fprintf('参数正常: %s = %.4f ✓\n', paramName, paramValue);
                    end
                else
                    fprintf('参数未找到: %s\n', paramName);
                    isValid = false;
                end
            end
        
        if isValid
            statusText.Text = '所有关键参数都在合理范围内 ✓';
            statusText.FontColor = [0, 0.5, 0];
            fprintf("所有关键参数都在合理范围内 ✓\n");
        else
            statusText.Text = '警告: 发现参数越界问题！建议调整参数值。';
            statusText.FontColor = [0.8, 0, 0];
            fprintf("警告: 发现参数越界问题！建议调整参数值。\n");
        end
        
    catch e
        statusText.Text = sprintf('参数检查错误: %s', e.message);
        statusText.FontColor = [0.8, 0, 0];
        fprintf("参数边界检查错误: %s\n", e.message);
    end
end

% 退出系统函数
function exitSystem(fig)
    % 自动清理临时文件
    fprintf('正在清理临时文件...');
    cleanupTemporaryFiles();
    cleanupDynareTempFolders();
    close(fig);
    fprintf('CMR模型预测系统已关闭，所有临时文件已清理');
end

% 清理临时文件
function cleanupTemporaryFiles()
    tempFiles = {
        '/Users/zuofei/Documents/MATLAB/CMR_Model/CMR_forecast_temp.mod',
        '/Users/zuofei/Documents/MATLAB/CMR_Model/CMR_forecast_temp/',
        '/Users/zuofei/Documents/MATLAB/CMR_Model/oo_.mat',
        '/Users/zuofei/Documents/MATLAB/CMR_Model/oo_.irfs.mat'
    };
    
    for i = 1:length(tempFiles)
        if exist(tempFiles{i}, 'file') || exist(tempFiles{i}, 'dir')
            if isdir(tempFiles{i})
                rmdir(tempFiles{i}, 's');
            else
                delete(tempFiles{i});
            end
            fprintf('删除临时文件: %s\n', tempFiles{i});
        end
    end
end

% GUI关闭回调函数
function closeGUI(fig)
    % 询问用户是否要清理临时文件
    choice = questdlg('是否清理临时文件？', ...
        '关闭确认', ...
        '清理并关闭', '直接关闭', '取消', '清理并关闭');
    
    switch choice
        case '清理并关闭'
            % 清理临时文件
            cleanupTemporaryFiles();
            % 清理Dynare临时文件夹
            cleanupDynareTempFolders();
            fprintf('临时文件已清理，关闭GUI\n');
            delete(fig);
            
        case '直接关闭'
            fprintf('直接关闭GUI，保留临时文件\n');
            delete(fig);
            
        case '取消'
            % 取消关闭操作
            fprintf('取消关闭操作\n');
            return;
    end
end

% 清理Dynare临时文件夹
function cleanupDynareTempFolders()
    tempFolders = {
        '/Users/zuofei/Documents/MATLAB/CMR_Model/+CMR_baseline_64_fixed',
        '/Users/zuofei/Documents/MATLAB/CMR_Model/+CMR_forecast_temp',
        '/Users/zuofei/Documents/MATLAB/CMR_Model/CMR_forecast_temp',
        '/Users/zuofei/Documents/MATLAB/CMR_Model/+CMR_FA_64_fixed',
        '/Users/zuofei/Documents/MATLAB/CMR_Model/+CMR_FA_64_original'
    };
    
    for i = 1:length(tempFolders)
        folderPath = tempFolders{i};
        if exist(folderPath, 'dir')
            try
                rmdir(folderPath, 's');
                fprintf('删除临时文件夹: %s\n', folderPath);
            catch e
                fprintf('无法删除文件夹 %s: %s\n', folderPath, e.message);
            end
        end
    end
    
    % 清理日志文件
    logFiles = {
        '/Users/zuofei/Documents/MATLAB/CMR_Model/CMR_baseline_64_fixed.log',
        '/Users/zuofei/Documents/MATLAB/CMR_Model/CMR_FA_64_fixed.log',
        '/Users/zuofei/Documents/MATLAB/CMR_Model/CMR_FA_64_original.log',
        '/Users/zuofei/Documents/MATLAB/CMR_Model/dynare_error_log.txt'
    };
    
    for i = 1:length(logFiles)
        filePath = logFiles{i};
        if exist(filePath, 'file')
            try
                delete(filePath);
                fprintf('删除日志文件: %s\n', filePath);
            catch e
                fprintf('无法删除文件 %s: %s\n', filePath, e.message);
            end
        end
    end
end

% 创建预测模型文件（简化版本）
function createForecastModFile(shockVar, shockValue)
    % 此函数现在仅用于兼容性，实际冲击设置已在runDynareForecast中处理
    fprintf('冲击设置: %s = %f', shockVar, shockValue);
    fprintf('注意: 现在直接使用原始模型文件，避免临时文件问题');
end
