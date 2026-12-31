function closer = jMPCloadModel(mdl)
%jMPCloadModel  Load a Simulink model for the duration of one simulation
%
%   closer = jMPCloadModel(mdl) loads the model MDL in the background. The
%   model is closed without saving when CLOSER is cleared.
%
%   sim() alone leaves its model in memory. If the file is replaced later, for
%   example by a new version of jMPC, Simulink keeps the old copy and warns that
%   the file has been changed on disk. A model that the user has open or has
%   edited is left alone.

%A hidden copy from an earlier run may be older than the file
if(bdIsLoaded(mdl) && strcmp(get_param(mdl,'Dirty'),'off') && ...
        isempty(find_system(mdl,'SearchDepth',0,'Open','on')))
    close_system(mdl,0);
end
names = {mdl,'jMPClib'}; %the model loads this library
loaded = cellfun(@(name) bdIsLoaded(name),names);
load_system(mdl);
closer = onCleanup(@() close_models(names(~loaded)));
end

function close_models(names)
for i = 1:length(names)
    if(bdIsLoaded(names{i})), close_system(names{i},0); end
end
end
