// Offline instruction recovery. ARC; no hooks, constructor, selector stub or fallback.
#import "AxsLiquidifyTabBarUIKitNativeView.h"
#import "AxsLiquidifyTabBarUIKitNativeInternal.h"
#import "AxsLiquidifyTabBarUIKitNativeBackend.h"
#include <math.h>
#include <string.h>
#import <objc/runtime.h>
#if !__has_feature(objc_arc)
#error View implementation requires ARC
#endif
#include "AxsLiquidifyTabBarUIKitNativeAssets.h"

char AxsLiquidifyTabBarUIKitNativeAnimationTokenMapKey;
static NSCache *AxsLiquidifyTabBarUIKitNative_MeshCache;
static id AxsLiquidifyTabBarUIKitNative_LightLUT;
static id AxsLiquidifyTabBarUIKitNative_DarkLUT;
static dispatch_once_t AxsLiquidifyTabBarUIKitNative_LUTOnce;
static UIImage *AxsLiquidifyTabBarUIKitNative_EdgeAttenuationImage;
static UIImage *AxsLiquidifyTabBarUIKitNative_EdgeAdditionImage;
static UIImage *AxsLiquidifyTabBarUIKitNative_EdgeDarkeningImage;
static dispatch_once_t AxsLiquidifyTabBarUIKitNative_AssetsOnce;

// 0x13718, fmaxnm + fcsel clamp, followed by the original platform test.
static double AxsLiquidifyTabBarUIKitNative_GlassBlur(NSInteger style, NSInteger scope, NSDictionary *configuration) {
    double r = AxsLiquidifyTabBarUIKitNativeDefaultNumber(configuration,@"blurRadius",
                                    (NSUInteger)(scope-1) < 2 ? 0.0 : 2.0);
    r = fmax(r,0.0); if (r > 10.0) r = 10.0;
    if (style == 1 && !AxsLiquidifyTabBarUIKitNativeIsOperatingSystemAtLeast(2,17,0,0)) r *= 3.0;
    return r;
}
// 0x13de4: exceptions return NO; nil receiver/empty key are not success.
static BOOL AxsLiquidifyTabBarUIKitNative_GlassSet(id receiver, NSString *key, id value) {
    if (!receiver || !key.length) return NO;
    @try { [receiver setValue:value forKey:key]; return YES; }
    @catch (NSException *exception) { (void)exception; return NO; }
}
// 0x137c0: key PATH, with a distinct catch boundary.
static void AxsLiquidifyTabBarUIKitNative_GlassSetBlur(id layer, NSNumber *radius) {
    if (!layer || ![@"filters.gaussianBlur.inputRadius" length]) return;
    @try { [layer setValue:radius forKeyPath:@"filters.gaussianBlur.inputRadius"]; }
    @catch (NSException *exception) { (void)exception; }
}
// 0x16db8: NSInvocation, not an unchecked objc_msgSend to CAFilter.
static id AxsLiquidifyTabBarUIKitNative_GlassFilter(NSString *name) {
    Class cls=NSClassFromString(@"CAFilter");
    SEL sel=NSSelectorFromString(@"filterWithName:");
    if (!cls || !sel || ![cls respondsToSelector:sel]) return nil;
    NSMethodSignature *sig=[cls methodSignatureForSelector:sel];
    if (!sig) return nil;
    NSInvocation *inv=[NSInvocation invocationWithMethodSignature:sig];
    inv.target=cls; inv.selector=sel;
    if (sig.numberOfArguments!=3 || sig.methodReturnLength!=sizeof(id)) return nil;
    @try { [inv setArgument:&name atIndex:2]; [inv invoke]; }
    @catch (NSException *exception) { (void)exception; return nil; }
    __unsafe_unretained id value=nil;
    [inv getReturnValue:&value];
    return value;
}

// 0x5e1e0 / block invoke 0x16f00: dispatch_once decodes the three exact
// embedded PNG byte ranges at original VAs 0x697b0, 0x6a8c0, and 0x6c4cb.
static __attribute__((used)) void AxsLiquidifyTabBarUIKitNative_GlassPrepareNativeRefractionAssets(void) {
    dispatch_once(&AxsLiquidifyTabBarUIKitNative_AssetsOnce, ^{
        {
            NSData *data0=[NSData dataWithBytes:AxsLiquidifyTabBarUIKitNative_GlassNativeRefractionPNG0
                                          length:sizeof(AxsLiquidifyTabBarUIKitNative_GlassNativeRefractionPNG0)];
            AxsLiquidifyTabBarUIKitNative_EdgeAttenuationImage=[UIImage imageWithData:data0 scale:3.0];
        }
        {
            NSData *data1=[NSData dataWithBytes:AxsLiquidifyTabBarUIKitNative_GlassNativeRefractionPNG1
                                          length:sizeof(AxsLiquidifyTabBarUIKitNative_GlassNativeRefractionPNG1)];
            AxsLiquidifyTabBarUIKitNative_EdgeAdditionImage=[UIImage imageWithData:data1 scale:3.0];
        }
        {
            NSData *data2=[NSData dataWithBytes:AxsLiquidifyTabBarUIKitNative_GlassNativeRefractionPNG2
                                          length:sizeof(AxsLiquidifyTabBarUIKitNative_GlassNativeRefractionPNG2)];
            AxsLiquidifyTabBarUIKitNative_EdgeDarkeningImage=[UIImage imageWithData:data2 scale:3.0];
        }
    });
}

// 0x13238: missing class returns nil without entering the allocation call.
static CALayer *AxsLiquidifyTabBarUIKitNative_GlassNativeBackdrop(void) {
    Class cls=NSClassFromString(@"CABackdropLayer");
    @try { return cls ? [[cls alloc] init] : nil; }
    @catch (NSException *exception) { (void)exception; return nil; }
}

// Complete 0x16640..0x167c0 block, including nil-image cleanup branches.
static UIImage *AxsLiquidifyTabBarUIKitNative_GlassNativeOuterMask(CGSize size,double radius,double scale) {
    NSUInteger width=AxsLiquidifyTabBarUIKitNative_GlassNativeCeilUnsigned(size.width*scale);
    NSUInteger height=AxsLiquidifyTabBarUIKitNative_GlassNativeCeilUnsigned(size.height*scale);
    if (width<=1) width=1;
    if (height<=1) height=1;
    uint32_t *pixels=calloc(width*height,4);
    if (!pixels) return nil;
    for (NSUInteger y=0;y<height;y++) for (NSUInteger x=0;x<width;x++) {
        double distance=AxsLiquidifyTabBarUIKitNative_GlassNativeRoundedRectDistance(
            ((double)x+0.5)/scale,((double)y+0.5)/scale,
            size.width,size.height,radius);
        double alpha=0.0;
        if (distance<=0.0) alpha=(fmax(distance+1.0,0.0)*0.6)*255.0;
        // FRINTX followed by FCVTZS; replicate the low byte into RGBA.
        uint32_t byte=(uint32_t)(int64_t)rint(alpha)&255;
        pixels[y*width+x]=byte*0x01010101u;
    }
    CGColorSpaceRef space=CGColorSpaceCreateDeviceRGB();
    CGContextRef context=CGBitmapContextCreate(pixels,width,height,8,width*4,
        space,(CGBitmapInfo)0x4001);
    UIImage *image=nil;
    if (context) {
        CGImageRef cg=CGBitmapContextCreateImage(context);
        if (cg) {
            image=[UIImage imageWithCGImage:cg scale:scale orientation:0];
            CGImageRelease(cg);
        }
        CGContextRelease(context);
    }
    CGColorSpaceRelease(space);
    free(pixels);
    return image;
}

