function [fig,add] = dialog_window(name,pos,siz)
%dialog_window  Create an empty dialog of the jMPC GUI
%
%   [fig,add] = dialog_window(name,pos,siz) creates a figure with the
%   lower left corner POS and the size SIZ in pixels. Use
%   h = add(style,string,position,...) to place a control in it.

bg = [0.94 0.94 0.94];
fig = figure('WindowStyle','normal','Name',name,'NumberTitle','off','IntegerHandle','off','MenuBar','none',...
             'ToolBar','none','Resize','off','Color',bg,...
             'Units','pixels','Position',[pos siz]);
add = @(style,str,position,varargin) uicontrol('Parent',fig,'Style',style,'String',str,...
             'Units','pixels','Position',position,'BackgroundColor',bg,...
             'FontUnits','pixels','FontSize',12,varargin{:});
end
