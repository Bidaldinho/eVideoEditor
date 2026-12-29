#include "video_core.h"

#include <cassert>
#include <cstdint>
#include <limits>

int main() {
  assert(evideo_core_abi_version() == 1);

  const int64_t timeline_starts[] = {0, 4000};
  const int64_t source_starts[] = {1000, 0};
  const int64_t clip_durations[] = {3000, 3500};
  const int64_t source_durations[] = {10000, 3500};
  int64_t timeline_duration = -1;

  assert(evideo_core_validate_timeline(
             timeline_starts, source_starts, clip_durations,
             source_durations, 2, &timeline_duration) == EVIDEO_STATUS_OK);
  assert(timeline_duration == 7500);

  const int64_t invalid_source_start[] = {8000};
  const int64_t one_clip[] = {0};
  const int64_t one_duration[] = {3000};
  const int64_t one_source_duration[] = {10000};
  assert(evideo_core_validate_timeline(
             one_clip, invalid_source_start, one_duration,
             one_source_duration, 1, &timeline_duration) ==
         EVIDEO_STATUS_SOURCE_RANGE);

  const int64_t overflowing_start[] = {
      std::numeric_limits<int64_t>::max()};
  const int64_t zero_start[] = {0};
  const int64_t one_millisecond[] = {1};
  assert(evideo_core_validate_timeline(
             overflowing_start, zero_start, one_millisecond,
             one_source_duration, 1, &timeline_duration) ==
         EVIDEO_STATUS_OVERFLOW);

  assert(evideo_core_validate_timeline(
             nullptr, nullptr, nullptr, nullptr, 0, &timeline_duration) ==
         EVIDEO_STATUS_OK);
  assert(timeline_duration == 0);
  assert(evideo_core_validate_timeline(
             nullptr, nullptr, nullptr, nullptr, 1, &timeline_duration) ==
         EVIDEO_STATUS_INVALID_ARGUMENT);

  return 0;
}
