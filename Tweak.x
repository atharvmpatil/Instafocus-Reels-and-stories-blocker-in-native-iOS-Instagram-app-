#import <UIKit/UIKit.h>

// ================= CONFIGURATION =================
#define HIDE_REELS_AND_EXPLORE_TABS YES
#define HIDE_STORIES_TRAY           YES
#define DISABLE_REELS_SCROLLING     YES  // Lets you watch 1 Reel sent in DMs, blocks swiping to the next
#define HIDE_ENTIRE_FEED            NO   // Change to YES to wipe Home feed posts completely
// =================================================

@interface IGTabBarButton : UIView
@end

@interface UITabBarButton : UIView
@end

@interface IGStoryTraySectionController : NSObject
@end

@interface IGStoryTrayCollectionViewCell : UICollectionViewCell
@end

@interface IGSundialFeedViewController : UIViewController
@end

@interface IGMainFeedViewController : UIViewController
@end

static BOOL isBlockedTabIdentifier(NSString *ident) {
    if (!ident) return NO;
    NSString *lower = ident.lowercaseString;
    return [lower containsString:@"clips"] ||
           [lower containsString:@"reel"] ||
           [lower containsString:@"explore"] ||
           [lower containsString:@"search"];
}

static void lockScrollViewsInView(UIView *view) {
    for (UIView *sub in view.subviews) {
        if ([sub isKindOfClass:[UIScrollView class]]) {
            UIScrollView *sv = (UIScrollView *)sub;
            if (sv.isPagingEnabled || sv.contentSize.height > sv.bounds.size.height) {
                sv.scrollEnabled = NO;
                sv.bounces = NO;
            }
        }
        lockScrollViewsInView(sub);
    }
}

%hook IGTabBarButton
- (void)layoutSubviews {
    %orig;
    if (HIDE_REELS_AND_EXPLORE_TABS && isBlockedTabIdentifier(self.accessibilityIdentifier)) {
        self.hidden = YES;
        self.userInteractionEnabled = NO;
        self.alpha = 0.0;
    }
}
%end

%hook UITabBarButton
- (void)layoutSubviews {
    %orig;
    if (HIDE_REELS_AND_EXPLORE_TABS && isBlockedTabIdentifier(self.accessibilityIdentifier)) {
        self.hidden = YES;
        self.userInteractionEnabled = NO;
    }
}
%end

%hook IGStoryTraySectionController
- (CGSize)sizeForItemAtIndex:(NSInteger)index {
    if (HIDE_STORIES_TRAY) {
        return CGSizeZero;
    }
    return %orig;
}
%end

%hook IGStoryTrayCollectionViewCell
- (void)didMoveToWindow {
    %orig;
    if (HIDE_STORIES_TRAY) {
        self.hidden = YES;
        self.alpha = 0.0;
        self.userInteractionEnabled = NO;
    }
}
%end

%hook IGSundialFeedViewController
- (void)viewDidAppear:(BOOL)animated {
    %orig;
    if (DISABLE_REELS_SCROLLING) {
        lockScrollViewsInView(self.view);
    }
}

- (void)viewDidLayoutSubviews {
    %orig;
    if (DISABLE_REELS_SCROLLING) {
        lockScrollViewsInView(self.view);
    }
}
%end

%hook IGMainFeedViewController
- (void)viewDidLayoutSubviews {
    %orig;
    if (HIDE_ENTIRE_FEED) {
        for (UIView *sub in self.view.subviews) {
            if ([sub isKindOfClass:[UICollectionView class]]) {
                sub.hidden = YES;
            }
        }
    }
}
%end
