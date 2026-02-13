#import "ViewController.h"
#import "MyAppError.h"
#import "DataManager.h"
#import "ErrorHandler.h"

@interface ViewController () <UITableViewDataSource, UITableViewDelegate>

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) UITextView *logView;
@property (nonatomic, strong) DataManager *dataManager;
@property (nonatomic, strong) ErrorHandler *errorHandler;
@property (nonatomic, strong) NSArray<NSString *> *demos;
@property (nonatomic, strong) NSMutableString *logText;

@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"NSError Patterns";
    self.view.backgroundColor = [UIColor systemBackgroundColor];

    _dataManager = [[DataManager alloc] init];
    _errorHandler = [[ErrorHandler alloc] init];
    _logText = [NSMutableString string];

    _demos = @[
        @"Check return value (not error)",
        @"Save nil data (error propagation)",
        @"Load missing config (chained errors)",
        @"Multi-step with rollback",
        @"Async load with completion",
        @"NSParameterAssert demo",
        @"Domain-based error handling",
        @"Clear log"
    ];

    [self setupUI];
}

- (void)setupUI {
    _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStyleInsetGrouped];
    _tableView.translatesAutoresizingMaskIntoConstraints = NO;
    _tableView.dataSource = self;
    _tableView.delegate = self;
    [_tableView registerClass:[UITableViewCell class] forCellReuseIdentifier:@"Cell"];
    [self.view addSubview:_tableView];

    UILabel *logLabel = [[UILabel alloc] init];
    logLabel.translatesAutoresizingMaskIntoConstraints = NO;
    logLabel.text = @"Output Log";
    logLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
    [self.view addSubview:logLabel];

    _logView = [[UITextView alloc] init];
    _logView.translatesAutoresizingMaskIntoConstraints = NO;
    _logView.editable = NO;
    _logView.font = [UIFont fontWithName:@"Menlo" size:12];
    _logView.backgroundColor = [UIColor secondarySystemBackgroundColor];
    _logView.layer.cornerRadius = 8;
    _logView.textContainerInset = UIEdgeInsetsMake(8, 8, 8, 8);
    [self.view addSubview:_logView];

    [NSLayoutConstraint activateConstraints:@[
        [_tableView.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [_tableView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_tableView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [_tableView.heightAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.heightAnchor multiplier:0.5],

        [logLabel.topAnchor constraintEqualToAnchor:_tableView.bottomAnchor constant:8],
        [logLabel.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:20],

        [_logView.topAnchor constraintEqualToAnchor:logLabel.bottomAnchor constant:4],
        [_logView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:16],
        [_logView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-16],
        [_logView.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor constant:-8],
    ]];
}

#pragma mark - UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.demos.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"Cell" forIndexPath:indexPath];
    cell.textLabel.text = self.demos[indexPath.row];
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    return cell;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return @"Tap a pattern to see it in action";
}

#pragma mark - UITableViewDelegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];

    switch (indexPath.row) {
        case 0: [self demoCheckReturnValue]; break;
        case 1: [self demoSaveNilData]; break;
        case 2: [self demoLoadMissingConfig]; break;
        case 3: [self demoMultiStep]; break;
        case 4: [self demoAsyncLoad]; break;
        case 5: [self demoParameterAssert]; break;
        case 6: [self demoDomainBasedHandling]; break;
        case 7:
            self.logText = [NSMutableString string];
            self.logView.text = @"";
            break;
    }
}

#pragma mark - Demo: Check Return Value (Code Block 1)

- (void)demoCheckReturnValue {
    [self appendLog:@"--- Check Return Value ---"];

    NSString *fakePath = @"/nonexistent/file.txt";

    // Right way: check the return value, not the error
    NSError *error;
    NSData *data = [NSData dataWithContentsOfFile:fakePath options:0 error:&error];
    if (!data) {
        [self appendLog:[NSString stringWithFormat:@"Correct: checked return value first"]];
        [self appendLog:[NSString stringWithFormat:@"Error: %@", error.localizedDescription]];
        return;
    }

    [self appendLog:@"Data loaded successfully"];
}

#pragma mark - Demo: Save Nil Data (Code Block 2)

- (void)demoSaveNilData {
    [self appendLog:@"--- Save Nil Data ---"];

    NSError *error;
    NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    NSString *path = [docs stringByAppendingPathComponent:@"test.dat"];

    // Pass nil data to trigger the guard clause
    BOOL success = [self.dataManager saveData:nil toPath:path error:&error];

    if (!success) {
        [self appendLog:[NSString stringWithFormat:@"Save failed (expected): %@", error.localizedDescription]];
        [self appendLog:[NSString stringWithFormat:@"Domain: %@, Code: %ld", error.domain, (long)error.code]];
    }

    // Now save real data
    NSData *realData = [@"Hello, World!" dataUsingEncoding:NSUTF8StringEncoding];
    error = nil;
    success = [self.dataManager saveData:realData toPath:path error:&error];

    if (success) {
        [self appendLog:@"Save with valid data succeeded"];
    } else {
        [self appendLog:[NSString stringWithFormat:@"Unexpected failure: %@", error.localizedDescription]];
    }
}

