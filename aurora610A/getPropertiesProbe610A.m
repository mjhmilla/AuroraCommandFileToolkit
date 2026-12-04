function configProbe = getPropertiesProbe610A(lengthFpeAtHalfFoMM,verbose)


configProbe.velocity = 1;
configProbe.waitTime = 1;
configProbe.passiveLength = lengthFpeAtHalfFoMM;

if(verbose==1)
    settingsFields = fields(configProbe);
    fprintf('getPropertiesProbe610A\n')
    for idxF = 1:1:length(settingsFields)
      param = num2str(configProbe.(settingsFields{idxF}));
      if(isnumeric(param))
        fprintf('\t%1.1f\t%s\n',param,settingsFields{idxF});
      else
        fprintf('\t%s\t%s\n',param,settingsFields{idxF});
      end
    end
    fprintf('\n\n');
end