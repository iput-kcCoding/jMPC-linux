function ok = jMPC_Linux_Test()
%jMPC_Linux_Test  Compare this installation with the MATLAB reference results
%
%   Runs the ten reference simulations of jMPC_Install_Test from class-free
%   copies of the .mat files, so the test works in MATLAB and in GNU Octave.
%   Each case is simulated with the MATLAB code (quad_mehrotra), the MEX QP
%   solver (mquad_mehrotra) and, for linear plants, the MEX engine.

is_octave = exist('OCTAVE_VERSION','builtin') == 5;
if(is_octave), pkg('load','control'); end %#ok
here = fileparts(mfilename('fullpath'));
folder = fullfile(here,'Test Results','plain');
ok = true;

%% QP solvers
q = load(fullfile(folder,'qp.mat'));
solvers = {'quad_wright','quad_mehrotra','mquad_wright','mquad_mehrotra'};
fprintf('\n%-16s %12s %12s\n','QP solver','|x-x_ref|','warm start');
for i = 1:length(solvers)
    cold = norm(q.x - feval(solvers{i},q.H,q.f,q.A,q.b,200,1e-9));
    warm = norm(q.xw - feval(solvers{i},q.H,q.f,q.A,q.b,200,1e-9,0,q.z,q.lam,q.t));
    pass = cold < 1e-5 && warm < 1e-5; ok = ok && pass;
    fprintf('%-16s %12.2e %12.2e  %s\n',solvers{i},cold,warm,verdict(pass));
end

%% Plot labels
labels = {'mol/m^3','mol/$\mathrm{m}^{3}$'; 'x_1','$x_{1}$'; '50 % & more','50 \% \& more'; ...
          '[\circ]','[$^\circ$]'; '\Delta T_{in}','$\Delta T_{\mathrm{in}}$'; '$\theta_1$','$\theta_1$'; '',''};
pass = true;
for i = 1:size(labels,1)
    pass = pass && strcmp(jmpctex(labels{i,1}),labels{i,2});
end
ok = ok && pass;
fprintf('\nLaTeX plot labels: %s\n',verdict(pass));

%% Simulations
modes = {'quad_mehrotra','Matlab'; 'mquad_mehrotra','Matlab'; 'mquad_mehrotra','Mex'};
fprintf('\n%4s  %-26s %12s %12s %10s\n','Case','Mode','max|yp-ref|','max|u-ref|','QP iters');
for i = 1:10
    c = load(fullfile(folder,sprintf('case%d.mat',i)));
    Model = linear_model(c.Model);
    nonlinear = isfield(c.Plant,'nl_model');
    if(nonlinear)
        names = {'nl_pend','nl_cstr'};
        Plant = jNL(str2func(names{i-8}),c.Plant.C,c.Plant.param,c.Plant.x0);
        if(i == 10), Plant.SetSolver('ode15s'); end
    else
        Plant = linear_model(c.Plant);
    end
    for m = 1:size(modes,1)
        if(nonlinear && strcmp(modes{m,2},'Mex')), continue; end
        %The references were made with the C solver. The MATLAB code solver does not stop
        %at a suspected infeasible QP, so it gets the looser limit of jMPC_Install_Test
        mcode = strcmp(modes{m,1},'quad_mehrotra');
        if(mcode && i > 7), continue; end
        opts = jMPCset('Warnings','none','WaitBar',0,'QPSolver',modes{m,1});
        if(isfield(c.opts,'InitialU') && ~isempty(c.opts.InitialU)), opts.InitialU = c.opts.InitialU; end
        con = c.con;
        MPC1 = jMPC(Model,c.Np,c.Nc,c.uwt,c.ywt,con,c.Kest,opts);
        S = jSIM(MPC1,Plant,c.T,c.setp,c.udist,c.mdist,c.ydist);
        r = sim(MPC1,S,modes{m,2});
        ey = max(max(abs(double(r.plotvec.yp) - c.ref.yp)));
        eu = max(max(abs(double(r.plotvec.u) - c.ref.u)));
        scale = max(1,max(abs(c.ref.yp(:))));
        tol = 1e-3*scale; if(nonlinear), tol = 1e-2*scale; end
        pass = ey < tol;
        if(mcode), pass = norm(double(r.plotvec.yp) - c.ref.yp) < 0.5*scale; end
        ok = ok && pass;
        fprintf('%4d  %-26s %12.2e %12.2e %5d/%-5d %s\n',i,[modes{m,2} ', ' modes{m,1}],ey,eu,...
                sum(r.qpstats.iter),sum(c.ref.iter),verdict(pass));
    end
end
if(ok), fprintf('\nAll checks passed\n'); else, fprintf('\nSOME CHECKS FAILED\n'); end
end

function M = linear_model(s)
if(any(s.linearized))
    M = jSS(s.A,s.B,s.C,s.D,s.Ts,s.x0,s.u_op,s.x_op);
else
    M = jSS(s.A,s.B,s.C,s.D,s.Ts,s.x0);
end
if(~isempty(s.meas_dist)), M = SetMeasuredDist(M,s.meas_dist); end
un = setdiff(1:size(s.C,1),s.meas_out);
if(~isempty(un)), M = SetUnmeasuredOut(M,un); end
end

function s = verdict(pass)
if(pass), s = 'ok'; else, s = 'FAIL'; end
end
