#import "SonicTouchOverlay.h"
#import <QuartzCore/QuartzCore.h>
#include <cmath>

SonicGCPadState g_sonicPadState;

// ---------------------------------------------------------
// Faceted Shiny Chaos Emerald Button
// ---------------------------------------------------------
@interface ChaosEmeraldButton : UIView
@property (nonatomic, assign) uint16_t mask;
@property (nonatomic, copy) NSString *keyName;
@property (nonatomic, assign) BOOL isEditing;
@property (nonatomic, assign) BOOL isPillGem;
@property (nonatomic, strong) UIColor *primaryColor;
@property (nonatomic, strong) UIColor *highlightColor;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UIImpactFeedbackGenerator *haptic;
@end

@implementation ChaosEmeraldButton

- (instancetype)initWithFrame:(CGRect)frame
                        title:(NSString *)title
                          key:(NSString *)key
                         mask:(uint16_t)mask
                      primary:(UIColor *)primary
                    highlight:(UIColor *)highlight
                       isPill:(BOOL)isPill {
    if (self = [super initWithFrame:frame]) {
        _mask = mask;
        _keyName = key;
        _primaryColor = primary;
        _highlightColor = highlight;
        _isPillGem = isPill;
        _haptic = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
        [_haptic prepare];

        self.backgroundColor = [UIColor clearColor];
        self.opaque = NO;

        _titleLabel = [[UILabel alloc] initWithFrame:self.bounds];
        _titleLabel.text = title;
        _titleLabel.textAlignment = NSTextAlignmentCenter;
        _titleLabel.textColor = [UIColor whiteColor];
        _titleLabel.layer.shadowColor = [UIColor blackColor].CGColor;
        _titleLabel.layer.shadowOffset = CGSizeMake(0, 1.5);
        _titleLabel.layer.shadowRadius = 2.0;
        _titleLabel.layer.shadowOpacity = 0.85;
        _titleLabel.font = [UIFont fontWithName:@"AvenirNext-HeavyItalic" size:frame.size.height * 0.44]
                           ?: [UIFont boldSystemFontOfSize:18];
        [self addSubview:_titleLabel];
    }
    return self;
}

- (void)drawRect:(CGRect)rect {
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGRect inset = CGRectInset(rect, 3.0, 3.0);
    CGFloat w = inset.size.width;
    CGFloat h = inset.size.height;
    CGFloat cx = CGRectGetMidX(inset);
    CGFloat cy = CGRectGetMidY(inset);

    // Build octagonal / diamond Chaos Emerald outer path
    UIBezierPath *gemPath = [UIBezierPath bezierPath];
    if (_isPillGem) {
        CGFloat cut = h * 0.28;
        [gemPath moveToPoint:CGPointMake(inset.origin.x + cut, inset.origin.y)];
        [gemPath addLineToPoint:CGPointMake(inset.origin.x + w - cut, inset.origin.y)];
        [gemPath addLineToPoint:CGPointMake(inset.origin.x + w, cy)];
        [gemPath addLineToPoint:CGPointMake(inset.origin.x + w - cut, inset.origin.y + h)];
        [gemPath addLineToPoint:CGPointMake(inset.origin.x + cut, inset.origin.y + h)];
        [gemPath addLineToPoint:CGPointMake(inset.origin.x, cy)];
        [gemPath closePath];
    } else {
        int sides = 8;
        CGFloat r = MIN(w, h) * 0.5;
        for (int i = 0; i < sides; i++) {
            CGFloat angle = (CGFloat)(i * (2.0 * M_PI / sides) - M_PI / 8.0);
            CGPoint pt = CGPointMake(cx + cos(angle) * r, cy + sin(angle) * r);
            if (i == 0) [gemPath moveToPoint:pt];
            else [gemPath addLineToPoint:pt];
        }
        [gemPath closePath];
    }

    CGContextSaveGState(ctx);
    [gemPath addClip];

    // Base radial jewel gradient
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    NSArray *colors = @[(__bridge id)_highlightColor.CGColor, (__bridge id)_primaryColor.CGColor];
    CGFloat locs[] = {0.0, 1.0};
    CGGradientRef grad = CGGradientCreateWithColors(space, (__bridge CFArrayRef)colors, locs);
    CGContextDrawRadialGradient(ctx, grad, CGPointMake(cx - w * 0.15, cy - h * 0.15), 2.0,
                                CGPointMake(cx, cy), MAX(w, h) * 0.65, kCGGradientDrawsAfterEndLocation);
    CGGradientRelease(grad);
    CGColorSpaceRelease(space);

    // Inner crown table facets for crystal shine
    CGRect tableRect = CGRectInset(inset, w * 0.22, h * 0.22);
    UIBezierPath *tablePath = [UIBezierPath bezierPathWithOvalInRect:tableRect];
    [[UIColor colorWithWhite:1.0 alpha:0.25] setFill];
    [tablePath fill];

    // Top-left glossy specular streak
    UIBezierPath *shine = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(inset.origin.x + w * 0.18, inset.origin.y + h * 0.10, w * 0.45, h * 0.22)];
    [[UIColor colorWithWhite:1.0 alpha:0.55] setFill];
    [shine fill];

    CGContextRestoreGState(ctx);

    // Metallic Gold-White Bezel Rim
    gemPath.lineWidth = 2.5;
    [[UIColor colorWithRed:1.0 green:0.88 blue:0.35 alpha:0.95] setStroke];
    [gemPath stroke];
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    if (self.isEditing) return;
    g_sonicPadState.buttons |= self.mask;
    self.transform = CGAffineTransformMakeScale(0.91, 0.91);
    self.alpha = 1.0;
    [self.haptic impactOccurred];
}

