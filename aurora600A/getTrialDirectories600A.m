function [codeDir, codeProtocolDir,codeWaveDir,codeLabelDir,dateId] = ...
    getTrialDirectories600A(projectFolders, appendIdName, ...
    settingsExperiment)

[y,m,d] = datevec(date());
if(~isempty(settingsExperiment))
    if(~isempty(settingsExperiment.date.y))
        y = settingsExperiment.date.y;
    end
    if(~isempty(settingsExperiment.date.m))
        m = settingsExperiment.date.m;
    end
    if(~isempty(settingsExperiment.date.d))
        d = settingsExperiment.date.d;
    end
end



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

codeFolderName = [dateId,appendIdName,'_600A'];
if(~isempty(settingsExperiment))
    if(~isempty(settingsExperiment.folderName))
        codeFolderName = settingsExperiment.folderName;
    end
end

codeDir         =...
    fullfile(projectFolders output600A_code,codeFolderName);
codeProtocolDir    = ...
    fullfile(projectFolders output600A_code,codeFolderName,...
    'protocols');
codeWaveDir    = ...
    fullfile(projectFolders output600A_code,codeFolderName,...
    'wave');
codeLabelDir    = ...
    fullfile(projectFolders output600A_code,codeFolderName,...
    'segmentLabels');
dataDir    = ...
    fullfile(projectFolders output600A_code,codeFolderName,...
    'data');

fileFolderList=dir(projectFolders output600A_code);
codeDirExists=0;

for i=1:1:length(fileFolderList)
    if(fileFolderList(i).isdir && strcmp(fileFolderList(i).name,codeFolderName))
        codeDirExists=1;
    end
end

forceClean = 0;
if(~isempty(settingsExperiment))
    forceClean = settingsExperiment.clean;
end

if(codeDirExists==1 && forceClean == 1)
    if(settingsExperiment.clean==1)
        [status, message, messageid] = rmdir(codeDir,'s');
        if(status==1)
            disp(['  successfully cleaned: ',codeDir]);
        else
            disp(['  cleaning failed     : ',codeDir]);        
        end
    end
end

if(codeDirExists==1 && forceClean == 0)
    waveDirExists=0;
    protocolDirExists=0;
    labelDirExists=0;  
    dataDirExists=0;
    fileFolderList=dir(codeDir);
    for i=1:1:length(fileFolderList)
        if(fileFolderList(i).isdir && strcmp(fileFolderList(i).name,'segmentLabels'))
            labelDirExists=1;
        end
        if(fileFolderList(i).isdir && strcmp(fileFolderList(i).name,'data'))
            dataDirExists=1;
        end
        if(fileFolderList(i).isdir && strcmp(fileFolderList(i).name,'protocols'))
            protocolDirExists=1;
        end
        if(fileFolderList(i).isdir && strcmp(fileFolderList(i).name,'wave'))
            waveDirExists=1;
        end
    end
    if(protocolDirExists==0)
        mkdir(codeProtocolDir);
    end
    if(labelDirExists==0)
        mkdir(codeLabelDir);
    end
    if(dataDirExists==0)
        mkdir(dataDir);
    end
    if(waveDirExists==0)
        mkdir(codeWaveDir);
    end
else
    mkdir(codeDir);
    mkdir(codeProtocolDir);
    mkdir(codeWaveDir);    
    mkdir(codeLabelDir); 
    mkdir(dataDir); 
end