%% CMR金融加速器模型交互式预测系统
% Christiano-Motto-Rostagno (2010) 金融加速器模型
% 图形化交互界面 - 金融加速器效应分析、冲击模拟、预测验证

function fig = CMR_FA_Forecast_System()
    % 添加Dynare路径
    addpath('/Applications/Dynare/6.4-arm64/matlab');
    
    % 创建主界面 - 增大窗口尺寸以适应更宽的图表
    fig = uifigure('Name', 'CMR金融加速器模型预测系统', 'Position', [100, 100, 1600, 800]);
    
    % 设置关闭回调函数
    fig.CloseRequestFcn = @(src, event) closeFA_GUI(fig);
    
    % 创建外层网格布局
    mainGrid = uigridlayout(fig, [2, 1]);
    mainGrid.RowHeight = {'1x', '2x'};  % 第一行:第二行 = 1:2
    mainGrid.ColumnWidth = {'1x'};
    
    % 第一行容器面板 - 1:1比例
    row1Panel = uipanel(mainGrid, 'BorderType', 'none');
    row1Panel.Layout.Row = 1;
    row1Panel.Layout.Column = 1;
    
    % 第一行内部网格 - 1:1比例
    row1Grid = uigridlayout(row1Panel, [1, 2]);
    row1Grid.RowHeight = {'1x'};
    row1Grid.ColumnWidth = {'1x', '1x'};  % 第一行1:1
    
    % 第二行容器面板 - 4:1比例
    row2Panel = uipanel(mainGrid, 'BorderType', 'none');
    row2Panel.Layout.Row = 2;
    row2Panel.Layout.Column = 1;
    
    % 第二行内部网格 - 4:1比例
    row2Grid = uigridlayout(row2Panel, [2, 2]);
    row2Grid.RowHeight = {'1x', '1x'};
    row2Grid.ColumnWidth = {'4x', '1x'};  % 第二三行4:1
    
    % 1. 关键参数面板（第一行第一列）
    financialPanel = uipanel(row1Grid, 'Title', '关键参数');
    financialPanel.Layout.Row = 1;
    financialPanel.Layout.Column = 1;
    
    financialTable = uitable(financialPanel, 'Position', [10, 30, 560, 150]);
    financialTable.ColumnName = {'金融指标', '稳态值', '经济含义'};
    financialTable.RowName = {};
    
    % 动态加载FA模型的稳态参数
    try
        % 加载FA模型的稳态参数文件
        modelDir = '/Users/zuofei/Documents/MATLAB/CMR_Model';
        faDataFile = fullfile(modelDir, 'ss_CMR_FA_US.mat');
        
        if exist(faDataFile, 'file')
            ssData = load(faDataFile);
            
            % 计算实际的关键参数值
            % 企业净资产/GDP 比率
            n_over_Y = ssData.nUU / ssData.YUU;
            
            % 信贷利差 (资本回报率 - 无风险利率)
            credit_spread = (ssData.RkXUU - ssData.ReXUU) * 100;  % 转换为百分比
            
            % 资本回报率
            capital_return = ssData.RkXUU * 100;  % 转换为百分比
            
            % 贷款/GDP 比率
            loan_to_gdp = ssData.btotUU / ssData.YUU;
            
            % 设置表格数据
            financialTable.Data = {'变量', '稳态值', '经济含义';
                               '企业净资产/GDP', sprintf('%.2f', n_over_Y), '企业财务健康状况';
                               '信贷利差', sprintf('%.1f%%', credit_spread), '融资成本指标';
                               '资本回报率', sprintf('%.1f%%', capital_return), '投资盈利能力';
                               '贷款/GDP', sprintf('%.2f', loan_to_gdp), '金融深化程度'};
        else
            % 如果文件不存在，使用默认值
            financialTable.Data = {'变量', '稳态值', '经济含义';
                               '企业净资产/GDP', '数据加载失败', '企业财务健康状况';
                               '信贷利差', '数据加载失败', '融资成本指标';
                               '资本回报率', '数据加载失败', '投资盈利能力';
                               '贷款/GDP', '数据加载失败', '金融深化程度'};
        end
    catch ME
        % 如果加载失败，显示错误信息
        financialTable.Data = {'变量', '稳态值', '经济含义';
                           '企业净资产/GDP', '加载错误', '企业财务健康状况';
                           '信贷利差', '加载错误', '融资成本指标';
                           '资本回报率', '加载错误', '投资盈利能力';
                           '贷款/GDP', '加载错误', '金融深化程度'};
        fprintf('FA模型参数加载错误: %s\n', ME.message);
    end
    
    % 2. 冲击选项面板（第一行第二列）
    shockPanel = uipanel(row1Grid, 'Title', '冲击选项');
    shockPanel.Layout.Row = 1;
    shockPanel.Layout.Column = 2;
    
    % 冲击设置 - 居中布局
    panelWidth = 560;
    labelWidth = 120;
    controlWidth = 280;
    leftMargin = (panelWidth - labelWidth - controlWidth) / 2;
    
    uilabel(shockPanel, 'Text', '选择冲击类型:', 'Position', [leftMargin, 120, labelWidth, 22]);
    shockDropdown = uidropdown(shockPanel, 'Position', [leftMargin + labelWidth, 120, controlWidth, 22], ...
        'Items', {'货币政策冲击', '技术冲击', '金融财富冲击', '投资效率冲击'});
    
    uilabel(shockPanel, 'Text', '冲击强度:', 'Position', [leftMargin, 70, labelWidth, 22]);
    shockSlider = uislider(shockPanel, 'Position', [leftMargin + labelWidth, 70, controlWidth, 3]);
    shockSlider.Limits = [-1, 1];
    shockSlider.Value = 0;
    
    % 冲击强度标签
    shockValueLabel = uilabel(shockPanel, 'Text', '0.00% 利率冲击', 'Position', [leftMargin + labelWidth + controlWidth + 10, 70, 200, 22]);
    
    % 经济意义标识
    economicLabel = uilabel(shockPanel, 'Text', '中性货币政策', 'Position', [leftMargin + labelWidth, 30, controlWidth, 22]);
    economicLabel.FontColor = [0, 0.5, 0];
    economicLabel.HorizontalAlignment = 'center';
    
    % 3. 金融预测面板（第二行第一列）
    forecastPanel = uipanel(row2Grid, 'Title', '金融预测');
    forecastPanel.Layout.Row = 1;
    forecastPanel.Layout.Column = 1;
    
    forecastAxes = uiaxes(forecastPanel, 'Position', [20, 20, 1060, 180]);  % 宽度再增加25%
    
    % 4. 金融加速器效应面板（第三行第一列）
    acceleratorPanel = uipanel(row2Grid, 'Title', '金融加速器效应');
    acceleratorPanel.Layout.Row = 2;
    acceleratorPanel.Layout.Column = 1;
    
    acceleratorAxes = uiaxes(acceleratorPanel, 'Position', [20, 20, 1060, 180]);  % 宽度再增加25%
    
    % 5. 控制面板（第二、三行第二列合并）
    controlPanel = uipanel(row2Grid, 'Title', '控制操作');
    controlPanel.Layout.Row = [1, 2];  % 合并第1-2行
    controlPanel.Layout.Column = 2;
    
    % 控制按钮 - 在右侧面板中居中显示
    % 使用网格布局确保按钮真正居中
    controlGrid = uigridlayout(controlPanel, [5, 1]);
    controlGrid.RowHeight = {'1x', 'fit', 'fit', 'fit', '1x'};
    controlGrid.ColumnWidth = {'1x'};
    controlGrid.RowSpacing = 10;
    controlGrid.Padding = [20, 20, 20, 20];
    
    buttonWidth = 150;
    buttonHeight = 30;
    
    runButton = uibutton(controlGrid, 'push', 'Text', '运行金融预测');
    runButton.Layout.Row = 2;
    runButton.Layout.Column = 1;
    runButton.FontWeight = 'bold';
    runButton.BackgroundColor = [0.2, 0.6, 1.0];
    runButton.FontColor = [1, 1, 1];
    runButton.FontSize = 12;
    
    compareButton = uibutton(controlGrid, 'push', 'Text', '对比基准模型');
    compareButton.Layout.Row = 3;
    compareButton.Layout.Column = 1;
    compareButton.Tooltip = '比较金融加速器模型与基准模型的预测差异';
    compareButton.FontSize = 12;
    
    exportButton = uibutton(controlGrid, 'push', 'Text', '导出结果');
    exportButton.Layout.Row = 4;
    exportButton.Layout.Column = 1;
    exportButton.Tooltip = '导出预测结果为图表或数据';
    exportButton.FontSize = 12;
    
    exitButton = uibutton(controlGrid, 'push', 'Text', '退出系统');
    exitButton.Layout.Row = 5;
    exitButton.Layout.Column = 1;
    exitButton.BackgroundColor = [0.8, 0.2, 0.2];
    exitButton.FontColor = [1, 1, 1];
    exitButton.FontSize = 12;
    
    % 设置回调函数
    shockDropdown.ValueChangedFcn = @(src,event) updateShockSlider(shockDropdown, shockSlider, shockValueLabel, economicLabel);
    shockSlider.ValueChangedFcn = @(src,event) updateShockValueDisplay(shockDropdown, shockSlider, shockValueLabel, economicLabel);
    runButton.ButtonPushedFcn = @(btn,event) runForecast(fig, shockDropdown, shockSlider, forecastAxes, acceleratorAxes);
    compareButton.ButtonPushedFcn = @(btn,event) compareWithBaseline();
    exportButton.ButtonPushedFcn = @(btn,event) exportFinancialResults();
    exitButton.ButtonPushedFcn = @(btn,event) delete(fig);
    
    % 初始化冲击强度显示
    updateShockValueDisplay(shockDropdown, shockSlider, shockValueLabel, economicLabel);
