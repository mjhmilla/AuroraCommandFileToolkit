clc;
close all;
clear all;

%disp('Update script to take in measured parameters: lceOptMM, fceMax, lpeHalf, fpeHalf')

%% 66 50 LR.: 10N max
% Folders
%%
fprintf('\nPhase 1 Updates');
fprintf('\n Get all functions to work with the updated auroraConfig and expConfig structs');

fprintf('\nPhase 2 updates');
fprintf('\n Update writeControlFunction command to return the meta-data struct');
fprintf('\n Append this struct into the array (perhaps write a function for this)');
fprintf('\n Write a function to create the meta data struct');
fprintf('\n Update all other functions to use this format and reduce the boiler plate\n\n');


rootDir        = getRootProjectDirectory('AuroraCommandFileToolkit');
projectFolders = getProjectFolders610A(rootDir);

addpath(projectFolders.postprocessing);
addpath(projectFolders.common);
addpath(projectFolders.signals);
addpath(projectFolders.aurora610A);
addpath(projectFolders.metaData610A);
addpath(projectFolders.experiments610A);
addpath(projectFolders.properties610A);
addpath(projectFolders.trials610A);
addpath(projectFolders.block610A);
addpath(projectFolders.impedance610A);

%
% Configurations for often used functions
%

dateIdOverride                  = ['20261209'];
verbose     = 1;

%
% Update during the experiment
%
lengthFpeAtHalfFoMM  = 3; %The stretch from 0mm at which the specimen
                          %develops 1/2 Fo.

%
% Update during the experiment
%
isTwitchCommandAvailable = 0;
muscleName               = 'EDL';
temperatureC             = 22; %22'C or 37'C
durationRecoveryS        = 120;
recoveryAmplitudeMM      = 1;

assert(abs(temperatureC-22)<eps,...
  ['Check: are you sure the bath is not 22C? This change affects the ',...
   'time for fused tetanus and shortening velocities.']);
%
% In-vitro exp at US
%
% isTwitchCommandAvailable=1;
% muscleName  ='EDL';
% temperatureC= 22;

lceOptMM_measured = [];
vceOptMM_measured = [];

sampleFrequency       = 1000;
sampleFrequencyRecovery=100;
sampleFrequencyTwitch = 4000; %2026/05/22: Twitches must be 0.25 ms, and so, 
                              %            a higher sample rate is needed
                              %            to record these signals

                 
%
% Generate configuration structs
%

configTiming   = getPropertiesTiming610A( sampleFrequency,...
                                          sampleFrequencyRecovery,...
                                          sampleFrequencyTwitch,...
                                          verbose);
configMuscle   = getPropertiesMuscle610A( muscleName,...
                                          temperatureC,...
                                          lceOptMM_measured, ...
                                          vceOptMM_measured, verbose);
configTetanus  = getPropertiesTetanus610A(configMuscle,...
                                          configTiming,verbose);
configTwitch   = getPropertiesTwitch610A( configTiming,verbose);
configRecovery = getPropertiesRecovery610A(durationRecoveryS,...
                                           recoveryAmplitudeMM,verbose);
configRelax = getPropertiesPassiveForceRelaxation610A(verbose);

configPositioning = getPropertiesPositioning610A(verbose);

configProbe = getPropertiesProbe610A(lengthFpeAtHalfFoMM,verbose);

configPlateau = getPropertiesPlateau610A(verbose);

%
% Sequence settings
%
experimentComputerFolder=...
  'C:\Users\Administrator.ASI601A-AHQNPTB\Desktop\skeletal_muscle\';


%
% Aurora configurationconfigTetanus.timeToReachMaxActivation
%
disp('auroraConfig.default');
auroraConfig.default = getDefaultAuroraConfiguration610A(...
                        isTwitchCommandAvailable,...
                        configTiming.sampleFrequency,...    
                        configMuscle.lceOptMM,...
                        configMuscle.vceMaxLPS,...
                        verbose);

disp('auroraConfig.recovery');
auroraConfig.recovery = getDefaultAuroraConfiguration610A(...
                        isTwitchCommandAvailable,...
                        configTiming.sampleFrequencyRecovery,...    
                        configMuscle.lceOptMM,...
                        configMuscle.vceMaxLPS,...
                        verbose);

disp('auroraConfig.twitch');
auroraConfig.twitch = getDefaultAuroraConfiguration610A(...
                    isTwitchCommandAvailable,...
                    configTiming.sampleFrequencyTwitch,...    
                    configMuscle.lceOptMM,...
                    configMuscle.vceMaxLPS,...
                    verbose);

%%
% Configure the experiment
%%

flag_plateauSearchProtocol    =0; 
flag_forceFrequencyProtocol   =0;
flag_degradationProtocol      =0;
flag_FLRProtocol              =0; %Needs to be updated
flag_rampImpededanceProtocol  =0; %Needs to be updated

flag_preScreeningProtocol     = 1;
flag_preInjuryProtocol        = 1;
flag_injuryRampProtocol       = 1;
flag_postInjuryProtocol       = 1;
flag_ruptureProtocol          = 1;


flag_impedanceCalibrationProtocol = 0;

%
% Stochastic wave settings
%
flag_generateRandomSignal         = 0;
flag_fitPerturbationPowerSpectrum = 1;
stochasticWaveScalesToTest        = [1];
stochasticWaveSetType             = 7; %only step waves;

