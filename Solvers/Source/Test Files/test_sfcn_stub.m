function ok = test_sfcn_stub()
%Run jMPC_sfcn.c without Simulink and compare with the MATLAB references.
%   Compiles the S Function against simulink_stub/ and closes the loop with a
%   linear plant. Works in GNU Octave; in MATLAB use the real Simulink models.
here = fileparts(mfilename('fullpath')); src = fileparts(here);
out = tempname(); mkdir(out); addpath(out);
f = {'jMPC_sfcn.c','quad_wright.c','quad_mehrotra.c','mpc_utils.c','jmath.c','qp_mem.c','qp_utils.c'};
f = cellfun(@(s) fullfile(src,s),f,'UniformOutput',false);
mkoctfile('--mex','-O2','-DSFUN','-DMEHROTRA','-DMATLAB_MEX_FILE',['-I' fullfile(here,'simulink_stub')],...
          ['-I' fullfile(src,'Include')],f{:},'-o',fullfile(out,'jMPC_sfcn_stub.mex'));
folder = fullfile(fileparts(fileparts(src)),'Utilities','Install','Test Results','plain');
ok = true;
for i = [1:4 6:8]
    c = load(fullfile(folder,sprintf('case%d.mat',i))); s = c.Model; p = c.Plant;
    M = jSS(s.A,s.B,s.C,s.D,s.Ts,s.x0);
    if(~isempty(s.meas_dist)), M = SetMeasuredDist(M,s.meas_dist); end
    un = setdiff(1:size(s.C,1),double(s.meas_out));
    if(~isempty(un)), M = SetUnmeasuredOut(M,un); end
    J = jMPC(M,c.Np,c.Nc,c.uwt,c.ywt,c.con,c.Kest,jMPCset('Warnings','none','WaitBar',0));
    v = zeros(1,c.T); if(~isempty(s.meas_dist)), v = c.mdist(1:c.T,:)'; end
    if(any(c.udist(:)) || any(c.ydist(:))), fprintf('%d skipped (unmeasured disturbance)\n',i); continue; end
    sp = c.setp; if(size(sp,1) < c.T), sp = [sp; repmat(sp(end,:),c.T-size(sp,1),1)]; end
    m = J.index.imeas_out;
    [~,y,iter,status] = jMPC_sfcn_stub(J.Model.A,J.Model.B,J.Model.Ts,J.Np,J.Nb,J.pred,J.sizes,J.state_est,J.QP,...
        J.index,J.constraints,J.initial,J.mpcopts,J.lin,v,sp(1:c.T,:)',p.A,p.B,p.C(m,:),p.x0,p.C(m,:)*p.x0,...
        J.index.imeas_dist-1,J.index.iman_u-1);
    n = min(size(y,2),size(c.ref.yp,1)-1);
    e = max(max(abs(y(:,1:n)' - c.ref.yp(2:n+1,m))));
    pass = e < 1e-3*max(1,max(abs(c.ref.yp(:)))); ok = ok && pass;
    fprintf('S Function case %d: max|yp-ref| %9.2e, QP iters %d/%d %s\n',i,e,sum(iter),sum(c.ref.iter),char(pass*'ok  '+~pass*'FAIL'));
end
end