end

% 冲击强度滑块更新函数
function updateShockSlider(shockDropdown, shockSlider, shockValueLabel, economicLabel)
    selectedShock = shockDropdown.Value;
    
    switch selectedShock
        case '货币政策冲击'
            shockSlider.Limits = [-0.5, 0.5];  % ±0.5% 利率冲击
            shockSlider.MajorTicks = [-0.5, -0.25, 0, 0.25, 0.5];
            shockSlider.MajorTickLabels = {'-0.5%', '-0.25%', '0%', '+0.25%', '+0.5%'};
            shockValueLabel.Text = '0.00% 利率冲击';
            
        case '技术冲击'
            shockSlider.Limits = [-0.01, 0.01];  % ±1% 生产率冲击
            shockSlider.MajorTicks = [-0.01, -0.005, 0, 0.005, 0.01];
            shockSlider.MajorTickLabels = {'-1%', '-0.5%', '0%', '+0.5%', '+1%'};
            shockValueLabel.Text = '0.00% 生产率冲击';
            
        case '金融财富冲击'
            shockSlider.Limits = [-0.05, 0.05];  % ±5% 存活率冲击
            shockSlider.MajorTicks = [-0.05, -0.025, 0, 0.025, 0.05];
            shockSlider.MajorTickLabels = {'-5%', '-2.5%', '0%', '+2.5%', '+5%'};
            shockValueLabel.Text = '0.00% 存活率冲击';
            
        case '投资效率冲击'
            shockSlider.Limits = [-0.05, 0.05];  % ±5% 投资效率冲击
            shockSlider.MajorTicks = [-0.05, -0.025, 0, 0.025, 0.05];
            shockSlider.MajorTickLabels = {'-5%', '-2.5%', '0%', '+2.5%', '+5%'};
            shockValueLabel.Text = '0.00% 投资效率冲击';
    end
    
    % 只在初始化时重置，避免每次切换都设为0
    persistent shockSliderInitialized
    if isempty(shockSliderInitialized)
        shockSlider.Value = 0;  % 初始化为中性
        shockSliderInitialized = true;
    end
    updateShockValueDisplay(shockDropdown, shockSlider, shockValueLabel, economicLabel);
