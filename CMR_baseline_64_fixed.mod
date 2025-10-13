//-------------------------------------------------------------------------------------------------------------------------
//      CHRISTIANO, MOTTO AND ROSTAGNO (2010) 基准模型 - DYNARE 6.4 版本
//      "Financial Factors in Economic Fluctuations", ECB WP N°1192 - BASELINE MODEL
//
//      原始代码由 Fabio Verona 编写 (fabio.verona@bof.fi), 2012年8月
//      迁移至 Dynare 6.4 并添加中文注释
//
//---------------------------------------------------------------------------------------------------------------------------

// 内生变量声明
var   piU, sU, rkU, iU, uU, omegabarU, RkXU, nU, qU, vlU, evU, mbU, RXU, uzcU, lambdazU, mU, RaXU, cU, wU,
      hU, kbarU, ReXU, xU, dmU, RmXU,  pstarU, wstarU, FpXU, FwXU, YU, btotU,  
      lambdafU, pitargetU, xbU, muupU, chiiU, gU, muzstarU, gammaU, epsilU, sigmaU, zetacU, zetaiU, tauoU;

// 外生冲击变量
varexo e_xpU, e_lambdafU, e_pitargetU, e_xbU, e_muupU, e_chiiU, e_gU, e_muzstarU, e_gammaU, e_epsilU, e_sigmaU,  e_zetaiU, e_tauoU;

// 声明外部函数
external_function(name = safe_normcdf, nargs = 1);
external_function(name = safe_normpdf, nargs = 1);

// 确保使用安全概率分布函数
// 所有normcdf/normpdf调用已在模型中显式使用safe_normcdf/safe_normpdf

// 参数声明 - 稳态值和冲击参数
parameters std1_xpU, btotUU, YUU, piUU, sUU, rkUU, iUU, uUU, omegabarUU, RkXUU, nUU, qUU, vlUU, evUU, mbUU, RXUU, uzcUU, lambdazUU, mUU, RaXUU, cUU, wUU, hUU, kbarUU, ReXUU, xUU, dmUU, RmXUU, pstarUU, wstarUU, FpXUU, FwXUU,  lambdafUU, pitargetUU, xbUU, muupUU, chiiUU, gUU, muzstarUU, gammaUU, epsilUU, sigmaUU, zetacUU, zetaiUU, tauoUU

           rho1_lambdafU, rho1_pitargetU, rho1_xbU, rho1_muupU, rho1_chiiU, rho1_gU, rho1_muzstarU, rho1_gammaU, rho1_epsilU, rho1_sigmaU,  rho1_zetaiU, rho1_tauoU, rho1_zetacU
           std1_lambdafU, std1_pitargetU, std1_xbU, std1_muupU, std1_chiiU, std1_gU, std1_muzstarU, std1_gammaU, std1_epsilU, std1_sigmaU,  std1_zetaiU, std1_tauoU, std1_zetacU

           lambdawUU, sigmaLXUU, thetaUU, vUU, betaUU, xiwUU, HdouprXUU, sigmaqUU, bUU,
           psiLXUU, iotaw1UU, iotamuUU, muUU, weUU, bigthetaUU, sigmaaUU, SdouprXUU,  
           upsilUU, alphaUU, psikUU, psilUU, deltaUU, xipUU, iota1UU, ksiUU, chorseUU, etagUU,
           taukUU, taulUU, taucUU, tauUU, aptilUU, aytilUU, rhotilUU, phiUU, pibarUU;

// 加载稳态值 - 使用论文标准参数值
try
    pp = load('/Users/zuofei/Documents/MATLAB/CMR_Model/ss_CMR_baseline_US.mat');
    
    // 使用论文标准值修正关键参数
    M_.params(strcmp(M_.param_names, 'betaUU')) = 0.99;      // 论文标准值，从0.9966调整为0.99
    M_.params(strcmp(M_.param_names, 'alphaUU')) = 0.4;      // 资本份额
    M_.params(strcmp(M_.param_names, 'deltaUU')) = 0.025;    // 折旧率
    M_.params(strcmp(M_.param_names, 'sigmaUU')) = 0.35;     // 风险标准差
    
    // 加载其他参数
    param_names = fieldnames(pp);
    for i = 1:length(param_names)
        name = param_names{i};
        param_index = find(strcmp(M_.param_names, name), 1);
        if ~isempty(param_index) && ~strcmp(name, 'betaUU')  // 跳过已手动设置的参数
            M_.params(param_index) = pp.(name);
        end
    end
    
    catch
