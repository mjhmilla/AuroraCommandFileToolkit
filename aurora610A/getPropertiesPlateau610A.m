function configPlateau = getPropertiesPlateau610A(verbose)

configPlateau.ramp.waitTime       = 1;
configPlateau.ramp.lengths        = [-3:1:3]';
configPlateau.ramp.duration       = 1;

if(verbose==1)
    settingsFields = fields(configPlateau.ramp);
    fprintf('getPropertiesPlateau610A\n')
    for idxF = 1:1:length(settingsFields)
      param = num2str(configPlateau.ramp.(settingsFields{idxF}));
      if(~isempty(param))
        for j=1:1:size(param,1)
          if(j==1)
            fprintf('\t%s\t%s\n',param(j,:),settingsFields{idxF});
          else
            fprintf('\t%s\n',param(j,:));
          end
        end
      end
    end
    fprintf('\n\n');
end