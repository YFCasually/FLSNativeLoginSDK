#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@class CLUIConfigure;

/// 厂商回调可能位于后台线程。桥接层只向主线程交付必要的布尔值和临时凭据。
void FLSCarrierInitialize(NSString *appID, NS_SWIFT_UI_ACTOR void (^complete)(BOOL));
void FLSCarrierPrefetch(NS_SWIFT_UI_ACTOR void (^complete)(BOOL));
void FLSCarrierOpen(CLUIConfigure *config, NS_SWIFT_UI_ACTOR void (^opened)(BOOL),
                   NS_SWIFT_UI_ACTOR void (^result)(NSString *_Nullable token, NSInteger code));
void FLSCarrierClose(NS_SWIFT_UI_ACTOR void (^complete)(void));

/// 监听当前授权页生命周期、实际勾选动作；返回对象由本次尝试持有。
NSObject *FLSCarrierObserve(NS_SWIFT_UI_ACTOR void (^page)(UIViewController *),
                           NS_SWIFT_UI_ACTOR void (^checked)(BOOL, BOOL));
NS_ASSUME_NONNULL_END
