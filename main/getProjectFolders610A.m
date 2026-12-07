%%
% SPDX-FileCopyrightText: 2023 Matthew Millard <millard.matthew@gmail.com>
%
% SPDX-License-Identifier: MIT
%
% If you use this code in your work please cite the pre-print of this paper
% or the most recent peer-reviewed version of this paper:
%
%    Matthew Millard, David W. Franklin, Walter Herzog. 
%    A three filament mechanistic model of musculotendon force and impedance. 
%    bioRxiv 2023.03.27.534347; doi: https://doi.org/10.1101/2023.03.27.534347 
%
%%

function projectFolders = getProjectFolders610A(rootProjectDirectoryFullPath)

currDir = pwd();

%check the root directory
cd(rootProjectDirectoryFullPath);
rootDirContents = dir();


flag_rootDirPathValid = 0;
for i=1:1:length(rootDirContents)
    if(strcmp(rootDirContents(i).name,'.rootDirectory') && ...
       rootDirContents(i).isdir == 0)
        flag_rootDirPathValid = 1;
    end
end
cd(currDir);

assert(flag_rootDirPathValid==1, ['Error: the rootProjectDirectoryFullPath ',...
    'does not appear to be the root project directory because it is missing ',...
    'hidden file (.rootDirectory) that marks it as the root project directory.']);

projectFolders.main    = fullfile(rootProjectDirectoryFullPath,'main'   ); 
projectFolders.aurora610A  = fullfile(rootProjectDirectoryFullPath,'aurora610A' );   

projectFolders.signals  = fullfile(rootProjectDirectoryFullPath,'signals' );   

projectFolders.output  = fullfile(rootProjectDirectoryFullPath,'output' );  
projectFolders.common  = ...
                    fullfile(rootProjectDirectoryFullPath,'common' );  


projectFolders.block610A = ...
                    fullfile(rootProjectDirectoryFullPath,'libraryBlock610A' );  

projectFolders.experiments610A  = ...
                    fullfile(rootProjectDirectoryFullPath,'libraryExperiments610A' );  
projectFolders.impedance610A  = ...
                    fullfile(rootProjectDirectoryFullPath,'impedance610A' );  

projectFolders.metaData610A = fullfile(rootProjectDirectoryFullPath,'metaData610A');

projectFolders.postprocessing  ...
                = fullfile(rootProjectDirectoryFullPath,'postprocessing' );  

projectFolders.output610A_plots     = fullfile(projectFolders.output,'plots','610A');
projectFolders.output610A_structs   = fullfile(projectFolders.output,'structs','610A');
projectFolders.output610A_tables    = fullfile(projectFolders.output,'tables','610A');
projectFolders.output610A_code      = fullfile(projectFolders.output,'code','610A');

projectFolders.properties610A  = ...
                    fullfile(rootProjectDirectoryFullPath,'libraryProperties610A' );  

projectFolders.trials610A  = ...
                    fullfile(rootProjectDirectoryFullPath,'libraryTrials610A' );  