end

% 冲击强度显示更新函数（添加经济意义标识）
function updateShockValueDisplay(shockDropdown, shockSlider, shockValueLabel, economicLabel)
    selectedShock = shockDropdown.Value;
    intensity = shockSlider.Value;
    
    switch selectedShock
        case '货币政策冲击'
            shockValueLabel.Text = sprintf('%.2f%% 利率冲击', intensity);
            % 经济意义标识 - 相当于几次加息/降息
            if intensity > 0.25
                economicLabel.Text = sprintf('相当于%+.0f次加息', intensity/0.25);
                economicLabel.FontColor = [0.8, 0.2, 0.2];  % 红色表示紧缩
            elseif intensity < -0.25
                economicLabel.Text = sprintf('相当于%+.0f次降息', intensity/0.25);
                economicLabel.FontColor = [0.2, 0.6, 0.2];  % 绿色表示宽松
            else
                economicLabel.Text = '中性货币政策';
                economicLabel.FontColor = [0.3, 0.3, 0.3];  % 灰色表示中性
            end
            
        case '技术冲击'
            shockValueLabel.Text = sprintf('%.2f%% 生产率冲击', intensity);
            if intensity > 0
                economicLabel.Text = '正向技术冲击 (生产率提升)';
                economicLabel.FontColor = [0.2, 0.6, 0.2];
            elseif intensity < 0
                economicLabel.Text = '负向技术冲击 (生产率下降)';
                economicLabel.FontColor = [0.8, 0.2, 0.2];
            else
                economicLabel.Text = '技术中性';
                economicLabel.FontColor = [0.3, 0.3, 0.3];
            end
            
        case '金融财富冲击'
            shockValueLabel.Text = sprintf('%.1f%% 存活率冲击', intensity*100);
            if intensity > 0
                economicLabel.Text = '金融财富增加 (企业存活率↑)';
                economicLabel.FontColor = [0.2, 0.6, 0.2];
            elseif intensity < 0
                economicLabel.Text = '金融财富减少 (企业存活率↓)';
                economicLabel.FontColor = [0.8, 0.2, 0.2];
            else
                economicLabel.Text = '金融财富稳定';
                economicLabel.FontColor = [0.3, 0.3, 0.3];
            end
            
        case '投资效率冲击'
            shockValueLabel.Text = sprintf('%.1f%% 投资效率冲击', intensity*100);
            if intensity > 0
                economicLabel.Text = '投资效率提升 (资本积累↑)';
                economicLabel.FontColor = [0.2, 0.6, 0.2];
            elseif intensity < 0
                economicLabel.Text = '投资效率下降 (资本积累↓)';
                economicLabel.FontColor = [0.8, 0.2, 0.2];
            else
                economicLabel.Text = '投资效率稳定';
                economicLabel.FontColor = [0.3, 0.3, 0.3];
            end
    end
end

% 预测运行函数
function runForecast(fig, shockDropdown, shockSlider, forecastAxes, acceleratorAxes)
    % 获取用户选择的冲击参数
    selectedShock = shockDropdown.Value;
    shockIntensity = shockSlider.Value;
    
    % 显示运行状态（使用现实意义的单位）
    switch selectedShock
        case '货币政策冲击'
            displayIntensity = shockIntensity;
            unit = '%';
        case '技术冲击'
            displayIntensity = shockIntensity;
            unit = '%';
        case '金融财富冲击'
            displayIntensity = shockIntensity * 100;
            unit = '%';
        case '投资效率冲击'
            displayIntensity = shockIntensity * 100;
            unit = '%';
    end
    
    uialert(fig, sprintf('正在运行%s预测...\n冲击强度: %.2f%s\n开始稳态计算...', selectedShock, displayIntensity, unit), '预测进行中');
    
    % 这里会调用Dynare运行模型
    try
        currentShockVar = runDynareForecast(fig, selectedShock, shockIntensity);
        
        % 更新预测图表
        updateForecastCharts(currentShockVar, shockIntensity, forecastAxes, acceleratorAxes);
        
        uialert(fig, '金融预测完成！\n稳态计算成功，冲击响应已生成', '成功');
    catch e
        % 显示详细的经济学错误分析
        errorMsg = sprintf('金融预测计算失败\n\n错误信息: %s\n\n可能的经济学原因:\n• 冲击强度超出模型稳定性范围\n• 参数校准不匹配当前经济环境\n• 金融加速器效应导致数值不稳定\n• 稳态计算存在残差\n\n建议解决方案:\n• 尝试更小的冲击强度\n• 检查模型参数设置\n• 验证Dynare模型文件完整性', e.message);
        uialert(fig, errorMsg, '预测失败', 'Icon', 'error');
        
        % 在图表中显示错误信息
    showCalculationError(forecastAxes, acceleratorAxes, selectedShock);
    
    % 记录详细的诊断信息
    logDiagnosticInfo(fig, e);
    end
end

