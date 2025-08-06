//
//  WebViewController.m
//  KKDollar-iOS
//
//  Created by Bhadresh on 12/11/24.
//

#import "WebViewController.h"
#import "KKDollar_iOS-Swift.h"

@interface WebViewController ()
@property (weak, nonatomic) IBOutlet UIView *viewContainer;
@property (strong, nonatomic) WKWebView *webView;
@property (weak, nonatomic) IBOutlet UILabel *lblTitle;
@property (weak, nonatomic) IBOutlet UIProgressView *progressView;
@property (weak, nonatomic) IBOutlet UIButton *btnback;
@end

@implementation WebViewController
    NSInteger remainingTime = 5;
    NSTimer *timer;

- (void)viewDidLoad {
    [super viewDidLoad];
    if (_shouldDisableBackButton) {
        remainingTime = 7;
        [self startTimer];
    } else {
        remainingTime = 0;
    }
    AppDelegate* appDele =(AppDelegate*)[[UIApplication sharedApplication] delegate];
    if (_allowLandscape) {
        appDele.isRotateScreen = YES;
    } else {
        appDele.isRotateScreen = NO;
    }
    
    WKWebViewConfiguration *config = [[WKWebViewConfiguration alloc] init];
    WKPreferences *preference = [[WKPreferences alloc] init];
    
    // Set the minimum font size, JavaScript, and other preferences
    preference.minimumFontSize = 0;
    preference.javaScriptEnabled = YES;
    preference.javaScriptCanOpenWindowsAutomatically = YES;
    config.preferences = preference;
    
    // Configure media playback settings
    config.allowsInlineMediaPlayback = YES;
//    config.mediaTypesRequiringUserActionForPlayback = WKAudiovisualMediaTypeAll; // Require user action
    config.mediaTypesRequiringUserActionForPlayback = WKAudiovisualMediaTypeNone; // Allow autoplay
    config.allowsPictureInPictureMediaPlayback = YES;
    config.applicationNameForUserAgent = @"ipad";
    
    // Inject viewport meta tag to adapt text size
    NSString *jSString = @"var meta = document.createElement('meta'); "
    "meta.setAttribute('name', 'viewport'); "
//    "meta.setAttribute('content', 'width=device-width, minimum-scale=0.1, maximum-scale=1, user-scalable=no'); "
    "document.getElementsByTagName('head')[0].appendChild(meta);";
    
    WKUserScript *wkUScript = [[WKUserScript alloc] initWithSource:jSString
                                                     injectionTime:WKUserScriptInjectionTimeAtDocumentEnd
                                                  forMainFrameOnly:YES];
    [config.userContentController addUserScript:wkUScript];
    // Autoplay script
      NSString *autoPlayScript = @"var videos = document.querySelectorAll('video');"
                                 "videos.forEach(function(video) {"
                                 "    video.setAttribute('autoplay', '');"
                                 "    video.setAttribute('muted', '');"
                                 "    video.play();"
                                 "});";

      WKUserScript *autoplayScript = [[WKUserScript alloc] initWithSource:autoPlayScript
                                                             injectionTime:WKUserScriptInjectionTimeAtDocumentEnd
                                                          forMainFrameOnly:YES];
      [config.userContentController addUserScript:autoplayScript];
    self.webView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    // Initialize the WKWebView with the custom configuration
//    self.webView = [[WKWebView alloc] initWithFrame:self.view.bounds configuration:config];
    // MARK: added this to fix web view in screen height, KKR-6866
    self.webView = [[WKWebView alloc] initWithFrame:CGRectZero configuration:config];
      self.webView.translatesAutoresizingMaskIntoConstraints = NO;
      [self.viewContainer addSubview:self.webView];
    [NSLayoutConstraint activateConstraints:@[
            [self.webView.leadingAnchor constraintEqualToAnchor:self.viewContainer.leadingAnchor],
            [self.webView.trailingAnchor constraintEqualToAnchor:self.viewContainer.trailingAnchor],
            [self.webView.topAnchor constraintEqualToAnchor:self.viewContainer.topAnchor],
            [self.webView.bottomAnchor constraintEqualToAnchor:self.viewContainer.bottomAnchor]
        ]];
//    self.webView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
 
    [self.webView addObserver:self
                   forKeyPath:NSStringFromSelector(@selector(estimatedProgress))
                      options:0
                      context:nil];
    if(_gameTitle == nil || [_gameTitle  isEqual: @""]){
        [self.webView addObserver:self
                       forKeyPath:@"title"
                          options:NSKeyValueObservingOptionNew
                          context:nil];
    } else {
        [self.lblTitle setText: _gameTitle];
    }
    
    
    if ([_gameContentType.lowercaseString isEqualToString:@"html"]) { // Load content
        [self.webView loadHTMLString:self.urlString ?: @"<html><body><p>Empty HTML</p></body></html>" baseURL:nil];
    } else { // Load a URL
        NSURL *url = [NSURL URLWithString:self.urlString];
        if (url) {
            NSURLRequest *request = [NSURLRequest requestWithURL:url];
            [self.webView loadRequest:request];
        } else {
            NSLog(@"❌ Invalid URL");
        }
    }
}

