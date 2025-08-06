//
//  WebViewController.h
//  KKDollar-iOS
//
//  Created by Bhadresh on 12/11/24.
//

#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface WebViewController : UIViewController

@property (nonatomic ,copy) NSString *urlString;
@property (nonatomic ,copy) NSString *gameTitle;
@property (nonatomic ,assign)BOOL allowLandscape;
@property (nonatomic ,copy) NSString *gameContentType;
@property (nonatomic, copy, nullable) void (^onDismiss)(void); // Block property
@property (nonatomic, assign) BOOL shouldDisableBackButton; 
@end

NS_ASSUME_NONNULL_END