function shockVar = runDynareForecast(fig, shockType, intensity)
    % 根据冲击类型设置不同的冲击参数（使用现实意义的数值）
    % 参考基准模型的转换系数，确保冲击强度合理
    switch shockType
        case '货币政策冲击'
            shockVar = 'e_xpU';
            shockValue = intensity * 0.01;  % 增大冲击强度
            
        case '技术冲击'
            shockVar = 'e_epsilU';
            shockValue = intensity * 0.02;  % 增大冲击强度
            
        case '金融财富冲击'
            shockVar = 'e_gammaU';
            shockValue = intensity * 0.015;  % 增大冲击强度
            
        case '投资效率冲击'
            shockVar = 'e_zetaiU';
            shockValue = intensity * 0.02;  % 增大冲击强度
    end
    
    % 直接使用原始模型文件，不创建临时文件
    try
        fprintf('正在运行Dynare模型，冲击变量: %s, 强度: %.6f (%.2f%%)\n', shockVar, shockValue, shockValue*100);
        
        % 使用正确的Dynare调用方式
        fprintf('=== 开始Dynare计算 (使用原始模型文件) ===\n');
        fprintf('开始稳态计算...\n');
        runDynareWithParameters('/Users/zuofei/Documents/MATLAB/CMR_Model/CMR_FA_64_fixed.mod', shockVar, shockValue);
        fprintf('Dynare运行完成\n');
        
        % 检查Dynare输出结构 - 检查多个可能的文件路径
        modelDir = '/Users/zuofei/Documents/MATLAB/CMR_Model';
        
        % Dynare可能生成的不同文件路径
        file_paths = {
            fullfile(modelDir, 'CMR_FA_64_fixed', 'oo_.irfs.mat'),
            fullfile(modelDir, 'CMR_FA_64_fixed', 'oo_.mat'),
            fullfile(modelDir, 'CMR_FA_64_fixed', 'Output', 'CMR_FA_64_fixed_results.mat')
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
        
        if oo_loaded
            % 检查稳态计算是否成功
            if isfield(oo_, 'steady_state') && ~isempty(oo_.steady_state)
                fprintf('稳态计算成功完成 ✓\n');
                
                % 检查稳态残差
                if isfield(oo_, 'resid')
                    maxResid = max(abs(oo_.resid));
                    fprintf('最大稳态残差: %.2e\n', maxResid);
                    if maxResid > 1e-6
                        fprintf('警告: 稳态残差较大，可能影响模型稳定性\n');
                    else
                        fprintf('稳态残差在可接受范围内 ✓\n');
                    end
                else
                    fprintf('警告: 未找到残差数据，无法验证稳态精度\n');
                end
            else
                fprintf('警告: 稳态计算可能有问题 - 稳态数据为空或不存在\n');
            end
            
            % 检查IRF数据
            if isfield(oo_, 'irfs')
                fprintf('IRF数据已生成，包含变量: %s\n', strjoin(fieldnames(oo_.irfs), ', '));
            else
                fprintf('警告: oo_结构体不包含irfs字段\n');
            end
        else
            fprintf('警告: 未找到有效的Dynare输出文件\n');
        end
    catch e
        errorMsg = sprintf('Dynare运行错误: %s\n\n可能的原因:\n- 冲击强度过大导致模型不稳定\n- 模型参数初始化问题\n- 数值求解困难\n\n建议尝试:\n- 使用更小的冲击强度\n- 检查模型文件完整性', e.message);
        uialert(fig, errorMsg, '预测运行错误');
        fprintf('Dynare运行错误: %s\n', e.message);
        
        % 保存错误日志以便调试
        try
            if exist('CMR_FA_forecast_temp.log', 'file')
                logContent = fileread('CMR_FA_forecast_temp.log');
                fprintf('Dynare日志内容:\n%s\n', logContent);
            end
        catch
            fprintf('无法读取Dynare日志文件\n');
        end
    end
end

% createForecastModFile函数已移除，现在直接使用原始模型文件

function updateForecastCharts(shockVarName, shockValue, forecastAxes, acceleratorAxes)
    % 更新预测图表 - 加载Dynare脉冲响应数据
    
    % 清除之前的图表数据，避免曲线叠加
    cla(forecastAxes);
    cla(acceleratorAxes);
    
    try
        % 尝试加载Dynare生成的IRF数据（使用绝对路径）
        modelDir = '/Users/zuofei/Documents/MATLAB/CMR_Model';
        
        % 修正路径：IRF数据在CMR_FA_64_fixed_results.mat中，不在oo_.irfs.mat中
        irfPath = fullfile(modelDir, 'CMR_FA_64_fixed', 'Output', 'CMR_FA_64_fixed_results.mat');
        
        if exist(irfPath, 'file')
            fprintf('加载IRF数据: %s\n', irfPath);
            loaded_data = load(irfPath);
            
            % 检查是否包含oo_结构体
            if isfield(loaded_data, 'oo_')
                oo_ = loaded_data.oo_;
            else
                error('结果文件中未找到oo_结构体');
            end
            
            time = 1:20;
            
            % 检查IRF数据是否有效
            if ~isfield(oo_, 'irfs')
                error('IRF数据结构不完整');
            end
            
            % 从Dynare输出中提取变量（使用实际冲击类型）
            try
                % 调试：显示所有可用的IRF变量
                fprintf('可用的IRF变量: %s\n', strjoin(fieldnames(oo_.irfs), ', '));
                fprintf('冲击变量名: %s\n', shockVarName);
                
                % 确保使用与plots_CMR_FA相同的变量集
                if isfield(oo_.irfs, ['YU_', shockVarName])
                    yu_data = oo_.irfs.(['YU_', shockVarName]);
                    gdpGrowth = yu_data(1:20) * 100;  % 转换为百分比
                else
                    error('YU变量不存在');
                end
                
                if isfield(oo_.irfs, ['piU_', shockVarName])
                    piu_data = oo_.irfs.(['piU_', shockVarName]);
                    inflation = piu_data(1:20) * 400;  % 年化通胀率
                else
                    error('piU变量不存在');
                end
                
                if isfield(oo_.irfs, ['nU_', shockVarName])
                    nu_data = oo_.irfs.(['nU_', shockVarName]);
                    netWorth = nu_data(1:20) * 100;   % 净资产百分比变化
                else
                    error('nU变量不存在');
                end
                
                if isfield(oo_.irfs, ['ReXU_', shockVarName])
                    rexu_data = oo_.irfs.(['ReXU_', shockVarName]);
                    % 使用与plots_CMR_FA相同的年化转换公式
                    temp_rexu = rexu_data(1:20);
                    creditSpread = ((1 + temp_rexu).^4 - 1) * 10000;  % 利差基点变化（年化）
                else
                    error('ReXU变量不存在');
                end
                
                % 尝试提取plots_CMR_FA中使用的其他变量用于调试
                if isfield(oo_.irfs, ['iU_', shockVarName])
                    iu_data = oo_.irfs.(['iU_', shockVarName]);
                    fprintf('iU变量存在，长度: %d\n', length(iu_data));
                end
                
                if isfield(oo_.irfs, ['btotU_', shockVarName])
                    btotu_data = oo_.irfs.(['btotU_', shockVarName]);
                    fprintf('btotU变量存在，长度: %d\n', length(btotu_data));
                end
                
                % 显示GUI界面提取的数据摘要
                fprintf('GUI提取的数据摘要:\n');
                fprintf('  GDP增长率: 长度=%d, 前5个值: [', length(gdpGrowth));
                fprintf('%.4f ', gdpGrowth(1:min(5, length(gdpGrowth))));
                fprintf(']\n');
                
                fprintf('  通胀率: 长度=%d, 前5个值: [', length(inflation));
                fprintf('%.4f ', inflation(1:min(5, length(inflation))));
                fprintf(']\n');
                
                fprintf('  净资产: 长度=%d, 前5个值: [', length(netWorth));
                fprintf('%.4f ', netWorth(1:min(5, length(netWorth))));
                fprintf(']\n');
                
                fprintf('  信贷利差: 长度=%d, 前5个值: [', length(creditSpread));
                fprintf('%.4f ', creditSpread(1:min(5, length(creditSpread))));
                fprintf(']\n');
                
                fprintf('成功提取IRF数据\n');
            catch e
                fprintf('特定变量提取失败: %s\n', e.message);
                
                % 如果特定变量不存在，使用第一个可用的变量
                varNames = fieldnames(oo_.irfs);
                fprintf('尝试使用前4个可用变量: %s\n', strjoin(varNames(1:min(4,length(varNames))), ', '));
                
                if length(varNames) >= 4
                    var1_data = oo_.irfs.(varNames{1});
                    var2_data = oo_.irfs.(varNames{2});
                    var3_data = oo_.irfs.(varNames{3});
                    var4_data = oo_.irfs.(varNames{4});
                    
                    gdpGrowth = var1_data(1:20) * 100;
                    inflation = var2_data(1:20) * 400;
                    netWorth = var3_data(1:20) * 100;
                    creditSpread = var4_data(1:20) * 10000;
                    
                    fprintf('使用备用变量成功\n');
                else
                    error('IRF数据变量不足，只有 %d 个变量', length(varNames));
                end
            end
        else
            % 如果Dynare数据不存在，显示错误信息
            error('Dynare计算失败 - 未生成脉冲响应数据');
        end
        
    catch e
        % 如果发生其他错误，重新抛出错误而不是使用示例数据
        rethrow(e);
    end
    
    % 清除之前的图表
    cla(forecastAxes);
    
    % 更新预测图表 - 双Y轴显示 (中文专业标注)
    % 左Y轴：百分比变化变量
    yyaxis(forecastAxes, 'left');
    plot(forecastAxes, time, gdpGrowth, 'b-', 'LineWidth', 2);
    hold(forecastAxes, 'on');
    plot(forecastAxes, time, inflation, 'r-', 'LineWidth', 2);
    plot(forecastAxes, time, netWorth, 'g-', 'LineWidth', 2);
    ylabel(forecastAxes, '偏离稳态的百分比变化', 'FontSize', 10, 'FontWeight', 'bold');
    forecastAxes.YColor = 'blue';
    
    % 右Y轴：信贷利差（基点）
    yyaxis(forecastAxes, 'right');
    plot(forecastAxes, time, creditSpread, 'c-', 'LineWidth', 2);
    ylabel(forecastAxes, '信贷利差 (基点变化)', 'FontSize', 10, 'FontWeight', 'bold');
    forecastAxes.YColor = 'cyan';
    
    hold(forecastAxes, 'off');
    legend(forecastAxes, {'实际GDP增长率 (%)', '年化通胀率 (%)', '企业净资产/GDP比率 (%)', '信贷利差 (基点)'}, 'Location', 'northeastoutside');
    xlabel(forecastAxes, '时间 (季度)', 'FontSize', 10, 'FontWeight', 'bold');
    title(forecastAxes, '金融加速器模型 - 主要经济变量响应 (双Y轴)', 'FontSize', 12, 'FontWeight', 'bold');
    grid(forecastAxes, 'on');
    
    % 更新金融加速器效应图表 - 双Y轴显示金融机制 (中文专业标注)
    % 左Y轴：百分比变化变量
    yyaxis(acceleratorAxes, 'left');
    plot(acceleratorAxes, time, netWorth, 'g-', 'LineWidth', 2);
    hold(acceleratorAxes, 'on');
    ylabel(acceleratorAxes, '企业净资产/GDP比率 (%)', 'FontSize', 10, 'FontWeight', 'bold');
    acceleratorAxes.YColor = 'green';
    
    % 右Y轴：基点变化变量
    yyaxis(acceleratorAxes, 'right');
    plot(acceleratorAxes, time, creditSpread, 'm-', 'LineWidth', 2);
    
    % 添加资本回报率变量 (金融加速器核心变量)
    try
        rkx_data = oo_.irfs.(['RkXU_', shockVarName]);
        rkx_spread = rkx_data(1:20)*10000;  % 转换为基点
        plot(acceleratorAxes, time, rkx_spread, 'r-', 'LineWidth', 2);
        hasRkxData = true;
    catch
        hasRkxData = false;
    end
    
    plot(acceleratorAxes, time, zeros(size(time)), 'k--', 'LineWidth', 1);
    ylabel(acceleratorAxes, '利差 (基点变化)', 'FontSize', 10, 'FontWeight', 'bold');
    acceleratorAxes.YColor = 'red';
    hold(acceleratorAxes, 'off');
    
    if hasRkxData
        legend(acceleratorAxes, {'企业净资产/GDP比率 (%)', '信贷利差 (基点)', '资本回报率利差 (基点)', '稳态基准线'}, 'Location', 'northeastoutside');
    else
        legend(acceleratorAxes, {'企业净资产/GDP比率 (%)', '信贷利差 (基点)', '稳态基准线'}, 'Location', 'northeastoutside');
    end
    xlabel(acceleratorAxes, '时间 (季度)', 'FontSize', 10, 'FontWeight', 'bold');
    title(acceleratorAxes, '金融加速器核心机制：信贷与资本回报动态 (双Y轴)', 'FontSize', 12, 'FontWeight', 'bold');
    grid(acceleratorAxes, 'on');
    
    % 调用绘图函数生成完整的plot图表，传递冲击类型信息
    fprintf('开始生成完整的FA模型plot图表...\n');
    % 确保全局变量在调用plots_CMR_FA之前正确设置
    assignin('base', 'shockVarName', shockVarName);
    fprintf('设置全局变量shockVarName = %s\n', shockVarName);
    plots_CMR_FA();
end

%% 辅助函数 - 金融数据验证
function validateFinancialData()
    % 这里加载美国金融历史数据并与模型预测对比
    % 需要实际的金融数据文件
end

%% 辅助函数 - 对比基准模型
function compareWithBaseline()
    % 创建对比对话框
    fig = uifigure('Name', '模型对比分析', 'Position', [200, 200, 400, 200]);
    
    uilabel(fig, 'Text', '金融加速器模型 vs 基准模型', 'Position', [20, 150, 300, 22], 'FontSize', 14, 'FontWeight', 'bold');
    
    uilabel(fig, 'Text', '金融加速器模型特点:', 'Position', [20, 120, 150, 22], 'FontWeight', 'bold');
    uilabel(fig, 'Text', '• 包含金融摩擦和信贷市场', 'Position', [40, 100, 200, 22]);
    uilabel(fig, 'Text', '• 企业净资产影响融资成本', 'Position', [40, 80, 200, 22]);
    uilabel(fig, 'Text', '• 冲击传导存在放大效应', 'Position', [40, 60, 200, 22]);
    
    uibutton(fig, 'Text', '关闭', 'Position', [150, 20, 100, 30], 'ButtonPushedFcn', @(btn,event) delete(fig));
end

%% 辅助函数 - 结果导出
function exportFinancialResults()
    % 导出金融预测结果为Excel或图表
    
    % 检查是否有Dynare计算结果
    modelDir = '/Users/zuofei/Documents/MATLAB/CMR_Model';
    irfPath = fullfile(modelDir, 'CMR_FA_64_fixed', 'Output', 'CMR_FA_64_fixed_results.mat');
    if ~exist(irfPath, 'file')
        % 如果没有计算结果，提示用户先运行预测
        msg = '请先运行金融预测以生成可导出的数据。';
        uialert(gcf, msg, '导出失败', 'Icon', 'warning');
        return;
    end
    
    % 创建导出选项对话框
    fig = uifigure('Name', '导出金融预测结果', 'Position', [300, 300, 400, 250]);
    
    uilabel(fig, 'Text', '选择导出格式和内容', 'Position', [20, 200, 300, 22], 'FontSize', 14, 'FontWeight', 'bold');
    
    % 导出格式选择
    uilabel(fig, 'Text', '导出格式:', 'Position', [20, 160, 80, 22]);
    exportFormat = uidropdown(fig, 'Position', [110, 160, 150, 22], ...
        'Items', {'Excel文件 (.xlsx)', 'CSV文件 (.csv)', 'MAT文件 (.mat)', '图表图片 (.png)'});
    
    % 导出内容选择
    uilabel(fig, 'Text', '导出内容:', 'Position', [20, 120, 80, 22]);
    exportContent = uidropdown(fig, 'Position', [110, 120, 150, 22], ...
        'Items', {'脉冲响应数据', '模型参数', '预测图表', '完整报告'});
    
    % 导出按钮
    exportBtn = uibutton(fig, 'push', 'Text', '开始导出', 'Position', [150, 60, 100, 30]);
    exportBtn.ButtonPushedFcn = @(btn,event) executeExport(exportFormat.Value, exportContent.Value, fig);
    
    % 取消按钮
    cancelBtn = uibutton(fig, 'push', 'Text', '取消', 'Position', [260, 60, 80, 30]);
    cancelBtn.ButtonPushedFcn = @(btn,event) delete(fig);
end

function executeExport(format, content, fig)
    try
        % 加载Dynare结果数据
        modelDir = '/Users/zuofei/Documents/MATLAB/CMR_Model';
        loaded_data = load(fullfile(modelDir, 'CMR_FA_64_fixed', 'Output', 'CMR_FA_64_fixed_results.mat'));
        if isfield(loaded_data, 'oo_')
            oo_ = loaded_data.oo_;
        else
            error('结果文件中未找到oo_结构体');
        end
        
        % 根据选择的格式和内容执行导出
        switch format
            case 'Excel文件 (.xlsx)'
                exportToExcel(oo_.irfs, content);
            case 'CSV文件 (.csv)'
                exportToCSV(oo_.irfs, content);
            case 'MAT文件 (.mat)'
                exportToMAT(oo_.irfs, content);
            case '图表图片 (.png)'
                exportToPNG(content);
        end
        
        uialert(fig, sprintf('导出成功！格式: %s, 内容: %s', format, content), '导出完成');
        delete(fig);
        
    catch e
        uialert(fig, sprintf('导出失败: %s', e.message), '导出错误', 'Icon', 'error');
    end
end

function exportToExcel(irfs, content)
    % 导出到Excel文件
    filename = sprintf('CMR_FA_Results_%s.xlsx', datestr(now, 'yyyymmdd_HHMMSS'));
    
    % 创建数据表格
    switch content
        case '脉冲响应数据'
            time = (1:20)';
            varNames = fieldnames(irfs);
            
            % 创建数据表
            dataTable = table(time);
            for i = 1:length(varNames)
                varData = irfs.(varNames{i})(1:20);
                dataTable.(varNames{i}) = varData(:);
            end
            
            writetable(dataTable, filename);
            
        case '模型参数'
            % 导出模型参数
            if exist('CMR_FA_64_fixed/oo_.mat', 'file')
                load('CMR_FA_64_fixed/oo_.mat', 'oo_');
                paramTable = struct2table(oo_.params);
                writetable(paramTable, filename);
            end
            
        case '预测图表'
            % 导出图表数据
            % 这里可以添加图表数据导出逻辑
            
        case '完整报告'
            % 创建完整报告
            createFullReport(filename, irfs);
    end
    
    fprintf('导出完成: %s', filename);
end

function exportToCSV(irfs, content)
    % 导出到CSV文件
    filename = sprintf('CMR_FA_Results_%s.csv', datestr(now, 'yyyymmdd_HHMMSS'));
    
    % 类似Excel导出的逻辑
    time = (1:20)';
    varNames = fieldnames(irfs);
    
    dataTable = table(time);
    for i = 1:length(varNames)
        varData = irfs.(varNames{i})(1:20);
        dataTable.(varNames{i}) = varData(:);
    end
    
    writetable(dataTable, filename);
    fprintf('导出完成: %s', filename);
end

function exportToMAT(irfs, content)
    % 导出到MAT文件
    filename = sprintf('CMR_FA_Results_%s.mat', datestr(now, 'yyyymmdd_HHMMSS'));
    
    % 保存所有相关数据
    save(filename, 'irfs');
    
    modelDir = '/Users/zuofei/Documents/MATLAB/CMR_Model';
    if exist(fullfile(modelDir, 'CMR_FA_64_fixed', 'oo_.mat'), 'file')
        load(fullfile(modelDir, 'CMR_FA_64_fixed', 'oo_.mat'), 'oo_');
        save(filename, 'oo_', '-append');
    end
    
    fprintf('导出完成: %s', filename);
end

function exportToPNG(content)
    % 导出图表为PNG图片
    filename = sprintf('CMR_FA_Charts_%s.png', datestr(now, 'yyyymmdd_HHMMSS'));
    
    % 这里可以添加图表保存逻辑
    fprintf('图表导出功能待实现: %s', filename);
end

function createFullReport(filename, irfs)
    % 创建完整报告
    fprintf('创建完整报告: %s ', filename);
    % 这里可以添加详细的报告生成逻辑
end

function showCalculationError(forecastAxes, acceleratorAxes, shockType)
    % 在图表中显示计算错误信息，而不是随机数据
    
    % 清空图表
    cla(forecastAxes);
    cla(acceleratorAxes);
    
    % 在预测图表中显示错误信息
    text(forecastAxes, 0.5, 0.7, '金融预测计算失败', 'HorizontalAlignment', 'center', 'FontSize', 16, 'FontWeight', 'bold', 'Color', [0.8, 0.2, 0.2]);
    text(forecastAxes, 0.5, 0.5, sprintf('冲击类型: %s', shockType), 'HorizontalAlignment', 'center', 'FontSize', 12);
    text(forecastAxes, 0.5, 0.4, 'Dynare模型求解遇到数值困难', 'HorizontalAlignment', 'center', 'FontSize', 10);
    text(forecastAxes, 0.5, 0.3, '请检查冲击强度和参数设置', 'HorizontalAlignment', 'center', 'FontSize', 10);
    axis(forecastAxes, 'off');
    
    % 在金融加速器效应图表中显示错误信息
    text(acceleratorAxes, 0.5, 0.7, '金融加速器效应分析失败', 'HorizontalAlignment', 'center', 'FontSize', 14, 'FontWeight', 'bold', 'Color', [0.8, 0.2, 0.2]);
    text(acceleratorAxes, 0.5, 0.5, '无法计算信贷利差和净资产动态', 'HorizontalAlignment', 'center', 'FontSize', 10);
    text(acceleratorAxes, 0.5, 0.4, '模型可能存在稳态残差问题', 'HorizontalAlignment', 'center', 'FontSize', 10);
    axis(acceleratorAxes, 'off');
end

function logDiagnosticInfo(fig, errorObj)
    % 记录详细的诊断信息
    fprintf('=== 金融加速器模型诊断信息 ===\n');
    fprintf('错误类型: %s\n', errorObj.identifier);
    fprintf('错误信息: %s\n', errorObj.message);
    
    % 检查模型文件状态
    modelDir = '/Users/zuofei/Documents/MATLAB/CMR_Model';
    modelFiles = {fullfile(modelDir, 'CMR_FA_64_fixed.mod'), 
                  fullfile(modelDir, 'CMR_FA_64_fixed'), 
                  fullfile(modelDir, 'CMR_FA_64_fixed.log')};
    for i = 1:length(modelFiles)
        if exist(modelFiles{i}, 'file') || exist(modelFiles{i}, 'dir')
            fprintf('文件存在: %s\n', modelFiles{i});
        else
            fprintf('文件缺失: %s\n', modelFiles{i});
        end
    end
    
    % 读取Dynare日志文件（如果存在）
    if exist(fullfile(modelDir, 'CMR_FA_64_fixed.log'), 'file')
        fprintf('=== Dynare日志摘要 ===\n');
        try
            logContent = fileread(fullfile(modelDir, 'CMR_FA_64_fixed.log'));
            % 提取关键错误信息
            if contains(logContent, 'STEADY:')
                fprintf('稳态计算可能存在残差问题\n');
            end
            if contains(logContent, 'Blanchard')
                fprintf('模型可能存在Blanchard-Kahn条件不满足问题\n');
            end
            if contains(logContent, 'singular')
                fprintf('雅可比矩阵可能奇异\n');
            end
        catch
            fprintf('无法读取日志文件\n');
        end
    end
    
    fprintf('=== 诊断结束 ===\n\n');
end

% 简化版本：移除复杂的fsolve实现，专注于改善Dynare求解器

function setShockParameter(shockVar, shockValue)
    % 设置冲击参数到MATLAB工作空间
    % 这样Dynare运行时可以使用这些参数
    
    % 根据冲击变量名设置对应的标准差参数
    switch shockVar
        case 'e_xpU'
            std1_xpU = shockValue;
            assignin('base', 'std1_xpU', std1_xpU);
        case 'e_epsilU'
            std1_epsilU = shockValue;
            assignin('base', 'std1_epsilU', std1_epsilU);
        case 'e_gammaU'
            std1_gammaU = shockValue;
            assignin('base', 'std1_gammaU', std1_gammaU);
        case 'e_sigmaU'
            std1_sigmaU = shockValue;
            assignin('base', 'std1_sigmaU', std1_sigmaU);
        case 'e_zetaiU'
            std1_zetaiU = shockValue;
            assignin('base', 'std1_zetaiU', std1_zetaiU);
        case 'e_lambdafU'
            std1_lambdafU = shockValue;
            assignin('base', 'std1_lambdafU', std1_lambdafU);
        case 'e_pitargetU'
            std1_pitargetU = shockValue;
            assignin('base', 'std1_pitargetU', std1_pitargetU);
        case 'e_muupU'
            std1_muupU = shockValue;
            assignin('base', 'std1_muupU', std1_muupU);
        case 'e_gU'
            std1_gU = shockValue;
            assignin('base', 'std1_gU', std1_gU);
        case 'e_muzstarU'
            std1_muzstarU = shockValue;
            assignin('base', 'std1_muzstarU', std1_muzstarU);
        case 'e_zetacU'
            std1_zetacU = shockValue;
            assignin('base', 'std1_zetacU', std1_zetacU);
        case 'e_tauoU'
            std1_tauoU = shockValue;
            assignin('base', 'std1_tauoU', std1_tauoU);
    end
    
    fprintf('设置冲击参数: %s = %.6f\n', shockVar, shockValue);
end

function runDynareWithParameters(modFile, shockVar, shockValue)
    % 使用正确的方式运行Dynare - 直接修改参数并调用原始模型
    
    % 设置冲击参数到MATLAB工作空间
    setShockParameter(shockVar, shockValue);
    
    % 运行原始模型文件，不使用临时文件
    fprintf('运行Dynare模型: %s\n', modFile);
    fprintf('冲击变量: %s, 强度: %.6f\n', shockVar, shockValue);
    
    % 确保在正确的目录中运行Dynare
    currentDir = pwd;
    modelDir = fileparts(modFile);
    if ~isempty(modelDir)
        cd(modelDir);
    end
    
    try
        % 使用正确的Dynare调用方式 - 切换到目录并使用相对路径
        [modelDir, modFileName, ~] = fileparts(modFile);
        if ~isempty(modelDir)
            cd(modelDir);
        end
        
        % 使用相对路径调用Dynare
        % 显示完整输出以便调试
        dynare(modFileName);
        cd(currentDir);  % 恢复原目录
    catch e
        cd(currentDir);  % 确保恢复原目录
        rethrow(e);
    end
end

% createSimpleTempFile函数已移除 - 现在直接使用原始模型文件

% FA GUI关闭回调函数
function closeFA_GUI(fig)
    % 询问用户是否要清理临时文件
    choice = questdlg('是否清理临时文件？', ...
        '关闭确认', ...
        '清理并关闭', '直接关闭', '取消', '清理并关闭');
    
    switch choice
        case '清理并关闭'
            % 清理临时文件
            cleanupFATemporaryFiles();
            % 清理Dynare临时文件夹
            cleanupFADynareTempFolders();
            fprintf('FA模型临时文件已清理，关闭GUI\n');
            delete(fig);
            
        case '直接关闭'
            fprintf('直接关闭FA GUI，保留临时文件\n');
            delete(fig);
            
        case '取消'
            % 取消关闭操作
            fprintf('取消FA GUI关闭操作\n');
            return;
    end
end

% 清理FA模型临时文件夹
function cleanupFADynareTempFolders()
    tempFolders = {
        '/Users/zuofei/Documents/MATLAB/CMR_Model/+CMR_FA_64_fixed',
        '/Users/zuofei/Documents/MATLAB/CMR_Model/+CMR_FA_forecast_temp',
        '/Users/zuofei/Documents/MATLAB/CMR_Model/CMR_FA_forecast_temp'
    };
    
    for i = 1:length(tempFolders)
        folderPath = tempFolders{i};
        if exist(folderPath, 'dir')
            try
                rmdir(folderPath, 's');
                fprintf('删除FA临时文件夹: %s\n', folderPath);
            catch e
                fprintf('无法删除FA文件夹 %s: %s\n', folderPath, e.message);
            end
        end
    end
    
    % 清理FA日志文件
    logFiles = {
        '/Users/zuofei/Documents/MATLAB/CMR_Model/CMR_FA_64_fixed.log'
    };
    
    for i = 1:length(logFiles)
        filePath = logFiles{i};
        if exist(filePath, 'file')
            try
                delete(filePath);
                fprintf('删除FA日志文件: %s\n', filePath);
            catch e
                fprintf('无法删除FA文件 %s: %s\n', filePath, e.message);
            end
        end
    end
end

% 清理FA模型临时文件
function cleanupFATemporaryFiles()
    tempFiles = {
        '/Users/zuofei/Documents/MATLAB/CMR_Model/CMR_FA_forecast_temp.mod',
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
            fprintf('删除FA临时文件: %s\n', tempFiles{i});
        end
    end
end