- (void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    if (!self.isEditing) return;
    self.center = [[touches anyObject] locationInView:self.superview];
}

- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    if (self.isEditing) return;
    g_sonicPadState.buttons &= ~self.mask;
    self.transform = CGAffineTransformIdentity;
    self.alpha = 0.90;
}

- (void)touchesCancelled:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [self touchesEnded:touches withEvent:event];
}

@end

// ---------------------------------------------------------
// Gold-Ring + Star Speed-Core Analog Stick
// ---------------------------------------------------------
@interface SonicStarAnalogStick : UIView
@property (nonatomic, strong) UIView *knobView;
@property (nonatomic, assign) BOOL isEditing;
@end

@implementation SonicStarAnalogStick

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        self.backgroundColor = [[UIColor colorWithRed:0.0 green:0.35 blue:1.0 alpha:1.0] colorWithAlphaComponent:0.25];
        self.layer.cornerRadius = frame.size.width * 0.5;
        self.layer.borderWidth = 4.5;
        self.layer.borderColor = [UIColor colorWithRed:1.0 green:0.84 blue:0.0 alpha:0.95].CGColor;

        CGFloat knobSize = frame.size.width * 0.48;
        _knobView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, knobSize, knobSize)];
        _knobView.center = CGPointMake(frame.size.width * 0.5, frame.size.height * 0.5);
        _knobView.backgroundColor = [UIColor colorWithRed:0.04 green:0.42 blue:1.0 alpha:0.92];
        _knobView.layer.cornerRadius = knobSize * 0.5;
        _knobView.layer.borderWidth = 3.0;
        _knobView.layer.borderColor = [UIColor colorWithRed:1.0 green:0.86 blue:0.1 alpha:1.0].CGColor;
        _knobView.userInteractionEnabled = NO;

        UILabel *star = [[UILabel alloc] initWithFrame:_knobView.bounds];
        star.text = @"★";
        star.textAlignment = NSTextAlignmentCenter;
        star.textColor = [UIColor colorWithRed:1.0 green:0.88 blue:0.15 alpha:1.0];
        star.font = [UIFont systemFontOfSize:knobSize * 0.56];
        [_knobView addSubview:star];

        [self addSubview:_knobView];
    }
    return self;
}