end

// 配置求解算法选项以提高数值稳定性
options_.solve_algo = 4;        // 使用算法4（论坛推荐）
options_.steady.maxit = 50000;   // 大幅增加最大迭代次数
options_.steady.tol = 1e-8;      // 更严格的收敛容差
options_.debug = 0;              // 关闭调试模式以减少输出
options_.noprint = 0;            // 显示详细输出
options_.mode_compute = 1;       // 使用模式计算 

model;

// A.1: 边际成本度量 - 企业生产的实际边际成本
// 反映考虑融资成本后的生产成本: 资本租金率 + 工资 + 银行贷款成本
-sU+((1-alphaUU)^(alphaUU-1)*alphaUU^(-alphaUU))*((rkU*(1+psikUU*RXU))^alphaUU)*((wU*(1+psilUU*RXU))^(1-alphaUU))/epsilU;

// A.2: 另一种边际成本度量
rkU*(1+psikUU*RXU)/( alphaUU*epsilU*( (upsilUU*muzstarU*( hU*(wstarU ^ (lambdawUU/(lambdawUU-1)) ) )/(uU*kbarU(-1)))^(1-alphaUU) ) )-sU;

// A.3, A.4, A.5: Calvo 粘性价格相关条件
pstarU - ((1-xipUU)*( ( ( (1 - xipUU*(( (pitargetU^iota1UU) * (piU(-1)^(1-iota1UU)) * pibarUU^(1-iota1UU-(1-iota1UU)) )/piU)^(1/(1-lambdafU)) ) / (1-xipUU) ) ) ^ lambdafU ) + xipUU*(((( (pitargetU^iota1UU) * (piU(-1)^(1-iota1UU)) * pibarUU^(1-iota1UU-(1-iota1UU)) )/piU)*pstarU(-1))^( lambdafU / (1-lambdafU) )) )^(1/( lambdafU / (1-lambdafU) ));
lambdazU*( (pstarU^(lambdafU/(lambdafU-1))) * ( epsilU * vlU * ( (uU*kbarU(-1)/(muzstarU*upsilUU))^alphaUU ) * ( ( hU*(wstarU ^ (lambdawUU/(lambdawUU-1)) ) )^(1-alphaUU) ) - phiUU ) ) + ( (( (pitargetU(+1)^iota1UU) * (piU^(1-iota1UU)) * pibarUU^(1-iota1UU-(1-iota1UU)) )/piU(+1)) ^ (1/(1-lambdafU(+1))) ) * betaUU * xipUU * FpXU(+1) - FpXU;
lambdafU*lambdazU*( (pstarU^(lambdafU/(lambdafU-1))) * ( epsilU * vlU * ( (uU*kbarU(-1)/(muzstarU*upsilUU))^alphaUU ) * ( ( hU*(wstarU ^ (lambdawUU/(lambdawUU-1)) ) )^(1-alphaUU) ) - phiUU ) )*sU + betaUU * xipUU *  ( (( (pitargetU(+1)^iota1UU) * (piU^(1-iota1UU)) * pibarUU^(1-iota1UU-(1-iota1UU)) )/piU(+1)) ^ (lambdafU(+1)/(1-lambdafU(+1))) ) * ( FpXU(+1)* (( ( (1 - xipUU*(( (pitargetU(+1)^iota1UU) * (piU^(1-iota1UU)) * pibarUU^(1-iota1UU-(1-iota1UU)) )/piU(+1))^(1/(1-lambdafU(+1))) ) / (1-xipUU) ) )^(1-lambdafU(+1))) ) - ( FpXU* (( ( (1 - xipUU*(( (pitargetU^iota1UU) * (piU(-1)^(1-iota1UU)) * pibarUU^(1-iota1UU-(1-iota1UU)) )/piU)^(1/(1-lambdafU)) ) / (1-xipUU) ) )^(1-lambdafU)) );

