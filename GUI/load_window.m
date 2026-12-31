function data = load_window(pos)
%Create a GUI for loading from the Workspace
%
%   Returns the selected jGUI object, or [] when the user cancels.

%   Jonathan Currie (C)
%   Control Engineering 2009

data = [];
%Find the jGUI objects in the base workspace
vars = evalin('base','who');
found = false(size(vars));
for i = 1:length(vars)
    found(i) = isa(evalin('base',vars{i}),'jGUI');
end
vars = vars(found);

[fig,add] = dialog_window('Load From Workspace',pos,[470 260]);
list = add('listbox',vars,[10 50 220 200],'BackgroundColor','w','Callback',@show);
info = add('text','No Data Available',[240 50 220 200],'HorizontalAlignment','left');
add('pushbutton','OK',[10 12 100 28],'Callback',@ok);
add('pushbutton','Cancel',[130 12 100 28],'Callback',@(varargin) delete(fig));
selected = [];
show();
uiwait(fig); %until the window is deleted

    function show(varargin)
        if(isempty(vars)), return; end
        selected = evalin('base',vars{get(list,'Value')});
        notes = '';
        if(isfield(selected.Options,'notes')), notes = selected.Options.notes; end
        if(isempty(strtrim(char(notes)))), notes = 'No Description Available'; end
        set(info,'String',notes);
    end

    function ok(varargin)
        data = selected;
        delete(fig);
    end
end
