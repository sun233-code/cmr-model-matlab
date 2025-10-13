function economicData = load_fred_data()
% LOAD_FRED_DATA 从FRED CSV文件加载美国宏观经济历史数据
% 数据文件应位于 /Users/zuofei/Documents/MATLAB/Forecast/USAdata/ 目录下

% 检查数据目录是否存在
dataDir = '/Users/zuofei/Documents/MATLAB/Forecast/USAdata/';
if ~exist(dataDir, 'dir')
    error('数据目录不存在: %s', dataDir);
end

% 定义要加载的数据文件
files = {
    'A191RL1Q225SBEA.csv', 'GDP_Growth', 'GDP增长率(%)';
    'CPIAUCSL.csv',        'CPI',        'CPI指数';
    'FEDFUNDS.csv',        'FedFunds',   '联邦基金利率(%)';
    'UNRATE.csv',          'Unemployment', '失业率(%)';
    'GS10.csv',            'GS10',       '10年期国债利率(%)';
    'BAA10Y.csv',          'BAA10Y',     '企业债利差(基点)';
    'INDPRO.csv',          'Industrial', '工业生产指数'
};

% 初始化数据表
economicData = table();

% 加载每个数据文件
for i = 1:size(files, 1)
    filename = files{i,1};
    varname = files{i,2};
    desc = files{i,3};
    
    filepath = fullfile(dataDir, filename);
    
    if ~exist(filepath, 'file')
        fprintf('警告: 文件不存在: %s\n', filename);
        continue;
    end
    
    % 读取CSV文件
    try
        opts = detectImportOptions(filepath);
        opts.VariableNames = {'Date', varname};
        opts = setvartype(opts, varname, 'double');
        
        tempData = readtable(filepath, opts);
        
        % 转换日期格式
        if iscell(tempData.Date)
            tempData.Date = datetime(tempData.Date, 'InputFormat', 'yyyy-MM-dd');
        end
        
        % 如果是CPI数据，计算年化通胀率
        if strcmp(varname, 'CPI')
            tempData.CPI_Inflation = [NaN; (tempData.CPI(2:end) ./ tempData.CPI(1:end-1) - 1) * 100 * 4];
        end
        
        % 重命名GDP增长率列
        if strcmp(varname, 'GDP_Growth')
            tempData.Properties.VariableNames{'GDP_Growth'} = 'GDP_Growth_Pct';
        end
        
        % 合并到主数据表
        if isempty(economicData)
            economicData = tempData;
        else
            economicData = outerjoin(economicData, tempData, 'Keys', 'Date', 'MergeKeys', true);
        end
        
        fprintf('已加载: %s (%s)\n', desc, filename);
        
    catch e
        fprintf('错误加载文件 %s: %s\n', filename, e.message);
    end
end

% 筛选2000-2020年的数据
startDate = datetime(2000,1,1);
endDate = datetime(2020,12,31);
economicData = economicData(economicData.Date >= startDate & economicData.Date <= endDate, :);

% 按日期排序
economicData = sortrows(economicData, 'Date');

% 保存处理后的数据
save('us_economic_data.mat', 'economicData');

fprintf('经济历史数据已处理并保存到 us_economic_data.mat\n');
fprintf('数据期间: %s 至 %s\n', datestr(min(economicData.Date)), datestr(max(economicData.Date)));
fprintf('包含变量: %s\n', strjoin(economicData.Properties.VariableNames, ', '));

end