/* Minimal stand-in for Simulink's simstruc.h, for testing jMPC_sfcn.c only.
 * It lets the unmodified S Function source be compiled as a MEX file without
 * Simulink (GNU Octave, continuous integration). Never use it with Simulink. */
#ifndef JMPC_SIMSTRUC_STUB
#define JMPC_SIMSTRUC_STUB
#include <mex.h>
#include <stdbool.h>
#define STUB_PORTS 8
typedef struct {
    int nparam; const mxArray **param;
    double *in[STUB_PORTS]; int inwidth[STUB_PORTS];
    void *out[STUB_PORTS]; int outwidth[STUB_PORTS];
    double ts; const char *err;
} SimStruct;
#define SS_UINT32 7
#define SS_INT32 6
#define USE_DEFAULT_SIM_STATE 0
#define ssPrintf mexPrintf
#define ssGetSFcnParam(S,i) ((S)->param[i])
#define ssSetNumSFcnParams(S,n) ((void)(n))
#define ssGetNumSFcnParams(S) (NUM_PARAMS)
#define ssGetSFcnParamsCount(S) ((S)->nparam)
#define ssSetSFcnParamTunable(S,i,t) ((void)(i))
#define ssSetNumContStates(S,n)
#define ssSetNumDiscStates(S,n)
#define ssSetNumInputPorts(S,n) (1)
#define ssSetNumOutputPorts(S,n) (1)
#define ssSetInputPortWidth(S,p,w) ((S)->inwidth[p] = (int)(w))
#define ssSetOutputPortWidth(S,p,w) ((S)->outwidth[p] = (int)(w))
#define ssSetInputPortDirectFeedThrough(S,p,f)
#define ssSetInputPortRequiredContiguous(S,p,f)
#define ssSetOutputPortDataType(S,p,t)
#define ssSetNumSampleTimes(S,n)
#define ssSetNumRWork(S,n)
#define ssSetNumIWork(S,n)
#define ssSetNumPWork(S,n)
#define ssSetNumModes(S,n)
#define ssSetNumNonsampledZCs(S,n)
#define ssSetSimStateCompliance(S,n)
#define ssSetOptions(S,n)
#define ssSetSampleTime(S,i,t) ((S)->ts = (t))
#define ssSetOffsetTime(S,i,t)
#define ssSetModelReferenceSampleTimeDefaultInheritance(S)
#define ssSetErrorStatus(S,m) ((S)->err = (m))
#define ssGetInputPortSignal(S,p) ((S)->in[p])
#define ssGetOutputPortSignal(S,p) ((S)->out[p])
#endif
