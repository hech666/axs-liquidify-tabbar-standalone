#import "AxsLiquidifyTabBarRh23TabBarContent.h"
#import "../../Headers/AxsLiquidifyTabBarUIKitPreferences.h"
#import <objc/runtime.h>
#import <objc/message.h>
#import <QuartzCore/QuartzCore.h>
#import <math.h>

void AxsLiquidifyTabBarRh23TabBarActivateIndex(UITabBarController *controller,NSInteger index);

/* 0x3c5cc and constant selector array 0x6ddc8, in original order. */
static UIControl *AxsLiquidifyTabBarRh23TabBarNativeControl(UITabBarItem *item) {
    for (NSString *name in @[@"_tabBarButton",@"view",@"_view"]) {
        SEL selector=NSSelectorFromString(name);
        if (![item respondsToSelector:selector]) continue;
        NSMethodSignature *signature=[item methodSignatureForSelector:selector];
        const char *type=signature.methodReturnType;
        if (!signature || signature.numberOfArguments!=2 || signature.methodReturnLength!=sizeof(id) || !type || type[0]!='@') continue;
        id value=((id(*)(id,SEL))objc_msgSend)(item,selector);
        if ([value isKindOfClass:UIControl.class]) return value;
    }
    return nil;
}


@interface AxsLiquidifyTabBarRh23TabBarItemControl : UIControl
@property(nonatomic,strong) UIImageView *AxsLiquidifyTabBarRh23TabBarImage;
@property(nonatomic,strong) UILabel *AxsLiquidifyTabBarRh23TabBarTitle;
@property(nonatomic,strong) UILabel *AxsLiquidifyTabBarRh23TabBarBadge;
@property(nonatomic,weak) UITabBarController *AxsLiquidifyTabBarRh23TabBarOwner;
@property(nonatomic,strong) UITabBarItem *AxsLiquidifyTabBarRh23TabBarItem;
@property(nonatomic) NSInteger AxsLiquidifyTabBarRh23TabBarIndex;
@property(nonatomic) BOOL AxsLiquidifyTabBarRh23TabBarCompact;
@property(nonatomic) BOOL AxsLiquidifyTabBarRh23TabBarWide;
@end
@implementation AxsLiquidifyTabBarRh23TabBarItemControl
- (instancetype)initWithFrame:(CGRect)frame {
    if ((self=[super initWithFrame:frame])) {
        self.backgroundColor=UIColor.clearColor;
        self.isAccessibilityElement=YES;
        self.accessibilityTraits=UIAccessibilityTraitButton;
        _AxsLiquidifyTabBarRh23TabBarImage=[UIImageView new];
        _AxsLiquidifyTabBarRh23TabBarImage.contentMode=UIViewContentModeScaleAspectFit;
        _AxsLiquidifyTabBarRh23TabBarImage.userInteractionEnabled=NO;
        [self addSubview:_AxsLiquidifyTabBarRh23TabBarImage];
        _AxsLiquidifyTabBarRh23TabBarTitle=[UILabel new];
        _AxsLiquidifyTabBarRh23TabBarTitle.textAlignment=NSTextAlignmentCenter;
        _AxsLiquidifyTabBarRh23TabBarTitle.numberOfLines=1;
        _AxsLiquidifyTabBarRh23TabBarTitle.adjustsFontSizeToFitWidth=YES;
        _AxsLiquidifyTabBarRh23TabBarTitle.minimumScaleFactor=0.72;
        _AxsLiquidifyTabBarRh23TabBarTitle.userInteractionEnabled=NO;
        [self addSubview:_AxsLiquidifyTabBarRh23TabBarTitle];
        _AxsLiquidifyTabBarRh23TabBarBadge=[UILabel new];
        _AxsLiquidifyTabBarRh23TabBarBadge.textAlignment=NSTextAlignmentCenter;
        _AxsLiquidifyTabBarRh23TabBarBadge.font=[UIFont systemFontOfSize:11 weight:UIFontWeightSemibold];
        _AxsLiquidifyTabBarRh23TabBarBadge.textColor=UIColor.whiteColor;
        _AxsLiquidifyTabBarRh23TabBarBadge.backgroundColor=UIColor.systemRedColor;
        _AxsLiquidifyTabBarRh23TabBarBadge.layer.cornerRadius=9;
        _AxsLiquidifyTabBarRh23TabBarBadge.layer.masksToBounds=YES;
        _AxsLiquidifyTabBarRh23TabBarBadge.hidden=YES;
        _AxsLiquidifyTabBarRh23TabBarBadge.userInteractionEnabled=NO;
        [self addSubview:_AxsLiquidifyTabBarRh23TabBarBadge];
    }
    return self;
}
- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat w=CGRectGetWidth(self.bounds),h=CGRectGetHeight(self.bounds);
    if (self.AxsLiquidifyTabBarRh23TabBarWide && self.AxsLiquidifyTabBarRh23TabBarItem.title.length) {
        CGFloat imageW=MIN(22,MAX(18,w*0.26));
        CGFloat imageX=MAX(3,(w-imageW-CGRectGetWidth(self.AxsLiquidifyTabBarRh23TabBarTitle.frame))*0.5);
        self.AxsLiquidifyTabBarRh23TabBarImage.frame=CGRectMake(imageX,(h-22)*0.5,imageW,22);
        self.AxsLiquidifyTabBarRh23TabBarTitle.textAlignment=NSTextAlignmentLeft;
        self.AxsLiquidifyTabBarRh23TabBarTitle.frame=CGRectMake(imageX+imageW+3,0,MAX(0,w-imageX-imageW-6),h);
    } else if (self.AxsLiquidifyTabBarRh23TabBarCompact) {
        CGFloat imageW=MIN(24,MAX(18,w-8)),imageH=20;
        self.AxsLiquidifyTabBarRh23TabBarImage.frame=CGRectMake((w-imageW)/2,2,imageW,imageH);
        self.AxsLiquidifyTabBarRh23TabBarTitle.textAlignment=NSTextAlignmentCenter;
        self.AxsLiquidifyTabBarRh23TabBarTitle.frame=CGRectMake(2,22,w-4,14);
    } else {
        CGFloat imageW=MIN(26,MAX(18,w-8)),imageH=24;
        CGFloat top=MAX(4,(h-42)/2);
        self.AxsLiquidifyTabBarRh23TabBarImage.frame=CGRectMake((w-imageW)/2,top,imageW,imageH);
        self.AxsLiquidifyTabBarRh23TabBarTitle.textAlignment=NSTextAlignmentCenter;
        self.AxsLiquidifyTabBarRh23TabBarTitle.frame=CGRectMake(2,top+24,w-4,17);
    }
    UIOffset titleOffset=self.AxsLiquidifyTabBarRh23TabBarItem.titlePositionAdjustment;
    CGRect titleFrame=self.AxsLiquidifyTabBarRh23TabBarTitle.frame;
    titleFrame.origin.x+=titleOffset.horizontal;titleFrame.origin.y+=titleOffset.vertical;
    self.AxsLiquidifyTabBarRh23TabBarTitle.frame=titleFrame;
    CGSize badge=[self.AxsLiquidifyTabBarRh23TabBarBadge sizeThatFits:CGSizeMake(72,22)];
    badge.width=MAX(18,MIN(38,badge.width+8));badge.height=18;
    self.AxsLiquidifyTabBarRh23TabBarBadge.frame=CGRectMake(CGRectGetMidX(self.AxsLiquidifyTabBarRh23TabBarImage.frame)+5,
                                                              CGRectGetMinY(self.AxsLiquidifyTabBarRh23TabBarImage.frame)-5,badge.width,badge.height);
}
- (CGSize)sizeThatFits:(CGSize)size {
    NSString *title=self.AxsLiquidifyTabBarRh23TabBarItem.title?:@"";
    if (self.AxsLiquidifyTabBarRh23TabBarWide && title.length) {
        CGSize text=[self.AxsLiquidifyTabBarRh23TabBarTitle sizeThatFits:CGSizeMake(100,MAX(1,size.height))];
        return CGSizeMake(MIN(128,22+4+text.width+8),MAX(34,size.height));
    }
    if (self.AxsLiquidifyTabBarRh23TabBarCompact) return CGSizeMake(54,38);
    CGSize text=[self.AxsLiquidifyTabBarRh23TabBarTitle sizeThatFits:CGSizeMake(120,18)];
    return CGSizeMake(MAX(56,MIN(128,text.width+14)),54);
}
- (void)AxsLiquidifyTabBarRh23TabBarConfigure:(UITabBarItem *)item owner:(UITabBarController *)owner index:(NSInteger)index {
    self.AxsLiquidifyTabBarRh23TabBarItem=item;
    self.AxsLiquidifyTabBarRh23TabBarOwner=owner;
    self.AxsLiquidifyTabBarRh23TabBarIndex=index;
    UITabBar *bar=owner.tabBar;
    UITraitCollection *traits=bar.traitCollection;
    BOOL compact=traits.verticalSizeClass==UIUserInterfaceSizeClassCompact;
    BOOL selected=(index>=0 && owner.selectedIndex==(NSUInteger)index);
    self.AxsLiquidifyTabBarRh23TabBarCompact=compact;
    self.AxsLiquidifyTabBarRh23TabBarWide=compact;
    self.enabled=item.enabled;
    self.selected=selected;
    UIImage *image=selected?(item.selectedImage?:item.image):item.image;
    UIImageSymbolConfiguration *configuration=[UIImageSymbolConfiguration configurationWithPointSize:compact?17.0:18.0 weight:UIImageSymbolWeightMedium];
    self.AxsLiquidifyTabBarRh23TabBarImage.image=image.renderingMode==UIImageRenderingModeAlwaysOriginal?image:[image imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    if (@available(iOS 13.0,*)) self.AxsLiquidifyTabBarRh23TabBarImage.preferredSymbolConfiguration=configuration;
    self.AxsLiquidifyTabBarRh23TabBarImage.tintColor=selected?(bar.tintColor?:UIColor.systemBlueColor):(bar.unselectedItemTintColor?:UIColor.secondaryLabelColor);
    self.AxsLiquidifyTabBarRh23TabBarImage.alpha=item.enabled?1.0:0.45;
    NSString *title=item.title?:@"";
    self.AxsLiquidifyTabBarRh23TabBarTitle.text=title;
    NSDictionary *titleAttributes=nil;
    UIControlState controlState=!item.enabled?UIControlStateDisabled:(selected?UIControlStateSelected:UIControlStateNormal);
    if (@available(iOS 13.0,*)) {
        UITabBarAppearance *appearance=item.standardAppearance?:bar.standardAppearance;
        UITabBarItemAppearance *itemAppearance=compact?
            (traits.horizontalSizeClass==UIUserInterfaceSizeClassCompact?appearance.compactInlineLayoutAppearance:appearance.inlineLayoutAppearance):
            appearance.stackedLayoutAppearance;
        UITabBarItemStateAppearance *stateAppearance=!item.enabled?itemAppearance.disabled:(selected?itemAppearance.selected:itemAppearance.normal);
        titleAttributes=stateAppearance.titleTextAttributes;
        if (stateAppearance.iconColor) self.AxsLiquidifyTabBarRh23TabBarImage.tintColor=stateAppearance.iconColor;
    }
    NSDictionary *directTitle=[item titleTextAttributesForState:controlState];
    if (directTitle.count) {
        NSMutableDictionary *merged=[titleAttributes mutableCopy]?:[NSMutableDictionary new];
        [merged addEntriesFromDictionary:directTitle];titleAttributes=merged;
    }
    UIColor *titleColor=titleAttributes[NSForegroundColorAttributeName];
    self.AxsLiquidifyTabBarRh23TabBarTitle.textColor=titleColor?:self.AxsLiquidifyTabBarRh23TabBarImage.tintColor;
    UIFont *font=titleAttributes[NSFontAttributeName];
    self.AxsLiquidifyTabBarRh23TabBarTitle.font=font?:[UIFont systemFontOfSize:compact?12.0:10.0 weight:UIFontWeightSemibold];
    self.AxsLiquidifyTabBarRh23TabBarTitle.alpha=item.enabled?1.0:0.45;
    NSString *badge=item.badgeValue;
    NSString *accessibility=item.accessibilityLabel.length?item.accessibilityLabel:(title.length?title:item.title);
    self.accessibilityLabel=accessibility;
    NSMutableArray<NSString *> *accessibilityParts=[NSMutableArray array];
    if (selected) [accessibilityParts addObject:NSLocalizedString(@"Selected",nil)];
    if (badge.length) [accessibilityParts addObject:[NSString stringWithFormat:NSLocalizedString(@"Badge %@",nil),badge]];
    self.accessibilityValue=accessibilityParts.count?[accessibilityParts componentsJoinedByString:@", "]:nil;
    self.accessibilityTraits=selected?(UIAccessibilityTraitButton|UIAccessibilityTraitSelected):UIAccessibilityTraitButton;
    if (!item.enabled) self.accessibilityTraits|=UIAccessibilityTraitNotEnabled;
    self.AxsLiquidifyTabBarRh23TabBarBadge.text=badge;
    self.AxsLiquidifyTabBarRh23TabBarBadge.hidden=badge.length==0;
    if (@available(iOS 10.0,*)) self.AxsLiquidifyTabBarRh23TabBarBadge.backgroundColor=item.badgeColor?:UIColor.systemRedColor;
    NSDictionary *badgeAttributes=[item badgeTextAttributesForState:selected?UIControlStateSelected:UIControlStateNormal];
    UIColor *badgeTextColor=badgeAttributes[NSForegroundColorAttributeName];
    if (badgeTextColor) self.AxsLiquidifyTabBarRh23TabBarBadge.textColor=badgeTextColor;
    UIFont *badgeFont=badgeAttributes[NSFontAttributeName];
    if (badgeFont) self.AxsLiquidifyTabBarRh23TabBarBadge.font=badgeFont;
    [self setNeedsLayout];
}
- (BOOL)beginTrackingWithTouch:(UITouch *)touch withEvent:(UIEvent *)event {
    if (!self.enabled) return NO;
    CGPoint p=[touch locationInView:self.AxsLiquidifyTabBarRh23TabBarOwner.tabBar];
    AxsLiquidifyTabBarRh23TabBarHandleTracking(self.AxsLiquidifyTabBarRh23TabBarOwner.tabBar,1,p);
    return YES;
}
- (BOOL)continueTrackingWithTouch:(UITouch *)touch withEvent:(UIEvent *)event {
    CGPoint p=[touch locationInView:self.AxsLiquidifyTabBarRh23TabBarOwner.tabBar];
    AxsLiquidifyTabBarRh23TabBarHandleTracking(self.AxsLiquidifyTabBarRh23TabBarOwner.tabBar,2,p);
    return YES;
}
- (void)endTrackingWithTouch:(UITouch *)touch withEvent:(UIEvent *)event {
    CGPoint p=[touch locationInView:self.AxsLiquidifyTabBarRh23TabBarOwner.tabBar];
    AxsLiquidifyTabBarRh23TabBarHandleTracking(self.AxsLiquidifyTabBarRh23TabBarOwner.tabBar,3,p);
}
- (void)cancelTrackingWithEvent:(UIEvent *)event {
    AxsLiquidifyTabBarRh23TabBarHandleTracking(self.AxsLiquidifyTabBarRh23TabBarOwner.tabBar,4,CGPointZero);
}
- (BOOL)accessibilityActivate {
    UITabBarController *owner=self.AxsLiquidifyTabBarRh23TabBarOwner;
    if (!owner || !self.enabled) return NO;
    AxsLiquidifyTabBarRh23TabBarActivateIndex(owner,self.AxsLiquidifyTabBarRh23TabBarIndex);
    return YES;
}
@end
static BOOL AxsLiquidifyTabBarRh23TabBarItemEnabled(UITabBarItem *item) { return item.enabled; }
void AxsLiquidifyTabBarRh23TabBarActivateIndex(UITabBarController *controller,NSInteger index) {
    NSArray<UIViewController *> *controllers=controller.viewControllers;
    NSArray<UITabBarItem *> *items=controller.tabBar.items;
    if (index<0 || (NSUInteger)index>=items.count || (NSUInteger)index>=controllers.count) return;
    UITabBarItem *item=items[(NSUInteger)index];
    if (!AxsLiquidifyTabBarRh23TabBarItemEnabled(item)) return;
    UIControl *native=AxsLiquidifyTabBarRh23TabBarNativeControl(item);
    if (native && ![native isKindOfClass:AxsLiquidifyTabBarRh23TabBarItemControl.class]) {
        /* 0x6dd98 exact 3-event priority: PrimaryAction, TouchDown, TouchUpInside.
         * Native action owns delegate/reselect side effects: do not duplicate them. */
        UIControlEvents events=native.allControlEvents;
        const UIControlEvents ordered[]={UIControlEventPrimaryActionTriggered,UIControlEventTouchDown,UIControlEventTouchUpInside};
        for (NSUInteger i=0;i<3;i++) if (events & ordered[i]) {
            [native sendActionsForControlEvents:ordered[i]];
            return;
        }
    }
    UIViewController *selected=controllers[(NSUInteger)index];
    id<UITabBarControllerDelegate> delegate=controller.delegate;
    if ([delegate respondsToSelector:@selector(tabBarController:shouldSelectViewController:)] &&
        ![delegate tabBarController:controller shouldSelectViewController:selected]) return;
    controller.selectedIndex=(NSUInteger)index;
    if ([delegate respondsToSelector:@selector(tabBarController:didSelectViewController:)])
        [delegate tabBarController:controller didSelectViewController:selected];
}

static unsigned char AxsLiquidifyTabBarRh23TabBarContentControlsKey;
NSArray<UIView *> *AxsLiquidifyTabBarRh23TabBarCreateContentControls(UITabBarController *controller) {
    UITabBar *bar=controller.tabBar;
    NSArray<UITabBarItem *> *items=bar.items?:@[];
    NSArray *cached=objc_getAssociatedObject(bar,&AxsLiquidifyTabBarRh23TabBarContentControlsKey);
    BOOL reusable=cached.count==items.count;
    if (reusable) for (NSUInteger i=0;i<items.count;i++) {
        id button=cached[i];
        if (![button isKindOfClass:AxsLiquidifyTabBarRh23TabBarItemControl.class] ||
            ((AxsLiquidifyTabBarRh23TabBarItemControl *)button).AxsLiquidifyTabBarRh23TabBarItem!=items[i] ||
            ((AxsLiquidifyTabBarRh23TabBarItemControl *)button).AxsLiquidifyTabBarRh23TabBarOwner!=controller) { reusable=NO;break; }
    }
    if (reusable) return cached;
    NSMutableArray<UIView *> *result=[NSMutableArray arrayWithCapacity:items.count];
    for (NSUInteger i=0;i<items.count;i++) {
        AxsLiquidifyTabBarRh23TabBarItemControl *button=[[AxsLiquidifyTabBarRh23TabBarItemControl alloc] initWithFrame:CGRectZero];
        [button AxsLiquidifyTabBarRh23TabBarConfigure:items[i] owner:controller index:(NSInteger)i];
        [result addObject:button];
    }
    NSArray *immutable=[result copy];
    objc_setAssociatedObject(bar,&AxsLiquidifyTabBarRh23TabBarContentControlsKey,immutable,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return immutable;
}
void AxsLiquidifyTabBarRh23TabBarUpdateContentControls(NSArray<UIView *> *controls,UITabBarController *controller) {
    NSArray<UITabBarItem *> *items=controller.tabBar.items?:@[];
    NSUInteger count=MIN(controls.count,items.count);
    if (!count) return;
    CGRect barBounds=controller.tabBar.bounds;
    CGRect bounds=CGRectMake(0,0,CGRectGetWidth(barBounds),CGRectGetHeight(barBounds));
    BOOL compact=controller.tabBar.traitCollection.verticalSizeClass==UIUserInterfaceSizeClassCompact;
    BOOL rtl=controller.view.effectiveUserInterfaceLayoutDirection==UIUserInterfaceLayoutDirectionRightToLeft;
    NSMutableArray<NSNumber *> *widths=[NSMutableArray arrayWithCapacity:count];
    for (NSUInteger i=0;i<count;i++) {
        AxsLiquidifyTabBarRh23TabBarItemControl *button=(id)controls[i];
        [button AxsLiquidifyTabBarRh23TabBarConfigure:items[i] owner:controller index:(NSInteger)i];
        CGFloat width=[button sizeThatFits:CGSizeMake(128,CGRectGetHeight(bounds))].width;
        [widths addObject:@(width)];
    }
    NSDictionary *geometry=AxsLiquidifyTabBarRh23TabBarGeometry(bounds,widths,compact,rtl);
    AxsLiquidifyTabBarRh23TabBarView *port=(id)AxsLiquidifyTabBarRh23TabBarPortForBar(controller.tabBar);
    if (port) [port AxsLiquidifyTabBarRh23TabBarSetPlatterFrame:[geometry[@"platter"] CGRectValue]];
    NSArray<NSValue *> *frames=geometry[@"buttons"];
    for (NSUInteger i=0;i<count;i++) {
        UIView *button=controls[i];
        if (i<frames.count) button.frame=frames[i].CGRectValue;
        button.hidden=NO;
    }
    /* The port lays out native content in its own coordinate space. */
}
@interface AxsLiquidifyTabBarRh23TabBarTrackingState : NSObject
@property(nonatomic) BOOL AxsLiquidifyTabBarRh23TabBarActive;
@property(nonatomic) BOOL AxsLiquidifyTabBarRh23TabBarShouldReselect;
@property(nonatomic) CGPoint AxsLiquidifyTabBarRh23TabBarInitial;
@property(nonatomic) CGFloat AxsLiquidifyTabBarRh23TabBarAnchor;
@property(nonatomic) NSInteger AxsLiquidifyTabBarRh23TabBarHighlight;
@end
@implementation AxsLiquidifyTabBarRh23TabBarTrackingState
@end
static unsigned char AxsLiquidifyTabBarRh23TabBarTrackingKey;
void AxsLiquidifyTabBarRh23TabBarHandleTracking(UITabBar *bar,NSInteger state,CGPoint location) {
    AxsLiquidifyTabBarRh23TabBarView *port=(id)AxsLiquidifyTabBarRh23TabBarPortForBar(bar);
    if (!port || !AxsLiquidifyTabBarUIKitFeatureEnabled(@"tabBarEnabled")) return;
    UITabBarController *controller=AxsLiquidifyTabBarRh23TabBarControllerForBar(bar);
    if (!controller) return;
    NSArray<UIView *> *controls=AxsLiquidifyTabBarRh23TabBarCreateContentControls(controller);
    AxsLiquidifyTabBarRh23TabBarUpdateContentControls(controls,controller);
    AxsLiquidifyTabBarRh23TabBarTrackingState *tracking=objc_getAssociatedObject(bar,&AxsLiquidifyTabBarRh23TabBarTrackingKey);
    if (!tracking) {
        tracking=[AxsLiquidifyTabBarRh23TabBarTrackingState new];
        tracking.AxsLiquidifyTabBarRh23TabBarHighlight=NSNotFound;
        objc_setAssociatedObject(bar,&AxsLiquidifyTabBarRh23TabBarTrackingKey,tracking,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    /* 0x3c164 tests the platter midpoint, not touch Y. The selected frame is
     * preferred before scanning overlapping expanded control hit frames. */
    NSInteger index=NSNotFound;
    NSUInteger selected=controller.selectedIndex;
    if (selected<controls.count) {
        CGRect f=controls[selected].frame;
        if (CGRectContainsPoint(f,CGPointMake(location.x,CGRectGetMidY(f)))) index=(NSInteger)selected;
    }
    if (index==NSNotFound) for (NSUInteger i=0;i<controls.count;i++) {
        CGRect f=controls[i].frame;
        if (CGRectContainsPoint(f,CGPointMake(location.x,CGRectGetMidY(f)))) { index=(NSInteger)i; break; }
    }
    if (state==1) {
        tracking.AxsLiquidifyTabBarRh23TabBarActive=YES;
        tracking.AxsLiquidifyTabBarRh23TabBarInitial=location;
        tracking.AxsLiquidifyTabBarRh23TabBarShouldReselect=YES;
        tracking.AxsLiquidifyTabBarRh23TabBarHighlight=index;
        if (index!=NSNotFound) {
            CGRect f=controls[(NSUInteger)index].frame;
            tracking.AxsLiquidifyTabBarRh23TabBarAnchor=CGRectGetWidth(f)>0?(location.x-CGRectGetMinX(f))/CGRectGetWidth(f):0.5;
        } else tracking.AxsLiquidifyTabBarRh23TabBarAnchor=0.5;
    } else if (!tracking.AxsLiquidifyTabBarRh23TabBarActive) return;
    if (state==2) {
        if (index!=NSNotFound) tracking.AxsLiquidifyTabBarRh23TabBarHighlight=index;
        if (fabs(location.x-tracking.AxsLiquidifyTabBarRh23TabBarInitial.x)>=4.0)
            tracking.AxsLiquidifyTabBarRh23TabBarShouldReselect=NO;
    }
    if (state==1 || state==2) {
        NSInteger highlighted=tracking.AxsLiquidifyTabBarRh23TabBarHighlight;
        if (highlighted!=NSNotFound) {
            [port AxsLiquidifyTabBarRh23TabBarSetHighlightedIndex:highlighted
                anchor:tracking.AxsLiquidifyTabBarRh23TabBarAnchor dragging:state==2 animated:YES];
            [port AxsLiquidifyTabBarRh23TabBarSetTrackingLocation:location
                initialLocation:tracking.AxsLiquidifyTabBarRh23TabBarInitial];
        }
        return;
    }
    if (state==3) {
        if (index!=NSNotFound) tracking.AxsLiquidifyTabBarRh23TabBarHighlight=index;
        NSInteger commit=tracking.AxsLiquidifyTabBarRh23TabBarHighlight;
        if (commit!=NSNotFound && ((NSUInteger)commit!=selected || tracking.AxsLiquidifyTabBarRh23TabBarShouldReselect))
            AxsLiquidifyTabBarRh23TabBarActivateIndex(controller,commit);
    }
    tracking.AxsLiquidifyTabBarRh23TabBarActive=NO;
    tracking.AxsLiquidifyTabBarRh23TabBarHighlight=NSNotFound;
    tracking.AxsLiquidifyTabBarRh23TabBarAnchor=0.5;
    [port AxsLiquidifyTabBarRh23TabBarResetHighlightAnimated:YES];
    AxsLiquidifyTabBarRh23TabBarUpdateContentControls(controls,controller);
}
void AxsLiquidifyTabBarRh23TabBarResetTracking(UITabBar *bar) {
    if (!bar) return;
    AxsLiquidifyTabBarRh23TabBarTrackingState *tracking=objc_getAssociatedObject(bar,&AxsLiquidifyTabBarRh23TabBarTrackingKey);
    tracking.AxsLiquidifyTabBarRh23TabBarActive=NO;
    tracking.AxsLiquidifyTabBarRh23TabBarHighlight=NSNotFound;
    tracking.AxsLiquidifyTabBarRh23TabBarShouldReselect=NO;
    tracking.AxsLiquidifyTabBarRh23TabBarAnchor=0.5;
    objc_setAssociatedObject(bar,&AxsLiquidifyTabBarRh23TabBarTrackingKey,nil,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    AxsLiquidifyTabBarRh23TabBarView *port=(id)AxsLiquidifyTabBarRh23TabBarPortForBar(bar);
    [port AxsLiquidifyTabBarRh23TabBarResetHighlightAnimated:NO];
}
NSDictionary<NSString *,id> *AxsLiquidifyTabBarRh23TabBarGeometry(CGRect bounds,NSArray<NSNumber *> *measuredWidths,BOOL compact,BOOL rightToLeft) {
    NSUInteger count=MIN((NSUInteger)5,measuredWidths.count);
    if (count<2 || CGRectIsEmpty(bounds)) return @{@"platter":[NSValue valueWithCGRect:CGRectZero],@"buttons":@[]};
    CGFloat w=CGRectGetWidth(bounds),h=CGRectGetHeight(bounds);
    CGFloat side=compact?10.0:16.0;
    CGFloat gap=compact?2.0:8.0;
    CGFloat available=MAX(0,w-2*side-gap*(count-1));
    CGFloat floorWidth=compact?54.0:56.0;
    NSMutableArray<NSNumber *> *widths=[NSMutableArray arrayWithCapacity:count];
    CGFloat wanted=0;
    for (NSUInteger i=0;i<count;i++) { CGFloat v=MAX(floorWidth,MIN(128.0,measuredWidths[i].doubleValue));[widths addObject:@(v)];wanted+=v; }
    CGFloat scale=wanted>available && wanted>0?available/wanted:1.0;
    CGFloat used=MIN(available,wanted*scale);
    CGFloat x=(w-used-gap*(count-1))*0.5;
    NSMutableArray<NSValue *> *frames=[NSMutableArray arrayWithCapacity:count];
    CGFloat contentHeight=compact?38.0:54.0;
    CGFloat y=(h-contentHeight)*0.5;
    for (NSUInteger i=0;i<count;i++) {
        CGFloat itemWidth=MAX(0,widths[i].doubleValue*scale);
        CGRect frame=CGRectMake(x,y,itemWidth,contentHeight);
        [frames addObject:[NSValue valueWithCGRect:frame]];
        x+=itemWidth+gap;
    }
    if (rightToLeft) {
        NSMutableArray *mirrored=[NSMutableArray arrayWithCapacity:frames.count];
        for (NSValue *value in frames) { CGRect f=value.CGRectValue;f.origin.x=w-CGRectGetMaxX(f);[mirrored addObject:[NSValue valueWithCGRect:f]]; }
        frames=mirrored;
    }
    CGFloat platterHeight=compact?44.0:62.0;
    CGFloat platterWidth=MIN(w,MAX(compact?176.0:208.0,used+2*(compact?12.0:20.0)));
    CGRect platter=CGRectMake((w-platterWidth)*0.5,(h-platterHeight)*0.5,platterWidth,platterHeight);
    return @{@"platter":[NSValue valueWithCGRect:platter],@"buttons":[frames copy]};
}
