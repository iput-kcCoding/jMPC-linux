/* A simple MEX Interface to the MKL djacobi Function
 *
 * Without -DUSE_MKL the Jacobian is calculated by the built-in central difference
 * routine below, so the file compiles on any platform without Intel MKL.
 *
 * Released Under the BSD 3-Clause License:
 * http://www.controlengineering.co.nz/Wiki/OPTI/index.php/DL/License
 *
 * Copyright (C) Jonathan Currie 2013
 * www.controlengineering.co.nz                             
 */

#include <mex.h>
#include <string.h>
#ifdef USE_MKL
    #include <mkl.h>
#else
    #include <math.h>
    #include <stddef.h>
    typedef ptrdiff_t MKL_INT;
    #define TR_SUCCESS 1501
#endif

//Matlab Data Structure
typedef struct {
     mxArray *plhs[1];
     mxArray *prhs[2];
} matlab_data;

#ifndef USE_MKL
//Central difference Jacobian, call compatible with MKL's djacobix
static int djacobix(void (*fcn)(MKL_INT*,MKL_INT*,double*,double*,void*), const MKL_INT *n, 
                    const MKL_INT *m, double *fjac, const double *x, const double *tol, void *data)
{
    MKL_INT i, j, nx = *n, mf = *m;
    double *xt = (double*)mxMalloc((size_t)nx*sizeof(double));
    double *fp = (double*)mxMalloc((size_t)mf*sizeof(double));
    double *fm = (double*)mxMalloc((size_t)mf*sizeof(double));
    
    memcpy(xt,x,(size_t)nx*sizeof(double));
    for(j = 0; j < nx; j++) {
        double h = *tol * (fabs(x[j]) > 1.0 ? fabs(x[j]) : 1.0), xp, xm;
        xp = x[j] + h; xm = x[j] - h;
        xt[j] = xp; fcn(&mf,&nx,xt,fp,data);
        xt[j] = xm; fcn(&mf,&nx,xt,fm,data);
        xt[j] = x[j];
        for(i = 0; i < mf; i++)
            fjac[i + j*mf] = (fp[i] - fm[i])/(xp - xm); //exactly representable step
    }
    mxFree(xt); mxFree(fp); mxFree(fm);
    return TR_SUCCESS;
}
#endif

void mFun(MKL_INT *m, MKL_INT *n, double *x, double *f, void *data);
void checkInputs(int nrhs, const mxArray *prhs[]);
MKL_INT dummyCallForSize(const mxArray *prhs[]);

void mexFunction(int nlhs, mxArray *plhs[],int nrhs, const mxArray *prhs[])
{
    //Input Args
    double *x;
    MKL_INT n, m = 1;
    
    //Return Args
    double *fjac, *status;
    
    //Internal Args
    double tol = 1e-6;
    matlab_data mdata;
    
    //Check Inputs
    if(nrhs < 1) {
        #ifdef USE_MKL
            mexPrintf("This is a MEX interface to Intel MKL %d.%d R%d djacobi function\n\n",__INTEL_MKL__,__INTEL_MKL_MINOR__,__INTEL_MKL_UPDATE__);
        #else
            mexPrintf("Central difference Jacobian [built-in, no Intel MKL]\n\n");
        #endif
        mexPrintf("Usage: [jac,status] = djacobi(fun,x,nrow,tol)\n");
        return;
    }
    checkInputs(nrhs,prhs);    
    
    //Get Inputs
    x = mxGetPr(prhs[1]); 
    n = (MKL_INT)mxGetNumberOfElements(prhs[1]);       //length of x
    if(nrhs > 2 && !mxIsEmpty(prhs[2]))
        m = (MKL_INT)*mxGetPr(prhs[2]); //length of f 
    else
        m = dummyCallForSize(prhs);     //have to get length from a dummy call (bad...)
    if(nrhs > 3 && !mxIsEmpty(prhs[3]))
        tol = *mxGetPr(prhs[3]);
    
    //Create Outputs
    plhs[0] = mxCreateDoubleMatrix(m,n, mxREAL);
    plhs[1] = mxCreateDoubleMatrix(1,1, mxREAL); 
    fjac = mxGetPr(plhs[0]); 
    status = mxGetPr(plhs[1]); 

    //Build Data Structure
    mdata.prhs[0] = (mxArray*)prhs[0];
    mdata.prhs[1] = mxCreateDoubleMatrix(n, 1, mxREAL);

    //Call Jacobi Function
    if(djacobix(mFun,&n,&m,fjac,x,&tol,&mdata) == TR_SUCCESS)
        *status = 1;
    else
        *status = 0;
}

//Wrapper to Call Matlab Function
void mFun(MKL_INT *m, MKL_INT *n, double *x, double *f, void *data)
{
    matlab_data *mdata = (matlab_data*)data;

    //Clear Current Pointer
    mdata->plhs[0] = NULL;
    //Insert x into RHS
    memcpy(mxGetPr(mdata->prhs[1]), x, *n * sizeof(double));
    //Call Matlab Function
    mexCallMATLAB(1, mdata->plhs, 2, mdata->prhs, "feval");
    //Check Return Size
    if(mxGetNumberOfElements(mdata->plhs[0]) != *m)
        mexErrMsgTxt("Incorrect sized vector returned from function - check nrow is specified correctly");
    //Save Result
    memcpy(f, mxGetPr(mdata->plhs[0]), *m * sizeof(double));    
    //Clean up
    mxDestroyArray(mdata->plhs[0]);
}

void checkInputs(int nrhs, const mxArray *prhs[])
{
    MKL_INT m;
    double tol;
    
    if(nrhs < 2)
        mexErrMsgTxt("You must supply at least 2 arguments to mklJac!");
    
    //fun
    if(mxIsEmpty(prhs[0]))
        mexErrMsgTxt("fun is empty!");
    if(!mxIsFunctionHandle(prhs[0]))
        mexErrMsgTxt("fun must be a function handle!");
    //x
    if(mxIsEmpty(prhs[1]))
        mexErrMsgTxt("x is empty!");
    //m
    if(nrhs > 2 && !mxIsEmpty(prhs[2])) {
        m = (MKL_INT)*mxGetPr(prhs[2]);
        if(m < 1 || m > 1e8)
            mexErrMsgTxt("The value of nrow must be 0 < len < 1e8");
    }
    //tol
    if(nrhs > 3 && !mxIsEmpty(prhs[3])) {
        tol = *mxGetPr(prhs[3]);
        if(tol < 1e-15 || tol > 1)
            mexErrMsgTxt("tol must be 1e-15 < tol < 1");
    }
}

//Dummy call to get size
MKL_INT dummyCallForSize(const mxArray *prhs[])
{
    MKL_INT m;
    matlab_data mdata;
    
    mdata.plhs[0] = NULL;
    mdata.prhs[0] = (mxArray*)prhs[0];
    mdata.prhs[1] = (mxArray*)prhs[1];
    mexCallMATLAB(1, mdata.plhs, 2, mdata.prhs, "feval");
    m = (MKL_INT)mxGetNumberOfElements(mdata.plhs[0]);
    mxDestroyArray(mdata.plhs[0]);
    return m;
}
