#import <UIKit/UIKit.h>
#import "SonicTouchOverlay.h"

// Automatically attaches the Chaos Emerald controls to the main window on launch
__attribute__((constructor))
static void InstallSonicTouchOverlay() {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
            if ([scene isKindOfClass:[UIWindowScene class]]) {
                UIWindowScene *windowScene = (UIWindowScene *)scene;
                for (UIWindow *window in windowScene.windows) {
                    if (window.isKeyWindow) {
                        SonicTouchOverlay *overlay = [[SonicTouchOverlay alloc] initWithFrame:window.bounds];
                        overlay.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
                        [window addSubview:overlay];
                        return;
                    }
                }
            }
        }
    });
}
