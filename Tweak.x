#import <UIKit/UIKit.h>

@interface YTIIcon : NSObject
@property (nonatomic, assign, readwrite) int iconType;
@end

@interface YTITopbarLogoRenderer : NSObject
@property (nonatomic, strong, readwrite) YTIIcon *iconImage;
@end

@interface YTHeaderLogoController : NSObject
- (void)setTopbarLogoRenderer:(YTITopbarLogoRenderer *)renderer;
@end

static int hookCount = 0;

%hook YTHeaderLogoController
- (void)setTopbarLogoRenderer:(YTITopbarLogoRenderer *)renderer {
    hookCount++;
    renderer.iconImage.iconType = 537;
    %orig;
}
%end

static UIViewController *topVC(void) {
    UIWindow *win = nil;
    for (UIScene *s in UIApplication.sharedApplication.connectedScenes) {
        if ([s isKindOfClass:UIWindowScene.class]) {
            for (UIWindow *w in ((UIWindowScene *)s).windows) {
                if (w.isKeyWindow) { win = w; break; }
            }
        }
    }
    UIViewController *vc = win.rootViewController;
    while (vc.presentedViewController) vc = vc.presentedViewController;
    return vc;
}

%ctor {
    [[NSNotificationCenter defaultCenter]
        addObserverForName:UIApplicationDidBecomeActiveNotification
        object:nil queue:NSOperationQueue.mainQueue
        usingBlock:^(NSNotification *n) {
        static dispatch_once_t once;
        dispatch_once(&once, ^{
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 6 * NSEC_PER_SEC),
                           dispatch_get_main_queue(), ^{
                NSString *msg = [NSString stringWithFormat:
                    @"Class YTHeaderLogoController: %@\nHook đã chạy: %d lần",
                    NSClassFromString(@"YTHeaderLogoController") ? @"có" : @"không",
                    hookCount];
                UIAlertController *a = [UIAlertController
                    alertControllerWithTitle:@"PremiumLogo đã tải"
                    message:msg
                    preferredStyle:UIAlertControllerStyleAlert];
                [a addAction:[UIAlertAction actionWithTitle:@"OK"
                    style:UIAlertActionStyleDefault handler:nil]];
                [topVC() presentViewController:a animated:YES completion:nil];
            });
        });
    }];
}
