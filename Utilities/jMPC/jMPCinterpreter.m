function mode = jMPCinterpreter(mode)
%jMPCinterpreter  Get or set how jMPC plots typeset their text
%
%   jMPCinterpreter()         returns the current interpreter
%   jMPCinterpreter('latex')  LaTeX fonts and formulas (default)
%   jMPCinterpreter('tex')    the MATLAB TeX markup of jMPC 3.22
%
%   The setting lasts until MATLAB is closed. Put the call in startup.m to keep it.

key = 'jMPC_Interpreter';
if(nargin > 0)
    if(~any(strcmp(mode,{'latex','tex'})))
        error('jMPC:Interpreter','The interpreter must be ''latex'' or ''tex''');
    end
    setappdata(0,key,mode);
elseif(isappdata(0,key))
    mode = getappdata(0,key);
else
    mode = 'latex';
    %Octave needs its Qt or FLTK graphics and a LaTeX installation for this
    if(exist('OCTAVE_VERSION','builtin') == 5)
        found = ~isempty(file_in_path(getenv('PATH'),'latex')) && ...
                ~isempty(file_in_path(getenv('PATH'),'dvipng'));
        if(strcmp(graphics_toolkit(),'gnuplot') || ~found), mode = 'tex'; end
    end
end
end
