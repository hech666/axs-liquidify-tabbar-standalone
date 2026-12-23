#import "AxsLiquidifyTabBarRh15TabBar.h"
#import "AxsLiquidifyTabBarRh23TabBarContent.h"
#import "../../Headers/AxsLiquidifyTabBarUIKitPreferences.h"
#import <objc/runtime.h>

@interface AxsLiquidifyTabBarRh23TabBarChildJournal : NSObject
@property(nonatomic,strong) UIView *view;
@property(nonatomic) BOOL originalHidden;
@end
@implementation AxsLiquidifyTabBarRh23TabBarChildJournal @end
@interface AxsLiquidifyTabBarRh23TabBarHostState : NSObject
@property(nonatomic,strong) AxsLiquidifyTabBarRh23TabBarView *port;
@property(nonatomic,strong) UIColor *savedColor;
@property(nonatomic,strong) UIColor *writtenColor;
@property(nonatomic) BOOL savedBackground;
@property(nonatomic) BOOL reconciling;
@property(nonatomic,strong) NSMutableArray<AxsLiquidifyTabBarRh23TabBarChildJournal *> *children;
@end
@implementation AxsLiquidifyTabBarRh23TabBarHostState
- (instancetype)init { if ((self=[super init])) _children=[NSMutableArray array]; return self; }
@end
static unsigned char AxsLiquidifyTabBarRh23TabBarStateKey;
static IMP AxsLiquidifyTabBarRh23TabBarOriginalLayout, AxsLiquidifyTabBarRh23TabBarOriginalPoint, AxsLiquidifyTabBarRh23TabBarOriginalHit;
static IMP AxsLiquidifyTabBarRh23TabBarLayoutHook, AxsLiquidifyTabBarRh23TabBarHookedPoint, AxsLiquidifyTabBarRh23TabBarHookedHit;
static Method AxsLiquidifyTabBarRh23TabBarLayoutMethod, AxsLiquidifyTabBarRh23TabBarPointMethod, AxsLiquidifyTabBarRh23TabBarHitMethod;
static NSHashTable<UITabBar *> *AxsLiquidifyTabBarRh23TabBarHosts;
static id AxsLiquidifyTabBarRh23TabBarPreferenceObserver;
static BOOL AxsLiquidifyTabBarRh23TabBarInstalled;

