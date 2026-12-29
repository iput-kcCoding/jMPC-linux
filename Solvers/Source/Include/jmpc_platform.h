/* Platform Layer for the jMPC MEX and S Function Sources
 *
 * Maps the few operating system services used by the toolbox (aligned memory,
 * high resolution timer, Ctrl-C detection) to Windows or POSIX (Linux, macOS).
 */
#ifndef JMPC_PLATFORM_H
#define JMPC_PLATFORM_H

#if !defined(_WIN32) && !defined(_POSIX_C_SOURCE)
    #define _POSIX_C_SOURCE 200112L /* clock_gettime and posix_memalign */
#endif

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* ----- Aligned Memory ----- */
#ifdef _WIN32
    #include <malloc.h>
    #define jmpc_aligned_malloc(bytes,align) _aligned_malloc((bytes),(align))
    #define jmpc_aligned_free(ptr)           _aligned_free(ptr)
#else
static void *jmpc_aligned_malloc(size_t bytes, size_t align)
{
    void *ptr = NULL;
    /* Never request 0 bytes, the result would be implementation defined */
    if(posix_memalign(&ptr, align, bytes ? bytes : align) != 0)
        return NULL;
    return ptr;
}
    #define jmpc_aligned_free(ptr)           free(ptr)
#endif

/* ----- High Resolution Timer (monotonic, returns milliseconds) ----- */
#ifdef JMPC_USE_TIMER
#ifdef _WIN32
    #include <windows.h>
static double jmpc_time_ms(void)
{
    LARGE_INTEGER count, freq;
    QueryPerformanceFrequency(&freq);
    QueryPerformanceCounter(&count);
    return (double)count.QuadPart*1e3/(double)freq.QuadPart;
}
#else
    #include <time.h>
static double jmpc_time_ms(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (double)ts.tv_sec*1e3 + (double)ts.tv_nsec*1e-6;
}
#endif
#endif

/* ----- Ctrl-C Detection ----- */
/* libut is an undocumented MATLAB library. Compile with -DJMPC_NO_LIBUT when it
 * is not available (GNU Octave, or a MATLAB release that does not export it). */
#ifdef JMPC_USE_INTERRUPT
#ifdef JMPC_NO_LIBUT
    #define jmpc_interrupted() (0)
#else
extern bool utIsInterruptPending(void);
extern bool utSetInterruptPending(bool);
static int jmpc_interrupted(void)
{
    if(!utIsInterruptPending())
        return 0;
    utSetInterruptPending(false); /* clear Ctrl-C status */
    return 1;
}
#endif
#endif

#endif /* JMPC_PLATFORM_H */
