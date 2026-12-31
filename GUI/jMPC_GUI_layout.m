function handles = jMPC_GUI_layout()
%jMPC_GUI_layout  Create the window and all controls of the jMPC GUI
%
%   handles = jMPC_GUI_layout() returns a structure with one field per
%   control. The window stays invisible, and jMPC_GUI adds the callbacks.
%
%   The layout is plain code, without a GUIDE figure file. Positions are in
%   pixels inside the parent, for a window of 1136 x 725 pixels.

bg = [0.94 0.94 0.94];
width = 1136; height = 725;
scrn = get(0,'ScreenSize');
%WindowStyle comes first: the user's default can be 'docked', which has no Position
fig = figure('WindowStyle','normal','Visible','off','Tag','jMPC_GUI','Name','jMPC Simulation Tool',...
             'NumberTitle','off','IntegerHandle','off','MenuBar','none',...
             'ToolBar','none','Color',bg,'Units','pixels',...
             'Position',[max(1,floor((scrn(3:4)-[width height])/2)) width height]);
handles = struct('figure1',fig);

%-- Menus --%
file = menu(fig,'file_menu','File');
    sub = menu(file,'load_menu','Load');
        menu(sub,'load_file_menu','From File');
        menu(sub,'load_workspace_menu','Import From Workspace');
        menu(sub,'load_example_menu','Example Models');
    sub = menu(file,'save_menu','Save');
        menu(sub,'save_file_menu','To File');
        menu(sub,'save_workspace_menu','Export to Workspace');
        menu(sub,'save_controller_menu','Export MPC Controller');
    menu(file,'exit_menu','Exit');
opts = menu(fig,'options_menu','Options');
    menu(opts,'auto_scale_menu','Auto Scaling','Checked','on');
    menu(opts,'auto_ts_menu','Auto Calculate Ts','Checked','on');
    menu(opts,'data_log_menu','Data Logging');
    menu(opts,'demo_mode','Demo Mode');
help = menu(fig,'help_menu','Help');
    menu(help,'doc_menu','Documentation');
    menu(help,'about_menu','About');

%-- Header --%
p = panel(fig,'sim_panel','',[4 686 136 36]);
    control(p,'start_button','pushbutton','Start',[4 4 62 26]);
    control(p,'pause_button','pushbutton','Pause',[69 4 62 26]);
control(fig,'title_text','text','jMPC Simulation Tool',[430 692 276 26],...
        'FontSize',20,'FontWeight','bold');
control(fig,'version_text','text','',[966 694 160 20],'HorizontalAlignment','right');

%-- Plots --%
plotaxes('outPres',[58 379 450 286]);
plotaxes('outPred',[508 379 150 286]);
plotaxes('inPres',[58 29 450 286]);
plotaxes('inPred',[508 29 150 286]);
plotaxes('out_led',[487 669 15 15]);
plotaxes('in_led',[487 319 15 15]);

%-- Plant & Model --%
top = panel(fig,'top_panel','',[668 468 458 212]);
    p = panel(top,'plant_panel','Plant',[6 6 160 202]);
        control(p,'plant_list','listbox','',[8 104 142 76]);
        control(p,'plant_text','text','Please Select a Plant',[8 4 146 96],...
                'HorizontalAlignment','left');
    p = panel(top,'model_panel','Model',[170 6 160 202]);
        control(p,'model_list','listbox','',[8 104 142 76]);
        control(p,'model_text','text','Please Select a Model',[8 4 146 96],...
                'HorizontalAlignment','left');
    control(top,'refresh_button','pushbutton','Refresh Variables',[336 164 114 28]);
    control(top,'auto_button','pushbutton','Auto Load',[336 130 114 28]);

%-- Tabs: one panel per tab, jMPC_GUI shows one of them --%
names = {'Setup','Advanced','Simulation'};
for i = 1:3
    control(fig,sprintf('tab_button%d',i),'togglebutton',names{i},[668+(i-1)*104 436 102 26]);
    tab(i) = panel(fig,sprintf('tab_panel%d',i),'',[668 208 458 228]); %#ok<AGROW>
end

%Setup tab
control(tab(1),'weights_label','text','Tuning Weights',[10 204 210 18]);
numbers(tab(1),'weights_table',{'U','Y'},76,[10 114 214 90]);
control(tab(1),'prediction_label','text','Prediction Horizon',[234 204 108 18]);
control(tab(1),'prediction_edit','edit','',[238 178 88 25]);
control(tab(1),'control_label','text',{'Control Horizon','or Blocking Moves'},[232 140 112 34]);
control(tab(1),'control_edit','edit','',[238 114 88 25]);
control(tab(1),'default_label','text','Default Settings',[346 204 106 18]);
control(tab(1),'default_button','pushbutton','Defaults',[350 178 98 25]);
control(tab(1),'qp_label','text','QP Solver',[346 140 106 18]);
control(tab(1),'qp_popup','popupmenu',{'jMPC Mehrotra'},[332 114 122 25]);
control(tab(1),'constraints_label','text','Constraints',[10 94 438 18]);
numbers(tab(1),'constraints_table',{'Umin','Umax','Umax Rate','Ymin','Ymax'},76,[10 5 438 89]);

%Advanced tab
p = panel(tab(2),'state_est_panel','State Estimation',[6 6 146 216]);
    control(p,'state_est_check','checkbox','Enable Estimation',[8 172 132 22]);
    slider(p,'state_est_slide',[12 12 20 152],[0 1],0.5);
    control(p,'state_est_text_top','text','Gain:',[44 124 90 18]);
    control(p,'state_est_text','text','',[44 104 90 18]);
