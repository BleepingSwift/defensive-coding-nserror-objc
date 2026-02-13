#import "DataManager.h"
#import "MyAppError.h"

@interface DataManager ()

@property (nonatomic, strong) dispatch_queue_t queue;

@end

@implementation DataManager

- (instancetype)init {
    self = [super init];
    if (self) {
        _queue = dispatch_queue_create("com.myapp.datamanager", DISPATCH_QUEUE_SERIAL);

        NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
        _configPath = [docs stringByAppendingPathComponent:@"config.plist"];
    }
    return self;
}

#pragma mark - Save Data (Code Block 2)

- (BOOL)saveData:(NSData *)data toPath:(NSString *)path error:(NSError **)error {
    if (!data) {
        if (error) {
            *error = [NSError errorWithDomain:@"MyAppDomain"
                                         code:100
                                     userInfo:@{NSLocalizedDescriptionKey: @"Data cannot be nil"}];
        }
        return NO;
    }

    NSError *writeError;
    BOOL success = [data writeToFile:path options:NSDataWritingAtomic error:&writeError];

    if (!success && error) {
        *error = writeError;
    }

    return success;
}

#pragma mark - Load Configuration (Code Block 4)

- (BOOL)loadConfiguration:(NSError **)error {
    NSError *readError;
    NSData *data = [NSData dataWithContentsOfFile:self.configPath
                                          options:0
                                            error:&readError];
    if (!data) {
        if (error) {
            *error = [MyAppError errorWithCode:MyAppErrorCodeFileMissing
                                   description:@"Could not load configuration file"
                               underlyingError:readError];
        }
        return NO;
    }
    return YES;
}

#pragma mark - Multi-Step Operation (Code Block 8)

- (BOOL)performMultiStepOperation:(NSError **)error {
    NSError *stepError;

    if (![self stepOne:&stepError]) {
        if (error) *error = stepError;
        return NO;
    }

    if (![self stepTwo:&stepError]) {
        if (error) {
            *error = [MyAppError errorWithCode:MyAppErrorCodeOperationFailed
                                   description:@"Step two failed"
                               underlyingError:stepError];
        }
        [self rollbackStepOne];
        return NO;
    }

    if (![self stepThree:&stepError]) {
        if (error) {
            *error = [MyAppError errorWithCode:MyAppErrorCodeOperationFailed
                                   description:@"Step three failed"
                               underlyingError:stepError];
        }
        [self rollbackStepTwo];
        [self rollbackStepOne];
        return NO;
    }

    return YES;
}

- (BOOL)stepOne:(NSError **)error {
    NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    NSString *path = [docs stringByAppendingPathComponent:@"step1.tmp"];
    BOOL ok = [@"step1" writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:error];
    return ok;
}

- (BOOL)stepTwo:(NSError **)error {
    NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    NSString *path = [docs stringByAppendingPathComponent:@"step2.tmp"];
    BOOL ok = [@"step2" writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:error];
    return ok;
}

- (BOOL)stepThree:(NSError **)error {
    NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    NSString *path = [docs stringByAppendingPathComponent:@"step3.tmp"];
    BOOL ok = [@"step3" writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:error];
    return ok;
}

- (void)rollbackStepOne {
    NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    [[NSFileManager defaultManager] removeItemAtPath:[docs stringByAppendingPathComponent:@"step1.tmp"] error:nil];
    NSLog(@"Rolled back step one");
}

- (void)rollbackStepTwo {
    NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    [[NSFileManager defaultManager] removeItemAtPath:[docs stringByAppendingPathComponent:@"step2.tmp"] error:nil];
    NSLog(@"Rolled back step two");
}

#pragma mark - Async Loading (Code Block 9)

- (void)loadDataWithCompletion:(void (^)(NSData *, NSError *))completion {
    dispatch_async(self.queue, ^{
        NSError *loadError;
        NSData *data = [self loadSynchronously:&loadError];

        dispatch_async(dispatch_get_main_queue(), ^{
            completion(data, loadError);
        });
    });
}

- (NSData *)loadSynchronously:(NSError **)error {
    NSError *readError;
    NSData *data = [NSData dataWithContentsOfFile:self.configPath options:0 error:&readError];
    if (!data && error) {
        *error = [MyAppError errorWithCode:MyAppErrorCodeFileMissing
                               description:@"Failed to load data synchronously"
                           underlyingError:readError];
    }
    return data;
}

@end