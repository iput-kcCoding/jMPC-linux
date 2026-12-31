function ok = jMPC_GUI_Test()
%jMPC_GUI_Test  Run the example systems in the GUI and report errors
%
%   ok = jMPC_GUI_Test() opens the jMPC GUI, loads each example, runs it for
%   two seconds and presses every tab. It takes about half a minute and
%   overwrites the variables Model, Plant, Np, Nc, uwt, ywt, con, setp and Ts
%   in the base workspace.

names = {'Rossiter SISO','Rossiter MIMO','Maciejowski Cessna','Quanser 3DOF Helicopter',...
         'Wood Berry','Lund NL Helicopter','DIW NL Pendulum','Lund NL Quad Tank'};
fig = jMPC_GUI();
h = guidata(fig);
ok = true;
fprintf('\njMPC GUI Test\n');
for i = 1:length(names)
    lastwarn('');
    try
        ex = gui_examples(i);
        vars = {'Model',ex.Model; 'Plant',ex.Plant; 'Np',ex.Np; 'Nc',ex.Nc;...
                'uwt',ex.Weights.uwt; 'ywt',ex.Weights.ywt; 'con',ex.Constraints;...
                'setp',ex.Setpoints; 'Ts',ex.Ts};
        for j = 1:size(vars,1), assignin('base',vars{j,1},vars{j,2}); end
        set(h.frame_popup,'Value',ex.Options.window);
        press(h.auto_button);
        press(h.start_button);
        for j = 1:3, press(h.(sprintf('tab_button%d',j))); end
        pause(2);
        if(~strcmp(get(h.start_button,'UserData'),'Running'))
            error('%s',strjoin(cellstr(get(h.console_text,'String'))',' '));
        end
        press(h.start_button); %stop
        result = 'ok';
        if(~isempty(lastwarn())), result = ['ok, warning: ' lastwarn()]; end
    catch ME
        ok = false;
        result = ['FAILED: ' ME.message];
        if(strcmp(get(h.start_button,'UserData'),'Running')), press(h.start_button); end
    end
    fprintf('  %-25s %s\n',names{i},result);
end
if(ok), fprintf('All checks passed\n'); end
end

function press(button)
%Do what a click on the control does
callback = get(button,'Callback');
callback(button,[]);
end
