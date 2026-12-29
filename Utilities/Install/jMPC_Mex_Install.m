function jMPC_Mex_Install(target)
%jMPC_Mex_Install  Compile the MEX files of the jMPC Toolbox
%
%   jMPC_Mex_Install compiles all MEX files for the current platform
%   (Windows, Linux, macOS) with the compiler selected by "mex -setup C".
%
%   jMPC_Mex_Install(target) compiles one group only: 'solvers', 'engine',
%   'simulink' or 'jacobian'.
%
%   Linux: gcc is required (Ubuntu: sudo apt install build-essential). Intel MKL
%   is optional everywhere. Without it, djacobi uses a built-in central
%   difference routine.
%
%   The function also runs in GNU Octave, where the S Function is skipped.

%   Jonathan Currie (C) 
%   Control Engineering 2011-2023, platform independent version 2026

if(nargin < 1 || isempty(target)), target = 'all'; end
is_octave = exist('OCTAVE_VERSION','builtin') == 5;

%Absolute locations, so the current directory does not matter
root = fileparts(fileparts(fileparts(mfilename('fullpath'))));
src = fullfile(root,'Solvers','Source');
solver_dir = fullfile(root,'Solvers');
sfun_dir = fullfile(root,'Simulink','S Functions');
qp = {'jmath.c','qp_mem.c','qp_utils.c'};
engine = [{'jMPCEngine.c','quad_wright.c','quad_mehrotra.c','mpc_utils.c'},qp];

fprintf('\n------------------------------------------------\n');
fprintf('jMPC MEX FILE INSTALL [%s]\n\n',mexext);
want = @(name) any(strcmpi(target,{'all',name}));

%% QP Solvers (double and single precision)
if(want('solvers'))
    build('mquad_wright',   [{'mquad_x.c','quad_wright.c'},qp],    {},solver_dir);
    build('msquad_wright',  [{'msquad_x.c','quad_wright.c'},qp],   {'-DSINGLE_PREC'},solver_dir);
    build('mquad_mehrotra', [{'mquad_x.c','quad_mehrotra.c'},qp],  {'-DMEHROTRA'},solver_dir);
    build('msquad_mehrotra',[{'msquad_x.c','quad_mehrotra.c'},qp], {'-DSINGLE_PREC','-DMEHROTRA'},solver_dir);
end

%% MPC Simulation Engines (double and single precision)
if(want('engine'))
    build_engine('jMPCEngine', {'-DMEX','-DMEHROTRA'});
    build_engine('jMPCSEngine',{'-DMEX','-DMEHROTRA','-DSINGLE_PREC'});
end

%% Simulink S Function
if(want('simulink'))
    if(is_octave || exist('simulink','file') == 0)
        fprintf('Simulink not found - jMPC_sfcn skipped\n\n');
    else
        build('jMPC_sfcn',[{'jMPC_sfcn.c','quad_wright.c','quad_mehrotra.c','mpc_utils.c'},qp],...
              {'-DSFUN','-DMEHROTRA'},sfun_dir);
    end
end

%% Numerical Jacobian
if(want('jacobian'))
    done = false;
    if(ispc)
        try %#ok<TRYNC> MKL is optional
            mkl_link = jMPC_FindMKL('seq');
            build('djacobi',{'djacobi.c'},[{'-DUSE_MKL'},strsplit(strtrim(mkl_link),' ')],solver_dir);
            done = true;
        end
    end
    if(~done), build('djacobi',{'djacobi.c'},{},solver_dir); end
end
fprintf('------------------------------------------------\n');

    function build_engine(name,flags)
        %libut provides Ctrl-C detection in MATLAB, but it is undocumented
        if(is_octave)
            build(name,engine,[flags,{'-DJMPC_NO_LIBUT'}],solver_dir);
            return;
        end
        if(ispc), lib = '-llibut'; else, lib = '-lut'; end
        try
            build(name,engine,[flags,{lib}],solver_dir);
        catch
            fprintf('  libut not usable, building without Ctrl-C detection\n');
            build(name,engine,[flags,{'-DJMPC_NO_LIBUT'}],solver_dir);
        end
    end

    function build(name,files,flags,outdir)
        fprintf('Compiling %s ... ',name);
        clear(name);
        files = cellfun(@(f) fullfile(src,f),files,'UniformOutput',false);
        inc = ['-I' fullfile(src,'Include')];
        if(is_octave)
            args = [{'-O2',inc},flags,files,{'-o',fullfile(outdir,[name '.' mexext])}];
            mkoctfile('--mex',args{:});
        else
            args = [{'-largeArrayDims',inc},flags,files,{'-outdir',outdir,'-output',name}];
            mex(args{:});
        end
        if(exist(fullfile(outdir,[name '.' mexext]),'file') == 0)
            error('jMPC:Mex','Compiling %s failed',name);
        end
        fprintf('Done\n');
    end
end
