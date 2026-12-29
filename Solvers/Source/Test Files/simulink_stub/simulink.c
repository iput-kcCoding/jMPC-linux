/* Stand-in for simulink.c: a MEX gateway that calls the S Function methods.
 *
 *   [u,yp,iter,status] = jMPC_sfcn_stub(p0,...,p13,v,setp,Ap,Bp,Cp,x0,y0,idist,iman)
 *
 * p0..p13 are the S Function parameters. v and setp hold one column per sample.
 * A linear plant closes the loop; idist and iman are zero based input indices. */
void mexFunction(int nlhs, mxArray *plhs[], int nrhs, const mxArray *prhs[])
{
    SimStruct SS, *S = &SS;
    int i, j, k, T, nx, nu, ny;
    double *Ap, *Bp, *Cp, *x, *xn, *up, *idist, *iman, *O[4], *Os;
    memset(S,0,sizeof(SimStruct));
    if(nlhs != 4) mexErrMsgTxt("Four outputs are required");
    if(nrhs != NUM_PARAMS+9) mexErrMsgTxt("Wrong number of arguments");
    S->nparam = NUM_PARAMS; S->param = prhs;
    mdlInitializeSizes(S);
    mdlInitializeSampleTimes(S);
    for(i = 0; i < 3; i++) S->in[i] = mxGetPr(mxCreateDoubleMatrix(S->inwidth[i],1,mxREAL));
    for(i = 0; i < 7; i++) S->out[i] = mxGetPr(mxCreateDoubleMatrix(S->outwidth[i],1,mxREAL));
    mdlStart(S);
    if(S->err) mexErrMsgTxt(S->err);
    Ap = mxGetPr(prhs[NUM_PARAMS+2]); Bp = mxGetPr(prhs[NUM_PARAMS+3]); Cp = mxGetPr(prhs[NUM_PARAMS+4]);
    nx = (int)mxGetM(prhs[NUM_PARAMS+3]); nu = (int)mxGetN(prhs[NUM_PARAMS+3]); ny = (int)mxGetM(prhs[NUM_PARAMS+4]);
    T = (int)mxGetN(prhs[NUM_PARAMS+1]);
    idist = mxGetPr(prhs[NUM_PARAMS+7]); iman = mxGetPr(prhs[NUM_PARAMS+8]);
    x = mxGetPr(mxDuplicateArray(prhs[NUM_PARAMS+5]));
    xn = mxGetPr(mxCreateDoubleMatrix(nx,1,mxREAL)); up = mxGetPr(mxCreateDoubleMatrix(nu,1,mxREAL));
    memcpy(S->in[2],mxGetPr(prhs[NUM_PARAMS+6]),ny*sizeof(double));
    plhs[0] = mxCreateDoubleMatrix(S->outwidth[0],T,mxREAL); O[0] = mxGetPr(plhs[0]);
    plhs[1] = mxCreateDoubleMatrix(ny,T,mxREAL);             O[1] = mxGetPr(plhs[1]);
    plhs[2] = mxCreateDoubleMatrix(1,T,mxREAL);              O[2] = mxGetPr(plhs[2]);
    plhs[3] = mxCreateDoubleMatrix(1,T,mxREAL);              Os = mxGetPr(plhs[3]);
    for(k = 0; k < T; k++) {
        for(i = 0; i < S->inwidth[0]; i++) S->in[0][i] = mxGetPr(prhs[NUM_PARAMS])[i + k*S->inwidth[0]];
        for(i = 0; i < S->inwidth[1]; i++) S->in[1][i] = mxGetPr(prhs[NUM_PARAMS+1])[i + k*S->inwidth[1]];
        mdlOutputs(S,0);
        for(i = 0; i < S->outwidth[0]; i++) {
            O[0][i + k*S->outwidth[0]] = ((double*)S->out[0])[i];
            up[(int)iman[i]] = ((double*)S->out[0])[i];
        }
        for(i = 0; i < (int)mxGetNumberOfElements(prhs[NUM_PARAMS+7]); i++) up[(int)idist[i]] = S->in[0][i];
        O[2][k] = *(unsigned int*)S->out[4]; Os[k] = *(int*)S->out[5];
        for(i = 0; i < nx; i++) {
            xn[i] = 0;
            for(j = 0; j < nx; j++) xn[i] += Ap[i + j*nx]*x[j];
            for(j = 0; j < nu; j++) xn[i] += Bp[i + j*nx]*up[j];
        }
        memcpy(x,xn,nx*sizeof(double));
        for(i = 0; i < ny; i++) {
            S->in[2][i] = 0;
            for(j = 0; j < nx; j++) S->in[2][i] += Cp[i + j*ny]*x[j];
            O[1][i + k*ny] = S->in[2][i];
        }
    }
    mdlTerminate(S);
}
