function indexEnd = ...
  createMavacamtenPilotExperiments600A_LarbSine(...
                      indexStart,...
                      seriesName,...
                      settingsMavacamten,...
                      stochasticWaveSet,...
                      calibrationStochasticWave,...
                      sinSeries,...
                      sinProbeSeries,...
                      sinCalibrationSeries,...
                      writeProtocolHeader,...
                      appendToFolderName,...
                      projectFolders,...
                      auroraConfigWaveSet,...
                      auroraConfigLowRes,...
                      settingsExperiment)



%%
% Basic input checking
%%

assert(strcmp(auroraConfigWaveSet.defaultTimeUnit,'ms'),...
       'Error: printed time values configured for ms only.');
assert(strcmp(auroraConfigWaveSet.defaultLengthUnit,'Lo'),...
       'Error: printed length values configured for Lo only.');
assert(strcmp(auroraConfigWaveSet.defaultFrequencyUnit,'Hz'),...
       'Error: printed frequency values configured for Hz only.');


assert(strcmp(auroraConfigWaveSet.defaultTimeUnit,...
              auroraConfigLowRes.defaultTimeUnit),...
  'Error: both auroraConfig structs need the same time units');
assert(strcmp(auroraConfigWaveSet.defaultLengthUnit,...
               auroraConfigLowRes.defaultLengthUnit),...
  'Error: both auroraConfig structs need the same length units');
assert(strcmp(auroraConfigWaveSet.defaultFrequencyUnit,...
               auroraConfigLowRes.defaultFrequencyUnit),...
  'Error: both auroraConfig structs need the same frequency units');



%%
% Setup files
%%

timeFieldName = ['time_',auroraConfigWaveSet.defaultTimeUnit];

bandwidthFieldName = ...
    ['bandwidth_',auroraConfigWaveSet.defaultFrequencyUnit];
amplitudeFieldName = ...
    ['amplitude_',auroraConfigWaveSet.defaultLengthUnit];        

nameMod='';
nameAppend = ['_impedance',appendToFolderName];
if(~isempty(seriesName))

  nameAppend = ['_',seriesName,nameAppend];
end

[codeDir, codeProtocolDir, codeWaveDir, codeLabelDir,dateId] = ...
    getTrialDirectories600AUpd(projectFolders,nameAppend,settingsExperiment);


trialFileFolderSettings.codeDir        = codeDir;
trialFileFolderSettings.codeWavesDir   = codeWaveDir;
trialFileFolderSettings.codeProtocolDir= codeProtocolDir;
trialFileFolderSettings.codeLabelDir   = codeLabelDir;
trialFileFolderSettings.dateId         = dateId;

fidProtocol = [];

if(writeProtocolHeader==1)
    fidProtocol = fopen(fullfile(codeProtocolDir,...
                          ['protocol_',dateId,'.csv']),'w');
    
    fprintf(fidProtocol,'%s,%s,%s,%s,%s,%s,%s\n',...
        'Number','Type','Starting_Length_Lo',...
        'Take_Photo','Block','FileName','Comment');
else
    fidProtocol = fopen(fullfile(codeProtocolDir,...
                          ['protocol_',dateId,'.csv']),'a');
end

assert(length(stochasticWaveSet)==1,...
    'Error: stochasticWaveSet should only have one element');


%%
% Isometric trials
%%


jsonFileNameArray = [];
fileCount=indexStart;


%%
% Impedance settings trials
%%
zTrialSettingsDefault.useMinimalData    = 1;

zTrialSettingsDefault.moveToStartingLength=1;
zTrialSettingsDefault.moveToTargetLength  =1;
zTrialSettingsDefault.applyStepChanges    =1;
zTrialSettingsDefault.applyLengthArb      =1;
zTrialSettingsDefault.applySinSeries      =1;

zTrialSettingsDefault.start.bathNumber  = nan;
zTrialSettingsDefault.start.length      = nan;
zTrialSettingsDefault.target.bathNumber = nan;
zTrialSettingsDefault.target.length     = nan;
zTrialSettingsDefault.length.isRelative = 0;
zTrialSettingsDefault.length.ratePerSecond = 0.1;
zTrialSettingsDefault.passiveRelaxationTime = 5*60*auroraConfigWaveSet.oneSecond; %5 min.

zTrialSettingsDefault.sineSeries.amplitude = 0.001;
zTrialSettingsDefault.Larb.amplitude       = 0.001;
zTrialSettingsDefault.sineProbe.amplitude  = 0.001;


fieldBW =auroraConfigWaveSet.labels.bandwidth;
flag_mergedStochasticSet=0;

