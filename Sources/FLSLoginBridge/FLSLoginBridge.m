#import "FLSLoginBridge.h"
#import <CL_ShanYanSDK/CL_ShanYanSDK.h>

void FLSCarrierInitialize(NSString *appID, void (^complete)(BOOL)) {
    [CLShanYanSDKManager printConsoleEnable:NO];
    [CLShanYanSDKManager forbiddenFullLogReport:YES];
    [CLShanYanSDKManager setPreGetPhonenumberTimeOut:4];
    [CLShanYanSDKManager setPreGetPhonenumberUseCacheIfNoCellularNetwork:NO];
    [CLShanYanSDKManager initWithAppId:appID complete:^(CLCompleteResult *r) {
        BOOL success = r.error == nil;
        dispatch_async(dispatch_get_main_queue(), ^{ complete(success); });
    }];
}

void FLSCarrierPrefetch(void (^complete)(BOOL)) {
    if (![CLShanYanSDKManager checkAuthEnable]) { complete(NO); return; }
    [CLShanYanSDKManager preGetPhonenumber:^(CLCompleteResult *r) {
        BOOL success = r.error == nil;
        dispatch_async(dispatch_get_main_queue(), ^{ complete(success); });
    }];
}

void FLSCarrierOpen(CLUIConfigure *config, void (^opened)(BOOL), void (^result)(NSString *, NSInteger)) {
    [CLShanYanSDKManager quickAuthLoginWithConfigure:config openLoginAuthListener:^(CLCompleteResult *r) {
        BOOL success = r.error == nil;
        dispatch_async(dispatch_get_main_queue(), ^{ opened(success); });
    } oneKeyLoginListener:^(CLCompleteResult *r) {
        NSString *token = r.error == nil && [r.data[@"token"] isKindOfClass:NSString.class] ? r.data[@"token"] : nil;
        NSInteger code = r.code;
        dispatch_async(dispatch_get_main_queue(), ^{ result(token, code); });
    }];
}

void FLSCarrierClose(void (^complete)(void)) {
    if (![CLShanYanSDKManager authNavigationController]) { complete(); return; }
    [CLShanYanSDKManager finishAuthControllerAnimated:NO Completion:^{
        dispatch_async(dispatch_get_main_queue(), complete);
    }];
}

/// 厂商代理是全局入口，业务层同一时间只允许一场授权。
@interface FLSCarrierObserver : NSObject <CLShanYanSDKManagerDelegate>
@property(nonatomic, copy) void (^page)(UIViewController *);
@property(nonatomic, copy) void (^checked)(BOOL, BOOL);
@end

@implementation FLSCarrierObserver
- (void)clShanYanSDKManagerAuthPageCompleteViewDidLoad:(UIViewController *)vc currentTelecom:(NSString *)op
                                                 object:(NSObject *)object userInfo:(NSDictionary *)info {
    if (NSThread.isMainThread) self.page(vc);
    else dispatch_async(dispatch_get_main_queue(), ^{ self.page(vc); });
}
- (void)clShanYanActionListener:(NSInteger)type code:(NSInteger)code message:(NSString *)message {
    if (type != 2 && type != 3) return;
    if (NSThread.isMainThread) self.checked(code == 1, type == 3);
    else dispatch_async(dispatch_get_main_queue(), ^{ self.checked(code == 1, type == 3); });
}
@end

NSObject *FLSCarrierObserve(void (^page)(UIViewController *), void (^checked)(BOOL, BOOL)) {
    FLSCarrierObserver *observer = [FLSCarrierObserver new];
    observer.page = page;
    observer.checked = checked;
    [CLShanYanSDKManager setCLShanYanSDKManagerDelegate:observer];
    return observer;
}
