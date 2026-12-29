#include "video_core.h"

#include <limits>

extern "C" int32_t evideo_core_abi_version(void) { return 1; }

extern "C" int32_t evideo_core_validate_timeline(
    const int64_t* timeline_start_ms,
    const int64_t* source_start_ms,
    const int64_t* clip_duration_ms,
    const int64_t* source_duration_ms,
    size_t clip_count,
    int64_t* out_timeline_duration_ms) {
  if (out_timeline_duration_ms == nullptr ||
      (clip_count > 0 &&
       (timeline_start_ms == nullptr || source_start_ms == nullptr ||
        clip_duration_ms == nullptr || source_duration_ms == nullptr))) {
    return EVIDEO_STATUS_INVALID_ARGUMENT;
  }

  int64_t timeline_duration_ms = 0;
  for (size_t i = 0; i < clip_count; ++i) {
    if (timeline_start_ms[i] < 0 || source_start_ms[i] < 0 ||
        clip_duration_ms[i] <= 0 || source_duration_ms[i] <= 0) {
      return EVIDEO_STATUS_INVALID_CLIP;
    }

    if (clip_duration_ms[i] > source_duration_ms[i] ||
        source_start_ms[i] > source_duration_ms[i] - clip_duration_ms[i]) {
      return EVIDEO_STATUS_SOURCE_RANGE;
    }

    if (timeline_start_ms[i] >
        std::numeric_limits<int64_t>::max() - clip_duration_ms[i]) {
      return EVIDEO_STATUS_OVERFLOW;
    }

    const int64_t clip_end_ms =
        timeline_start_ms[i] + clip_duration_ms[i];
    if (clip_end_ms > timeline_duration_ms) {
      timeline_duration_ms = clip_end_ms;
    }
  }

  *out_timeline_duration_ms = timeline_duration_ms;
  return EVIDEO_STATUS_OK;
}