- (void)updateStickWithPoint:(CGPoint)pt {
    CGPoint center = CGPointMake(self.bounds.size.width * 0.5, self.bounds.size.height * 0.5);
    CGFloat maxRadius = self.bounds.size.width * 0.36;
    CGFloat dx = pt.x - center.x;
    CGFloat dy = pt.y - center.y;
    CGFloat dist = hypotf(dx, dy);

    if (dist > maxRadius) {
        dx = (dx / dist) * maxRadius;
        dy = (dy / dist) * maxRadius;
    }
    self.knobView.center = CGPointMake(center.x + dx, center.y + dy);
    g_sonicPadState.stickX = dx / maxRadius;
    g_sonicPadState.stickY = -(dy / maxRadius);
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    if (self.isEditing) return;
    [self updateStickWithPoint:[[touches anyObject] locationInView:self]];
}

- (void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    if (self.isEditing) {
        self.center = [[touches anyObject] locationInView:self.superview];
        return;
    }
    [self updateStickWithPoint:[[touches anyObject] locationInView:self]];
}

- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    if (self.isEditing) return;
    self.knobView.center = CGPointMake(self.bounds.size.width * 0.5, self.bounds.size.height * 0.5);
    g_sonicPadState.stickX = 0.0f;
    g_sonicPadState.stickY = 0.0f;
}

- (void)touchesCancelled:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [self touchesEnded:touches withEvent:event];
}

@end

// ---------------------------------------------------------
// Sonic Cobalt Cross D-Pad
// ---------------------------------------------------------
@interface SonicCrossDPad : UIView
@property (nonatomic, assign) BOOL isEditing;
@end

@implementation SonicCrossDPad

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        self.backgroundColor = [UIColor clearColor];
        self.opaque = NO;
    }
    return self;
}

- (void)drawRect:(CGRect)rect {
    CGFloat w = rect.size.width;
    CGFloat h = rect.size.height;
    CGFloat arm = w * 0.34;
    CGFloat off = (w - arm) * 0.5;

    UIBezierPath *cross = [UIBezierPath bezierPath];
    [cross moveToPoint:CGPointMake(off, 2)];
    [cross addLineToPoint:CGPointMake(off + arm, 2)];
    [cross addLineToPoint:CGPointMake(off + arm, off)];
    [cross addLineToPoint:CGPointMake(w - 2, off)];
    [cross addLineToPoint:CGPointMake(w - 2, off + arm)];
    [cross addLineToPoint:CGPointMake(off + arm, off + arm)];
    [cross addLineToPoint:CGPointMake(off + arm, h - 2)];
    [cross addLineToPoint:CGPointMake(off, h - 2)];
    [cross addLineToPoint:CGPointMake(off, off + arm)];
    [cross addLineToPoint:CGPointMake(2, off + arm)];
    [cross addLineToPoint:CGPointMake(2, off)];
    [cross addLineToPoint:CGPointMake(off, off)];
    [cross closePath];

    [[UIColor colorWithRed:0.05 green:0.42 blue:1.0 alpha:0.85] setFill];
    [cross fill];
    cross.lineWidth = 2.0;
    [[UIColor whiteColor] setStroke];
    [cross stroke];
}

- (void)applyDPadPoint:(CGPoint)pt {
    g_sonicPadState.buttons &= ~(GC_PAD_UP | GC_PAD_DOWN | GC_PAD_LEFT | GC_PAD_RIGHT);
    CGFloat cx = self.bounds.size.width * 0.5;
    CGFloat cy = self.bounds.size.height * 0.5;
    CGFloat dx = pt.x - cx;
    CGFloat dy = pt.y - cy;
    if (hypot(dx, dy) < 10.0) return;

    if (fabs(dx) > fabs(dy)) {
        g_sonicPadState.buttons |= (dx > 0) ? GC_PAD_RIGHT : GC_PAD_LEFT;
    } else {
        g_sonicPadState.buttons |= (dy > 0) ? GC_PAD_DOWN : GC_PAD_UP;
    }
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    if (self.isEditing) return;
    [self applyDPadPoint:[[touches anyObject] locationInView:self]];
}

- (void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    if (self.isEditing) {
        self.center = [[touches anyObject] locationInView:self.superview];
        return;
    }
    [self applyDPadPoint:[[touches anyObject] locationInView:self]];
}

- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    if (self.isEditing) return;
    g_sonicPadState.buttons &= ~(GC_PAD_UP | GC_PAD_DOWN | GC_PAD_LEFT | GC_PAD_RIGHT);
}

- (void)touchesCancelled:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [self touchesEnded:touches withEvent:event];
}

@end

// ---------------------------------------------------------
// Main Overlay Container
// ---------------------------------------------------------
@implementation SonicTouchOverlay {
    SonicStarAnalogStick *_stick;
    SonicCrossDPad *_dpad;
    NSMutableArray<ChaosEmeraldButton *> *_buttons;
    UIButton *_editToggleBtn;
    BOOL _editMode;
}

- (NSString *)layoutFilePath {
    NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    return [docs stringByAppendingPathComponent:@"sonic_controls.json"];
}

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        self.backgroundColor = [UIColor clearColor];
        self.multipleTouchEnabled = YES;
        _buttons = [NSMutableArray array];

        CGFloat w = frame.size.width;
        CGFloat h = frame.size.height;
        UIColor *goldRing = [UIColor colorWithRed:1.0 green:0.84 blue:0.0 alpha:1.0];
        UIColor *darkBlue = [UIColor colorWithRed:0.06 green:0.12 blue:0.28 alpha:0.85];

        // 1. Gold-Ring Star Stick & Cross D-Pad (Left)
        _stick = [[SonicStarAnalogStick alloc] initWithFrame:CGRectMake(52, h - 195, 142, 142)];
        [self addSubview:_stick];

        _dpad = [[SonicCrossDPad alloc] initWithFrame:CGRectMake(198, h - 255, 92, 92)];
        [self addSubview:_dpad];

        // 2. 4 Face Chaos Emeralds (A=Green, B=Red, X=Blue, Y=Yellow)
        [self addGem:@"A" key:@"gem_a" mask:GC_PAD_A frame:CGRectMake(w - 150, h - 145, 78, 78)
             primary:[UIColor colorWithRed:0.0 green:0.72 blue:0.30 alpha:0.92]
           highlight:[UIColor colorWithRed:0.55 green:1.0 blue:0.72 alpha:1.0] isPill:NO];

        [self addGem:@"B" key:@"gem_b" mask:GC_PAD_B frame:CGRectMake(w - 224, h - 110, 62, 62)
             primary:[UIColor colorWithRed:0.88 green:0.08 blue:0.20 alpha:0.92]
           highlight:[UIColor colorWithRed:1.0 green:0.55 blue:0.65 alpha:1.0] isPill:NO];

        [self addGem:@"X" key:@"gem_x" mask:GC_PAD_X frame:CGRectMake(w - 78, h - 208, 62, 62)
             primary:[UIColor colorWithRed:0.04 green:0.38 blue:0.95 alpha:0.92]
           highlight:[UIColor colorWithRed:0.55 green:0.82 blue:1.0 alpha:1.0] isPill:NO];

        [self addGem:@"Y" key:@"gem_y" mask:GC_PAD_Y frame:CGRectMake(w - 158, h - 228, 62, 62)
             primary:[UIColor colorWithRed:0.95 green:0.72 blue:0.0 alpha:0.92]
           highlight:[UIColor colorWithRed:1.0 green:0.96 blue:0.55 alpha:1.0] isPill:NO];

        // 3. 3 Shoulder Chaos Emeralds (L=Cyan, Z=Purple, R=Silver-White) + Start
        [self addGem:@"L" key:@"gem_l" mask:GC_PAD_L frame:CGRectMake(55, 24, 82, 42)
             primary:[UIColor colorWithRed:0.0 green:0.78 blue:0.88 alpha:0.90]
           highlight:[UIColor colorWithRed:0.70 green:1.0 blue:1.0 alpha:1.0] isPill:YES];

        [self addGem:@"Z" key:@"gem_z" mask:GC_PAD_Z frame:CGRectMake(148, 24, 82, 42)
             primary:[UIColor colorWithRed:0.55 green:0.15 blue:0.90 alpha:0.90]
           highlight:[UIColor colorWithRed:0.88 green:0.65 blue:1.0 alpha:1.0] isPill:YES];

        [self addGem:@"R" key:@"gem_r" mask:GC_PAD_R frame:CGRectMake(w - 137, 24, 82, 42)
             primary:[UIColor colorWithRed:0.75 green:0.82 blue:0.92 alpha:0.90]
           highlight:[UIColor whiteColor] isPill:YES];

        [self addGem:@"START" key:@"btn_start" mask:GC_PAD_START frame:CGRectMake(w * 0.5 - 48, h - 46, 96, 34)
             primary:darkBlue highlight:[UIColor colorWithRed:0.15 green:0.25 blue:0.45 alpha:1.0] isPill:YES];

        // 4. Edit Pad Button
        _editToggleBtn = [UIButton buttonWithType:UIButtonTypeSystem];
        _editToggleBtn.frame = CGRectMake(w * 0.5 - 55, 18, 110, 28);
        [_editToggleBtn setTitle:@"EDIT PAD" forState:UIControlStateNormal];
        [_editToggleBtn setTitleColor:goldRing forState:UIControlStateNormal];
        _editToggleBtn.titleLabel.font = [UIFont boldSystemFontOfSize:11];
        _editToggleBtn.backgroundColor = darkBlue;
        _editToggleBtn.layer.cornerRadius = 14;
        _editToggleBtn.layer.borderWidth = 1.5;
        _editToggleBtn.layer.borderColor = goldRing.CGColor;
        [_editToggleBtn addTarget:self action:@selector(toggleEditMode) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:_editToggleBtn];

        [self loadSavedLayout];
    }
    return self;
}

