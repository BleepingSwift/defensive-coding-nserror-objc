#import "MyAppError.h"

NSString *const MyAppErrorDomain = @"com.myapp.error";

@implementation MyAppError

+ (NSError *)errorWithCode:(MyAppErrorCode)code
               description:(NSString *)description
           underlyingError:(NSError *)underlying {
    NSMutableDictionary *userInfo = [NSMutableDictionary dictionary];
    userInfo[NSLocalizedDescriptionKey] = description;

    if (underlying) {
        userInfo[NSUnderlyingErrorKey] = underlying;
    }

    return [NSError errorWithDomain:MyAppErrorDomain code:code userInfo:userInfo];
}

+ (void)logError:(NSError *)error {
    NSMutableString *log = [NSMutableString stringWithFormat:@"Error: %@ (%@ %ld)",
                            error.localizedDescription,
                            error.domain,
                            (long)error.code];

    NSError *underlying = error.userInfo[NSUnderlyingErrorKey];
    while (underlying) {
        [log appendFormat:@"\n  Caused by: %@ (%@ %ld)",
         underlying.localizedDescription,
         underlying.domain,
         (long)underlying.code];
        underlying = underlying.userInfo[NSUnderlyingErrorKey];
    }

    NSLog(@"%@", log);
}

@end