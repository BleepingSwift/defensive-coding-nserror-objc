#import <UIKit/UIKit.h>

@interface ErrorHandler : NSObject

- (void)handleError:(NSError *)error presenter:(UIViewController *)presenter;

@end