// 0x133a8: nil != transparent, and the four-decimal quantization is intentional.
static NSString *AxsLiquidifyTabBarUIKitNative_GlassColorSignature(UIColor *color) {
    if (!color) return @"nil";
    CGFloat r=0,g=0,b=0,a=0,w=0;
    if (![color getRed:&r green:&g blue:&b alpha:&a] && [color getWhite:&w alpha:&a])
        r=g=b=w;
    return [NSString stringWithFormat:@"%.4f:%.4f:%.4f:%.4f",r,g,b,a];
}
// 0x13f6c + block 0x1b9d0. The ellipse uses DIAMETER, not radius.
static UIImage *AxsLiquidifyTabBarUIKitNative_GlassFillImage(double diameter, UIColor *color) {
    double side=fmax(diameter+0.0,2.0);
    UIGraphicsImageRenderer *renderer=[[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(side,side)];
    UIImage *image=[renderer imageWithActions:^(UIGraphicsImageRendererContext *context) {
        CGContextRef cg=context.CGContext;
        CGContextClearRect(cg,CGRectMake(0,0,side,side));
        CGContextSetBlendMode(cg,kCGBlendModeCopy);
        CGContextSetFillColorWithColor(cg,color.CGColor);
        CGContextFillEllipseInRect(cg,CGRectMake(0,0,diameter,diameter));
        CGContextSetBlendMode(cg,kCGBlendModeNormal);
    }];
    double half=side*0.5;
    return [image resizableImageWithCapInsets:UIEdgeInsetsMake(half,half,half,half)];
}
// ARM b.hi after fcmp includes unordered. Do not silently substitute ordinary >.
static BOOL AxsLiquidifyTabBarUIKitNative_GlassDimension(double v) { return !(v <= 1.0); }
// 0x13a04: cache and preference policy; the geometry backend remains an explicit dependency.
static id AxsLiquidifyTabBarUIKitNative_GlassMesh(CGSize size,double radius,NSInteger scope,NSNumber *strengthOverride,NSNumber *heightOverride,NSDictionary *configuration) {
    if (!AxsLiquidifyTabBarUIKitNative_GlassDimension(size.width) || !AxsLiquidifyTabBarUIKitNative_GlassDimension(size.height)) return nil;
    double strength=strengthOverride ? strengthOverride.doubleValue :
        AxsLiquidifyTabBarUIKitNativeDefaultNumber(configuration,@"refractionStrength",
                               scope==1 ? 50.0 : scope==2 ? radius : 20.0);
    double edge;
    if (heightOverride) edge=heightOverride.doubleValue;
    else {
        edge=AxsLiquidifyTabBarUIKitNativeDefaultNumber(configuration,@"refractionEdgeDistance",
                                  scope==2 ? radius*0.5 : scope==1 ? 38.0 : 12.0);
        if (scope!=2) { edge=fmax(edge,1.0); if (edge>64.0) edge=64.0; }
    }
    double outer=AxsLiquidifyTabBarUIKitNativeDefaultNumber(configuration,@"refractionOuterEdgeDistance",scope==1?2.5:2.0);
    outer=fmax(outer,0.0); if (outer>16.0) outer=16.0;
    double res=AxsLiquidifyTabBarUIKitNativeDefaultNumber(configuration,@"meshCornerResolution",12.0);
    res=fmax(res,4.0); if (res>14.0) res=14.0;
    NSInteger resolution=(NSInteger)round(res); // fcvtas, ties away from zero
    if (![NSThread isMainThread])
        return AxsLiquidifyTabBarUIKitNativeCreateMesh(size.width,size.height,radius,strength,edge,outer,resolution,scope==2);
    if (!AxsLiquidifyTabBarUIKitNative_MeshCache) {
        AxsLiquidifyTabBarUIKitNative_MeshCache=[NSCache new]; AxsLiquidifyTabBarUIKitNative_MeshCache.countLimit=128;
    }
    NSString *key=[[NSString stringWithFormat:@"%.1fx%.1f@%.1f#%.3f/%.3f/%.3f/%ld",
        round(size.width+size.width)*0.5,round(size.height+size.height)*0.5,
        round(radius+radius)*0.5,strength,edge,outer,(long)resolution]
        stringByAppendingFormat:@"/native:%d",scope==2];
    id mesh=[AxsLiquidifyTabBarUIKitNative_MeshCache objectForKey:key];
    if (!mesh) {
        mesh=AxsLiquidifyTabBarUIKitNativeCreateMesh(size.width,size.height,radius,strength,edge,outer,resolution,scope==2);
        if (mesh) [AxsLiquidifyTabBarUIKitNative_MeshCache setObject:mesh forKey:key];
    }
    return mesh;
}

// 0x1ba6c, called by once thunk 0x5e208: original 32^3 LUTs.
static void AxsLiquidifyTabBarUIKitNative_GlassPrepareLUT(void) {
    dispatch_once(&AxsLiquidifyTabBarUIKitNative_LUTOnce, ^{
        for (NSUInteger variant=0;variant<2;variant++) {
            NSMutableArray *values=[NSMutableArray arrayWithCapacity:0x20000];
            for (NSUInteger b=0;b<32;b++) for (NSUInteger g=0;g<32;g++) for (NSUInteger r=0;r<32;r++) {
                double rgb[3]={(double)r/31.0,(double)g/31.0,(double)b/31.0};
                double luminance=fma(rgb[2],0.0722,fma(rgb[0],0.2126,rgb[1]*0.7152));
                double attenuation=fma(-luminance,variant ? 0.4 : 0.06,1.0);
                if (attenuation>1.0) attenuation=1.0;
                attenuation=fmax(attenuation,0.0);
                double saturation=fma(1.0-attenuation,0.3,1.0);
                for (NSUInteger c=0;c<3;c++)
                    [values addObject:@(attenuation*fma(rgb[c]-luminance,saturation,luminance))];
                [values addObject:@1.0];
            }
            id filter=AxsLiquidifyTabBarUIKitNative_GlassFilter(@"lut"); AxsLiquidifyTabBarUIKitNative_GlassSet(filter,@"inputValues",values);
            if (variant==0) AxsLiquidifyTabBarUIKitNative_LightLUT=filter;
            else AxsLiquidifyTabBarUIKitNative_DarkLUT=filter;
        }
    });
}


static BOOL AxsLiquidifyTabBarUIKitNativeAttachedMeshMatches(id attached,id expected) {
    if (!attached || !expected) return NO;
    Class cls=NSClassFromString(@"CAMeshTransform") ?: NSClassFromString(@"CAMutableMeshTransform");
    if (!cls || ![attached isKindOfClass:cls]) return NO;
    if (attached==expected || [attached isEqual:expected]) return YES;
    // Some OS releases copy mesh values; accept a structurally matching copy.
    @try {
        NSNumber *av=[attached valueForKey:@"vertexCount"],*ev=[expected valueForKey:@"vertexCount"];
        NSNumber *af=[attached valueForKey:@"faceCount"],*ef=[expected valueForKey:@"faceCount"];
        return [av isKindOfClass:NSNumber.class] && [ev isKindOfClass:NSNumber.class] &&
            [af isKindOfClass:NSNumber.class] && [ef isKindOfClass:NSNumber.class] &&
            av.unsignedLongLongValue>0 && af.unsignedLongLongValue>0 && [av isEqual:ev] && [af isEqual:ef];
    } @catch (NSException *exception) { (void)exception; return NO; }
}

static BOOL AxsLiquidifyTabBarUIKitNativeFilterStructure(CALayer *layer,BOOL needsMatrix,double expectedRadius) {
    @try {
        id objects=[layer valueForKey:@"filters"];
        if (![objects isKindOfClass:NSArray.class]) return NO;
        BOOL blur=NO,matrix=NO;
        for (id filter in objects) {
            if (![filter isKindOfClass:NSClassFromString(@"CAFilter")]) return NO;
            NSString *name=[filter valueForKey:@"name"];
            if ([name isEqualToString:@"gaussianBlur"]) {
                id radius=[filter valueForKey:@"inputRadius"];
                blur=[radius respondsToSelector:@selector(doubleValue)] && isfinite([radius doubleValue]) &&
                    fabs([radius doubleValue]-expectedRadius)<0.0001;
            } else if ([name isEqualToString:@"colorMatrix"]) {
                id value=[filter valueForKey:@"inputColorMatrix"];
                matrix=[value isKindOfClass:NSValue.class] &&
                    strcmp([value objCType],"{CAColorMatrix=ffffffffffffffffffff}")==0;
            }
        }
        return blur && (!needsMatrix || matrix);
    } @catch (NSException *exception) { (void)exception; return NO; }
}

@implementation AxsLiquidifyTabBarUIKitNativeView
+ (nullable instancetype)axs_liquidifyTabBarCreateWithFrame:(CGRect)frame {
    if (![NSThread isMainThread]) return nil;
    @try { return [[self alloc] initWithFrame:frame]; }
    @catch (NSException *exception) { (void)exception; return nil; }
}
@synthesize AxsLiquidifyTabBarUIKitNative_contentView=_AxsLiquidifyTabBarUIKitNative_contentView, AxsLiquidifyTabBarUIKitNative_manualBackdropView=_AxsLiquidifyTabBarUIKitNative_manualBackdropView;
@synthesize AxsLiquidifyTabBarUIKitNative_backdropLayer=_AxsLiquidifyTabBarUIKitNative_backdropLayer, AxsLiquidifyTabBarUIKitNative_shadowView=_AxsLiquidifyTabBarUIKitNative_shadowView, AxsLiquidifyTabBarUIKitNative_foregroundView=_AxsLiquidifyTabBarUIKitNative_foregroundView;
@synthesize AxsLiquidifyTabBarUIKitNative_directionalBorderLayer=_AxsLiquidifyTabBarUIKitNative_directionalBorderLayer, AxsLiquidifyTabBarUIKitNative_directionalBorderMaskLayer=_AxsLiquidifyTabBarUIKitNative_directionalBorderMaskLayer;
@synthesize AxsLiquidifyTabBarUIKitNative_cachedShellPrepared=_AxsLiquidifyTabBarUIKitNative_cachedShellPrepared, AxsLiquidifyTabBarUIKitNative_cachedCornerRadius=_AxsLiquidifyTabBarUIKitNative_cachedCornerRadius, AxsLiquidifyTabBarUIKitNative_cachedIsDark=_AxsLiquidifyTabBarUIKitNative_cachedIsDark;
@synthesize AxsLiquidifyTabBarUIKitNative_cachedStyle=_AxsLiquidifyTabBarUIKitNative_cachedStyle, AxsLiquidifyTabBarUIKitNative_cachedUsesManualBackdrop=_AxsLiquidifyTabBarUIKitNative_cachedUsesManualBackdrop;
@synthesize AxsLiquidifyTabBarUIKitNative_cachedMeshEnabled=_AxsLiquidifyTabBarUIKitNative_cachedMeshEnabled, AxsLiquidifyTabBarUIKitNative_cachedMeshSize=_AxsLiquidifyTabBarUIKitNative_cachedMeshSize;
@synthesize AxsLiquidifyTabBarUIKitNative_cachedMeshCornerRadius=_AxsLiquidifyTabBarUIKitNative_cachedMeshCornerRadius, AxsLiquidifyTabBarUIKitNative_cachedMeshUsesManualBackdrop=_AxsLiquidifyTabBarUIKitNative_cachedMeshUsesManualBackdrop;
@synthesize AxsLiquidifyTabBarUIKitNative_cachedMeshTransform=_AxsLiquidifyTabBarUIKitNative_cachedMeshTransform;
@synthesize AxsLiquidifyTabBarUIKitNative_outerRefractionBackdrop=_AxsLiquidifyTabBarUIKitNative_outerRefractionBackdrop, AxsLiquidifyTabBarUIKitNative_outerRefractionMask=_AxsLiquidifyTabBarUIKitNative_outerRefractionMask;
@synthesize AxsLiquidifyTabBarUIKitNative_nativeOuterContainer=_AxsLiquidifyTabBarUIKitNative_nativeOuterContainer, AxsLiquidifyTabBarUIKitNative_nativeRingShadow=_AxsLiquidifyTabBarUIKitNative_nativeRingShadow;
@synthesize AxsLiquidifyTabBarUIKitNative_nativeRingShadowClip=_AxsLiquidifyTabBarUIKitNative_nativeRingShadowClip, AxsLiquidifyTabBarUIKitNative_nativeAmbientShadow=_AxsLiquidifyTabBarUIKitNative_nativeAmbientShadow;
@synthesize AxsLiquidifyTabBarUIKitNative_nativeAmbientShadowClip=_AxsLiquidifyTabBarUIKitNative_nativeAmbientShadowClip, AxsLiquidifyTabBarUIKitNative_nativeEdgeAttenuation=_AxsLiquidifyTabBarUIKitNative_nativeEdgeAttenuation;
@synthesize AxsLiquidifyTabBarUIKitNative_nativeEdgeAddition=_AxsLiquidifyTabBarUIKitNative_nativeEdgeAddition, AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkening=_AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkening;
@synthesize AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkMask=_AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkMask, AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkBackdrop=_AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkBackdrop;
@synthesize AxsLiquidifyTabBarUIKitNative_nativeEdgeAdditionImage=_AxsLiquidifyTabBarUIKitNative_nativeEdgeAdditionImage, AxsLiquidifyTabBarUIKitNative_nativeInnerMaterial=_AxsLiquidifyTabBarUIKitNative_nativeInnerMaterial;
@synthesize AxsLiquidifyTabBarUIKitNative_nativeSourceBackdrop=_AxsLiquidifyTabBarUIKitNative_nativeSourceBackdrop, AxsLiquidifyTabBarUIKitNative_nativeFillExtreme=_AxsLiquidifyTabBarUIKitNative_nativeFillExtreme, AxsLiquidifyTabBarUIKitNative_nativeFillNormal=_AxsLiquidifyTabBarUIKitNative_nativeFillNormal;
@synthesize AxsLiquidifyTabBarUIKitNative_outerRefractionSize=_AxsLiquidifyTabBarUIKitNative_outerRefractionSize, AxsLiquidifyTabBarUIKitNative_outerRefractionRadius=_AxsLiquidifyTabBarUIKitNative_outerRefractionRadius;
@synthesize AxsLiquidifyTabBarUIKitNative_outerRefractionScale=_AxsLiquidifyTabBarUIKitNative_outerRefractionScale, AxsLiquidifyTabBarUIKitNative_outerRefractionIsDark=_AxsLiquidifyTabBarUIKitNative_outerRefractionIsDark;
@synthesize AxsLiquidifyTabBarUIKitNative_cachedFillColorSignature=_AxsLiquidifyTabBarUIKitNative_cachedFillColorSignature, AxsLiquidifyTabBarUIKitNative_cachedShellEnabled=_AxsLiquidifyTabBarUIKitNative_cachedShellEnabled;
@synthesize AxsLiquidifyTabBarUIKitNative_loggedBackdropUnavailable=_AxsLiquidifyTabBarUIKitNative_loggedBackdropUnavailable, AxsLiquidifyTabBarUIKitNative_loggedMeshUnavailable=_AxsLiquidifyTabBarUIKitNative_loggedMeshUnavailable;
@synthesize AxsLiquidifyTabBarUIKitNative_loggedMeshApplyFailed=_AxsLiquidifyTabBarUIKitNative_loggedMeshApplyFailed, AxsLiquidifyTabBarUIKitNative_meshEnabled=_AxsLiquidifyTabBarUIKitNative_meshEnabled;
@synthesize AxsLiquidifyTabBarUIKitNative_usesLockScreenCoverPreferences=_AxsLiquidifyTabBarUIKitNative_usesLockScreenCoverPreferences, AxsLiquidifyTabBarUIKitNative_usesTabBarPreferences=_AxsLiquidifyTabBarUIKitNative_usesTabBarPreferences;
@synthesize glassFillColorOverride=_glassFillColorOverride, blurRadiusOverride=_blurRadiusOverride;
@synthesize refractionStrengthOverride=_refractionStrengthOverride, refractionHeightOverride=_refractionHeightOverride;
@synthesize backdropColorMatrixOverride=_backdropColorMatrixOverride, AxsLiquidifyTabBarUIKitNative_glassShellEnabled=_AxsLiquidifyTabBarUIKitNative_glassShellEnabled;
@synthesize AxsLiquidifyTabBarUIKitNative_directionalBorderEnabled=_AxsLiquidifyTabBarUIKitNative_directionalBorderEnabled;

// 0x12b94. Gate failure (including backdrop allocation failure) returns nil.
- (instancetype)initWithFrame:(CGRect)frame {
    if (![NSThread isMainThread] || !isfinite(frame.size.width) || !isfinite(frame.size.height) ||
        !isfinite(frame.origin.x) || !isfinite(frame.origin.y) || frame.size.width<0 || frame.size.height<0) return nil;
    self=[super initWithFrame:frame];
    if (!self || !NSClassFromString(@"CABackdropLayer") || !NSClassFromString(@"CAFilter") ||
        !NSSelectorFromString(@"filterWithName:") || !NSClassFromString(@"CAMutableMeshTransform") ||
        !NSSelectorFromString(@"meshTransformWithVertexCount:vertices:faceCount:faces:depthNormalization:")) return nil;
    self.userInteractionEnabled=NO; self.backgroundColor=UIColor.clearColor;
    self.opaque=NO; self.clipsToBounds=NO; self.AxsLiquidifyTabBarUIKitNative_meshEnabled=YES; self.AxsLiquidifyTabBarUIKitNative_glassShellEnabled=YES;
    self.AxsLiquidifyTabBarUIKitNative_contentView=[[UIView alloc] initWithFrame:CGRectZero];
    self.AxsLiquidifyTabBarUIKitNative_contentView.userInteractionEnabled=NO; self.AxsLiquidifyTabBarUIKitNative_contentView.opaque=NO; self.AxsLiquidifyTabBarUIKitNative_contentView.clipsToBounds=YES;
    [self addSubview:self.AxsLiquidifyTabBarUIKitNative_contentView];
    self.AxsLiquidifyTabBarUIKitNative_manualBackdropView=[[UIImageView alloc] initWithFrame:CGRectZero];
    self.AxsLiquidifyTabBarUIKitNative_manualBackdropView.userInteractionEnabled=NO; self.AxsLiquidifyTabBarUIKitNative_manualBackdropView.contentMode=UIViewContentModeScaleToFill;
    self.AxsLiquidifyTabBarUIKitNative_manualBackdropView.hidden=YES; [self.AxsLiquidifyTabBarUIKitNative_contentView addSubview:self.AxsLiquidifyTabBarUIKitNative_manualBackdropView];
    self.AxsLiquidifyTabBarUIKitNative_backdropLayer=AxsLiquidifyTabBarUIKitNative_GlassNativeBackdrop(); // helper 0x13238
    if (!self.AxsLiquidifyTabBarUIKitNative_backdropLayer) return nil;
    [self.AxsLiquidifyTabBarUIKitNative_contentView.layer addSublayer:self.AxsLiquidifyTabBarUIKitNative_backdropLayer];
    self.AxsLiquidifyTabBarUIKitNative_foregroundView=[[UIImageView alloc] initWithFrame:CGRectZero];
    self.AxsLiquidifyTabBarUIKitNative_foregroundView.userInteractionEnabled=NO; self.AxsLiquidifyTabBarUIKitNative_foregroundView.opaque=NO;
    [self addSubview:self.AxsLiquidifyTabBarUIKitNative_foregroundView];
    self.AxsLiquidifyTabBarUIKitNative_directionalBorderLayer=[CAGradientLayer layer];
    self.AxsLiquidifyTabBarUIKitNative_directionalBorderLayer.startPoint=CGPointMake(0,0); self.AxsLiquidifyTabBarUIKitNative_directionalBorderLayer.endPoint=CGPointMake(1,1);
    self.AxsLiquidifyTabBarUIKitNative_directionalBorderLayer.locations=@[@0.0,@0.18,@0.42,@0.58,@0.82,@1.0];
    self.AxsLiquidifyTabBarUIKitNative_directionalBorderMaskLayer=[CALayer layer];
    self.AxsLiquidifyTabBarUIKitNative_directionalBorderMaskLayer.borderColor=UIColor.whiteColor.CGColor;
    self.AxsLiquidifyTabBarUIKitNative_directionalBorderMaskLayer.borderWidth=0.65;
    self.AxsLiquidifyTabBarUIKitNative_directionalBorderLayer.mask=self.AxsLiquidifyTabBarUIKitNative_directionalBorderMaskLayer;
    [self.AxsLiquidifyTabBarUIKitNative_foregroundView.layer addSublayer:self.AxsLiquidifyTabBarUIKitNative_directionalBorderLayer];
    self.AxsLiquidifyTabBarUIKitNative_directionalBorderEnabled=YES;
    [self AxsLiquidifyTabBarUIKitNative_cc_installBackdropFiltersForStyle:0];
    // Probe both filters and a real mesh attachment; never substitute a flat renderer.
    if (!_AxsLiquidifyTabBarUIKitNative_filtersConfigured || !AxsLiquidifyTabBarUIKitNativeFilterStructure(self.AxsLiquidifyTabBarUIKitNative_backdropLayer,YES,2.0)) return nil;
    if (!AxsLiquidifyTabBarUIKitNative_GlassFilter(@"colorMatrix")) return nil;
    id probe=AxsLiquidifyTabBarUIKitNativeCreateMesh(8,8,4,20,12,2,12,NO);
    if (!probe || !AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_backdropLayer,@"meshTransform",probe)) return nil;
    @try {
        id attached=[self.AxsLiquidifyTabBarUIKitNative_backdropLayer valueForKey:@"meshTransform"];
        if (!AxsLiquidifyTabBarUIKitNativeAttachedMeshMatches(attached,probe)) return nil;
    } @catch (NSException *exception) { (void)exception; return nil; }
    if (!AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_backdropLayer,@"meshTransform",nil)) return nil;
    self.layer.hidden=YES; // Becomes visible only following a structurally ready host update.

    // No preference IO, registry, Darwin notification or external lifecycle ownership.
    return self;
}
// 0x13270
- (UIColor *)AxsLiquidifyTabBarUIKitNative_cc_currentGlassFillColor { return self.glassFillColorOverride ?: [UIColor colorWithWhite:0 alpha:0]; }
// 0x132e8: equal quantized signatures leave the ORIGINAL object in place.
- (void)setGlassFillColorOverride:(UIColor *)color {
    if (![AxsLiquidifyTabBarUIKitNative_GlassColorSignature(_glassFillColorOverride) isEqualToString:AxsLiquidifyTabBarUIKitNative_GlassColorSignature(color)]) {
        _glassFillColorOverride=color; self.AxsLiquidifyTabBarUIKitNative_cachedShellPrepared=NO;
    }
}
// 0x13480
- (void)setAxsLiquidifyTabBarUIKitNative_glassShellEnabled:(BOOL)value {
    if (_AxsLiquidifyTabBarUIKitNative_glassShellEnabled==value) return;
    _AxsLiquidifyTabBarUIKitNative_glassShellEnabled=value; self.AxsLiquidifyTabBarUIKitNative_cachedShellPrepared=NO;
}
// 0x134a8: does not short-circuit equal values.
- (void)setAxsLiquidifyTabBarUIKitNative_directionalBorderEnabled:(BOOL)value {
    _AxsLiquidifyTabBarUIKitNative_directionalBorderEnabled=value; self.AxsLiquidifyTabBarUIKitNative_directionalBorderLayer.hidden=!value;
}
// 0x13504: lock-screen scope wins if both bits were written directly.
- (NSInteger)AxsLiquidifyTabBarUIKitNative_cc_preferenceScope { return self.AxsLiquidifyTabBarUIKitNative_usesLockScreenCoverPreferences ? 1 : self.AxsLiquidifyTabBarUIKitNative_usesTabBarPreferences ? 2 : 0; }
// 0x13548 / 0x135b8: mutually exclusive only when switching ON.
- (void)setAxsLiquidifyTabBarUIKitNative_usesLockScreenCoverPreferences:(BOOL)value {
    if (_AxsLiquidifyTabBarUIKitNative_usesLockScreenCoverPreferences==value) return;
    _AxsLiquidifyTabBarUIKitNative_usesLockScreenCoverPreferences=value; if (value) _AxsLiquidifyTabBarUIKitNative_usesTabBarPreferences=NO;
    [self AxsLiquidifyTabBarUIKitNative_cc_applyBackdropBlurRadius]; [self AxsLiquidifyTabBarUIKitNative_cc_applyGlassRefractionStrength];
}
- (void)setAxsLiquidifyTabBarUIKitNative_usesTabBarPreferences:(BOOL)value {
    if (_AxsLiquidifyTabBarUIKitNative_usesTabBarPreferences==value) return;
    _AxsLiquidifyTabBarUIKitNative_usesTabBarPreferences=value; if (value) _AxsLiquidifyTabBarUIKitNative_usesLockScreenCoverPreferences=NO;
    [self AxsLiquidifyTabBarUIKitNative_cc_applyBackdropBlurRadius]; [self AxsLiquidifyTabBarUIKitNative_cc_applyGlassRefractionStrength];
}
// 0x13628
- (void)AxsLiquidifyTabBarUIKitNative_cc_applyBackdropBlurRadius {
    double radius=self.blurRadiusOverride ? self.blurRadiusOverride.doubleValue : AxsLiquidifyTabBarUIKitNative_GlassBlur(self.AxsLiquidifyTabBarUIKitNative_cachedStyle,self.AxsLiquidifyTabBarUIKitNative_cc_preferenceScope,self.AxsLiquidifyTabBarUIKitNative_configurationNumbers);
    AxsLiquidifyTabBarUIKitNative_GlassSetBlur(self.AxsLiquidifyTabBarUIKitNative_backdropLayer,@(radius));
}
// 0x13844: only reapply an already enabled cached mesh, no cache-size mutation.
- (void)AxsLiquidifyTabBarUIKitNative_cc_applyGlassRefractionStrength {
    if (!self.AxsLiquidifyTabBarUIKitNative_cachedMeshEnabled) return;
    CGSize size=self.bounds.size;
    if (!AxsLiquidifyTabBarUIKitNative_GlassDimension(size.width) || !AxsLiquidifyTabBarUIKitNative_GlassDimension(size.height)) return;
    self.AxsLiquidifyTabBarUIKitNative_cachedMeshTransform=AxsLiquidifyTabBarUIKitNative_GlassMesh(size,self.AxsLiquidifyTabBarUIKitNative_cachedMeshCornerRadius,self.AxsLiquidifyTabBarUIKitNative_cc_preferenceScope,
                                     self.refractionStrengthOverride,self.refractionHeightOverride,self.AxsLiquidifyTabBarUIKitNative_configurationNumbers);
    if (self.AxsLiquidifyTabBarUIKitNative_cachedMeshUsesManualBackdrop)
        AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_manualBackdropView.layer,@"meshTransform",self.AxsLiquidifyTabBarUIKitNative_cachedMeshTransform);
    else AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_backdropLayer,@"meshTransform",self.AxsLiquidifyTabBarUIKitNative_cachedMeshTransform);
}
// 0x13e80
- (void)AxsLiquidifyTabBarUIKitNative_cc_applyGlassFillAppearance {
    if (!self.AxsLiquidifyTabBarUIKitNative_cachedShellPrepared) return;
    self.AxsLiquidifyTabBarUIKitNative_foregroundView.image=self.AxsLiquidifyTabBarUIKitNative_glassShellEnabled ?
        AxsLiquidifyTabBarUIKitNative_GlassFillImage(self.AxsLiquidifyTabBarUIKitNative_cachedCornerRadius*2.0,[self AxsLiquidifyTabBarUIKitNative_cc_currentGlassFillColor]) : nil;
}
// 0x140a8. The tab-bar/no-strength-override case suppresses only visibility.
- (void)AxsLiquidifyTabBarUIKitNative_cc_updateDirectionalLensBorderForBounds:(CGRect)bounds cornerRadius:(double)radius
                                   cornerCurve:(NSString *)curve maskedCorners:(NSUInteger)corners isDark:(BOOL)dark {
    BOOL native=self.AxsLiquidifyTabBarUIKitNative_usesTabBarPreferences && !self.refractionStrengthOverride;
    self.AxsLiquidifyTabBarUIKitNative_directionalBorderLayer.hidden=!self.AxsLiquidifyTabBarUIKitNative_directionalBorderEnabled || native;
    self.AxsLiquidifyTabBarUIKitNative_directionalBorderLayer.frame=bounds; self.AxsLiquidifyTabBarUIKitNative_directionalBorderMaskLayer.frame=bounds;
    self.AxsLiquidifyTabBarUIKitNative_directionalBorderMaskLayer.borderWidth=0.65;
    double width=CGRectGetWidth(bounds),height=CGRectGetHeight(bounds);
    double limit=(width<height ? width : height)*0.5;
    self.AxsLiquidifyTabBarUIKitNative_directionalBorderMaskLayer.cornerRadius=fmax(radius<limit ? radius : limit,0.0);
    self.AxsLiquidifyTabBarUIKitNative_directionalBorderMaskLayer.cornerCurve=curve ?: kCACornerCurveCircular;
    self.AxsLiquidifyTabBarUIKitNative_directionalBorderMaskLayer.maskedCorners=corners;
    double a=dark?0.62:0.82,b=dark?0.34:0.48,c=dark?0.015:0.025;
    UIColor *ca=[UIColor colorWithWhite:1 alpha:a],*cb=[UIColor colorWithWhite:1 alpha:b],*cc=[UIColor colorWithWhite:1 alpha:c];
    self.AxsLiquidifyTabBarUIKitNative_directionalBorderLayer.colors=@[(__bridge id)ca.CGColor,(__bridge id)cb.CGColor,(__bridge id)cc.CGColor,
        (__bridge id)cc.CGColor,(__bridge id)cb.CGColor,(__bridge id)ca.CGColor];
}
// 0x144c0..0x16db8, v60@0:8B16{CGRect={CGPoint=dd}{CGSize=dd}}20d52.
// AAPCS64: x0=self, x1=_cmd, w2=BOOL, d0..d3=CGRect, d4=radius.
// Only AxsLiquidifyTabBarUIKitNative_GlassSet catches KVC exceptions; all other exceptions propagate.
- (void)AxsLiquidifyTabBarUIKitNative_cc_updateNativeOuterRefraction:(BOOL)enabled bounds:(CGRect)bounds radius:(double)radius {
    // 0x14674..0x149d0: dismantle outer layers even if inner never existed.
    if ((enabled&1)==0) {
        [self.AxsLiquidifyTabBarUIKitNative_nativeOuterContainer removeFromSuperlayer];
        self.AxsLiquidifyTabBarUIKitNative_nativeOuterContainer=nil;
        self.AxsLiquidifyTabBarUIKitNative_outerRefractionBackdrop=nil; self.AxsLiquidifyTabBarUIKitNative_outerRefractionMask=nil;
        AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_backdropLayer,@"groupName",nil);
        if (!self.AxsLiquidifyTabBarUIKitNative_nativeInnerMaterial) return;
        [self.AxsLiquidifyTabBarUIKitNative_contentView.layer insertSublayer:self.AxsLiquidifyTabBarUIKitNative_backdropLayer atIndex:0];
        [self.AxsLiquidifyTabBarUIKitNative_nativeInnerMaterial removeFromSuperlayer]; self.AxsLiquidifyTabBarUIKitNative_nativeInnerMaterial=nil;
        self.AxsLiquidifyTabBarUIKitNative_nativeFillExtreme=nil; self.AxsLiquidifyTabBarUIKitNative_nativeFillNormal=nil;
        [self.AxsLiquidifyTabBarUIKitNative_nativeSourceBackdrop removeFromSuperlayer]; self.AxsLiquidifyTabBarUIKitNative_nativeSourceBackdrop=nil;
        [self.AxsLiquidifyTabBarUIKitNative_nativeRingShadow removeFromSuperlayer]; self.AxsLiquidifyTabBarUIKitNative_nativeRingShadow=nil;
        self.AxsLiquidifyTabBarUIKitNative_nativeRingShadowClip=nil;
        [self.AxsLiquidifyTabBarUIKitNative_nativeAmbientShadow removeFromSuperlayer]; self.AxsLiquidifyTabBarUIKitNative_nativeAmbientShadow=nil;
        self.AxsLiquidifyTabBarUIKitNative_nativeAmbientShadowClip=nil;
        [self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAttenuation removeFromSuperlayer];
        [self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAddition removeFromSuperlayer];
        self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAttenuation=nil; self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAddition=nil;
        [self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkening removeFromSuperlayer]; self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkening=nil;
        self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkMask=nil; self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkBackdrop=nil;
        self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAdditionImage=nil;
        self.layer.shadowOpacity=0.0f; self.layer.shadowPath=NULL;
        self.AxsLiquidifyTabBarUIKitNative_contentView.layer.filters=nil;
        [self AxsLiquidifyTabBarUIKitNative_cc_installBackdropFiltersForStyle:self.AxsLiquidifyTabBarUIKitNative_cachedStyle];
        return;
    }
    // 0x14520..0x14670 / 0x149d4..0x15c44: one-time native layer tree.
    if (!self.AxsLiquidifyTabBarUIKitNative_nativeInnerMaterial) {
        self.AxsLiquidifyTabBarUIKitNative_nativeSourceBackdrop=AxsLiquidifyTabBarUIKitNative_GlassNativeBackdrop();
        NSString *group=[NSString stringWithFormat:@"AxsLiquidifyTabBarUIKitNativeTab-%p",self];
        AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_nativeSourceBackdrop,@"groupName",group);
        AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_nativeSourceBackdrop,@"scale",@0.5);
        id sourceBlur=AxsLiquidifyTabBarUIKitNative_GlassFilter(@"gaussianBlur");
        AxsLiquidifyTabBarUIKitNative_GlassSet(sourceBlur,@"inputRadius",@0.0);
        AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_nativeSourceBackdrop,@"filters",sourceBlur ? @[sourceBlur] : @[]);
        [self.AxsLiquidifyTabBarUIKitNative_contentView.layer insertSublayer:self.AxsLiquidifyTabBarUIKitNative_nativeSourceBackdrop atIndex:0];
        self.AxsLiquidifyTabBarUIKitNative_nativeInnerMaterial=[CALayer layer];
        [self.AxsLiquidifyTabBarUIKitNative_contentView.layer insertSublayer:self.AxsLiquidifyTabBarUIKitNative_nativeInnerMaterial above:self.AxsLiquidifyTabBarUIKitNative_nativeSourceBackdrop];
        [self.AxsLiquidifyTabBarUIKitNative_nativeInnerMaterial addSublayer:self.AxsLiquidifyTabBarUIKitNative_backdropLayer];
        self.AxsLiquidifyTabBarUIKitNative_nativeFillExtreme=AxsLiquidifyTabBarUIKitNative_GlassNativeBackdrop();
        self.AxsLiquidifyTabBarUIKitNative_nativeFillNormal=AxsLiquidifyTabBarUIKitNative_GlassNativeBackdrop();
        AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_backdropLayer,@"groupName",group);
        // Keep the original array literal/fast enumeration (nil is not skipped).
        for (CALayer *fill in @[self.AxsLiquidifyTabBarUIKitNative_nativeFillExtreme,self.AxsLiquidifyTabBarUIKitNative_nativeFillNormal]) {
            id blur=AxsLiquidifyTabBarUIKitNative_GlassFilter(@"gaussianBlur");
            double scale=self.window.screen.scale;
            if (scale==0.0) scale=UIScreen.mainScreen.scale;
            AxsLiquidifyTabBarUIKitNative_GlassSet(blur,@"inputRadius",@(8.0/(scale*3.4641016151377544)));
            AxsLiquidifyTabBarUIKitNative_GlassSet(blur,@"inputNormalizeEdges",@YES);
            AxsLiquidifyTabBarUIKitNative_GlassSet(fill,@"filters",blur ? @[blur] : @[]);
            AxsLiquidifyTabBarUIKitNative_GlassSet(fill,@"scale",@0.5); AxsLiquidifyTabBarUIKitNative_GlassSet(fill,@"groupName",group);
            [self.AxsLiquidifyTabBarUIKitNative_nativeInnerMaterial addSublayer:fill];
        }
        self.AxsLiquidifyTabBarUIKitNative_nativeFillExtreme.opacity=0.9f; self.AxsLiquidifyTabBarUIKitNative_nativeFillNormal.opacity=0.5f;
        self.AxsLiquidifyTabBarUIKitNative_nativeRingShadow=[CALayer layer];
        self.AxsLiquidifyTabBarUIKitNative_nativeRingShadow.shadowColor=UIColor.blackColor.CGColor;
        self.AxsLiquidifyTabBarUIKitNative_nativeRingShadow.shadowOpacity=0.06f;
        self.AxsLiquidifyTabBarUIKitNative_nativeRingShadow.shadowRadius=5.0;
        self.AxsLiquidifyTabBarUIKitNative_nativeRingShadow.shadowOffset=CGSizeMake(0.0,8.0);
        self.AxsLiquidifyTabBarUIKitNative_nativeRingShadowClip=[CAShapeLayer layer];
        self.AxsLiquidifyTabBarUIKitNative_nativeRingShadowClip.fillColor=UIColor.whiteColor.CGColor;
        self.AxsLiquidifyTabBarUIKitNative_nativeRingShadow.mask=self.AxsLiquidifyTabBarUIKitNative_nativeRingShadowClip;
        [self.AxsLiquidifyTabBarUIKitNative_foregroundView.layer addSublayer:self.AxsLiquidifyTabBarUIKitNative_nativeRingShadow];
        self.AxsLiquidifyTabBarUIKitNative_nativeAmbientShadow=[CALayer layer];
        self.AxsLiquidifyTabBarUIKitNative_nativeAmbientShadow.shadowColor=UIColor.blackColor.CGColor;
        self.AxsLiquidifyTabBarUIKitNative_nativeAmbientShadow.shadowOpacity=0.04f;
        self.AxsLiquidifyTabBarUIKitNative_nativeAmbientShadow.shadowRadius=4.0;
        self.AxsLiquidifyTabBarUIKitNative_nativeAmbientShadow.shadowOffset=CGSizeMake(0.0,8.0);
        self.AxsLiquidifyTabBarUIKitNative_nativeAmbientShadowClip=[CAShapeLayer layer];
        self.AxsLiquidifyTabBarUIKitNative_nativeAmbientShadowClip.fillColor=UIColor.whiteColor.CGColor;
        self.AxsLiquidifyTabBarUIKitNative_nativeAmbientShadowClip.fillRule=kCAFillRuleEvenOdd;
        self.AxsLiquidifyTabBarUIKitNative_nativeAmbientShadow.mask=self.AxsLiquidifyTabBarUIKitNative_nativeAmbientShadowClip;
        [self.AxsLiquidifyTabBarUIKitNative_foregroundView.layer addSublayer:self.AxsLiquidifyTabBarUIKitNative_nativeAmbientShadow];
        // 0x152c8..0x152d0: CMN #1 means token != -1, NOT token != 1.
        // 0x16dac calls the once thunk and branches back to 0x152d4.
        if (AxsLiquidifyTabBarUIKitNative_AssetsOnce!=(dispatch_once_t)-1)
            AxsLiquidifyTabBarUIKitNative_GlassPrepareNativeRefractionAssets();
        self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkening=[CALayer layer];
        self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkBackdrop=AxsLiquidifyTabBarUIKitNative_GlassNativeBackdrop();
        id darkBlur=AxsLiquidifyTabBarUIKitNative_GlassFilter(@"gaussianBlur");
        AxsLiquidifyTabBarUIKitNative_GlassSet(darkBlur,@"inputRadius",@0);
        AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkBackdrop,@"filters",darkBlur ? @[darkBlur] : @[]);
        AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkBackdrop,@"scale",@1.0);
        [self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkening addSublayer:self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkBackdrop];
        self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkMask=[CALayer layer];
        self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkMask.contents=(__bridge id)AxsLiquidifyTabBarUIKitNative_EdgeDarkeningImage.CGImage;
        self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkMask.contentsScale=3.0;
        self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkMask.contentsCenter=CGRectMake(0.171875,0.0,0.65625,1.0);
        self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkening.mask=self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkMask;
        id curves=AxsLiquidifyTabBarUIKitNative_GlassFilter(@"curves");
        NSArray *curveValues=@[@0,@0.03333333333333333,@0.26666666666666666,@0.7];
        for (NSString *channel in @[@"inputRedValues",@"inputGreenValues",@"inputBlueValues"])
            AxsLiquidifyTabBarUIKitNative_GlassSet(curves,channel,curveValues);
        AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkening,@"filters",curves ? @[curves] : @[]);
        AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkening,@"scale",@1.0);
        AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkening,@"allowsInPlaceFiltering",@NO);
        [self.AxsLiquidifyTabBarUIKitNative_foregroundView.layer addSublayer:self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkening];
        self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAttenuation=[CALayer layer]; self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAddition=[CALayer layer];
        self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAttenuation.backgroundColor=UIColor.blackColor.CGColor;
        self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAdditionImage=AxsLiquidifyTabBarUIKitNative_GlassNativeBackdrop();
        id additionBlur=AxsLiquidifyTabBarUIKitNative_GlassFilter(@"gaussianBlur");
        AxsLiquidifyTabBarUIKitNative_GlassSet(additionBlur,@"inputRadius",@0);
        AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAdditionImage,@"filters",additionBlur ? @[additionBlur] : @[]);
        AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAdditionImage,@"scale",@1.0);
        [self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAddition addSublayer:self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAdditionImage];
        CALayer *attenuationMask=[CALayer layer],*additionMask=[CALayer layer];
        attenuationMask.contents=(__bridge id)AxsLiquidifyTabBarUIKitNative_EdgeAttenuationImage.CGImage;
        self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAttenuation.mask=attenuationMask;
        additionMask.contents=(__bridge id)AxsLiquidifyTabBarUIKitNative_EdgeAdditionImage.CGImage;
        self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAddition.mask=additionMask;
        id matrix=AxsLiquidifyTabBarUIKitNative_GlassFilter(@"colorMatrix");
        const float values[20]={1,0,0,0,0.25,0,1,0,0,0.25,0,0,1,0,0.25,0,0,0,1,0};
        AxsLiquidifyTabBarUIKitNative_GlassSet(matrix,@"inputColorMatrix",[NSValue valueWithBytes:values
            objCType:"{CAColorMatrix=ffffffffffffffffffff}"]);
        self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAddition.filters=matrix ? @[matrix] : @[];
        for (CALayer *edge in @[self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAttenuation,self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAddition]) {
            edge.mask.contentsScale=3.0;
            edge.mask.contentsCenter=CGRectMake(0.171875,0.0,0.65625,1.0);
            [self.AxsLiquidifyTabBarUIKitNative_foregroundView.layer addSublayer:edge];
        }
        [self AxsLiquidifyTabBarUIKitNative_cc_installBackdropFiltersForStyle:self.AxsLiquidifyTabBarUIKitNative_cachedStyle];
    }
    // 0x15c48..0x15dd8: always update these frames and extreme blend mode,
    // even when the later size/radius/scale cache permits an early return.
    self.AxsLiquidifyTabBarUIKitNative_nativeInnerMaterial.frame=bounds; self.AxsLiquidifyTabBarUIKitNative_nativeSourceBackdrop.frame=bounds;
    self.AxsLiquidifyTabBarUIKitNative_nativeFillExtreme.frame=bounds; self.AxsLiquidifyTabBarUIKitNative_nativeFillNormal.frame=bounds;
    BOOL dark=self.traitCollection.userInterfaceStyle==UIUserInterfaceStyleDark;
    self.AxsLiquidifyTabBarUIKitNative_nativeFillExtreme.compositingFilter=dark ? @"darkenBlendMode" : @"lightenBlendMode";
    double scale=self.window.screen.scale;
    if (scale==0.0) scale=UIScreen.mainScreen.scale;
    BOOL hadOuter=self.AxsLiquidifyTabBarUIKitNative_outerRefractionBackdrop!=nil;
    BOOL refreshFilters=!hadOuter;
    if (hadOuter) refreshFilters=(self.AxsLiquidifyTabBarUIKitNative_outerRefractionIsDark!=dark);
    else {
        // 0x15e14..0x160e8: only this failed allocation exits early.
        self.AxsLiquidifyTabBarUIKitNative_outerRefractionBackdrop=AxsLiquidifyTabBarUIKitNative_GlassNativeBackdrop();
        if (!self.AxsLiquidifyTabBarUIKitNative_outerRefractionBackdrop) return;
        self.AxsLiquidifyTabBarUIKitNative_nativeOuterContainer=[CALayer layer]; self.AxsLiquidifyTabBarUIKitNative_outerRefractionMask=[CALayer layer];
        self.AxsLiquidifyTabBarUIKitNative_nativeOuterContainer.mask=self.AxsLiquidifyTabBarUIKitNative_outerRefractionMask;
        [self.AxsLiquidifyTabBarUIKitNative_nativeOuterContainer addSublayer:self.AxsLiquidifyTabBarUIKitNative_outerRefractionBackdrop];
        NSString *group=[NSString stringWithFormat:@"AxsLiquidifyTabBarUIKitNativeTab-%p",self];
        AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_backdropLayer,@"groupName",group);
        AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_outerRefractionBackdrop,@"groupName",group);
        AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_outerRefractionBackdrop,@"scale",@0.5);
        AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_outerRefractionBackdrop,@"marginWidth",@20.0);
        AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_outerRefractionBackdrop,@"ignoresScreenClip",@YES);
        AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_outerRefractionBackdrop,@"allowsInPlaceFiltering",@NO);
        [self.AxsLiquidifyTabBarUIKitNative_contentView.layer insertSublayer:self.AxsLiquidifyTabBarUIKitNative_nativeOuterContainer above:self.AxsLiquidifyTabBarUIKitNative_nativeInnerMaterial];
    }
    if (refreshFilters) { // 0x160ec..0x161c8
        id blur=AxsLiquidifyTabBarUIKitNative_GlassFilter(@"gaussianBlur");
        AxsLiquidifyTabBarUIKitNative_GlassSet(blur,@"inputRadius",@(5.0/(scale*3.4641016151377544)));
        NSMutableArray *filters=[NSMutableArray array];
        if (blur) [filters addObject:blur];
        AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_outerRefractionBackdrop,@"filters",filters);
        self.AxsLiquidifyTabBarUIKitNative_outerRefractionIsDark=dark;
    }
    // 0x161cc..0x16214: size is exact; radius tolerance is STRICT < .01.
    if (hadOuter) {
        CGSize previous=self.AxsLiquidifyTabBarUIKitNative_outerRefractionSize;
        if (bounds.size.width==previous.width && bounds.size.height==previous.height &&
            fabs(radius-self.AxsLiquidifyTabBarUIKitNative_outerRefractionRadius)<0.01 && scale==self.AxsLiquidifyTabBarUIKitNative_outerRefractionScale)
            return;
    }
    // 0x16218..0x1663c: retain the original nonzero CGRect origins.
    self.AxsLiquidifyTabBarUIKitNative_nativeOuterContainer.frame=bounds;
    self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAttenuation.frame=CGRectInset(bounds,-2.0,-2.0);
    self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAddition.frame=CGRectInset(bounds,-2.0,-2.0);
    self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAdditionImage.frame=self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAddition.bounds;
    self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAttenuation.mask.frame=self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAttenuation.bounds;
    self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAddition.mask.frame=self.AxsLiquidifyTabBarUIKitNative_nativeEdgeAddition.bounds;
    self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkening.frame=CGRectInset(bounds,-2.0,-2.0);
    self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkMask.frame=self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkening.bounds;
    self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkBackdrop.frame=self.AxsLiquidifyTabBarUIKitNative_nativeEdgeDarkening.bounds;
    self.AxsLiquidifyTabBarUIKitNative_outerRefractionBackdrop.frame=CGRectInset(bounds,-20.0,-20.0);
    self.AxsLiquidifyTabBarUIKitNative_outerRefractionMask.frame=bounds; self.AxsLiquidifyTabBarUIKitNative_outerRefractionMask.contentsScale=scale;
    { // 0x16640..0x167f8: allocation failure writes nil contents, then continues.
        UIImage *mask=AxsLiquidifyTabBarUIKitNative_GlassNativeOuterMask(bounds.size,radius,scale);
        self.AxsLiquidifyTabBarUIKitNative_outerRefractionMask.contents=(__bridge id)mask.CGImage;
    }
    // 0x167fc..0x1697c: shared rounded path, ring stroke cap/join both round.
    UIBezierPath *rounded=[UIBezierPath bezierPathWithRoundedRect:bounds cornerRadius:radius];
    self.AxsLiquidifyTabBarUIKitNative_nativeRingShadow.frame=bounds; self.AxsLiquidifyTabBarUIKitNative_nativeRingShadowClip.frame=bounds;
    self.AxsLiquidifyTabBarUIKitNative_nativeRingShadowClip.path=rounded.CGPath;
    CGPathRef stroke=CGPathCreateCopyByStrokingPath(rounded.CGPath,NULL,4.0,
        kCGLineCapRound,kCGLineJoinRound,0.0);
    self.AxsLiquidifyTabBarUIKitNative_nativeRingShadow.shadowPath=stroke;
    CGPathRelease(stroke);
    self.AxsLiquidifyTabBarUIKitNative_nativeAmbientShadow.frame=bounds; self.AxsLiquidifyTabBarUIKitNative_nativeAmbientShadow.shadowPath=rounded.CGPath;
    // 0x16980..0x16a98: even-odd ambient mask is rect minus rounded inset.
    self.AxsLiquidifyTabBarUIKitNative_nativeAmbientShadowClip.frame=CGRectInset(bounds,-24.0,-24.0);
    UIBezierPath *ambient=[UIBezierPath bezierPathWithRect:self.AxsLiquidifyTabBarUIKitNative_nativeAmbientShadowClip.bounds];
    [ambient appendPath:[UIBezierPath bezierPathWithRoundedRect:CGRectOffset(bounds,24.0,24.0)
        cornerRadius:radius]];
    self.AxsLiquidifyTabBarUIKitNative_nativeAmbientShadowClip.path=ambient.CGPath;
    // 0x16a9c..0x16d24: hold the receiver across factory invocation; do not
    // catch exceptions, substitute a mesh, or skip the nil mesh KVC write.
    CALayer *outer=self.AxsLiquidifyTabBarUIKitNative_outerRefractionBackdrop;
    id mesh=AxsLiquidifyTabBarUIKitNative_GlassNativeOuterMesh(bounds.size,radius);
    AxsLiquidifyTabBarUIKitNative_GlassSet(outer,@"meshTransform",mesh);
    self.AxsLiquidifyTabBarUIKitNative_outerRefractionSize=bounds.size; self.AxsLiquidifyTabBarUIKitNative_outerRefractionRadius=radius;
    self.AxsLiquidifyTabBarUIKitNative_outerRefractionScale=scale;
}

