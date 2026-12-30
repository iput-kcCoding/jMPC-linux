function out = jmpctex(str)
%jmpctex  Convert a plot label to valid LaTeX
%
%   Names and units from jMPCset may contain simple TeX markup, such as
%   'mol/m^3', 'x_1' or '\theta', and characters that LaTeX reserves, such as
%   '%'. A label with a formula in $...$ is taken as finished LaTeX and not changed.

str = char(str);
if(numel(regexp(str,'(?<!\\)\$')) > 1)
    out = str; return;
end
%Characters outside ASCII are not reliable in the LaTeX interpreter
if(exist('OCTAVE_VERSION','builtin') == 5)
    special = {char([194 176]),char([194 181]),char([206 188]),char([206 169]),char([194 183])};
else
    special = {char(176),char(181),char(956),char(937),char(183)};
end
plain = {'^\circ','\mu','\mu','\Omega','\cdot'};
for i = 1:length(special)
    str = strrep(str,special{i},[plain{i} ' ']);
end
str = regexprep(str,'(?<!\^)(?<!\^\{)\\circ(?![A-Za-z])','^\\circ'); %degree sign
str = regexprep(str,'\\circ([A-Z])','\\circ $1');
str = strrep(str,'\_',char(1)); %already protected by the user

%Sub- and superscripts and commands become formulas, everything else stays text
script = '(\^(\{[^{}]*\}|\\[A-Za-z]+ ?|[+-]?[0-9]+|[A-Za-z])|_(\{[^{}]*\}|\\[A-Za-z]+ ?|[A-Za-z0-9]+))';
command = '\\[A-Za-z]+ ?';
[math,text] = regexp(str,['(' command '|[A-Za-z0-9]+)?' script '+|' command],'match','split');
out = escape(text{1});
for i = 1:length(math)
    m = strtrim(math{i});
    m = regexprep(m,'([\^_])([+-]?[A-Za-z0-9]+)','$1{$2}');
    %Units such as m^3 and words such as in x_{in} are upright, symbols are italic
    if(isempty(strfind(m,'_')))
        m = regexprep(m,'^([A-Za-z0-9]+)','\\mathrm{$1}');
    else
        m = regexprep(m,'^([A-Za-z]{2,})','\\mathrm{$1}');
        m = regexprep(m,'_\{([A-Za-z]{2,})\}','_{\\mathrm{$1}}');
    end
    out = [out '$' m '$' escape(text{i+1})]; %#ok<AGROW>
end
out = strrep(out,'$$',' '); %join neighbouring formulas
out = strrep(out,char(1),'\_');
end

function s = escape(s)
%Protect the characters that LaTeX reserves in text
s = regexprep(s,'(?<!\\)([%&#_{}$])','\\$1');
s = strrep(s,'^','\^{}');
s = strrep(strrep(s,'<','$<$'),'>','$>$');
end