perturbationLengthMM              = 0.125;
perturbationBandwidth             = [2, 90]; %Only 2/3 of the upper bandwidth
                                             %will be realized
perturbationDuration = [0.5,2];


settingsImpedance.createMultiTemperatureProtocol = 0;
settingsImpedance.amplitude_mm                   = 0.125;
settingsImpedance.addRampAtStart                 = 1;
settingsImpedance.waveAmplitudeStudy             = 0;

if(strcmp(configMuscle.name,'CAL'))
  settingsImpedance.amplitude_mm=2;
end

%
% Perturbation wave settings
%
pointsPower   = round(log2(configTiming.sampleFrequency.*perturbationDuration));
pointsSet     = 2.^(pointsPower);
unitSystem    = 'mm_mN_s_Hz'; %Alternative: 'mm_mN_s_Hz'

assert(strcmp(unitSystem,'Ref_s_Hz')==0, ...
   ['Error: Cannot use Ref_s_Hz because this unit system does not work',...
    ' properly on the 1200A']);



flag_plotRandomSignal       = 1 && flag_generateRandomSignal;


%%
% File name dateId identifier
%%

[y,m,d] = datevec(date());

yStr = int2str(y);
mStr = int2str(m);
dStr = int2str(d);
if(length(mStr)<2)
    mStr = ['0',mStr];
end
if(length(dStr)<2)
    dStr = ['0',dStr];
end
dateId = [yStr,mStr,dStr];

if(~isempty(dateIdOverride))
  dateId = dateIdOverride;
end

%%
% Plot Configuration
%%

plotDir         = fullfile(projectFolders.output610A_plots,[dateId,'_610A']); 
if(~exist(plotDir,'dir'))
  mkdir(plotDir);
end


plotConfig.numberOfHorizontalPlotColumns    = 2;
plotConfig.numberOfVerticalPlotRows         = 1;
plotConfig.plotWidth                        = 8;
plotConfig.plotHeight                       = 6;
plotConfig.plotHorizMarginCm                = 2;
plotConfig.plotVertMarginCm                 = 2;
plotConfig.baseFontSize                     = 10;

[subplotPanel_1R2C,plotConfig_1R2C]=plotConfigGeneric(plotConfig);


plotConfig.numberOfHorizontalPlotColumns    = 1;
plotConfig.numberOfVerticalPlotRows         = 2;
plotConfig.plotWidth                        = 18;
plotConfig.plotHeight                       = 6;

[subplotPanel_2R1C,plotConfig_2R1C]=plotConfigGeneric(plotConfig);

plotConfig.numberOfHorizontalPlotColumns    = 1;
plotConfig.numberOfVerticalPlotRows         = 3;
plotConfig.plotWidth                        = 18;
plotConfig.plotHeight                       = 6;

[subplotPanel_3R1C,plotConfig_3R1C]=plotConfigGeneric(plotConfig);

%%
% Exp Config
%%
%expConfig = getDefaultExperimentConfiguration610A();



%%
% Perturbation settings
%%

perturbation(length(pointsSet)) = ...
  struct('magnitude',[],'bandwidth',[],'unit',[],'points',[]);

for i=1:1:length(pointsSet)

  perturbation(i).magnitude = perturbationLengthMM;
  perturbation(i).bandwidth = perturbationBandwidth;
  perturbation(i).unit      = 'mm';
  perturbation(i).points    = pointsSet(i);
          
  assert(strcmp(auroraConfig.default.unitSystem,'mm_mN_s_Hz'));
  if(perturbation(i).magnitude > 0.25)
    disp(['Warning: Perturbation magnitude > 0.25mm, expect low coherence']);
  end
end

%%
% System identification perturbation signal configuration
%%
waveConfig(3) = struct('name','','commandFunctionName','');

waveConfig(1).name = 'Step';
waveConfig(1).commandFunctionName = 'Step';

waveConfig(2).name = 'Ramp';
waveConfig(2).commandFunctionName = 'Ramp';

waveConfig(3).name = 'Sine';
waveConfig(3).commandFunctionName = 'Sine Wave';


