#import "ErrorHandler.h"
#import "MyAppError.h"

@implementation ErrorHandler

#pragma mark - Domain-Based Handling (Code Block 5)

- (void)handleError:(NSError *)error presenter:(UIViewController *)presenter {
    [MyAppError logError:error];

    if ([error.domain isEqualToString:NSURLErrorDomain]) {
        switch (error.code) {
            case NSURLErrorNotConnectedToInternet:
                [self showAlert:@"Offline" message:@"You appear to be offline. Check your connection and try again." presenter:presenter];
                return;
            case NSURLErrorTimedOut:
                [self showAlert:@"Timed Out" message:@"The request timed out. Would you like to retry?" presenter:presenter];
                return;
            default:
                break;
        }
    }

    if ([error.domain isEqualToString:NSCocoaErrorDomain]) {
        if (error.code == NSFileNoSuchFileError || error.code == NSFileReadNoSuchFileError) {
            [self showAlert:@"File Missing" message:@"The requested file could not be found." presenter:presenter];
            return;
        }
    }

    if ([error.domain isEqualToString:MyAppErrorDomain]) {
        switch (error.code) {
            case MyAppErrorCodeFileMissing:
                [self showAlert:@"File Missing" message:error.localizedDescription presenter:presenter];
                return;
            case MyAppErrorCodeOperationFailed:
                [self showAlert:@"Operation Failed" message:error.localizedDescription presenter:presenter];
                return;
            default:
                break;
        }
    }

    [self showAlert:@"Error" message:error.localizedDescription presenter:presenter];
}

- (void)showAlert:(NSString *)title message:(NSString *)message presenter:(UIViewController *)presenter {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title
                                                                  message:message
                                                           preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [presenter presentViewController:alert animated:YES completion:nil];
}

@end