if(length(stochasticWaveSet(1).metadata.(fieldBW))==1)
  
  bwStr = ['',num2str(round(stochasticWaveSet(1).metadata.bandwidth_Hz)),'Hz'];
  ampStr= sprintf('%1.3f%s',zTrialSettingsDefault.Larb.amplitude,...
                            auroraConfigWaveSet.defaultLengthUnit);
  id=strfind(ampStr,'.');
  ampStr(id)='p';
  
  zTrialSettingsDefault.Larb.fileName = ['larb_',dateId,'_',bwStr,'_',ampStr];
  flag_mergedStochasticSet=0;
else
  zTrialSettingsDefault.Larb.fileName = '';
  flag_mergedStochasticSet=1;
end

zTrialSettingsDefault.Larb.scaleAmplitude = 1;
if(flag_mergedStochasticSet==1)
  zTrialSettingsDefault.Larb.scaleAmplitude=0;
end

zTrialSettingsDefault.Larb.id = nan;
zTrialSettingsDefault.Larb.writeFile=0;

%To match Figure 2 of Kawai and Halvorson 2007 
% (data from Davis et al.2002)
stepSeries.steps  = [-0.0012,0.0012,0.0012,-0.0012];
stepSeries.isRelative=1;

%
% Generate a passive and active impedance trial across all of the
% conditions
%
idxZ=1;

% Mavacamten concentration
for idxMava = 1:1:length(settingsMavacamten.mavacamten)



  % Temperature
  for idxTemp = 1:1:length(settingsMavacamten.temperature)

%     blockName=sprintf('%s_%s_%s',...
%                       settingsMavacamten.mavacamten{idxMava},...
%                       settingsMavacamten.temperature{idxTemp},...
%                       'screen');
% 
%     startingLength = 1.0;
%     startingBathId = auroraConfigLowRes.bath.passive;
%   
%     jsonFileNames=createActivePassiveScreeningTrial600A(...    
%                     fileCount,...                    
%                     seriesName,...
%                     blockName,...
%                     startingLength,...
%                     startingBathId,...
%                     fidProtocol,...
%                     auroraConfigLowRes,...
%                     trialFileFolderSettings,...
%                     settingsExperiment);
%     jsonFileNameArray = [jsonFileNameArray,jsonFileNames];
%     fileCount=fileCount+1;

    zTrialSettings=zTrialSettingsDefault;

    % Passive/active
    for idxT = 1:1:2

      switch idxT
        case 1

          zTrialSettings.start.bathNumber  = auroraConfigWaveSet.bath.passive;
          zTrialSettings.target.bathNumber = auroraConfigWaveSet.bath.passive;
          zTrialSettings.start.length = 1.0;
          zTrialSettings.target.length= settingsMavacamten.isometricNormLengths(idxZ);
  
          zTrialSettings.Larb.id=1;
          zTrialSettings.Larb.writeFile = 1;
          zTrialSettings.Larb.fileName = '';
          zTrialSettings.Larb.useProtocolFileName=1;
        
          blockName=sprintf('%s_%s_%s',...
                            settingsMavacamten.mavacamten{idxMava},...
                            settingsMavacamten.temperature{idxTemp},...
                            'passive');

        case 2
          zTrialSettings.start.bathNumber  = auroraConfigWaveSet.bath.passive;
          zTrialSettings.target.bathNumber = auroraConfigWaveSet.bath.active;
          zTrialSettings.start.length = 1.0;
          zTrialSettings.target.length= settingsMavacamten.isometricNormLengths(idxZ);
  
    
          zTrialSettings.Larb.id=1;
          zTrialSettings.Larb.writeFile = 1;
          zTrialSettings.Larb.fileName = '';
          zTrialSettings.Larb.useProtocolFileName=1;

          blockName=sprintf('%s_%s_%s',...
                            settingsMavacamten.mavacamten{idxMava},...
                            settingsMavacamten.temperature{idxTemp},...
                            'active');
        otherwise 
          assert(0,'Error');
      end

      if(flag_mergedStochasticSet==1)
        zTrialSettings.Larb.useProtocolFileName=1;
        zTrialSettings.Larb.id=1;
        zTrialSettings.Larb.writeFile = 1;
        zTrialSettings.Larb.fileName = '';              
      end
    
      jsonFileNames = createImpedanceTrial600A_LarbSine(...    
                                    fileCount,...                    
                                    seriesName,...
                                    blockName,...
                                    stochasticWaveSet,...
                                    sinSeries,...
                                    stepSeries,...
                                    zTrialSettings,...
                                    fidProtocol,... 
                                    auroraConfigWaveSet,...
                                    trialFileFolderSettings,...
                                    settingsExperiment);
  
      jsonFileNameArray = [jsonFileNameArray,jsonFileNames];
      fileCount=fileCount+1; 

    end

  end
end



%%
%Screening trials again, so we can quantify the degradation.
%%

