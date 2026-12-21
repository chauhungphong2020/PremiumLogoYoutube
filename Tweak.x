#import <Foundation/Foundation.h>
#import <YouTubeHeader/YTHeaderLogoController.h>
#import <YouTubeHeader/YTITopbarLogoRenderer.h>
#import <YouTubeHeader/YTIIcon.h>

%hook YTHeaderLogoController
- (void)setTopbarLogoRenderer:(YTITopbarLogoRenderer *)renderer {
    YTIIcon *icon = renderer.iconImage;
    icon.iconType = 537;
    %orig;
}
%end
