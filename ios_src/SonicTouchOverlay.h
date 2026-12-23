#pragma once
#import <UIKit/UIKit.h>
#include <cstdint>

struct SonicGCPadState {
    uint16_t buttons = 0;
    float stickX = 0.0f;
    float stickY = 0.0f;
};

enum GCButtonMask : uint16_t {
    GC_PAD_LEFT  = 0x0001,
    GC_PAD_RIGHT = 0x0002,
    GC_PAD_DOWN  = 0x0004,
    GC_PAD_UP    = 0x0008,
    GC_PAD_Z     = 0x0010,
    GC_PAD_R     = 0x0020,
    GC_PAD_L     = 0x0040,
    GC_PAD_A     = 0x0100,
    GC_PAD_B     = 0x0200,
    GC_PAD_X     = 0x0400,
    GC_PAD_Y     = 0x0800,
    GC_PAD_START = 0x1000
};

extern SonicGCPadState g_sonicPadState;

@interface SonicTouchOverlay : UIView
- (instancetype)initWithFrame:(CGRect)frame;
@end