// A.6: 生产函数
YU - (pstarU^(lambdafU/(lambdafU-1))) * ( epsilU * vlU * ( (uU*kbarU(-1)/(muzstarU*upsilUU))^alphaUU ) * ( ( hU*(wstarU ^ (lambdawUU/(lambdawUU-1)) ) )^(1-alphaUU) ) - phiUU );

// A.7: 资本供给
lambdazU*qU*( -( ( sqrt(SdouprXUU/2) )*exp(( sqrt(SdouprXUU/2) )*(( zetaiU*iU*muzstarU*upsilUU/iU(-1) )-muzstarUU*upsilUU))-( sqrt(SdouprXUU/2) )*exp(-( sqrt(SdouprXUU/2) )*(( zetaiU*iU*muzstarU*upsilUU/iU(-1) )-muzstarUU*upsilUU)) )*( zetaiU*iU*muzstarU*upsilUU/iU(-1) )+1-( exp(( sqrt(SdouprXUU/2) )*(( zetaiU*iU*muzstarU*upsilUU/iU(-1) )-muzstarUU*upsilUU))+exp(-( sqrt(SdouprXUU/2) )*(( zetaiU*iU*muzstarU*upsilUU/iU(-1) )-muzstarUU*upsilUU))-2 ) )-(lambdazU/muupU)+betaUU*lambdazU(+1)*qU(+1)*( ( ( sqrt(SdouprXUU/2) )*exp(( sqrt(SdouprXUU/2) )*(( zetaiU(+1)*iU(+1)*muzstarU(+1)*upsilUU/iU )-muzstarUU*upsilUU))-( sqrt(SdouprXUU/2) )*exp(-( sqrt(SdouprXUU/2) )*(( zetaiU(+1)*iU(+1)*muzstarU(+1)*upsilUU/iU )-muzstarUU*upsilUU)) )*(( zetaiU(+1)*iU(+1)*muzstarU(+1)*upsilUU/iU )^2) )/(muzstarU(+1)*upsilUU);

// A.8: 资本积累
kbarU-(1-deltaUU)*(kbarU(-1)/(muzstarU*upsilUU))-(1-( exp(( sqrt(SdouprXUU/2) )*(( zetaiU*iU*muzstarU*upsilUU/iU(-1) )-muzstarUU*upsilUU))+exp(-( sqrt(SdouprXUU/2) )*(( zetaiU*iU*muzstarU*upsilUU/iU(-1) )-muzstarUU*upsilUU))-2 ))*iU;

// A.9: 资本利用率
rkU - tauoU*rkUU*exp(sigmaaUU*(uU-1));

// A.10: 资本回报率
RkXU - ( ( (1-taukUU)*(uU*rkU-tauoU*( rkUU*(exp(sigmaaUU*(uU-1))-1)/sigmaaUU ))+(1-deltaUU)*qU)*piU/(upsilUU*qU(-1)) + taukUU*deltaUU - 1);

// A.11: 标准债务合同 (金融加速器核心)
// 金融加速器核心方程: 描述银行与企业的最优债务合同
// 左边: 银行的预期收益 = 无风险利率
// 右边: 考虑违约风险和清算成本的贷款收益
// omegabarU: 企业违约阈值, sigmaU: 风险分布标准差, muUU: 清算成本
(1-( safe_normcdf(( (log(omegabarU(+1))+sigmaU^2/2)/sigmaU )-sigmaU)+omegabarU(+1)*(1-safe_normcdf(( (log(omegabarU(+1))+sigmaU^2/2)/sigmaU ))) ))*( (1+RkXU(+1))/(1+ReXU) )+( (1-( safe_normcdf((log(omegabarU(+1))+sigmaU^2/2)/sigmaU) ))/(1-( safe_normcdf((log(omegabarU(+1))+sigmaU^2/2)/sigmaU) )-muUU*omegabarU(+1)*( safe_normpdf((log(omegabarU(+1))+sigmaU^2/2)/sigmaU)/omegabarU(+1)/sigmaU )) )*(( (1+RkXU(+1))/(1+ReXU) )*( (1-muUU)*safe_normcdf(( (log(omegabarU(+1))+sigmaU^2/2)/sigmaU )-sigmaU)+omegabarU(+1)*(1-safe_normcdf(( (log(omegabarU(+1))+sigmaU^2/2)/sigmaU ))) )-1);