static BOOL AxsLiquidifyTabBarRh23TabBarExcluded(void) {
    NSString *identifier=NSBundle.mainBundle.bundleIdentifier;
    for (NSString *name in @[@"com.tencent.xin",@"com.xingin.discover"])
        if ([identifier isEqualToString:name] || [identifier hasPrefix:[name stringByAppendingString:@"."]]) return YES;
    return NO;
}
static AxsLiquidifyTabBarRh23TabBarHostState *AxsLiquidifyTabBarRh23TabBarState(UITabBar *bar,BOOL create) {
    AxsLiquidifyTabBarRh23TabBarHostState *state=objc_getAssociatedObject(bar,&AxsLiquidifyTabBarRh23TabBarStateKey);
    if (!state && create) {
        state=[AxsLiquidifyTabBarRh23TabBarHostState new];
        objc_setAssociatedObject(bar,&AxsLiquidifyTabBarRh23TabBarStateKey,state,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [AxsLiquidifyTabBarRh23TabBarHosts addObject:bar];
    }
    return state;
}
static UITabBarController *AxsLiquidifyTabBarRh23TabBarOwner(UITabBar *bar) {
    for (UIResponder *cursor=bar.nextResponder;cursor;cursor=cursor.nextResponder)
        if ([cursor isKindOfClass:UITabBarController.class] && ((UITabBarController *)cursor).tabBar==bar) return (id)cursor;
    return nil;
}
UITabBarController *AxsLiquidifyTabBarRh23TabBarControllerForBar(UITabBar *bar) { return AxsLiquidifyTabBarRh23TabBarOwner(bar); }
UIView *AxsLiquidifyTabBarRh23TabBarPortForBar(UITabBar *bar) { return AxsLiquidifyTabBarRh23TabBarState(bar,NO).port; }
static void AxsLiquidifyTabBarRh23TabBarRestoreChildren(AxsLiquidifyTabBarRh23TabBarHostState *state) {
    for (AxsLiquidifyTabBarRh23TabBarChildJournal *entry in state.children)
        if (entry.view.hidden) entry.view.hidden=entry.originalHidden;
    [state.children removeAllObjects];
}
static void AxsLiquidifyTabBarRh23TabBarRestore(UITabBar *bar,AxsLiquidifyTabBarRh23TabBarHostState *state,BOOL remove,BOOL restoreColor) {
    if (!state) return;
    state.port.hidden=YES;
    AxsLiquidifyTabBarRh23TabBarResetTracking(bar);
    AxsLiquidifyTabBarRh23TabBarRestoreChildren(state);
    if (restoreColor && state.savedBackground && bar &&
        (bar.backgroundColor==state.writtenColor || [bar.backgroundColor isEqual:state.writtenColor]))
        bar.backgroundColor=state.savedColor;
    state.savedBackground=NO; state.savedColor=nil; state.writtenColor=nil;
    if (remove) { [state.port removeFromSuperview]; state.port=nil; }
}
static BOOL AxsLiquidifyTabBarRh23TabBarEligible(UITabBar *bar,UITabBarController *owner) {
    if (!bar || !owner || AxsLiquidifyTabBarRh23TabBarExcluded()) return NO;
    Class actual=object_getClass(bar);
    if (class_getMethodImplementation(actual,@selector(pointInside:withEvent:))!=AxsLiquidifyTabBarRh23TabBarHookedPoint ||
        class_getMethodImplementation(actual,@selector(hitTest:withEvent:))!=AxsLiquidifyTabBarRh23TabBarHookedHit) return NO;
    NSArray<UITabBarItem *> *items=bar.items?:@[]; NSArray<UIViewController *> *controllers=owner.viewControllers?:@[];
    if (items.count<2 || items.count>5 || controllers.count!=items.count) return NO;
    Class button=NSClassFromString(@"UITabBarButton"),background=NSClassFromString(@"_UIBarBackground");
    if (!button || !background) return NO;
    NSUInteger count=0; BOOL hasBackground=NO;
    for (UIView *child in bar.subviews) {
        if ([child isKindOfClass:AxsLiquidifyTabBarRh23TabBarView.class]) continue;
        if (object_getClass(child)==button) { count++; continue; }
        if ([child isKindOfClass:background]) { hasBackground=YES; continue; }
        return NO;
    }
    if (count!=items.count || !hasBackground) return NO;
    for (NSUInteger i=0;i<items.count;i++) if (controllers[i].tabBarItem!=items[i]) return NO;
    return YES;
}
static AxsLiquidifyTabBarRh23TabBarChildJournal *AxsLiquidifyTabBarRh23TabBarJournal(AxsLiquidifyTabBarRh23TabBarHostState *state,UIView *view) {
    for (AxsLiquidifyTabBarRh23TabBarChildJournal *entry in state.children) if (entry.view==view) return entry;
    AxsLiquidifyTabBarRh23TabBarChildJournal *entry=[AxsLiquidifyTabBarRh23TabBarChildJournal new];
    entry.view=view; entry.originalHidden=view.hidden; [state.children addObject:entry]; return entry;
}
static void AxsLiquidifyTabBarRh23TabBarReconcileOne(UITabBar *bar) {
    if (!bar || !NSThread.isMainThread || !AxsLiquidifyTabBarRh23TabBarInstalled) return;
    AxsLiquidifyTabBarRh23TabBarHostState *state=AxsLiquidifyTabBarRh23TabBarState(bar,YES);
    if (state.reconciling) return;
    state.reconciling=YES;
    @try {
        UITabBarController *owner=AxsLiquidifyTabBarRh23TabBarOwner(bar);
        if (!AxsLiquidifyTabBarUIKitFeatureEnabled(@"tabBarEnabled") || !owner ||
            !AxsLiquidifyTabBarRh23TabBarEligible(bar,owner)) {
            AxsLiquidifyTabBarRh23TabBarRestore(bar,state,YES,YES); return;
        }
        AxsLiquidifyTabBarRh23TabBarView *port=state.port;
        if (!port) {
            for (UIView *child in bar.subviews) if ([child isKindOfClass:AxsLiquidifyTabBarRh23TabBarView.class]) return;
            port=[[AxsLiquidifyTabBarRh23TabBarView alloc] initWithFrame:bar.bounds]; state.port=port;
        }
        [port AxsLiquidifyTabBarRh23TabBarSetController:owner];
        port.frame=bar.bounds;
        NSArray<UIView *> *controls=AxsLiquidifyTabBarRh23TabBarCreateContentControls(owner);
        AxsLiquidifyTabBarRh23TabBarUpdateContentControls(controls,owner);
        [port AxsLiquidifyTabBarRh23TabBarSetContentControls:controls];
        [port AxsLiquidifyTabBarRh23TabBarSynchronize];
        NSError *error=[port AxsLiquidifyTabBarRh23TabBarRenderError];
        if (error) { NSLog(@"[RH23 TabBar] Native renderer not ready; retaining native tab bar: %@",error); AxsLiquidifyTabBarRh23TabBarRestore(bar,state,YES,YES); return; }

        // The real two-surface CA/backdrop/mesh readiness check occurs before
        // any native content, background color, or hit testing is changed.
        if (!state.savedBackground) { state.savedColor=bar.backgroundColor; state.writtenColor=UIColor.clearColor; state.savedBackground=YES; }
        bar.backgroundColor=state.writtenColor;
        if (port.superview!=bar) [bar insertSubview:port atIndex:0];
        port.frame=bar.bounds; port.hidden=NO;
        Class button=NSClassFromString(@"UITabBarButton"),background=NSClassFromString(@"_UIBarBackground");
        for (UIView *child in bar.subviews) if ((button && [child isKindOfClass:button]) || (background && [child isKindOfClass:background])) {
            AxsLiquidifyTabBarRh23TabBarJournal(state,child);
            child.hidden=YES;
        }
        [port AxsLiquidifyTabBarRh23TabBarSynchronize];
        error=[port AxsLiquidifyTabBarRh23TabBarRenderError];
        if (error) { NSLog(@"[RH23 TabBar] Post-attach native readiness failed: %@",error); AxsLiquidifyTabBarRh23TabBarRestore(bar,state,YES,YES); return; }
        [port layoutIfNeeded];
    } @catch (NSException *exception) {
        NSLog(@"[RH23 TabBar] Reconcile exception; restoring native tab bar: %@",exception.reason);
        AxsLiquidifyTabBarRh23TabBarRestore(bar,state,YES,YES);
    } @finally { state.reconciling=NO; }
}
void AxsLiquidifyTabBarRh23TabBarReconcile(UITabBar *bar) {
    NSCAssert(NSThread.isMainThread,@"TabBar reconciliation requires main thread");
    if (bar) { AxsLiquidifyTabBarRh23TabBarReconcileOne(bar); return; }
    for (UITabBar *host in AxsLiquidifyTabBarRh23TabBarHosts.allObjects) AxsLiquidifyTabBarRh23TabBarReconcileOne(host);
}
void AxsLiquidifyTabBarRh23TabBarInstall(void) {
    NSCAssert(NSThread.isMainThread,@"TabBar hooks require main thread");
    if (AxsLiquidifyTabBarRh23TabBarInstalled || AxsLiquidifyTabBarRh23TabBarExcluded()) return;
    AxsLiquidifyTabBarUIKitStartPreferences();
    Class cls=UITabBar.class;
    SEL layout=@selector(layoutSubviews),point=@selector(pointInside:withEvent:),hit=@selector(hitTest:withEvent:);
    Method lm=class_getInstanceMethod(cls,layout),pm=class_getInstanceMethod(cls,point),hm=class_getInstanceMethod(cls,hit);
    if (!lm || !pm || !hm) return;
    AxsLiquidifyTabBarRh23TabBarOriginalLayout=method_getImplementation(lm);
    AxsLiquidifyTabBarRh23TabBarOriginalPoint=method_getImplementation(pm);
    AxsLiquidifyTabBarRh23TabBarOriginalHit=method_getImplementation(hm);
    AxsLiquidifyTabBarRh23TabBarHosts=[NSHashTable weakObjectsHashTable];
    IMP layoutHook=imp_implementationWithBlock(^(UITabBar *bar) {
        ((void(*)(id,SEL))AxsLiquidifyTabBarRh23TabBarOriginalLayout)(bar,layout);
        AxsLiquidifyTabBarRh23TabBarReconcileOne(bar);
    });
    AxsLiquidifyTabBarRh23TabBarHookedPoint=imp_implementationWithBlock(^BOOL(UITabBar *bar,CGPoint p,UIEvent *event) {
        AxsLiquidifyTabBarRh23TabBarView *port=AxsLiquidifyTabBarRh23TabBarState(bar,NO).port;
        if (port && !port.hidden && [port pointInside:[bar convertPoint:p toView:port] withEvent:event]) return YES;
        return ((BOOL(*)(id,SEL,CGPoint,id))AxsLiquidifyTabBarRh23TabBarOriginalPoint)(bar,point,p,event);
    });
    AxsLiquidifyTabBarRh23TabBarHookedHit=imp_implementationWithBlock(^UIView *(UITabBar *bar,CGPoint p,UIEvent *event) {
        UIView *prior=((id(*)(id,SEL,CGPoint,id))AxsLiquidifyTabBarRh23TabBarOriginalHit)(bar,hit,p,event);
        AxsLiquidifyTabBarRh23TabBarView *port=AxsLiquidifyTabBarRh23TabBarState(bar,NO).port;
        if (!port || (prior && prior!=bar && ![prior isDescendantOfView:port]) || port.hidden || bar.hidden ||
            bar.alpha<0.01 || !bar.userInteractionEnabled) return prior;
        UIView *result=[port hitTest:[bar convertPoint:p toView:port] withEvent:event];
        return result && result!=port ? result : prior;
    });
    if (!layoutHook || !AxsLiquidifyTabBarRh23TabBarHookedPoint || !AxsLiquidifyTabBarRh23TabBarHookedHit) return;
    if (!class_addMethod(cls,layout,layoutHook,method_getTypeEncoding(lm))) {
        AxsLiquidifyTabBarRh23TabBarLayoutMethod=class_getInstanceMethod(cls,layout);
        AxsLiquidifyTabBarRh23TabBarOriginalLayout=method_setImplementation(AxsLiquidifyTabBarRh23TabBarLayoutMethod,layoutHook);
    } else AxsLiquidifyTabBarRh23TabBarLayoutMethod=class_getInstanceMethod(cls,layout);
    if (!class_addMethod(cls,point,AxsLiquidifyTabBarRh23TabBarHookedPoint,method_getTypeEncoding(pm))) {
        AxsLiquidifyTabBarRh23TabBarPointMethod=class_getInstanceMethod(cls,point);
        AxsLiquidifyTabBarRh23TabBarOriginalPoint=method_setImplementation(AxsLiquidifyTabBarRh23TabBarPointMethod,AxsLiquidifyTabBarRh23TabBarHookedPoint);
    } else AxsLiquidifyTabBarRh23TabBarPointMethod=class_getInstanceMethod(cls,point);
    if (!class_addMethod(cls,hit,AxsLiquidifyTabBarRh23TabBarHookedHit,method_getTypeEncoding(hm))) {
        AxsLiquidifyTabBarRh23TabBarHitMethod=class_getInstanceMethod(cls,hit);
        AxsLiquidifyTabBarRh23TabBarOriginalHit=method_setImplementation(AxsLiquidifyTabBarRh23TabBarHitMethod,AxsLiquidifyTabBarRh23TabBarHookedHit);
    } else AxsLiquidifyTabBarRh23TabBarHitMethod=class_getInstanceMethod(cls,hit);
    AxsLiquidifyTabBarRh23TabBarLayoutHook=layoutHook;
    AxsLiquidifyTabBarRh23TabBarInstalled=YES;
    AxsLiquidifyTabBarRh23TabBarPreferenceObserver=[NSNotificationCenter.defaultCenter addObserverForName:AxsLiquidifyTabBarUIKitPreferencesDidChangeNotification object:nil queue:NSOperationQueue.mainQueue usingBlock:^(__unused NSNotification *note) {
        for (UITabBar *bar in AxsLiquidifyTabBarRh23TabBarHosts.allObjects) { AxsLiquidifyTabBarRh23TabBarReconcileOne(bar); [bar setNeedsLayout]; }
    }];
}
void AxsLiquidifyTabBarRh23TabBarUninstall(void) {
    NSCAssert(NSThread.isMainThread,@"TabBar uninstall requires main thread");
    AxsLiquidifyTabBarRh23TabBarInstalled=NO;
    if (AxsLiquidifyTabBarRh23TabBarPreferenceObserver) { [NSNotificationCenter.defaultCenter removeObserver:AxsLiquidifyTabBarRh23TabBarPreferenceObserver]; AxsLiquidifyTabBarRh23TabBarPreferenceObserver=nil; }
    for (UITabBar *bar in AxsLiquidifyTabBarRh23TabBarHosts.allObjects) {
        AxsLiquidifyTabBarRh23TabBarRestore(bar,AxsLiquidifyTabBarRh23TabBarState(bar,NO),YES,YES);
        objc_setAssociatedObject(bar,&AxsLiquidifyTabBarRh23TabBarStateKey,nil,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
#define RH23_RESTORE(method, hook, original) do { if ((method) && method_getImplementation(method)==(hook)) { method_setImplementation((method),(original)); imp_removeBlock((hook)); } } while (0)
    RH23_RESTORE(AxsLiquidifyTabBarRh23TabBarLayoutMethod,AxsLiquidifyTabBarRh23TabBarLayoutHook,AxsLiquidifyTabBarRh23TabBarOriginalLayout);
    RH23_RESTORE(AxsLiquidifyTabBarRh23TabBarPointMethod,AxsLiquidifyTabBarRh23TabBarHookedPoint,AxsLiquidifyTabBarRh23TabBarOriginalPoint);
    RH23_RESTORE(AxsLiquidifyTabBarRh23TabBarHitMethod,AxsLiquidifyTabBarRh23TabBarHookedHit,AxsLiquidifyTabBarRh23TabBarOriginalHit);
#undef RH23_RESTORE
    AxsLiquidifyTabBarRh23TabBarHosts=nil;
    AxsLiquidifyTabBarRh23TabBarLayoutMethod=NULL; AxsLiquidifyTabBarRh23TabBarPointMethod=NULL; AxsLiquidifyTabBarRh23TabBarHitMethod=NULL;
    AxsLiquidifyTabBarRh23TabBarLayoutHook=NULL; AxsLiquidifyTabBarRh23TabBarHookedPoint=NULL; AxsLiquidifyTabBarRh23TabBarHookedHit=NULL;
    AxsLiquidifyTabBarRh23TabBarOriginalLayout=NULL; AxsLiquidifyTabBarRh23TabBarOriginalPoint=NULL; AxsLiquidifyTabBarRh23TabBarOriginalHit=NULL;
}
void AxsLiquidifyTabBarRh15TabBarInstall(void) { AxsLiquidifyTabBarRh23TabBarInstall(); }
void AxsLiquidifyTabBarRh15TabBarUninstall(void) { AxsLiquidifyTabBarRh23TabBarUninstall(); }
void AxsLiquidifyTabBarRh15TabBarReconcile(UITabBar *bar) { AxsLiquidifyTabBarRh23TabBarReconcile(bar); }
NSDictionary<NSString *,id> *AxsLiquidifyTabBarRh15TabBarStatus(void) {
    NSUInteger active=0,ready=0; NSArray<UITabBar *> *hosts=AxsLiquidifyTabBarRh23TabBarHosts.allObjects ?: @[];
    for (UITabBar *bar in hosts) { AxsLiquidifyTabBarRh23TabBarHostState *state=AxsLiquidifyTabBarRh23TabBarState(bar,NO);
        if (state.port.superview==bar && !state.port.hidden) active++;
        if (state.port && ![state.port AxsLiquidifyTabBarRh23TabBarRenderError]) ready++;
    }
    return @{@"installed":@(AxsLiquidifyTabBarRh23TabBarInstalled),@"featureEnabled":@(AxsLiquidifyTabBarUIKitFeatureEnabled(@"tabBarEnabled")),@"trackedTabBars":@(hosts.count),@"activeTabBars":@(active),@"readyTabBars":@(ready)};
}