// 0x17040. Original class has NO layoutSubviews implementation.
- (void)traitCollectionDidChange:(UITraitCollection *)previous {
    [super traitCollectionDidChange:previous];
    if (self.AxsLiquidifyTabBarUIKitNative_usesTabBarPreferences && self.AxsLiquidifyTabBarUIKitNative_backdropLayer &&
        previous.userInterfaceStyle!=self.traitCollection.userInterfaceStyle &&
        self.bounds.size.width>1.0 && self.bounds.size.height>1.0)
        [self AxsLiquidifyTabBarUIKitNative_updateForHostView:self preferredStyle:self.AxsLiquidifyTabBarUIKitNative_cachedStyle];
}
// 0x17168 / 0x171f0. nil-to-nil still enters: messaging nil isEqual: returns NO.
- (void)setBlurRadiusOverride:(NSNumber *)value {
    if (value && (![value isKindOfClass:NSNumber.class] || !isfinite(value.doubleValue))) return;
    if ([_blurRadiusOverride isEqual:value]) return;
    _blurRadiusOverride=value; [self AxsLiquidifyTabBarUIKitNative_cc_installBackdropFiltersForStyle:self.AxsLiquidifyTabBarUIKitNative_cachedStyle];
}
- (void)setBackdropColorMatrixOverride:(NSArray *)value {
    if (value && (![value isKindOfClass:NSArray.class] || value.count!=20)) return;
    for (id number in value) if (![number isKindOfClass:NSNumber.class] || !isfinite([number doubleValue])) return;
    if ([_backdropColorMatrixOverride isEqual:value]) return;
    _backdropColorMatrixOverride=[value copy]; [self AxsLiquidifyTabBarUIKitNative_cc_installBackdropFiltersForStyle:self.AxsLiquidifyTabBarUIKitNative_cachedStyle];
}
// 0x17280 / 0x17310. Do not invent immediate mesh regeneration here.
- (void)setRefractionHeightOverride:(NSNumber *)value {
    if (value && (![value isKindOfClass:NSNumber.class] || !isfinite(value.doubleValue))) return;
    if ([_refractionHeightOverride isEqual:value]) return;
    _refractionHeightOverride=value; self.AxsLiquidifyTabBarUIKitNative_cachedMeshSize=CGSizeZero; self.layer.hidden=YES; [self setNeedsLayout];
}
- (void)setRefractionStrengthOverride:(NSNumber *)value {
    if (value && (![value isKindOfClass:NSNumber.class] || !isfinite(value.doubleValue))) return;
    if ([_refractionStrengthOverride isEqual:value]) return;
    _refractionStrengthOverride=value; self.AxsLiquidifyTabBarUIKitNative_cachedMeshSize=CGSizeZero; self.layer.hidden=YES; [self setNeedsLayout];
}
// 0x173a0. Original raw double tables: 0x6da90/0x6db30/0x6dbd0.
- (void)AxsLiquidifyTabBarUIKitNative_cc_installBackdropFiltersForStyle:(NSInteger)style {
    _AxsLiquidifyTabBarUIKitNative_filtersConfigured=NO;
    static const double darkMatrix[20]={1.23622,-0.2146564,-0.0215636,0,0.125,-0.0637731,1.0854616,-0.0216885,0,0.125,-0.0638473,-0.2144927,1.27834,0,0.125,0,0,0,1,0};
    static const double lightMatrix[20]={0.8630544,-0.3262024,-0.032852,0,0.52,-0.0969405,0.6338847,-0.0329442,0,0.52,-0.0969953,-0.3260815,0.9270768,0,0.52,0,0,0,1,0};
    static const double normalMatrix[20]={1.420862,-0.382345,-0.038517,0,0,-0.113621,1.152207,-0.038586,0,0,-0.11369,-0.382207,1.495897,0,0,0,0,0,1,0};
    id gaussian=AxsLiquidifyTabBarUIKitNative_GlassFilter(@"gaussianBlur"); if (!gaussian) return;
    NSNumber *override=self.blurRadiusOverride;
    AxsLiquidifyTabBarUIKitNative_GlassSet(gaussian,@"inputRadius",override ?: @(AxsLiquidifyTabBarUIKitNative_GlassBlur(style,self.AxsLiquidifyTabBarUIKitNative_cc_preferenceScope,self.AxsLiquidifyTabBarUIKitNative_configurationNumbers)));
    if (self.backdropColorMatrixOverride.count==20) AxsLiquidifyTabBarUIKitNative_GlassSet(gaussian,@"inputNormalizeEdges",@YES);
    NSMutableArray *filters=[NSMutableArray array];
    BOOL native=self.AxsLiquidifyTabBarUIKitNative_usesTabBarPreferences && !self.refractionStrengthOverride && self.backdropColorMatrixOverride.count!=20;
    if (style==0 || self.backdropColorMatrixOverride.count==20 || native) {
        id matrix=AxsLiquidifyTabBarUIKitNative_GlassFilter(@"colorMatrix");
        if (matrix) {
            BOOL dark=self.traitCollection.userInterfaceStyle==UIUserInterfaceStyleDark;
            const double *defaults=native ? (dark?darkMatrix:lightMatrix) : normalMatrix;
            float values[20];
            for (NSUInteger i=0;i<20;i++)
                values[i]=(float)(self.backdropColorMatrixOverride.count==20 ?
                    [self.backdropColorMatrixOverride[i] doubleValue] : defaults[i]);
            NSValue *value=[NSValue valueWithBytes:values objCType:"{CAColorMatrix=ffffffffffffffffffff}"];
            AxsLiquidifyTabBarUIKitNative_GlassSet(matrix,@"inputColorMatrix",value); AxsLiquidifyTabBarUIKitNative_GlassSet(matrix,@"inputBackdropAware",@YES);
            if (native && self.AxsLiquidifyTabBarUIKitNative_nativeInnerMaterial) {
                AxsLiquidifyTabBarUIKitNative_GlassPrepareLUT(); id lut=dark?AxsLiquidifyTabBarUIKitNative_DarkLUT:AxsLiquidifyTabBarUIKitNative_LightLUT;
                self.AxsLiquidifyTabBarUIKitNative_contentView.layer.filters=lut ? @[lut,matrix] : @[matrix];
            } else {
                self.AxsLiquidifyTabBarUIKitNative_contentView.layer.filters=nil; [filters addObject:matrix];
            }
        }
    }
    if (self.backdropColorMatrixOverride.count==20) [filters insertObject:gaussian atIndex:0];
    else [filters addObject:gaussian];
    _AxsLiquidifyTabBarUIKitNative_filtersConfigured=AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_backdropLayer,@"filters",filters);
    NSNumber *scale=self.backdropColorMatrixOverride.count==20 ? @0.25 :
        !self.AxsLiquidifyTabBarUIKitNative_usesTabBarPreferences ? @0.4 : self.refractionStrengthOverride ? @1.0 : @0.5;
    _AxsLiquidifyTabBarUIKitNative_filtersConfigured=AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_backdropLayer,@"scale",scale) && _AxsLiquidifyTabBarUIKitNative_filtersConfigured;
    if (self.backdropColorMatrixOverride.count==20)
        AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_backdropLayer,@"groupName",[NSString stringWithFormat:@"AxsLiquidifyTabBarUIKitNativeSelection-%p",self]);
    self.AxsLiquidifyTabBarUIKitNative_backdropLayer.rasterizationScale=1.0;
}
// 0x17a6c / 0x17a74: real dynamic dispatch, not C forwarding aliases.
- (void)AxsLiquidifyTabBarUIKitNative_updateForHostView:(UIView *)host { [self AxsLiquidifyTabBarUIKitNative_updateForHostView:host preferredStyle:0]; }
- (void)AxsLiquidifyTabBarUIKitNative_updateForHostView:(UIView *)host preferredStyle:(NSInteger)style {
    [self AxsLiquidifyTabBarUIKitNative_updateForHostView:host preferredStyle:style sourceView:nil];
}
// 0x17a7c. Full IMP control flow; original native callee 0x144c0 is recovered above.
- (void)AxsLiquidifyTabBarUIKitNative_updateForHostView:(UIView *)host preferredStyle:(NSInteger)style sourceView:(UIView *)source {
    if (!host || source) return;
    BOOL dark=host.traitCollection.userInterfaceStyle==UIUserInterfaceStyleDark;
    double radius=fmax(host.layer.cornerRadius,0.0);
    double width=CGRectGetWidth(self.bounds),height=CGRectGetHeight(self.bounds);
    double limit=(width<height ? width : height)*0.5; // fcsel mi, not fminnm
    radius=radius<limit ? radius : limit;
    CALayer *backdrop=self.AxsLiquidifyTabBarUIKitNative_backdropLayer; Class backdropClass=NSClassFromString(@"CABackdropLayer");
    BOOL available=backdrop && backdropClass && [backdrop isKindOfClass:backdropClass];
    if (!available && !self.AxsLiquidifyTabBarUIKitNative_loggedBackdropUnavailable) self.AxsLiquidifyTabBarUIKitNative_loggedBackdropUnavailable=YES;
    CGRect bounds=self.bounds; CGSize size=bounds.size;
    [CATransaction begin]; [CATransaction setDisableActions:YES];
    @try {
    self.AxsLiquidifyTabBarUIKitNative_contentView.frame=bounds; self.AxsLiquidifyTabBarUIKitNative_contentView.layer.cornerRadius=radius;
    self.AxsLiquidifyTabBarUIKitNative_contentView.layer.maskedCorners=host.layer.maskedCorners;
    self.AxsLiquidifyTabBarUIKitNative_contentView.layer.cornerCurve=self.AxsLiquidifyTabBarUIKitNative_usesTabBarPreferences ? kCACornerCurveCircular :
        host.layer.cornerCurve ?: kCACornerCurveCircular;
    // Integration adaptation of 0x17d94: maintain only our corner animation copies.
    // Source timing/delegate and cancelled/replaced keys must not restart native work.
    CALayer *from=host.layer,*to=self.AxsLiquidifyTabBarUIKitNative_contentView.layer;
    NSString *prefix=@"AxsLiquidifyTabBarUIKitNative.cornerRadius.";
    NSMutableSet *wanted=[NSMutableSet set];
    NSMutableDictionary *sourceTokens=objc_getAssociatedObject(from,&AxsLiquidifyTabBarUIKitNativeAnimationTokenMapKey);
    if (![sourceTokens isKindOfClass:NSMutableDictionary.class]) sourceTokens=[NSMutableDictionary dictionary];
    NSMutableDictionary *targetTokens=objc_getAssociatedObject(to,&AxsLiquidifyTabBarUIKitNativeAnimationTokenMapKey);
    if (![targetTokens isKindOfClass:NSMutableDictionary.class]) targetTokens=[NSMutableDictionary dictionary];
    objc_setAssociatedObject(to,&AxsLiquidifyTabBarUIKitNativeAnimationTokenMapKey,targetTokens,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    for (NSString *key in from.animationKeys) {
        if (![key hasPrefix:prefix]) continue;
        CAAnimation *animation=[from animationForKey:key];
        if (![animation isKindOfClass:CAPropertyAnimation.class] ||
            ![((CAPropertyAnimation *)animation).keyPath isEqualToString:@"cornerRadius"]) continue;
        id token=sourceTokens[key];
        if (!token) continue;
        [wanted addObject:key];
        CAAnimation *previous=[to animationForKey:key];
        id previousToken=targetTokens[key];
        if (previous && [token isEqual:previousToken]) continue;
        CAAnimation *copy=[animation copy]; copy.delegate=nil;
        if (animation.beginTime!=0) copy.beginTime=[to convertTime:animation.beginTime fromLayer:from];
        [to addAnimation:copy forKey:key]; targetTokens[key]=token;
    }
    for (NSString *key in to.animationKeys) if ([key hasPrefix:prefix] && ![wanted containsObject:key]) {
        [to removeAnimationForKey:key]; [targetTokens removeObjectForKey:key];
    }
    self.AxsLiquidifyTabBarUIKitNative_backdropLayer.frame=bounds; self.AxsLiquidifyTabBarUIKitNative_foregroundView.frame=bounds;
    NSString *curve=host.layer.cornerCurve ?: kCACornerCurveCircular;
    [self AxsLiquidifyTabBarUIKitNative_cc_updateDirectionalLensBorderForBounds:bounds cornerRadius:radius cornerCurve:curve
                                    maskedCorners:host.layer.maskedCorners isDark:dark];
    BOOL manual=source!=nil;
    self.AxsLiquidifyTabBarUIKitNative_manualBackdropView.hidden=!manual; self.AxsLiquidifyTabBarUIKitNative_backdropLayer.hidden=manual || !available;
    // Manual sources deliberately unsupported: public facade always supplies nil.
    double blurRadius=self.blurRadiusOverride ? self.blurRadiusOverride.doubleValue : AxsLiquidifyTabBarUIKitNative_GlassBlur(style,self.AxsLiquidifyTabBarUIKitNative_cc_preferenceScope,self.AxsLiquidifyTabBarUIKitNative_configurationNumbers);
    if (!manual) {
        if (self.AxsLiquidifyTabBarUIKitNative_cachedStyle!=style || (self.AxsLiquidifyTabBarUIKitNative_usesTabBarPreferences && self.AxsLiquidifyTabBarUIKitNative_cachedIsDark!=dark))
            [self AxsLiquidifyTabBarUIKitNative_cc_installBackdropFiltersForStyle:style];
        else AxsLiquidifyTabBarUIKitNative_GlassSetBlur(self.AxsLiquidifyTabBarUIKitNative_backdropLayer,@(blurRadius));
    }
    BOOL shellChanged=!self.AxsLiquidifyTabBarUIKitNative_cachedShellPrepared || fabs(self.AxsLiquidifyTabBarUIKitNative_cachedCornerRadius-radius)>0.5 ||
        self.AxsLiquidifyTabBarUIKitNative_cachedIsDark!=dark || self.AxsLiquidifyTabBarUIKitNative_cachedStyle!=style || self.AxsLiquidifyTabBarUIKitNative_cachedUsesManualBackdrop!=manual ||
        self.AxsLiquidifyTabBarUIKitNative_cachedShellEnabled!=self.AxsLiquidifyTabBarUIKitNative_glassShellEnabled ||
        ![self.AxsLiquidifyTabBarUIKitNative_cachedFillColorSignature isEqualToString:AxsLiquidifyTabBarUIKitNative_GlassColorSignature([self AxsLiquidifyTabBarUIKitNative_cc_currentGlassFillColor])];
    if (shellChanged) {
        self.AxsLiquidifyTabBarUIKitNative_cachedShellPrepared=YES; self.AxsLiquidifyTabBarUIKitNative_cachedCornerRadius=radius; self.AxsLiquidifyTabBarUIKitNative_cachedIsDark=dark;
        self.AxsLiquidifyTabBarUIKitNative_cachedStyle=style; self.AxsLiquidifyTabBarUIKitNative_cachedUsesManualBackdrop=manual; self.AxsLiquidifyTabBarUIKitNative_cachedShellEnabled=self.AxsLiquidifyTabBarUIKitNative_glassShellEnabled;
        self.AxsLiquidifyTabBarUIKitNative_cachedFillColorSignature=AxsLiquidifyTabBarUIKitNative_GlassColorSignature([self AxsLiquidifyTabBarUIKitNative_cc_currentGlassFillColor]);
        UIColor *color=[self AxsLiquidifyTabBarUIKitNative_cc_currentGlassFillColor];
        self.AxsLiquidifyTabBarUIKitNative_foregroundView.image=self.AxsLiquidifyTabBarUIKitNative_glassShellEnabled ? AxsLiquidifyTabBarUIKitNative_GlassFillImage(radius+radius,color) : nil;
    }
    self.AxsLiquidifyTabBarUIKitNative_foregroundView.alpha=manual ? 0.34 : available ? 1.0 : style==1 ? 0.18 : 0.32;
    BOOL dimensions=size.width>1.0 && size.height>1.0; // csel le excludes unordered here
    BOOL native=self.AxsLiquidifyTabBarUIKitNative_usesTabBarPreferences && self.AxsLiquidifyTabBarUIKitNative_meshEnabled && !self.refractionStrengthOverride && !manual && dimensions;
    // Recovered native IMP is implemented here; public main-scope facade leaves it disabled.
    [self AxsLiquidifyTabBarUIKitNative_cc_updateNativeOuterRefraction:native bounds:bounds radius:radius];
    BOOL enabled=self.AxsLiquidifyTabBarUIKitNative_meshEnabled && dimensions;
    CGSize cached=self.AxsLiquidifyTabBarUIKitNative_cachedMeshSize;
    BOOL meshChanged=self.AxsLiquidifyTabBarUIKitNative_cachedMeshEnabled!=enabled || cached.width!=size.width || cached.height!=size.height ||
        fabs(self.AxsLiquidifyTabBarUIKitNative_cachedMeshCornerRadius-radius)>0.5 || self.AxsLiquidifyTabBarUIKitNative_cachedMeshUsesManualBackdrop!=manual;
    if (!enabled) {
        if (self.AxsLiquidifyTabBarUIKitNative_cachedMeshEnabled || self.AxsLiquidifyTabBarUIKitNative_cachedMeshTransform) {
            CALayer *old=self.AxsLiquidifyTabBarUIKitNative_cachedMeshUsesManualBackdrop ? self.AxsLiquidifyTabBarUIKitNative_manualBackdropView.layer : self.AxsLiquidifyTabBarUIKitNative_backdropLayer;
            AxsLiquidifyTabBarUIKitNative_GlassSet(old,@"meshTransform",nil);
        }
        self.AxsLiquidifyTabBarUIKitNative_cachedMeshTransform=nil; self.AxsLiquidifyTabBarUIKitNative_cachedMeshEnabled=NO;
        self.AxsLiquidifyTabBarUIKitNative_cachedMeshSize=size; self.AxsLiquidifyTabBarUIKitNative_cachedMeshCornerRadius=radius; self.AxsLiquidifyTabBarUIKitNative_cachedMeshUsesManualBackdrop=manual;
    } else if (meshChanged) {
        self.AxsLiquidifyTabBarUIKitNative_cachedMeshTransform=AxsLiquidifyTabBarUIKitNative_GlassMesh(size,radius,self.AxsLiquidifyTabBarUIKitNative_cc_preferenceScope,
            self.refractionStrengthOverride,self.refractionHeightOverride,self.AxsLiquidifyTabBarUIKitNative_configurationNumbers);
        self.AxsLiquidifyTabBarUIKitNative_cachedMeshEnabled=YES; self.AxsLiquidifyTabBarUIKitNative_cachedMeshSize=size;
        self.AxsLiquidifyTabBarUIKitNative_cachedMeshCornerRadius=radius; self.AxsLiquidifyTabBarUIKitNative_cachedMeshUsesManualBackdrop=manual;
        if (!self.AxsLiquidifyTabBarUIKitNative_cachedMeshTransform) {
            if (!self.AxsLiquidifyTabBarUIKitNative_loggedMeshUnavailable) self.AxsLiquidifyTabBarUIKitNative_loggedMeshUnavailable=YES;
        } else {
            BOOL applied=NO;
            if (manual) applied=AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_manualBackdropView.layer,@"meshTransform",self.AxsLiquidifyTabBarUIKitNative_cachedMeshTransform);
            else if (available) applied=AxsLiquidifyTabBarUIKitNative_GlassSet(self.AxsLiquidifyTabBarUIKitNative_backdropLayer,@"meshTransform",self.AxsLiquidifyTabBarUIKitNative_cachedMeshTransform);
            if (!applied && !self.AxsLiquidifyTabBarUIKitNative_loggedMeshApplyFailed) self.AxsLiquidifyTabBarUIKitNative_loggedMeshApplyFailed=YES;
        }
    }
    } @finally { [CATransaction commit]; }
}