- (void)addGem:(NSString *)title key:(NSString *)key mask:(uint16_t)mask frame:(CGRect)frame
       primary:(UIColor *)primary highlight:(UIColor *)highlight isPill:(BOOL)isPill {
    ChaosEmeraldButton *btn = [[ChaosEmeraldButton alloc] initWithFrame:frame title:title key:key mask:mask
                                                                primary:primary highlight:highlight isPill:isPill];
    btn.alpha = 0.90;
    [self addSubview:btn];
    [_buttons addObject:btn];
}

- (void)toggleEditMode {
    _editMode = !_editMode;
    _stick.isEditing = _editMode;
    _dpad.isEditing = _editMode;
    for (ChaosEmeraldButton *btn in _buttons) btn.isEditing = _editMode;
    [_editToggleBtn setTitle:(_editMode ? @"SAVE PAD" : @"EDIT PAD") forState:UIControlStateNormal];
    if (!_editMode) [self saveLayout];
}

- (void)saveLayout {
    NSMutableDictionary *dict = [NSMutableDictionary dictionary];
    dict[@"stick"] = @{@"x": @(_stick.center.x), @"y": @(_stick.center.y)};
    dict[@"dpad"]  = @{@"x": @(_dpad.center.x),  @"y": @(_dpad.center.y)};
    for (ChaosEmeraldButton *btn in _buttons) {
        dict[btn.keyName] = @{@"x": @(btn.center.x), @"y": @(btn.center.y)};
    }
    NSData *data = [NSJSONSerialization dataWithJSONObject:dict options:NSJSONWritingPrettyPrinted error:nil];
    [data writeToFile:[self layoutFilePath] atomically:YES];
}

- (void)loadSavedLayout {
    NSData *data = [NSData dataWithContentsOfFile:[self layoutFilePath]];
    if (!data) return;
    NSDictionary *dict = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
    if (![dict isKindOfClass:[NSDictionary class]]) return;

    if (dict[@"stick"]) _stick.center = CGPointMake([dict[@"stick"][@"x"] floatValue], [dict[@"stick"][@"y"] floatValue]);
    if (dict[@"dpad"])  _dpad.center  = CGPointMake([dict[@"dpad"][@"x"] floatValue],  [dict[@"dpad"][@"y"] floatValue]);
    for (ChaosEmeraldButton *btn in _buttons) {
        if (dict[btn.keyName]) {
            btn.center = CGPointMake([dict[btn.keyName][@"x"] floatValue], [dict[btn.keyName][@"y"] floatValue]);
        }
    }
}

- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *hit = [super hitTest:point withEvent:event];
    return (hit == self) ? nil : hit;
}

@end