% blockName=sprintf('%s_%s_%s',...
%                   settingsMavacamten.mavacamten{idxMava},...
%                   settingsMavacamten.temperature{idxTemp},...
%                   'screen');
% 
% startingLength = 1.0;
% startingBathId = auroraConfigLowRes.bath.passive;
% 
% jsonFileNames=createActivePassiveScreeningTrial600A(...    
%                 fileCount,...                    
%                 seriesName,...
%                 blockName,...
%                 startingLength,...
%                 startingBathId,...
%                 fidProtocol,...
%                 auroraConfigLowRes,...
%                 trialFileFolderSettings,...
%                 settingsExperiment);
% jsonFileNameArray = [jsonFileNameArray,jsonFileNames];
% fileCount=fileCount+1;


%%
%Karnovsky trial (fixation - needed to calibrate the machine)
%%

zTrialSettingsDefault.moveToStartingLength=0;
zTrialSettingsDefault.moveToTargetLength  =0;
zTrialSettingsDefault.applyStepChanges    =0;
zTrialSettingsDefault.applyLengthArb      =1;
zTrialSettingsDefault.applySinSeries      =1;

zTrialSettings=zTrialSettingsDefault;

zTrialSettings.start.bathNumber  = auroraConfigWaveSet.bath.Karnovsky;
zTrialSettings.target.bathNumber = auroraConfigWaveSet.bath.Karnovsky;
zTrialSettings.start.length = 1.0;
zTrialSettings.target.length= 1.0;
zTrialSettings.activationScaling =1;     

zTrialSettings.Larb.id=1;
zTrialSettings.Larb.writeFile = 1;
zTrialSettings.Larb.fileName = '';
zTrialSettings.Larb.useProtocolFileName=1;      

zTrialSettings.sineSeries.amplitude = 0.001;
zTrialSettings.Larb.amplitude       = 0.001;
zTrialSettings.sineProbe.amplitude  = 0.001;  

sinSeriesTrial=sinCalibrationSeries;
blockName='Karnovsky';

if(flag_mergedStochasticSet==1)
  zTrialSettings.Larb.useProtocolFileName=1;
  zTrialSettings.Larb.id=1;
  zTrialSettings.Larb.writeFile = 1;
  zTrialSettings.Larb.fileName = '';      
end

jsonFileNames = createImpedanceTrial600A_LarbSine(...    
                              fileCount,...                    
                              seriesName,...
                              blockName,...
                              calibrationStochasticWave,...
                              sinSeriesTrial,...
                              stepSeries,...
                              zTrialSettings,...
                              fidProtocol,... 
                              auroraConfigWaveSet,...
                              trialFileFolderSettings,...
                              settingsExperiment);

jsonFileNameArray = [jsonFileNameArray,jsonFileNames];
fileCount=fileCount+1; 


%%
% Write the experiment-level meta data files
%%
fclose(fidProtocol);

protocolMetaData.trials = jsonFileNameArray;

protocolMetaData.experiment.date = 'YYYY/MM/DD';
protocolMetaData.experiment.location = 'University of Stuttgart';
protocolMetaData.experiment.experimenter='Sven Weidner';
protocolMetaData.experiment.apparatus = 'Aurora 1400A';
protocolMetaData.experiment.specimen = 'animal-muscle-name';
protocolMetaData.experiment.temperature_C = nan;
protocolMetaData.experiment.temperature_control = nan;
protocolMetaData.experiment.length_mm = nan;
protocolMetaData.experiment.width_mm = nan;
protocolMetaData.experiment.height_mm = nan;
protocolMetaData.experiment.rho_kg_m3 = nan;
protocolMetaData.experiment.material = '';
protocolMetaData.experiment.maximum_isometric_stress_kPa = nan;
protocolMetaData.experiment.comment = nan;

protocolMetaData.funding.agency = 'Deutsche Forschungsgemeinschaft';
protocolMetaData.funding.number = {'540349998','405834662'};
protocolMetaData.funding.authors = 'Matthew Millard, André Tomalka';
protocolMetaData.funding.institution = 'Institute of Sport and Movement Science, University of Stuttgart, Stuttgart, Germany';

protocolMetaData.ethics.board = 'Regierungspräsidium Stuttgart, Referat 35';
protocolMetaData.ethics.number = 'RPS35-9185-99/411';
protocolMetaData.ethics.dates = 'January 1, 2024 to December 31, 2028';

jsonProtocolMetaData = jsonencode(protocolMetaData);

if(~isempty(settingsExperiment))
    fnameJsonProtocol = fullfile(codeDir,[settingsExperiment.folderName,'.json']);
else
    fnameJsonProtocol = fullfile(codeDir,...
        [dateId,'_',seriesName,'_impedance','_600A.json']);
end
fidJsonProtocol = fopen(fnameJsonProtocol,'w');
fprintf(fidJsonProtocol,jsonProtocolMetaData);
fclose(fidJsonProtocol);

indexEnd=indexStart+fileCount;



