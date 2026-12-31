function example = example_window(pos)
%Create a GUI for selecting an Example System
%
%   Returns a jGUI object, or [] when the user cancels.

% Jonathan Currie (C)
% Control Engineering 2009

names = {'Rossiter SISO','Rossiter MIMO','Maciejowski Cessna','Quanser 3DOF Helicopter',...
         'Wood Berry','Lund NL Helicopter','DIW NL Pendulum','Lund NL Quad Tank'};
example = [];
[fig,add] = dialog_window('Example Loader',pos,[470 260]);
add('text','Select An Example',[10 232 450 20],'FontSize',14);
list = add('listbox',names,[10 50 200 176],'BackgroundColor','w','Callback',@show);
info = add('text','',[220 50 240 176],'HorizontalAlignment','left');
add('pushbutton','OK',[60 12 100 28],'Callback',@ok);
add('pushbutton','Cancel',[290 12 100 28],'Callback',@(varargin) delete(fig));
selected = [];
show();
uiwait(fig); %until the window is deleted

    function show(varargin)
        selected = gui_examples(get(list,'Value'));
        set(info,'String',selected.Options.notes);
    end

    function ok(varargin)
        example = selected;
        delete(fig);
    end
end