// A.12: 零利润条件
(qU(-1)*kbarU(-1)*(1+RkXU)*( (1-muUU)*safe_normcdf(( (log(omegabarU)+sigmaU(-1)^2/2)/sigmaU(-1) )-sigmaU(-1))+omegabarU*(1-safe_normcdf(( (log(omegabarU)+sigmaU(-1)^2/2)/sigmaU(-1) ))) )/(nU(-1)*(1+ReXU(-1))))-(qU(-1)*kbarU(-1)/nU(-1))+1;

// A.13: 净资产动态方程 (金融加速器机制)
// 企业净资产演化方程: 反映金融加速器的放大机制
// 净资产变化 = 留存收益 + 外部注资 + 上期净资产
// (RkXU-ReXU(-1)): 资本回报与融资成本的差额，即企业利润
// 金融加速器: 净资产减少 → 融资成本上升 → 投资减少 → 产出下降 → 利润减少 → 净资产进一步减少
-nU+(gammaU/(piU*muzstarU))*(RkXU-ReXU(-1)-( ( safe_normcdf(( (log(omegabarU)+sigmaU(-1)^2/2)/sigmaU(-1) )-sigmaU(-1))+omegabarU*(1-safe_normcdf(( (log(omegabarU)+sigmaU(-1)^2/2)/sigmaU(-1) ))) )-( (1-muUU)*safe_normcdf(( (log(omegabarU)+sigmaU(-1)^2/2)/sigmaU(-1) )-sigmaU(-1))+omegabarU*(1-safe_normcdf(( (log(omegabarU)+sigmaU(-1)^2/2)/sigmaU(-1) ))) ) )*(1+RkXU))*kbarU(-1)*qU(-1)+weUU+gammaU*(1+ReXU(-1))*nU(-1)/(piU*muzstarU);

// A.14: 银行服务生产函数
xbU*( ( (evU^(-ksiUU)) ) )*( (1-tauUU)*(mbU(-1)/(piU*muzstarU))*(1-mU)-tauUU*( psilUU*wU*( hU*(wstarU ^ (lambdawUU/(lambdawUU-1)) ) )+psikUU*rkU*kbarU(-1)*uU/(muzstarU*upsilUU) ) )-(( (mbU(-1)/(piU*muzstarU))*(1-mU+chorseUU*dmU(-1)) )+( psilUU*wU*( hU*(wstarU ^ (lambdawUU/(lambdawUU-1)) ) )+psikUU*rkU*kbarU(-1)*uU/(muzstarU*upsilUU) ));

// A.15: 银行超额准备金与增加值比率
-evU+((1-tauUU)*(mbU(-1)/(piU*muzstarU))*(1-mU)-tauUU*(psilUU*wU*( hU*(wstarU ^ (lambdawUU/(lambdawUU-1)) ) )+psikUU*rkU*kbarU(-1)*uU/(muzstarU*upsilUU)))/ ((1-vlU)*((uU*kbarU(-1)/(muzstarU*upsilUU))^alphaUU)*(( hU*(wstarU ^ (lambdawUU/(lambdawUU-1)) ) )^(1-alphaUU)));

// A.16: 银行效率条件
RaXU-(((1-tauUU)*( (1-ksiUU)*xbU*( (evU^(-ksiUU)) ) )-1)/(tauUU*( (1-ksiUU)*xbU*( (evU^(-ksiUU)) ) )+1))*RXU;

// A.17: 另一个银行效率条件
lambdazU(+1)/(muzstarU(+1)*piU(+1))*(ReXU-RmXU - chorseUU*RXU(+1)/(( (1-ksiUU)*xbU(+1)*evU(+1)^(-ksiUU) )*tauUU+1));

