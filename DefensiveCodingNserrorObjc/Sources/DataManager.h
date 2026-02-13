#import <Foundation/Foundation.h>

@interface DataManager : NSObject

@property (nonatomic, copy) NSString *configPath;

- (BOOL)saveData:(NSData *)data toPath:(NSString *)path error:(NSError **)error;
- (BOOL)loadConfiguration:(NSError **)error;
- (BOOL)performMultiStepOperation:(NSError **)error;
- (void)loadDataWithCompletion:(void (^)(NSData *, NSError *))completion;

@end