if(flag_generateRandomSignal==1)
    figPerturbation=figure;
    for idxWave = 1:1:length(waveConfig)

      waveName = waveConfig(idxWave).name;      
      waveNameLC = lower(waveName);

      commandFunctionName = waveConfig(idxWave).commandFunctionName;      
      
      verbose=1;

  
      perturbationPlotConfig.subplot= subplotPanel_3R1C;
      perturbationPlotConfig.config = plotConfig_3R1C;    
  
      preconditioningWave(length(perturbation)) ...
        = struct('signal',[],'config',[],'controlFunctions',[]);
  
      stochasticWave(length(perturbation)) ...
        = struct('signal',[],'config',[], 'controlFunctions',[]);
      
      for idxP = 1:1:length(perturbation)
        preconditioningWave(idxP) = ...
          struct('signal',[],'config',[],'controlFunctions',[]);
        stochasticWave(idxP)      =...
          struct('signal',[],'config',[], 'controlFunctions',[]);
      end
  
      for idxP = 1:1:length(perturbation)
        assert(strcmp(perturbation(idxP).unit,...
                      auroraConfig.default.defaultLengthUnit),...
            ['Error: perturbation unit and the defaultLengthUnit must',...
             'match']);
    
        configStochasticWave = getPerturbationConfiguration610A(...
                                 perturbation(idxP).magnitude,...
                                 perturbation(idxP).bandwidth,...
                                 perturbation(idxP).points,...
                                 flag_fitPerturbationPowerSpectrum,...
                                 auroraConfig.default);
    
        commandFunctionOption = getCommandFunctionOptions610A(...
                          commandFunctionName,'Length Out',auroraConfig.default);
    
        [preconditioningWave(idxP), ...
         stochasticWave(idxP), ...    
         figPerturbation] = ...
          createPerturbationWave610A(...
                  commandFunctionName,...
                  commandFunctionOption,...
                  configStochasticWave,...
                  auroraConfig.default, ...
                  figPerturbation,...
                  perturbationPlotConfig,...
                  verbose);
  
        saveas(figPerturbation,...
               fullfile(plotDir,...
               sprintf('fig_random%sWave_%i',waveName,idxP)),'pdf');
        savefig(figPerturbation,...
                fullfile(plotDir,...
                sprintf('fig_random%sWave_%i.fig',waveName,idxP)));  
  
        clf(figPerturbation);
      
      end
      
      stochasticWaveNewName=sprintf('%sStochasticWave',waveNameLC);
      assignin('base',stochasticWaveNewName,stochasticWave);

      preconditioningWaveNewName=sprintf('%sPreconditioningWave',waveNameLC);
      assignin('base',preconditioningWaveNewName,preconditioningWave);


      save(fullfile(projectFolders.output610A_structs,...
           [stochasticWaveNewName,'.mat']),...
           stochasticWaveNewName,'-mat');        
      save(fullfile(projectFolders.output610A_structs,...
           [preconditioningWaveNewName,'.mat']),...
           preconditioningWaveNewName,'-mat');         

    end

else

  for idxWave = 1:1:length(waveConfig)
    waveName = waveConfig(idxWave).name;
    waveNameLC = lower(waveName);

    load(fullfile(projectFolders.output610A_structs,...
      sprintf('%sStochasticWave.mat',waveNameLC)));
    load(fullfile(projectFolders.output610A_structs,...
      sprintf('%sPreconditioningWave.mat',waveNameLC)));
    
  end

end


%
% Package the stochastic waves into the set that will 
% be applied to the specimen
%

switch stochasticWaveSetType
    case 1
        waveSet = {'rampPreconditioningWave','rampStochasticWave',...
                   'sinePreconditioningWave','sineStochasticWave'};        
    case 2
        waveSet = {'sineStochasticWave'};  
    case 3
        waveSet = {'rampStochasticWave'};      
    case 4
        waveSet = {'rampStochasticWave','sineStochasticWave'};  
    case 5
        waveSet = {'stepStochasticWave',...
                   'sinePreconditioningWave',...
                   'sineStochasticWave'};          
    case 6
        waveSet = {'stepStochasticWave',...
                   'sineStochasticWave'}; 
    case 7
        waveSet = {'stepStochasticWave'};
    otherwise
        assert(0,'Error: stochasticWaveSetType incorrectly set');
end

controlFields = {'controlFunction','waitDuration','optionValues','options'};
lineCountStochastic = 0;

disp('Including stochastic waves:');

numberOfWaves=0;
for i=1:1:length(waveSet)
    switch waveSet{i}
        case 'stepPreconditioningWave'
            numberOfWaves = numberOfWaves  ...
              + length(stepPreconditioningWave);  
        case 'stepStochasticWave'
            numberOfWaves = numberOfWaves  ...
              + length(stepStochasticWave);        
        case 'rampPreconditioningWave'
            numberOfWaves = numberOfWaves  ...
              + length(rampPreconditioningWave);  
        case 'rampStochasticWave'
            numberOfWaves = numberOfWaves  ...
              + length(rampStochasticWave);  
        case 'sinePreconditioningWave'
            numberOfWaves = numberOfWaves  ...
              + length(sinePreconditioningWave);           
        case 'sineStochasticWave'
            numberOfWaves = numberOfWaves  ...
              + length(sineStochasticWave); 
        otherwise
            assert(0,'Error: waveSet set incorrectly');
    end
end

stochasticWaves(numberOfWaves)...
    =struct('controlFunction',[],'waitDuration',[],...
            'optionValues',[],'options',[],'type','');

idx=0;
for i=1:1:length(waveSet)
    wave= [];
    typeName = '';
    fprintf('\t%s\n',waveSet{i});
    switch waveSet{i}
        case 'stepPreconditioningWave'
            wave = stepPreconditioningWave;  
            typeName = 'Preconditioning-Length-Step';          
        case 'stepStochasticWave'
            wave = stepStochasticWave;
            typeName = 'Stochastic-Length-Step';
        case 'rampPreconditioningWave'
            wave = rampPreconditioningWave;  
            typeName = 'Preconditioning-Length-Ramp';          
        case 'rampStochasticWave'
            wave = rampStochasticWave;
            typeName = 'Stochastic-Length-Ramp';
        case 'sinePreconditioningWave'
            wave = sinePreconditioningWave;
            typeName = 'Preconditioning-Length-Sine-Wave';
        case 'sineStochasticWave'
            wave = sineStochasticWave;
            typeName = 'Stochastic-Length-Sine-Wave';
        otherwise
            assert(0,'Error: waveSet set incorrectly');
    end
    for j = 1:1:length(wave)
      idx=idx+1;
      for k=1:1:length(controlFields)    
          stochasticWaves(idx).(controlFields{k}) = ...
              wave(j).controlFunctions.(controlFields{k});
      end
      stochasticWaves(idx).type = typeName;
      stochasticWaves(idx).config=wave(j).config;    
  
      lineCountStochastic = lineCountStochastic ...
          + size(wave(j).controlFunctions.optionValues,1);

      assert(size(wave(j).controlFunctions.optionValues,1) ...
           < (auroraConfig.default.maximumNumberOfCommands + 40),...
        'Error: the number of perturbation commands in this perturbation is too high');      
    end
