function saved = save_window(pos,data)
%Create a GUI for Saving to the Workspace
%
%   Returns true when DATA was assigned to a variable in the workspace.

%   Jonathan Currie (C)
%   Control Engineering 2009

saved = false;
name = 'MPC1';
if(isa(data,'jGUI')), name = 'MPC_GUI1'; end

[fig,add] = dialog_window('Save To Workspace',pos,[300 110]);
add('text','Variable Name',[10 82 100 18],'HorizontalAlignment','left');
warn = add('text','Not a valid name!',[150 82 140 18],'ForegroundColor','r','Visible','off');
edit = add('edit',name,[10 52 280 26],'BackgroundColor','w','HorizontalAlignment','left');
add('pushbutton','OK',[10 12 100 28],'Callback',@ok);
add('pushbutton','Cancel',[190 12 100 28],'Callback',@(varargin) delete(fig));
uiwait(fig); %until the window is deleted

    function ok(varargin)
        str = strtrim(get(edit,'String'));
        if(~isvarname(str))
            set(warn,'Visible','on');
            return
        end
        assignin('base',str,data);
        saved = true;
        delete(fig);
    end
end
