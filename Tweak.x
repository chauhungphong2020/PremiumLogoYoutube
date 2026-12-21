#import <UIKit/UIKit.h>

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

static UIImage *logoImage(BOOL dark) {
    static UIImage *imgs[2];
    int i = dark ? 1 : 0;
    if (imgs[i]) return imgs[i];

    UIGraphicsImageRendererFormat *f = [UIGraphicsImageRendererFormat preferredFormat];
    f.opaque = NO;
    UIGraphicsImageRenderer *r =
        [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(122, 48) format:f];

    UIImage *img = [r imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        CGRect icon = CGRectMake(15, 14.5, 28, 19.5);
        [[UIColor colorWithRed:0.93 green:0.20 blue:0.25 alpha:1] setFill];
        [[UIBezierPath bezierPathWithRoundedRect:icon cornerRadius:5.5] fill];

        [[UIColor whiteColor] setFill];
        CGFloat cx = CGRectGetMidX(icon), cy = CGRectGetMidY(icon);
        UIBezierPath *tri = [UIBezierPath bezierPath];
        [tri moveToPoint:CGPointMake(cx - 3.5, cy - 5)];
        [tri addLineToPoint:CGPointMake(cx + 5.5, cy)];
        [tri addLineToPoint:CGPointMake(cx - 3.5, cy + 5)];
        [tri closePath];
        [tri fill];

        NSDictionary *attr = @{
            NSFontAttributeName: [UIFont systemFontOfSize:17 weight:UIFontWeightBold],
            NSForegroundColorAttributeName: dark ? UIColor.whiteColor : UIColor.blackColor,
            NSKernAttributeName: @(-0.5)
        };
        NSString *t = @"Premium";
        CGSize ts = [t sizeWithAttributes:attr];
        [t drawAtPoint:CGPointMake(48, 24 - ts.height / 2) withAttributes:attr];
    }];
    imgs[i] = [img imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    return imgs[i];
}

static void scan(UIView *v, int depth) {
    if (depth > 24) return;
    if ([v isKindOfClass:UIImageView.class]) {
        CGRect r = [v convertRect:v.bounds toView:nil];
        if (fabs(r.origin.x) <= 4 && r.origin.y > 20 && r.origin.y < 120 &&
            r.size.width > 110 && r.size.width < 135 &&
            r.size.height > 40 && r.size.height < 56) {
            UIImageView *iv = (UIImageView *)v;
            BOOL dark = v.traitCollection.userInterfaceStyle != UIUserInterfaceStyleLight;
            UIImage *img = logoImage(dark);
            if (iv.image != img) {
                iv.contentMode = UIViewContentModeScaleAspectFit;
                iv.image = img;
            }
        }
    }
    for (UIView *s in v.subviews) scan(s, depth + 1);
}

%ctor {
    [[NSNotificationCenter defaultCenter]
        addObserverForName:UIApplicationDidBecomeActiveNotification
        object:nil queue:NSOperationQueue.mainQueue
        usingBlock:^(NSNotification *n) {
        static dispatch_once_t once;
        dispatch_once(&once, ^{
            [NSTimer scheduledTimerWithTimeInterval:0.4 repeats:YES block:^(NSTimer *t) {
                UIWindow *w = keyWin();
                if (w) scan(w, 0);
            }];
        });
    }];
}
