function configSequence=getConfigurationSequence610A(...
                         expComputerFolderPath,...
                         isWindows)

configSequence.fileName = '';
configSequence.baseFile = '';
configSequence.isTimed   = nan;
configSequence.delayTime = nan;
configSequence.repeats   = nan;
configSequence.pathToParentFolder = expComputerFolderPath;
configSequence.isWindows = isWindows;

if(isWindows==1)
  assert(~contains(expComputerFolderPath,'/'),...
    ['Error: expComputerFilePath cannot ',...
    'have / as it is for a windows machine']);
else
  assert(~contains(expComputerFolderPath,'\'),...
    ['Error: expComputerFilePath cannot ',...
    'have \ as it is for a linux/apple machine']);
end