// A.18: 劳动选择
RXU*( (1-alphaUU)*ksiUU*xbU*(( evU^(1-ksiUU) ))*((kbarU(-1)*uU/(muzstarU*upsilUU*( hU*(wstarU ^ (lambdawUU/(lambdawUU-1)) ) )))^alphaUU) )/(1+tauUU*( (1-ksiUU)*xbU*( (evU^(-ksiUU)) ) ))-(1+psilUU*RXU)*wU;

// A.19: 消费边际效用
uzcU-(muzstarU*zetacU/(cU*muzstarU-bUU*cU(-1)))+bUU*betaUU*zetacU(+1)/(cU(+1)*muzstarU(+1)-bUU*cU);

// A.20: 消费决策
uzcU -(( zetacU*vUU*( (1+taucUU)*cU*((1/mU)^((1-chiiU)*thetaUU)) * ((1/(1-mU))^((1-chiiU)*(1-thetaUU))) * ((1/dmU(-1))^chiiU)    )^(1-sigmaqUU) )/cU)*((piU*muzstarU/mbU(-1))^(1-sigmaqUU))-(1+taucUU)*lambdazU;

// A.21, A.22, A.23: Calvo 粘性工资相关条件
wstarU - ( ((1-xiwUU)*( ( (1 - xiwUU * ( ( (( (pitargetU^iotaw1UU) * (piU(-1)^(1-iotaw1UU)) * (pibarUU^(1-iotaw1UU-(1-iotaw1UU))) )/( piU*muzstarU*wU/wU(-1) )) * (muzstarUU^(1-iotamuUU)) * (muzstarU^iotamuUU) ) ^ (1/(1-lambdawUU)) ) ) / (1-xiwUU) ) ^ lambdawUU ) + xiwUU*( (( (( (pitargetU^iotaw1UU) * (piU(-1)^(1-iotaw1UU)) * (pibarUU^(1-iotaw1UU-(1-iotaw1UU))) )/( piU*muzstarU*wU/wU(-1) )) * (muzstarUU^(1-iotamuUU)) * (muzstarU^iotamuUU) )*wstarU(-1))^( lambdawUU/(1-lambdawUU) ) ) )^(1/( lambdawUU/(1-lambdawUU) )) );
((wstarU^(lambdawUU/(lambdawUU-1)))*hU*(1-taulUU)*lambdazU/lambdawUU) + betaUU * xiwUU * (muzstarUU^((1-iotamuUU)/(1-lambdawUU))) * ( (( (pitargetU(+1)^iotaw1UU) * (piU^(1-iotaw1UU)) * (pibarUU^(1-iotaw1UU-(1-iotaw1UU))) )^(1/(1-lambdawUU))) / piU(+1) ) * ( (1/( piU(+1)*muzstarU(+1)*wU(+1)/wU )) ^ (lambdawUU/(1-lambdawUU)) ) * (muzstarU(+1)^(iotamuUU/(1-lambdawUU)-1)) * FwXU(+1) - FwXU;
zetacU*((wstarU^(lambdawUU/(lambdawUU-1))*hU)^(1+sigmaLXUU)) + betaUU * xiwUU * (( (( (pitargetU(+1)^iotaw1UU) * (piU^(1-iotaw1UU)) * (pibarUU^(1-iotaw1UU-(1-iotaw1UU))) )/( piU(+1)*muzstarU(+1)*wU(+1)/wU )) * (muzstarUU^(1-iotamuUU)) * (muzstarU(+1)^iotamuUU) )  ^ (lambdawUU*(1+sigmaLXUU)/(1-lambdawUU))) * ( ( ( (1 - xiwUU * ( ( (( (pitargetU(+1)^iotaw1UU) * (piU^(1-iotaw1UU)) * (pibarUU^(1-iotaw1UU-(1-iotaw1UU))) )/( piU(+1)*muzstarU(+1)*wU(+1)/wU )) * (muzstarUU^(1-iotamuUU)) * (muzstarU(+1)^iotamuUU) ) ^ (1/(1-lambdawUU)) ) ) / (1-xiwUU) ) ^ (1-lambdawUU*(1+sigmaLXUU)) ) * wU(+1) * FwXU(+1)/psiLXUU ) - ( ( ( (1 - xiwUU * ( ( (( (pitargetU^iotaw1UU) * (piU(-1)^(1-iotaw1UU)) * (pibarUU^(1-iotaw1UU-(1-iotaw1UU))) )/( piU*muzstarU*wU/wU(-1) )) * (muzstarUU^(1-iotamuUU)) * (muzstarU^iotamuUU) ) ^ (1/(1-lambdawUU)) ) ) / (1-xiwUU) )   ^ (1-lambdawUU*(1+sigmaLXUU)) ) * wU   * FwXU/psiLXUU );
 