end




%%
% Generate the experiment folder structure
%%

dataFolderName        = 'data';
protocolFolderName    = 'protocols';
blockLabelsFolderName = 'segmentLabels';
sequenceMetaData      = 'sequenceMetaData';
timeSeriesDataFolderName = 'timeSeriesData';
timeSeriesImagesFolderName = 'timeSeriesImages';


codeDir         = fullfile(projectFolders.output610A_code,[dateId,'_610A']); 
if(~exist(codeDir,'dir'))
  mkdir(codeDir);
end

dataDir         = fullfile(codeDir,dataFolderName); 
if(~exist(dataDir,'dir'))
  mkdir(dataDir);
end

protocolDir     = fullfile(codeDir,protocolFolderName); 
protocolLocalDir= fullfile([dateId,'_610A'],protocolFolderName);
if(~exist(protocolDir,'dir'))
  mkdir(protocolDir);
end

labelDir = fullfile(codeDir,blockLabelsFolderName); 
if(~exist(labelDir,'dir'))
  mkdir(labelDir);
end


expFolders.rootFolderPath             = codeDir;
expFolders.dataFolderName             = dataFolderName;
expFolders.protocolFolderName         = protocolFolderName;
expFolders.blockLabelsFolderName      = blockLabelsFolderName;
expFolders.sequenceMetaData           = sequenceMetaData;
expFolders.timeSeriesDataFolderName   = timeSeriesDataFolderName;
expFolders.timeSeriesImagesFolderName = timeSeriesImagesFolderName;


%%
% Generate the protocols
%%
trialId = 1;
sequenceId = 1;

if(flag_plateauSearchProtocol==1)  
  if(verbose==1)
    fprintf('createPlateauSearchTrial610A\n');
  end

  plateauConfig.muscle = configMuscle;
  plateauConfig.timing = configTiming;
  plateauConfig.twitch = configTwitch;
  plateauConfig.tetanus= configTetanus;
  plateauConfig.relax  = configRelax;
  plateauConfig.positioning = configPositioning;

  plateauConfig.plateau.ramp.waitTime       = 1;
  plateauConfig.plateau.ramp.lengths        = [-3:1:3]';
  plateauConfig.plateau.ramp.duration       = 5;
  startEndLength = 0;

  trialIdStart=trialId;
  flag_isASequence=0;
  jsonSequenceMetaData=[];

  trialFileNameNoExt  = ...
  getTrialName('',trialId,'plateauSearch',startEndLength,...
               auroraConfig.default.defaultLengthUnit, dateId,'');  

  [trialId,jsonSequenceMetaData] = createPlateauSearchTrial610A_02(...
                        startEndLength,...
                        trialFileNameNoExt,...
                        trialId,...
                        auroraConfig,...
                        plateauConfig,...
                        expFolders,...
                        projectFolders,...
                        flag_isASequence,...
                        jsonSequenceMetaData);  

  sequenceId=sequenceId+1;

end

if(flag_forceFrequencyProtocol==1)

  if(verbose==1)
    fprintf('createForceFrequencyTrials610A\n');
  end

  ffrConfig.muscle    = configMuscle;
  ffrConfig.timing    = configTiming;
  ffrConfig.tetanus   = configTetanus;
  ffrConfig.recovery  = configRecovery;
  ffrConfig.positioning=configPositioning;

  %Make sure the duty cycle less than 50% (for no apparent reason)
  assert(configTetanus.pulseWidth*0.001 ...
         < 0.5/max(ffrConfig.tetanus.pulseFrequency));  
  
  %Make sure the ADC is running fast enough to record the pulses
  assert((1/auroraConfig.default.analogToDigitalSampleRateHz) ...
                < (configTetanus.pulseWidth/1000));

  ffrConfig.tetanus.pulseFrequency = [50,100,200,300,400,500];
  ffrConfig.tetanus.duration       = configTetanus.timeToReachMaxActivation*2;
  ffrConfig.tetanus.sampleFrequency= configTiming.sampleFrequency;
  ffrConfig.waitTime       =1;

  flag_isASequence=0; 
  startEndLength=0;

  trialId = constructForceFrequencyExperiment610A(...
                      startEndLength,...
                      dateId,...
                      trialId,...                      
                      sequenceId,...
                      auroraConfig,...
                      ffrConfig,...   
                      expFolders,...
                      projectFolders,...
                      flag_isASequence);

  sequenceId=sequenceId+1;
end