- (void)observeValueForKeyPath:(NSString *)keyPath
                      ofObject:(id)object
                        change:(NSDictionary<NSKeyValueChangeKey,id> *)change
                       context:(void *)context{
    
    if ([keyPath isEqualToString:NSStringFromSelector(@selector(estimatedProgress))]
        && object == _webView) {
        
        self.progressView.progress = _webView.estimatedProgress;
        if (_webView.estimatedProgress >= 1.0f) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                self.progressView.progress = 0;
            });
        }
        
    }else if([keyPath isEqualToString:@"title"]
             && object == self.webView && _gameTitle == nil){
        self.title = self.webView.title;
    }else{
        [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
    }
    
    if ([keyPath isEqualToString:@"contentSize"]) {
        dispatch_async(dispatch_get_global_queue(0,0), ^{
            [self.webView evaluateJavaScript:@"document.documentElement.offsetHeight" completionHandler:^(id _Nullable result, NSError * _Nullable error) {
                
            }];
        });
    }
}

- (IBAction)didTapBackButton:(id)sender {
    [SwiftUIAlertPresenter presentAlertOn:self
                     disableConfirmButton: true
                            remainingTime: remainingTime
                                onOkayTap:^{
        [self dismissViewControllerAnimated:YES completion:nil];
    }
                              onCancelTap:^{
        AppDelegate* appDele =(AppDelegate*)[[UIApplication sharedApplication] delegate];
        appDele.isRotateScreen = NO;
        [UIViewController attemptRotationToDeviceOrientation];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.05 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//            [self dismissViewControllerAnimated:YES completion:nil];
            [self dismissViewControllerAnimated:YES completion:nil];
            if (self.onDismiss) {
                    self.onDismiss(); // Call the block
                }
        });
    }];
}

- (void)startTimer {
    NSLog(@"Start timer....");
    // Create a repeating timer that fires every second
    timer = [NSTimer scheduledTimerWithTimeInterval:1.0
                                             target:self
                                           selector:@selector(updateTimer)
                                           userInfo:nil
                                            repeats:YES];
}
- (void)updateTimer {
    // Increment the counter and log it
    
    // Example: Stop timer after 10 seconds
    if (remainingTime <= 0) {
        [self stopTimer];
    }
    remainingTime -= 1;
}

- (void)stopTimer {
    // Invalidate the timer
    if (timer) {
        [timer invalidate];
        timer = nil;
    }
}
- (void)dealloc {
    
    [self.webView removeObserver:self forKeyPath:NSStringFromSelector(@selector(estimatedProgress))];
    if(_gameTitle == nil){
        [self.webView removeObserver:self forKeyPath:NSStringFromSelector(@selector(title))];
    }
    
    [self.webView stopLoading];
    [self.webView setNavigationDelegate:nil];
}

@end