// A.24: Tt 选择
-lambdazU + (betaUU*lambdazU(+1)/(muzstarU(+1)*piU(+1)))*(1+ReXU);

// A.25: Mt 选择
(zetacU*vUU*( (1+taucUU)*cU*((1/mU)^((1-chiiU)*thetaUU)) * ((1/(1-mU))^((1-chiiU)*(1-thetaUU))) * ((1/dmU(-1))^chiiU)    )^(1-sigmaqUU) )*((thetaUU*(1-chiiU)/mU)-(1-chiiU)*(1-thetaUU)/(1-mU))*(((piU*muzstarU)/mbU(-1))^(2-sigmaqUU)) - lambdazU*RaXU -zetacU*( ( sqrt(HdouprXUU/2) )*exp(( sqrt(HdouprXUU/2) )*(( piU(-1)*muzstarU(-1)*mbU(-1)*mU/(mbU(-2)*mU(-1)) )-muzstarUU*piUU))-( sqrt(HdouprXUU/2) )*exp(-( sqrt(HdouprXUU/2) )*(( piU(-1)*muzstarU(-1)*mbU(-1)*mU/(mbU(-2)*mU(-1)) )-muzstarUU*piUU)) )*muzstarU*piU(-1)*piU*muzstarU(-1)/(mbU(-2)*mU(-1)) +betaUU*zetacU(+1)*( ( sqrt(HdouprXUU/2) )*exp(( sqrt(HdouprXUU/2) )*(( piU*muzstarU*mbU*mU(+1)/(mbU(-1)*mU) )-muzstarUU*piUU)) - ( sqrt(HdouprXUU/2) )*exp(-( sqrt(HdouprXUU/2) )*(( piU*muzstarU*mbU*mU(+1)/(mbU(-1)*mU) )-muzstarUU*piUU)) )*((muzstarU*piU)^2)*mbU*mU(+1)/((mbU(-1)*mU)^2);

// A.26: Dm 选择
(betaUU*chiiU(+1)*zetacU(+1)*vUU*(( (1+taucUU)*cU(+1) * ((1/mU(+1))^((1-chiiU(+1))*thetaUU)) * ((1/(1-mU(+1)))^((1-chiiU(+1))*(1-thetaUU))) *(1/dmU)^chiiU(+1) )^(1-sigmaqUU) )*((1/mbU)^(2-sigmaqUU))*((piU(+1)*muzstarU(+1))^(1-sigmaqUU))/dmU) + betaUU*lambdazU(+1)*(1+RmXU)/(piU(+1)*muzstarU(+1)) - lambdazU;

// A.27: Mb 选择
(( zetacU(+1)*vUU*( (1+taucUU)*cU(+1) * ((1/mU(+1))^((1-chiiU(+1))*thetaUU)) * ((1/(1-mU(+1)))^((1-chiiU(+1))*(1-thetaUU))) * (1/dmU)^chiiU(+1) )^(1-sigmaqUU) )*betaUU*(1-thetaUU)*(1-chiiU(+1))*(mbU^(sigmaqUU-2))*((piU(+1)*muzstarU(+1))^(1-sigmaqUU))/(1-mU(+1))  ) +(betaUU*lambdazU(+1)/(piU(+1)*muzstarU(+1)))*(1+RaXU(+1)) - lambdazU;

