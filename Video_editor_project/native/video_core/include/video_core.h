#ifndef EVIDEO_CORE_H
#define EVIDEO_CORE_H

#include <stddef.h>
#include <stdint.h>

#if defined(_WIN32)
#define EVIDEO_API __declspec(dllexport)
#else
#define EVIDEO_API __attribute__((visibility("default")))
#endif

#ifdef __cplusplus
extern "C" {
#endif

enum EVideoStatus {
  EVIDEO_STATUS_OK = 0,
  EVIDEO_STATUS_INVALID_ARGUMENT = 1,
  EVIDEO_STATUS_INVALID_CLIP = 2,
  EVIDEO_STATUS_SOURCE_RANGE = 3,
  EVIDEO_STATUS_OVERFLOW = 4,
};

EVIDEO_API int32_t evideo_core_abi_version(void);

EVIDEO_API int32_t evideo_core_validate_timeline(
    const int64_t* timeline_start_ms,
    const int64_t* source_start_ms,
    const int64_t* clip_duration_ms,
    const int64_t* source_duration_ms,
    size_t clip_count,
    int64_t* out_timeline_duration_ms);

#ifdef __cplusplus
}
#endif

#endif