p = panel(tab(2),'options_panel','Options',[156 6 146 216]);
    control(p,'sample_label','text',{'Controller Sampling','Period (s)'},[6 162 132 34]);
    control(p,'sample_edit','edit','0.1',[22 136 100 25]);
    control(p,'frame_label','text','Window Length',[6 106 132 18]);
    control(p,'frame_popup','popupmenu',{'0.01s','0.1s','1s','10s','100s','1000s'},[22 80 100 25]);
    control(p,'soft_label','text','Soft Output Constraints',[2 44 140 18]);
    control(p,'soft_check','checkbox','Enable Soft Y',[20 20 116 22]);
p = panel(tab(2),'setpoints_panel','Initial Setpoints',[306 80 146 142]);
    numbers(p,'setpoints_table',{'Value'},70,[8 6 128 112]);
p = panel(tab(2),'speed_panel','Simulation Speed',[306 6 146 70]);
    control(p,'speed_check','checkbox','Enable Slow Mode',[6 18 136 22]);

%Simulation tab
p = panel(tab(3),'setpoint_panel','Setpoint',[6 6 146 216]);
    slider(p,'setpoint_slide',[12 12 20 180],[-10 10],0);
    control(p,'setpoint_popup','popupmenu',{'Output 1'},[42 168 94 25]);
p = panel(tab(3),'noise_panel','Measurement Noise',[156 6 146 216]);
    control(p,'noise_check','checkbox','Enable Noise',[8 172 132 22]);
    slider(p,'noise_slide',[12 12 20 152],[-5 5],-5);
    control(p,'noise_popup','popupmenu',{'Output 1'},[42 140 94 25]);
    control(p,'noise_text_top','text','Noise Value:',[42 112 94 18]);
    control(p,'noise_text','text','',[42 92 94 18]);
p = panel(tab(3),'load_panel','Load Disturbance',[306 6 146 216]);
    control(p,'load_check','checkbox','Enable Disturbance',[4 172 138 22]);
    slider(p,'load_slide',[12 12 20 152],[-5 5],0);
    control(p,'load_popup','popupmenu',{'Input 1'},[42 140 94 25]);
    control(p,'load_text_top','text','Load Value:',[42 112 94 18]);
    control(p,'load_text','text','',[42 92 94 18]);

%-- Console & Description --%
p = panel(fig,'console_panel','Console',[668 6 290 198]);
    control(p,'console_text','text','',[8 8 272 168],'HorizontalAlignment','left',...
            'BackgroundColor','w');
p = panel(fig,'desc_panel','Description',[962 6 164 198]);
    control(p,'desc_edit','edit','',[7 8 148 168],'Max',15,'HorizontalAlignment','left');

set([handles.outPred handles.inPred],'YTick',[]); %they share the scale of the left axes

%Let the controls follow the size of the window
tags = fieldnames(handles);
for i = 1:length(tags)
    h = handles.(tags{i});
    if(~any(strcmp(get(h,'Type'),{'figure','uimenu'})))
        set(h,'Units','normalized');
    end
end
%A window that does not fit on the screen loses its title bar and menus
avail = 0.88*scrn(3:4);
if(all(scrn(3:4) > 1) && any([width height] > avail))
    siz = floor([width height]*min(avail./[width height]));
    set(fig,'Position',[max(1,floor((scrn(3:4)-siz)/2)) siz]);
end

    %-- Constructors, they also store the handle under the tag --%
    function h = menu(parent,tag,label,varargin)
        h = uimenu(parent,'Tag',tag,'Label',label,varargin{:});
        handles.(tag) = h;
    end

    function h = panel(parent,tag,label,pos)
        h = uipanel('Parent',parent,'Tag',tag,'Title',label,'Units','pixels',...
                    'Position',pos,'BackgroundColor',bg,'FontUnits','pixels',...
                    'FontSize',12,'FontWeight','bold');
        handles.(tag) = h;
    end

    function h = control(parent,tag,style,str,pos,varargin)
        colour = bg;
        if(any(strcmp(style,{'edit','listbox','popupmenu'}))), colour = [1 1 1]; end
        h = uicontrol('Parent',parent,'Tag',tag,'Style',style,'String',str,...
                      'Units','pixels','Position',pos,'BackgroundColor',colour,...
                      'FontUnits','pixels','FontSize',12,varargin{:});
        handles.(tag) = h;
    end

    function slider(parent,tag,pos,limits,value)
        control(parent,tag,'slider','',pos,'Min',limits(1),'Max',limits(2),'Value',value,...
                'SliderStep',[0.01 0.1],'BackgroundColor',[0.9 0.9 0.9]);
    end

    function numbers(parent,tag,columns,colwidth,pos)
        h = uitable('Parent',parent,'Tag',tag,'ColumnName',columns,...
                    'ColumnWidth',repmat({colwidth},1,length(columns)),...
                    'ColumnEditable',true(1,length(columns)),...
                    'Data',repmat({''},10,length(columns)),...
                    'Units','pixels','Position',pos,'FontUnits','pixels','FontSize',12);
        handles.(tag) = h;
    end

    function plotaxes(tag,pos)
        handles.(tag) = axes('Parent',fig,'Tag',tag,'Units','pixels','Position',pos,...
                             'Box','on','XTick',[],'FontUnits','pixels','FontSize',12);
    end
end