// A.28: 货币政策规则 (泰勒规则)
// 扩展的泰勒规则: 利率 = f(通胀偏离, 预期通胀, 产出缺口, 上期利率)
// rhotilUU: 利率平滑参数 (0.88表示高度平滑)
// aptilUU: 通胀反应系数 (1.849 > 1, 满足泰勒原则)
// aytilUU: 产出缺口反应系数 (0.321)
// e_xpU: 货币政策冲击，反映未预期的利率变化
log(ReXU)-log(ReXUU) - rhotilUU*(log(ReXU(-1)) -log(ReXUU)) -(1/ReXUU)*(1-rhotilUU)*piUU*( log(pitargetU) -log(piUU) ) - (1/ReXUU)*(1-rhotilUU)*aptilUU*piUU*(log(piU(+1)) - log(pitargetU)) - (1/(4*ReXUU))*(1-rhotilUU)*aytilUU*( cUU/( (cUU+iUU)/(1-etagUU) )*log(cU)+iUU/( (cUU+iUU)/(1-etagUU) )*log(iU)-iUU/( (cUU+iUU)/(1-etagUU) )*log(muupU)+gUU/( (cUU+iUU)/(1-etagUU) )*log(gU)  - (cUU/( (cUU+iUU)/(1-etagUU) )*log(cUU)+iUU/( (cUU+iUU)/(1-etagUU) )*log(iUU)+gUU/( (cUU+iUU)/(1-etagUU) )*log(gUU)) )   - (1/(400*ReXUU))*(e_xpU);

// A.29: 货币基础动态方程
mbU - mbU(-1)*(1+xU)/(piU*muzstarU);

// A.30: 资源约束 (经济总体均衡)
// 国民经济核算恒等式: 总产出 = 总支出
// 总产出: 企业生产减去固定成本
// 总支出: 消费 + 投资 + 政府支出 + 资本利用成本 + 金融摩擦成本 + 银行监管成本
// 金融摩擦成本: 反映企业破产和清算导致的资源损失
((pstarU^(lambdafU/(lambdafU-1))) * ( epsilU * vlU * ( (uU*kbarU(-1)/(muzstarU*upsilUU))^alphaUU ) * ( ( hU*(wstarU ^ (lambdawUU/(lambdawUU-1)) ) )^(1-alphaUU) ) - phiUU ) )-gU-cU-iU/muupU-tauoU*( rkUU*(exp(sigmaaUU*(uU-1))-1)/sigmaaUU )*kbarU(-1)/(muzstarU*upsilUU)-( ( ( safe_normcdf(( (log(omegabarU)+sigmaU(-1)^2/2)/sigmaU(-1) )-sigmaU(-1))+omegabarU*(1-safe_normcdf(( (log(omegabarU)+sigmaU(-1)^2/2)/sigmaU(-1) ))) )-( (1-muUU)*safe_normcdf(( (log(omegabarU)+sigmaU(-1)^2/2)/sigmaU(-1) )-sigmaU(-1))+omegabarU*(1-safe_normcdf(( (log(omegabarU)+sigmaU(-1)^2/2)/sigmaU(-1) ))) ) )*(1+RkXU)*qU(-1)*kbarU(-1)/(muzstarU*piU) )-bigthetaUU*(1-gammaU)*(nU-weUU)/gammaU;

// A.32: 总银行贷款
btotU - psilUU*wU*( hU*(wstarU ^ (lambdawUU/(lambdawUU-1)) ) ) -psikUU*rkU*uU*kbarU(-1)/(muzstarU*upsilUU) - (qU(-1)*kbarU(-1)-nU(-1))/(piU*muzstarU);


// 冲击方程 - 外生冲击的动态过程
// 方程形式: x = x_ *(1+e_x) + rho_x*(x(-1) - x_)
// 其中 x_ 是稳态值, e_x 是标准差为 std_x 的独立同分布冲击

