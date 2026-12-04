function configTetanus = ...
  getPropertiesTetanus610A(configMuscle,configTiming,verbose)


switch configMuscle.name 

  case 'EDL'
    refData.temperatureC            = [  22,    37    ];        
    
    refData.pulseFrequencyHz        = [  70,   300    ];  %From our exp: 20260519
    refData.pulseWidthMs            = [   5,     0.4  ];  %Our settings

    %From our experiments
    % 20260326 at 22'C
    % 20260519 at 34'C
    %
    % In these experiments the muscle was repeatedly stimulated with a 
    % maximum tetanus (using the stimulation parameters above). Below
    % are the maximum times required to reach a 70%, 80%, 90%, 95%, 97.5%
    % and 100% contractions
    %
    refData.riseTimeS = [0.70, 0.092 ,0.032;...
                         0.80, 0.126, 0.041;...
                         0.90, 0.183, 0.058;...
                         0.95, 0.280, 0.075;...
                         0.975,0.401, 0.087;...
                         1.00, 0.886, 0.120];

    %refData.riseTimeS               = [   0.401, 0.087];  


    [tempError,idxMin] = min(abs(refData.temperatureC-configMuscle.temperatureC));

    configTetanus.initialDelay   = 0;   

    configTetanus.pulseFrequency   =   interp1(refData.temperatureC,...
                                              refData.pulseFrequencyHz,...
                                              configMuscle.temperatureC,...
                                              'linear','extrap');

    configTetanus.pulseWidth       = interp1(refData.temperatureC,...
                                              refData.pulseWidthMs,...
                                              configMuscle.temperatureC,...
                                              'linear','extrap');
   
    idx95=4;
    configTetanus.timeToReachMaxActivation = ...
        interp1(refData.temperatureC,...
                [refData.riseTimeS(idx95,2),refData.riseTimeS(idx95,3)],...
                configMuscle.temperatureC,...
                'linear','extrap');
   
    idx80=2;
    configTetanus.timeToReach80PercentMaxActivation = ...
        interp1(refData.temperatureC,...
                [refData.riseTimeS(idx80,2),refData.riseTimeS(idx80,3)],...
                configMuscle.temperatureC,...
                'linear','extrap');


    configTetanus.durationExtension        = 0.1;
    %2026/07/27
    %This is used to lengthen the tetanus period when ramps are used
    %Why? Sometimes the ramp and tetanus timing are not completely 
    %synchronized and this can result in a post-tetanus ramp beginning
    %before the tetanus has completed.
    
    configTetanus.recoveryTime            = 5;
    %2026/07/28
    %The time needed to return to baseline.

  case 'SOL'
    assert(0,'Error: Populate the solues settings');

  case 'GL'
    %From Reuvers et al. 2026
    configTetanus.initialDelay   = 0;   

    configTetanus.pulseFrequency   =  100;

    configTetanus.pulseWidth       = 0.100; %In ms
   
    halfRiseTime=mean([13.2,13.8,9.97]).*0.001;

    configTetanus.timeToReachMaxActivation = ...
      round(4*halfRiseTime.*1000).*0.001;
    %Set to 4 half rise times to accomodate the fact that
    %the muscle might not reach its maximum activation is quickly 
    %towards the end of the protocol

    configTetanus.durationExtension        = 0.05;
    
    configTetanus.recoveryTime            = 5;

  otherwise
    assert(0,'Error: unrecognized muscle name');

end


if( ~((1000/configTiming.sampleFrequency)< configTetanus.pulseWidth) )
  disp('----------------------------------------');
  disp(['Warning: configTiming.sampleFrequency is not high enough to ensure that ',...
         'stimulation pulses are recorded.']);
  disp('----------------------------------------');  
end
if(verbose==1)
    settingsFields = fields(configTetanus);
    fprintf('getPropertiesTetanus610A\n')
    for idxF = 1:1:length(settingsFields)
      param = num2str(configTetanus.(settingsFields{idxF}));
      if(isnumeric(param))
        fprintf('\t%1.1f\t%s\n',param,settingsFields{idxF});
      else
        fprintf('\t%s\t%s\n',param,settingsFields{idxF});
      end
    end
    fprintf('\n\n');
end