#pragma mark - Demo: Load Missing Config (Code Blocks 3 & 4)

- (void)demoLoadMissingConfig {
    [self appendLog:@"--- Load Missing Config ---"];

    NSError *error;
    BOOL success = [self.dataManager loadConfiguration:&error];

    if (!success) {
        [self appendLog:[NSString stringWithFormat:@"Load failed: %@", error.localizedDescription]];
        [self appendLog:[NSString stringWithFormat:@"Domain: %@, Code: %ld", error.domain, (long)error.code]];

        // Walk the underlying error chain (Code Block 10)
        NSError *underlying = error.userInfo[NSUnderlyingErrorKey];
        while (underlying) {
            [self appendLog:[NSString stringWithFormat:@"  Caused by: %@ (%@ %ld)",
                             underlying.localizedDescription,
                             underlying.domain,
                             (long)underlying.code]];
            underlying = underlying.userInfo[NSUnderlyingErrorKey];
        }
    }
}

#pragma mark - Demo: Multi-Step with Rollback (Code Block 8)

- (void)demoMultiStep {
    [self appendLog:@"--- Multi-Step Operation ---"];

    NSError *error;
    BOOL success = [self.dataManager performMultiStepOperation:&error];

    if (success) {
        [self appendLog:@"All three steps completed successfully"];
    } else {
        [self appendLog:[NSString stringWithFormat:@"Operation failed: %@", error.localizedDescription]];
        [MyAppError logError:error];
    }
}

#pragma mark - Demo: Async Load (Code Block 9)

- (void)demoAsyncLoad {
    [self appendLog:@"--- Async Load ---"];
    [self appendLog:@"Loading asynchronously..."];

    [self.dataManager loadDataWithCompletion:^(NSData *data, NSError *error) {
        if (data) {
            [self appendLog:[NSString stringWithFormat:@"Loaded %lu bytes", (unsigned long)data.length]];
        } else {
            [self appendLog:[NSString stringWithFormat:@"Async load failed: %@", error.localizedDescription]];
            [self appendLog:@"(This is expected since no config file exists yet)"];
        }
    }];
}

#pragma mark - Demo: NSParameterAssert (Code Block 7)

- (void)demoParameterAssert {
    [self appendLog:@"--- NSParameterAssert ---"];

    // Show that valid input works
    [self setName:@"Valid Name"];
    [self appendLog:@"setName: with valid input succeeded"];

    // Attempting nil or empty would trigger NSParameterAssert and crash in debug,
    // so we demonstrate the concept without actually crashing
    [self appendLog:@"Calling setName:nil would trigger NSParameterAssert"];
    [self appendLog:@"In debug builds this crashes immediately, catching bugs early"];
    [self appendLog:@"In release builds the assert is stripped out"];
}

- (void)setName:(NSString *)name {
    NSParameterAssert(name != nil);
    NSParameterAssert(name.length > 0);
    // In a real app, _name = [name copy];
    NSLog(@"Name set to: %@", name);
}

#pragma mark - Demo: Domain-Based Handling (Code Blocks 5 & 6)

- (void)demoDomainBasedHandling {
    [self appendLog:@"--- Domain-Based Handling ---"];

    // Simulate a network timeout error
    NSError *timeoutError = [NSError errorWithDomain:NSURLErrorDomain
                                                code:NSURLErrorTimedOut
                                            userInfo:@{NSLocalizedDescriptionKey: @"The request timed out."}];

    [self appendLog:[NSString stringWithFormat:@"Handling NSURLErrorTimedOut..."]];
    [self.errorHandler handleError:timeoutError presenter:self];

    // Simulate a custom domain error
    NSError *appError = [MyAppError errorWithCode:MyAppErrorCodeFileMissing
                                      description:@"Configuration file not found at expected path"
                                  underlyingError:nil];

    [self appendLog:[NSString stringWithFormat:@"Handling MyAppErrorCodeFileMissing..."]];
    [self.errorHandler handleError:appError presenter:self];
}

#pragma mark - Logging

- (void)appendLog:(NSString *)message {
    [self.logText appendFormat:@"%@\n", message];
    self.logView.text = [self.logText copy];

    // Scroll to bottom
    if (self.logView.text.length > 0) {
        NSRange bottom = NSMakeRange(self.logView.text.length - 1, 1);
        [self.logView scrollRangeToVisible:bottom];
    }
}

@end