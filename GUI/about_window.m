function fig = about_window(pos,ver)
%Create a GUI for displaying information about jMPC

% Jonathan Currie (C)
% Control Engineering 2009

[fig,add] = dialog_window('About',pos,[300 170]);
add('text','jMPC Simulation Tool',[10 136 280 24],'FontSize',16,'FontWeight','bold');
add('text',sprintf('Version %1.2f',ver),[10 114 280 18]);
add('text',{'Built on the jMPC class for constructing and','simulating simple Model Predictive Controllers.',...
            '','Jonathan Currie (C)','AUT University 2009'},[10 10 280 90]);
if(~nargout), clear fig; end
end