- (NSDictionary *)AxsLiquidifyTabBarUIKitNative_configurationNumbers { return _AxsLiquidifyTabBarUIKitNative_configurationNumbers; }
- (void)setAxsLiquidifyTabBarUIKitNative_configurationNumbers:(NSDictionary *)value {
    if (value && ![value isKindOfClass:NSDictionary.class]) return;
    NSMutableDictionary *clean=[NSMutableDictionary dictionary];
    for (NSString *key in @[@"blurRadius",@"refractionStrength",@"refractionEdgeDistance",@"refractionOuterEdgeDistance",@"meshCornerResolution"]) {
        id number=value[key];
        if ([number isKindOfClass:NSNumber.class] && isfinite([number doubleValue])) clean[key]=number;
    }
    _AxsLiquidifyTabBarUIKitNative_configurationNumbers=[clean copy];
    self.AxsLiquidifyTabBarUIKitNative_cachedMeshSize=CGSizeZero;
    self.layer.hidden=YES;
    [self AxsLiquidifyTabBarUIKitNative_cc_installBackdropFiltersForStyle:self.AxsLiquidifyTabBarUIKitNative_cachedStyle];
}
- (BOOL)axs_liquidifyTabBarNativeReady {
    if (![NSThread isMainThread] || !_AxsLiquidifyTabBarUIKitNative_filtersConfigured ||
        !self.AxsLiquidifyTabBarUIKitNative_cachedShellPrepared || !self.AxsLiquidifyTabBarUIKitNative_cachedMeshEnabled ||
        self.AxsLiquidifyTabBarUIKitNative_usesTabBarPreferences || self.AxsLiquidifyTabBarUIKitNative_usesLockScreenCoverPreferences ||
        self.AxsLiquidifyTabBarUIKitNative_cachedUsesManualBackdrop || !self.AxsLiquidifyTabBarUIKitNative_cachedMeshTransform) return NO;
    CGSize size=self.bounds.size;
    if (!isfinite(size.width) || !isfinite(size.height) || size.width<=1 || size.height<=1 ||
        !CGSizeEqualToSize(size,self.AxsLiquidifyTabBarUIKitNative_cachedMeshSize)) return NO;
    if (self.AxsLiquidifyTabBarUIKitNative_contentView.layer.superlayer!=self.layer ||
        self.AxsLiquidifyTabBarUIKitNative_backdropLayer.superlayer!=self.AxsLiquidifyTabBarUIKitNative_contentView.layer ||
        ![self.AxsLiquidifyTabBarUIKitNative_backdropLayer isKindOfClass:NSClassFromString(@"CABackdropLayer")]) return NO;
    double blur=self.blurRadiusOverride ? self.blurRadiusOverride.doubleValue :
        AxsLiquidifyTabBarUIKitNative_GlassBlur(self.AxsLiquidifyTabBarUIKitNative_cachedStyle,0,self.AxsLiquidifyTabBarUIKitNative_configurationNumbers);
    if (!AxsLiquidifyTabBarUIKitNativeFilterStructure(self.AxsLiquidifyTabBarUIKitNative_backdropLayer,self.AxsLiquidifyTabBarUIKitNative_cachedStyle==0 || self.backdropColorMatrixOverride.count==20,blur)) return NO;
    @try {
        id mesh=[self.AxsLiquidifyTabBarUIKitNative_backdropLayer valueForKey:@"meshTransform"];
        return AxsLiquidifyTabBarUIKitNativeAttachedMeshMatches(mesh,self.AxsLiquidifyTabBarUIKitNative_cachedMeshTransform);
    } @catch (NSException *exception) { (void)exception; return NO; }
}
- (void)axs_liquidifyTabBarUpdateForHost:(UIView *)host style:(NSInteger)style {
    if (![NSThread isMainThread]) return;
    self.layer.hidden=YES;
    CGSize size=self.bounds.size;
    if (!host || !isfinite(size.width) || !isfinite(size.height) || size.width<=1 || size.height<=1 ||
        !isfinite(host.layer.cornerRadius) || !isfinite(self.bounds.origin.x) || !isfinite(self.bounds.origin.y) ||
        (style!=0 && style!=1)) { _AxsLiquidifyTabBarUIKitNative_filtersConfigured=NO; return; }
    self.AxsLiquidifyTabBarUIKitNative_usesTabBarPreferences=NO; self.AxsLiquidifyTabBarUIKitNative_usesLockScreenCoverPreferences=NO;
    @try {
        if (!_AxsLiquidifyTabBarUIKitNative_filtersConfigured) [self AxsLiquidifyTabBarUIKitNative_cc_installBackdropFiltersForStyle:style];
        [self AxsLiquidifyTabBarUIKitNative_updateForHostView:host preferredStyle:style sourceView:nil];
        self.layer.hidden=![self axs_liquidifyTabBarNativeReady];
    } @catch (NSException *exception) { (void)exception; _AxsLiquidifyTabBarUIKitNative_filtersConfigured=NO; self.layer.hidden=YES; }
}

// Used only by explicit non-Dock route owners after an update readback failed.
// Cached geometry can still match after UIKit/CA has reset the live filter/mesh.
// Reinstall once in the same transaction; never enqueue retries or relax readiness.
- (BOOL)axs_liquidifyTabBarRebuildForHost:(UIView *)host style:(NSInteger)style {
    if (![NSThread isMainThread] || !host || (style!=0 && style!=1)) return NO;
    _AxsLiquidifyTabBarUIKitNative_filtersConfigured=NO;
    self.AxsLiquidifyTabBarUIKitNative_cachedMeshSize=CGSizeZero;
    self.AxsLiquidifyTabBarUIKitNative_cachedShellPrepared=NO;
    [self axs_liquidifyTabBarUpdateForHost:host style:style];
    return [self axs_liquidifyTabBarNativeReady];
}

// ARC emits original .cxx_destruct (0x19658) for the 31 strong ivars, in reverse declaration order.
@end
