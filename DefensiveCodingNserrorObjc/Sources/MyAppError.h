#import <Foundation/Foundation.h>

extern NSString *const MyAppErrorDomain;

typedef NS_ENUM(NSInteger, MyAppErrorCode) {
    MyAppErrorCodeUnknown = 0,
    MyAppErrorCodeNetworkUnavailable = 1,
    MyAppErrorCodeInvalidResponse = 2,
    MyAppErrorCodeFileMissing = 3,
    MyAppErrorCodeOperationFailed = 4,
    MyAppErrorCodeInvalidFormat = 5,
    MyAppErrorCodeValueOutOfRange = 6,
};

@interface MyAppError : NSObject

+ (NSError *)errorWithCode:(MyAppErrorCode)code
               description:(NSString *)description
           underlyingError:(NSError *)underlying;

+ (void)logError:(NSError *)error;

@end