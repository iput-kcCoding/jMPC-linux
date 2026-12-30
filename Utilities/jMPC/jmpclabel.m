function varargout = jmpclabel(fun,str,varargin)
%jmpclabel  Write a title, axis label or legend in the font of jMPC plots
%
%   jmpclabel(@title,'Input: $u(k)$') typesets the text with the interpreter
%   that jMPCinterpreter selects. FUN is @title, @xlabel, @ylabel or @legend,
%   or @(varargin) text(x,y,varargin{:}).
%   STR is LaTeX. Use jmpctex for text that a user supplies.

mode = jMPCinterpreter();
if(ischar(str) && strcmp(str,'[]')), str = ''; end %no unit was given
labels = str;
if(~iscell(labels)), labels = {labels}; end
if(strcmp(mode,'tex'))
    for i = 1:length(labels) %TeX markup knows no $ and no \mathrm
        labels{i} = regexprep(labels{i},'\\mathrm\{([^{}]*)\}','$1');
        labels{i} = regexprep(labels{i},'(?<!\\)\$','');
        labels{i} = regexprep(labels{i},'\\([%&#$])','$1');
    end
end
if(~iscell(str)), labels = labels{1}; end
h = fun(labels,'Interpreter',mode,varargin{:});
%The numbers on the axes should have the same font. Octave 8.4 can crash with a corrupted
%heap when it prints axes with LaTeX numbers, so they stay as they are there
ax = gca;
if(exist('OCTAVE_VERSION','builtin') ~= 5 && isprop(ax,'TickLabelInterpreter'))
    set(ax,'TickLabelInterpreter',mode);
end
if(nargout > 0), varargout{1} = h; end
end