if(flag_degradationProtocol==1)


  degradationConfig.muscle    = configMuscle;
  degradationConfig.timing    = configTiming;
  degradationConfig.recovery  = configRecovery;
  degradationConfig.tetanus   = configTetanus;
  degradationConfig.positioning=configPositioning;

  degradationConfig.exp.numberOfTrials      = [10,10];
  degradationConfig.exp.stimulationDuration = [1,0.25];

  startEndLength=0;
  flag_isASequence=1;
  [trialId,degradationFolders]= constructDegradationExperiment610A(...
                                  startEndLength,...
                                  dateId,...
                                  trialId,...
                                  sequenceId,...
                                  auroraConfig,...                                  
                                  degradationConfig,...
                                  expFolders,...
                                  projectFolders,...
                                  flag_isASequence);   
  sequenceId=sequenceId+1;


  [protocolPath,sequenceName] = fileparts(degradationFolders.protocolFolderName);
  protocolLocalDirWindows = strrep(protocolLocalDir,'/','\');

  degradationSequenceSettings.sequenceFileName = [sequenceName,'.dsf'];
  degradationSequenceSettings.baseFile = [dateId,'_degradation_610A'];
  degradationSequenceSettings.isTimed = 1;
  degradationSequenceSettings.delayTime =0;
  degradationSequenceSettings.repeats   =0;
  degradationSequenceSettings.expProtocolFolderName = ...
    [ experimentComputerFolder,...
      protocolLocalDirWindows,...
      '\',sequenceName,'\'];

  success=generateSequenceFile(...
    fullfile(degradationFolders.rootFolderPath,...
             degradationFolders.protocolFolderName),...
    degradationSequenceSettings)  ;
end

if(flag_impedanceCalibrationProtocol==1)


  settingsImpedanceCalibration.timing       = configTiming;
  settingsImpedanceCalibration.positioning  = configPositioning;
  settingsImpedanceCalibration.muscle       = configMuscle;


  settingsImpedanceCalibration.amplitudeMM = 4; %peak-to-peak 
  settingsImpedanceCalibration.amplitudeN  = 0.1;

  freqSample = [sqrt(2/100):0.1:1]';
  settingsImpedanceCalibration.frequencyHz = (freqSample.^2)*100;

  settingsImpedanceCalibration.perturbation.bandwidthHz  = ...
      [1,100];
  settingsImpedanceCalibration.perturbation.points = ...
      2.^round(log2(configTiming.sampleFrequency.*4));

  settingsImpedanceCalibration.perturbation.amplitudeMM = ...
      settingsImpedanceCalibration.amplitudeMM;

  startEndLength=0;
  flag_isASequence=1;

  success= createCalibrationImpedanceTrial610A(...     
                    startEndLength,...
                    dateId,...                      
                    auroraConfig.default,...
                    settingsImpedanceCalibration,...                    
                    expFolders,...
                    plotConfig,...
                    flag_isASequence);
  sequenceId=sequenceId+1;



end



if(flag_FLRProtocol==1)

  flrConfig.muscle    = configMuscle;
  flrConfig.recovery  = configRecovery;
  flrConfig.tetanus   = configTetanus;
  flrConfig.timing    = configTiming;
  
  flrConfig.ramp.velocity = 1; 
  flrConfig.ramp.waitTime = 1;
  flrConfig.ramp.length   = [0,-3,3,-2,2,0,-1,1,-4,4,0];  
  flrConfig.ramp.duration = abs(flrConfig.ramp.length./flrConfig.ramp.velocity);
  flrConfig.ramp.duration = max(flrConfig.ramp.duration,0.1);



  [trialId, flrFolders]= constructForceLengthRelationshipExperiment610A(...
                          dateId,...
                          trialId,...
                          sequenceId,...
                          auroraConfig,...
                          flrConfig,...
                          expFolders,...
                          projectFolders);  
  sequenceId=sequenceId+1;

  [protocolPath,sequenceName] = fileparts(flrFolders.protocolFolderName);
  protocolLocalDirWindows = strrep(protocolLocalDir,'/','\');

  flrSequenceSettings.sequenceFileName = [sequenceName,'.dsf'];
  flrSequenceSettings.baseFile = [dateId,'_flr_610A'];
  flrSequenceSettings.isTimed = 1;
  flrSequenceSettings.delayTime =0;
  flrSequenceSettings.repeats   =0;
  flrSequenceSettings.expProtocolFolderName = ...
    [ experimentComputerFolder,...
      protocolLocalDirWindows,...
      '\',sequenceName,'\'];

  success=generateSequenceFile(...
            fullfile(flrFolders.rootFolderPath,...
                     flrFolders.protocolFolderName),...
                     flrSequenceSettings)  ;

end

if(flag_rampImpededanceProtocol==1)  

  rampImpConfig.muscle    = configMuscle;
  rampImpConfig.recovery  = configRecovery;
  rampImpConfig.timing    = configTiming;
  rampImpConfig.tetanus   = configTetanus;
  rampImpConfig.relax     = configRelax;

  %trialId=1;

  switch configMuscle.name
    case 'EDL'
      rampImpConfig.isStochasticWaveActive = [1,0];
    case 'SOL'
      rampImpConfig.isStochasticWaveActive = [1,0];
    case 'CAL'
      rampImpConfig.isStochasticWaveActive = [0,0];
    otherwise
      assert(0,'Error: unrecognized muscle name');
  end

  %rampImpConfig.stopWaitTime = 5;
  %rampImpConfig.temperature = muscleTemperature;

  rampImpConfig.ramp.waitTime = 1;
  rampImpConfig.ramp.length = [0];  
  rampImpConfig.ramp.duration = 1;


  if(settingsImpedance.addRampAtStart==1)
    rampImpConfig.ramp.waitTime = 1;
    rampImpConfig.ramp.length = [0:1:4]';  
    rampImpConfig.ramp.duration = 1;
  end

  %This is the relaxation sine wave between trials

  %rampImpConfig.sineWave.waitTime  = 1;
  %rampImpConfig.sineWave.frequency = 1;
  %rampImpConfig.sineWave.amplitude = sineWaveRecoveryAmplitude;
  %rampImpConfig.sineWave.cycles    = ...
  %rampImpConfig.sineWave.frequency*sineWaveRecoveryDurationS;
  %rampImpConfig.sineWave.sampleFrequency = 100;
  %rampImpConfig.muscleName  =muscleName;
  %rampImpConfig.unitSystem  =unitSystem;
  %rampImpConfig.lceOptMM    =lceOptMM;
  %rampImpConfig.vceMaxLPS   =vceMaxLPS;

  %This sine wave brings the passive force more quickly to a static
  %value
  rampImpConfig.sineWaveEqualization.waitTime  = 10;
  rampImpConfig.sineWaveEqualization.frequency = 20;
  rampImpConfig.sineWaveEqualization.amplitude = 1;
  rampImpConfig.sineWaveEqualization.cycles    = ...
  rampImpConfig.sineWaveEqualization.frequency*5;

  %rampImpConfig.tetanus.waitTime       = 1;
  %rampImpConfig.tetanus.initialDelay   = 0;
  %rampImpConfig.tetanus.pulseFrequency = pulseFrequency;
  %rampImpConfig.tetanus.pulseWidth     = configTetanus.pulseWidth;
  %rampImpConfig.tetanus.duration       = nan;
  %rampImpConfig.tetanus.durationExtension = 0.5;

  rampImpConfig.stochasticWaves.waitTime                 = 5;
  rampImpConfig.stochasticWaves.timeToReachMaxActivation = ...
      configTetanus.timeToReachMaxActivation;

  switch configMuscle.name
    case 'EDL'
      rampImpConfig.stochasticWaves.amplitudeSet             = [1];
      rampImpConfig.stochasticWaves.overridePassiveAmplitude = 0.125;
      rampImpConfig.stochasticWaves.overrideActiveAmplitude  = 0.125;
      rampImpConfig.stochasticWaves.scalePassiveAmplitude    = [];
      rampImpConfig.stochasticWaves.scaleActiveAmplitude     = [];  
      
    case 'SOL'
      rampImpConfig.stochasticWaves.amplitudeSet             = [1];
      rampImpConfig.stochasticWaves.overridePassiveAmplitude = 0.125;
      rampImpConfig.stochasticWaves.overrideActiveAmplitude  = 0.125;
      rampImpConfig.stochasticWaves.scalePassiveAmplitude    = [];
      rampImpConfig.stochasticWaves.scaleActiveAmplitude     = [];  
      
    case 'CAL'
      rampImpConfig.sineWave.waitTime                        = 1;
      rampImpConfig.stochasticWaves.amplitudeSet             = [1];
      rampImpConfig.stochasticWaves.overridePassiveAmplitude = settingsImpedance.amplitude_mm;
      rampImpConfig.stochasticWaves.overrideActiveAmplitude  = [];
      rampImpConfig.stochasticWaves.scalePassiveAmplitude    = [];
      rampImpConfig.stochasticWaves.scaleActiveAmplitude     = [];  
      
    otherwise
      assert(0,'Error: unrecognized muscle name');
  end

  if(settingsImpedance.waveAmplitudeStudy==1)
    rampImpConfig.stochasticWaves.amplitudeSet = [1,0.5,0.25,0.125,0.0625];
  end

  %rampImpConfig.stop.waitTime                            = 5;

  assert(length(stochasticWaves)==length(rampImpConfig.isStochasticWaveActive),...
         ['Error: number of stochasticWaves and isStochasticWaveActive',...
          ' are incompatible.']);

  if(settingsImpedance.createMultiTemperatureProtocol==1)

    %seriesId = 'temperature_00';
    %trialId = 1;
    trialId = constructRampImpedanceExperiments610A(...
                            dateId,...
                            trialId,...
                            sequenceId,...
                            stochasticWaves,...             
                            auroraConfig.default,...
                            rampImpConfig,...
                            expFolders,...
                            projectFolders);
  
    seriesId = 'temperature_01';
    %trialId = 1;
    trialId = constructRampImpedanceExperiments610A(...
                            dateId,...    
                            trialId,...
                            sequenceId,...
                            stochasticWaves,...             
                            auroraConfig.default,...
                            rampImpConfig,...
                            expFolders,...
                            projectFolders);
  
    seriesId = 'temperature_02';
    %trialId = 1;
    trialId = constructRampImpedanceExperiments610A(...
                            dateId,...    
                            trialId,...
                            sequenceId,...
                            stochasticWaves,...             
                            auroraConfig.default,...
                            rampImpConfig,...
                            expFolders,...
                            projectFolders);
  else
    seriesId = ['impedance_',configMuscle.name];
    %trialId = 1;
    trialId = constructRampImpedanceExperiments610A(...
                            dateId,...    
                            trialId,...
                            sequenceId,...
                            stochasticWaves,...             
                            auroraConfig.default,...
                            rampImpConfig,...
                            expFolders,...
                            projectFolders);    

  end
  sequenceId=sequenceId+1;

end


if(flag_preScreeningProtocol==1)

  screeningConfig.muscle      = configMuscle;
  screeningConfig.timing      = configTiming;
  screeningConfig.recovery    = configRecovery;
  screeningConfig.tetanus     = configTetanus;
  screeningConfig.twitch      = configTwitch;
  screeningConfig.positioning = configPositioning;
  screeningConfig.relax       = configRelax;
  screeningConfig.isometric.lengths = [0];
  screeningConfig.plateau = configPlateau;

  screeningConfig.recovery.amplitudeScaling=[1,1.5,2];

  sequenceName = 'screening';
  sequenceId   = 0;
  
  screeningFolders = ...
    constructScreeningExperiment610A(...
                          dateId,...
                          sequenceId,...
                          sequenceName,...                   
                          auroraConfig,...
                          screeningConfig,...
                          expFolders,...
                          projectFolders);
    sequenceId=sequenceId+1;

    [protocolPath,sequenceName] = ...
      fileparts(screeningFolders.protocolFolderName);
    protocolLocalDirWindows = strrep(protocolLocalDir,'/','\');
  
    screeningSequenceSettings.sequenceFileName = [sequenceName,'.dsf'];
    screeningSequenceSettings.baseFile = ['screening_610A_',dateId];
    screeningSequenceSettings.isTimed = 0;
    screeningSequenceSettings.delayTime =0;
    screeningSequenceSettings.repeats   =0;
    screeningSequenceSettings.expProtocolFolderName = ...
      [ experimentComputerFolder,...
        protocolLocalDirWindows,...
        '\',sequenceName,'\'];
  
    success=generateSequenceFile(...
      fullfile(screeningFolders.rootFolderPath,...
               screeningFolders.protocolFolderName),...
      screeningSequenceSettings)  ;      

end

if(flag_preInjuryProtocol==1)

  prePostConfig.muscle      = configMuscle;
  prePostConfig.timing      = configTiming;
  prePostConfig.recovery    = configRecovery;
  prePostConfig.tetanus     = configTetanus;
  prePostConfig.twitch      = configTwitch;
  prePostConfig.positioning = configPositioning;
  prePostConfig.relax       = configRelax;
  prePostConfig.probe       = configProbe;
  
  prePostConfig.passive.ramp.velocity = [0.01,0.33,1].*(configMuscle.vceMaxMMPS*0.5); 
  prePostConfig.passive.ramp.waitTime = 1;
  prePostConfig.passive.ramp.length   = [1,1,1].*lengthFpeAtHalfFoMM;  

  durationRamp      = prePostConfig.passive.ramp.length ...
                     ./ prePostConfig.passive.ramp.velocity;
  durationRamp      = roundTimeToNearestSampleTime(durationRamp,auroraConfig.default);
  

  velocityRampMMPS  = prePostConfig.passive.ramp.length./durationRamp;

  prePostConfig.passive.ramp.duration = durationRamp;
  prePostConfig.passive.ramp.holdDuration=[5,5,5];
  prePostConfig.passive.ramp.velocity = velocityRampMMPS;
  prePostConfig.passive.ramp.isActive = zeros(size(prePostConfig.passive.ramp.length));
  
  prePostConfig.passive.impedance.waitTime = 1;
  prePostConfig.passive.impedance.length = [0.5,1].*lengthFpeAtHalfFoMM;
  prePostConfig.passive.impedance.stochasticWaveIndex=2;
  prePostConfig.passive.impedance.amplitude=perturbationLengthMM;  

  f0 = sqrt(min(perturbationBandwidth)/max(perturbationBandwidth));
  sineFreqSample = [f0:((1-f0)/10):1]';
  prePostConfig.passive.impedance.sine.frequencyHz = ...
      (sineFreqSample.^2)*max(perturbationBandwidth);
  prePostConfig.passive.impedance.sine.amplitude = ...
      perturbationLengthMM*0.5;
  prePostConfig.passive.impedance.sine.cycles = 10;

  %Isometric
  prePostConfig.isometric.lengths = [-3,1,3];    


  %Active ramp
  prePostConfig.activeRamp.lengths = [1,-1;...
                                      1,-1;...
                                     -1, 1];
  prePostConfig.activeRamp.velocity= [-0.5;-0.25;0.5].*(configMuscle.vceMaxMMPS);

  %Active impedance
  prePostConfig.active.impedance.waitTime = 1;
  prePostConfig.active.impedance.length = [0];
  prePostConfig.active.impedance.stochasticWaveIndex=1;
  prePostConfig.active.impedance.amplitude=perturbationLengthMM;  

  prePostConfig.plateau = configPlateau;
  
  prePostConfig.flag_addStartingProbe = 1;
  prePostConfig.flag_addEndingProbe   = 1;
  

  sequenceName = 'preInjury';

  preInjuryFolders = ...
    constructPrePostInjuryExperiment610A_01(...
                          dateId,...
                          sequenceId,...
                          sequenceName,...
                          stochasticWaves,...                          
                          auroraConfig,...
                          prePostConfig,...
                          expFolders,...
                          projectFolders);  
  sequenceId=sequenceId+1;


  [protocolPath,sequenceName] = fileparts(preInjuryFolders.protocolFolderName);
  protocolLocalDirWindows = strrep(protocolLocalDir,'/','\');

  preInjurySequenceSettings.sequenceFileName = [sequenceName,'.dsf'];
  preInjurySequenceSettings.baseFile = ['preInjury_610A_',dateId];
  preInjurySequenceSettings.isTimed = 1;
  preInjurySequenceSettings.delayTime =0;
  preInjurySequenceSettings.repeats   =0;
  preInjurySequenceSettings.expProtocolFolderName = ...
    [ experimentComputerFolder,...
      protocolLocalDirWindows,...
      '\',sequenceName,'\'];

  success=generateSequenceFile(...
    fullfile(preInjuryFolders.rootFolderPath,...
             preInjuryFolders.protocolFolderName),...
    preInjurySequenceSettings)  ;  

end

if(flag_injuryRampProtocol==1)


  rampConfig.muscle=configMuscle;
  rampConfig.timing=configTiming;
  rampConfig.tetanus=configTetanus;
  rampConfig.recovery = configRecovery;
  rampConfig.positioning = configPositioning;
  
  rampConfig.ramp.velocity = configMuscle.vceMaxMMPS*0.5; 
  rampConfig.ramp.waitTime = 1;
  rampConfig.ramp.length   = [3,5,7,9];  

  rampConfig.ramp.duration = rampConfig.ramp.length ./ rampConfig.ramp.velocity;
  rampConfig.ramp.duration = ...
    roundTimeToNearestSampleTime(rampConfig.ramp.duration,auroraConfig.default);
  rampConfig.ramp.velocity = rampConfig.ramp.length./rampConfig.ramp.duration;
  rampConfig.ramp.isActive = ones(size(rampConfig.ramp.length));
  

  %Probe trial settings
  rampConfig.probe = configProbe;


  alFolders = ...
    constructActiveLengtheningInjuryExperiment610A_01(...
                              dateId,...
                              sequenceId,...
                              'rampInjury',...
                              auroraConfig,...
                              rampConfig,...
                              expFolders,...
                              projectFolders);  

  [protocolPath,sequenceName] = fileparts(alFolders.protocolFolderName);
  protocolLocalDirWindows = strrep(protocolLocalDir,'/','\');

  alSequenceSettings.sequenceFileName = [sequenceName,'.dsf'];
  alSequenceSettings.baseFile = ['rampInjury_610A_',dateId];
  alSequenceSettings.isTimed = 0;
  alSequenceSettings.delayTime =0;
  alSequenceSettings.repeats   =0;
  alSequenceSettings.expProtocolFolderName = ...
    [ experimentComputerFolder,...
      protocolLocalDirWindows,...
      '\',sequenceName,'\'];

  success=generateSequenceFile(...
            fullfile(alFolders.rootFolderPath,...
                     alFolders.protocolFolderName),...
                     alSequenceSettings)  ;

  sequenceId=sequenceId+1;



end



if(flag_postInjuryProtocol==1)

  prePostConfig.flag_addStartingProbe = 1;
  prePostConfig.flag_addEndingProbe   = 1;
  

  sequenceName = 'postInjury';

  postInjuryFolders = ...
    constructPrePostInjuryExperiment610A_01(...
                          dateId,...
                          sequenceId,...
                          sequenceName,...
                          stochasticWaves,...                          
                          auroraConfig,...
                          prePostConfig,...
                          expFolders,...
                          projectFolders);  
  sequenceId=sequenceId+1;


  [protocolPath,sequenceName] = fileparts(postInjuryFolders.protocolFolderName);
  protocolLocalDirWindows = strrep(protocolLocalDir,'/','\');

  postInjurySequenceSettings.sequenceFileName = [sequenceName,'.dsf'];
  postInjurySequenceSettings.baseFile = ['postInjury_610A_',dateId];
  postInjurySequenceSettings.isTimed = 1;
  postInjurySequenceSettings.delayTime =0;
  postInjurySequenceSettings.repeats   =0;
  postInjurySequenceSettings.expProtocolFolderName = ...
    [ experimentComputerFolder,...
      protocolLocalDirWindows,...
      '\',sequenceName,'\'];

  success=generateSequenceFile(...
    fullfile(postInjuryFolders.rootFolderPath,...
             postInjuryFolders.protocolFolderName),...
    postInjurySequenceSettings)  ;  

end


if(flag_ruptureProtocol == 1)

  ruptureConfig.muscle      = configMuscle;
  ruptureConfig.timing      = configTiming;
  ruptureConfig.tetanus     = configTetanus;
  ruptureConfig.positioning = configPositioning;
  ruptureConfig.rupture.length      = [-10, 10];
  ruptureConfig.rupture.velocity    = [-1,1].*configMuscle.vceMaxMMPS*0.5;
  
  sequenceName = 'rupture';
  
  ruptureFolders = ...
    constructRuptureExperiment610A(...
                          dateId,...
                          sequenceId,...
                          sequenceName,...                   
                          auroraConfig,...
                          ruptureConfig,...
                          expFolders,...
                          projectFolders);
    sequenceId=sequenceId+1;

    [protocolPath,sequenceName] = ...
      fileparts(ruptureFolders.protocolFolderName);
    protocolLocalDirWindows = strrep(protocolLocalDir,'/','\');
  
    ruptureSequenceSettings.sequenceFileName = [sequenceName,'.dsf'];
    ruptureSequenceSettings.baseFile = ['rupture_610A_',dateId];
    ruptureSequenceSettings.isTimed = 0;
    ruptureSequenceSettings.delayTime =0;
    ruptureSequenceSettings.repeats   =0;
    ruptureSequenceSettings.expProtocolFolderName = ...
      [ experimentComputerFolder,...
        protocolLocalDirWindows,...
        '\',sequenceName,'\'];
  
    success=generateSequenceFile(...
      fullfile(ruptureFolders.rootFolderPath,...
               ruptureFolders.protocolFolderName),...
      ruptureSequenceSettings)  ;  
end
