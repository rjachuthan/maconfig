#include <CoreGraphics/CoreGraphics.h>
#include <stdio.h>
#include <stdlib.h>

/* Read or set the brightness of the built-in display (0.0 to 1.0).
 * DisplayServices is a private Apple framework. A macOS update can break it.
 *
 *   brightness          print the current level
 *   brightness 0.01     set the level
 */
extern int DisplayServicesGetBrightness(CGDirectDisplayID, float *);
extern int DisplayServicesSetBrightness(CGDirectDisplayID, float);

static CGDirectDisplayID builtin_display(void) {
  CGDirectDisplayID displays[16];
  uint32_t count = 0;
  CGGetOnlineDisplayList(16, displays, &count);
  for (uint32_t i = 0; i < count; i++) {
    if (CGDisplayIsBuiltin(displays[i])) return displays[i];
  }
  return CGMainDisplayID();
}

int main(int argc, char **argv) {
  CGDirectDisplayID display = builtin_display();

  if (argc < 2) {
    float level = 0;
    if (DisplayServicesGetBrightness(display, &level) != 0) return 1;
    printf("%.4f\n", level);
    return 0;
  }

  char *end = NULL;
  float level = strtof(argv[1], &end);
  if (end == argv[1] || *end != '\0' || !(level >= 0.0f && level <= 1.0f)) {
    fprintf(stderr, "usage: brightness [0.0-1.0]\n");
    return 2;
  }
  return DisplayServicesSetBrightness(display, level) == 0 ? 0 : 1;
}
