#import <Foundation/Foundation.h>

@interface YTIIcon : NSObject
@property (nonatomic, assign, readwrite) int iconType;
@end

@interface YTITopbarLogoRenderer : NSObject
@property (nonatomic, strong, readwrite) YTIIcon *iconImage;
@end

@interface YTHeaderLogoController : NSObject
- (void)setTopbarLogoRenderer:(YTITopbarLogoRenderer *)renderer;
@end

%hook YTHeaderLogoController
- (void)setTopbarLogoRenderer:(YTITopbarLogoRenderer *)renderer {
    renderer.iconImage.iconType = 537;
    %orig;
}
%end