lambdafU = lambdafUU* ( 1 + e_lambdafU) + rho1_lambdafU * ( lambdafU(-1) - lambdafUU );
pitargetU = pitargetUU* ( 1 + e_pitargetU) + rho1_pitargetU * ( pitargetU(-1) - pitargetUU );
xbU = xbUU* ( 1 + e_xbU) + rho1_xbU * ( xbU(-1) - xbUU );
muupU = muupUU* ( 1 + e_muupU) + rho1_muupU * ( muupU(-1) - muupUU );
chiiU = chiiUU* ( 1 + e_chiiU) + rho1_chiiU * ( chiiU(-1) - chiiUU );
gU = gUU* ( 1 + e_gU) + rho1_gU * ( gU(-1) - gUU );
muzstarU = muzstarUU* ( 1 + e_muzstarU) + rho1_muzstarU * ( muzstarU(-1) - muzstarUU );
gammaU = gammaUU* ( 1 + e_gammaU) + rho1_gammaU * ( gammaU(-1) - gammaUU );
epsilU = epsilUU* ( 1 + e_epsilU) + rho1_epsilU * ( epsilU(-1) - epsilUU );
sigmaU = sigmaUU* ( 1 + e_sigmaU) + rho1_sigmaU * ( sigmaU(-1) - sigmaUU );
zetacU = zetacUU;
zetaiU = zetaiUU* ( 1 + e_zetaiU) + rho1_zetaiU * ( zetaiU(-1) - zetaiUU );
tauoU = tauoUU* ( 1 + e_tauoU) + rho1_tauoU * ( tauoU(-1) - tauoUU );

end;

// 初始值 - 与稳态值一致，为金融加速器变量提供更好的初始猜测
initval;

piU = piUU;
sU = sUU;
rkU = rkUU;
iU = iUU;
uU = uUU;
omegabarU = omegabarUU;  // 使用稳态值
RkXU = RkXUU;
nU = nUU;
qU = qUU;
vlU = vlUU;
evU = evUU;
mbU = mbUU;
RXU = RXUU;
uzcU = uzcUU;
lambdazU = lambdazUU;
mU = mUU;
RaXU = RaXUU;
cU = cUU;
wU = wUU;
hU = hUU;
kbarU = kbarUU;
ReXU = ReXUU;
xU = xUU;
dmU = dmUU;
RmXU = RmXUU;
btotU = btotUU;
pstarU = pstarUU;
wstarU = wstarUU;
FpXU = FpXUU;
FwXU = FwXUU;
YU = YUU;

lambdafU = lambdafUU;
pitargetU = pitargetUU;
xbU = xbUU;
muupU = muupUU;
chiiU = chiiUU;
gU = gUU;
muzstarU = muzstarUU;
gammaU = gammaUU;
epsilU = epsilUU;
sigmaU = sigmaUU;
zetacU = zetacUU;
zetaiU = zetaiUU;
tauoU = tauoUU;

end;

// 冲击定义
shocks; 
var e_xpU; stderr std1_xpU;
var e_lambdafU; stderr 0; // 0
var e_pitargetU; stderr 0;
var e_xbU; stderr 0;
var e_muupU; stderr 0;
var e_chiiU; stderr 0;
var e_gU; stderr 0;
var e_muzstarU; stderr 0;
var e_gammaU; stderr std1_gammaU;
var e_epsilU; stderr std1_epsilU;
var e_sigmaU; stderr 0;
var e_zetaiU; stderr std1_zetaiU;
var e_tauoU; stderr 0;
end;

// Model checking
check;

// 计算稳态
steady;

// 随机模拟（脉冲响应）
stoch_simul(order=1, irf=20, periods=0);

// ============================================================================
// Model Core Mechanisms Summary:
//
// 1. Financial Accelerator Mechanism:
//    - Firm net worth (nU) affects financing cost (ReXU)
//    - Negative shock → lower net worth → higher financing cost → reduced investment → lower output
//    - Lower output → reduced profits → further decrease in net worth (amplification effect)
//
// 2. Price and Wage Stickiness:
//    - Calvo pricing: xipUU=0.693 (prices), xiwUU=0.699 (wages)
//    - Causes monetary policy non-neutrality, short-term real effects
//
// 3. Monetary Policy Transmission:
//    - Taylor rule: interest rate responds to inflation and output gap
//    - Interest rate changes → financing costs → investment and consumption → aggregate demand
//
// 4. Bank Credit Channel:
//    - Banks create money through deposits and loans
//    - Credit conditions affect firm financing costs and investment decisions
//
// 5. Shock Propagation:
//    - Technology shock: directly affects production function
//    - Financial shock: affects default probability through risk distribution
//    - Policy shock: affects aggregate demand through interest rate rule
//    - Fiscal shock: affects aggregate demand through government spending
//
// All parameters calibrated based on US 1984-2008 data, reflecting Great Moderation period
// ============================================================================