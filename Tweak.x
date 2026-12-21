#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import <string.h>
#import <strings.h>

static UIWindow *keyWin(void) {
    for (UIScene *s in UIApplication.sharedApplication.connectedScenes) {
        if ([s isKindOfClass:UIWindowScene.class]) {
            for (UIWindow *w in ((UIWindowScene *)s).windows) {
                if (w.isKeyWindow) return w;
            }
        }
    }
    return nil;
}

static void walk(UIView *v, int depth, NSMutableString *out, int *count) {
    if (*count >= 25 || depth > 16) return;
    CGRect r = [v convertRect:v.bounds toView:nil];
    if (r.origin.x < 130 && r.origin.y > 30 && r.origin.y < 110 &&
        r.size.width > 15 && r.size.width < 250 && r.size.height < 80) {
        [out appendFormat:@"%d %@ %.0fx%.0f @%.0f,%.0f\n", depth,
            NSStringFromClass(v.class), r.size.width, r.size.height,
            r.origin.x, r.origin.y];
        (*count)++;
    }
    for (UIView *s in v.subviews) walk(s, depth + 1, out, count);
}

static NSString *dump(void) {
    NSMutableString *out = [NSMutableString string];
    [out appendString:@"== CLASS co 'logo' ==\n"];
    int n = objc_getClassList(NULL, 0);
    Class *list = (Class *)malloc(sizeof(Class) * n);
    n = objc_getClassList(list, n);
    int c = 0;
    for (int i = 0; i < n && c < 25; i++) {
        const char *nm = class_getName(list[i]);
        if (strcasestr(nm, "logo") && nm[0] != '_' &&
            strncmp(nm, "UI", 2) && strncmp(nm, "NS", 2)) {
            [out appendFormat:@"%s\n", nm];
            c++;
        }
    }
    free(list);
    [out appendString:@"== VIEW goc tren trai ==\n"];
    int count = 0;
    UIWindow *w = keyWin();
    if (w) walk(w, 0, out, &count);
    return out;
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
                NSString *msg = dump();
                UIPasteboard.generalPasteboard.string = msg;
                UIAlertController *a = [UIAlertController
                    alertControllerWithTitle:@"Dump (da copy)"
                    message:msg
                    preferredStyle:UIAlertControllerStyleAlert];
                [a addAction:[UIAlertAction actionWithTitle:@"OK"
                    style:UIAlertActionStyleDefault handler:nil]];
                UIViewController *vc = keyWin().rootViewController;
                while (vc.presentedViewController) vc = vc.presentedViewController;
                [vc presentViewController:a animated:YES completion:nil];
            });
        });
    }];
}
