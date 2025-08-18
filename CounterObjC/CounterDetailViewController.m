//
//  CounterDetailViewController.m
//  CounterObjC
//
//  Created by Matthew Yuen on 18/8/2025.
//

#import "CounterDetailViewController.h"

#import "Counter.h"

/// Context for KVO
static void * const CounterDetailViewControllerContext = (void *)&CounterDetailViewControllerContext;

@interface CounterDetailViewController ()

// MARK: Core Data
@property(nonatomic, readonly, null_unspecified) NSManagedObjectContext *context;
@property(nonatomic, null_unspecified) Counter *counter;
- (void)loadCounter;
- (void)contextDidChange:(NSNotification *)notification;

// MARK: Configuration
- (void)configure;

@end

@implementation CounterDetailViewController

// MARK: - View Lifecycle

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self configure];
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
}


// MARK: - Actions

- (IBAction)addButtonTapped:(id)sender {
    self.counter.count += 1;
}

- (IBAction)removeButtonTapped:(id)sender {
    self.counter.count -= 1;
}


// MARK: - Core Data

- (NSManagedObjectContext *)context {
    return self.coreDataStack.persistentContainer.viewContext;
}

- (void)setCounterID:(NSManagedObjectID *)counterID {
    _counterID = counterID;
    if (_counterID && self.viewLoaded) {
        [self loadCounter];
    }
}

- (void)loadCounter {
    self.counter = [self.context objectWithID:self.counterID];
    
    self.counterLabel.text = [NSString stringWithFormat:@"%lld", self.counter.count];
    self.navigationItem.title = self.counter.name;
    
    [self.counter addObserver:self
                   forKeyPath:@"count"
                      options:0
                      context:CounterDetailViewControllerContext];
    
    [self.context addObserver:self
                   forKeyPath:@"name"
                      options:0
                      context:CounterDetailViewControllerContext];
    
    [NSNotificationCenter.defaultCenter addObserver:self
                                           selector:@selector(contextDidChange:)
                                               name:NSManagedObjectContextObjectsDidChangeNotification
                                             object:self.context];
}

/// Respond to context changes
///
/// This is used to detect when the currently viewed object is deleted, so the detail view can be dismissed.
- (void)contextDidChange:(NSNotification *)notification {
    NSDictionary *userInfo = notification.userInfo;
    if (!userInfo) return;
    NSSet<NSManagedObject *> *deletedObjects = [userInfo objectForKey:NSDeletedObjectsKey];
    if (!deletedObjects) return;
    if (![deletedObjects containsObject:self.counter]) return;
    self.counterID = nil;
    [self.navigationController popViewControllerAnimated:YES];
}


// MARK: - KVO

- (void)observeValueForKeyPath:(NSString *)keyPath
                      ofObject:(id)object
                        change:(NSDictionary<NSKeyValueChangeKey,id> *)change
                       context:(void *)context {
    
    if (context != CounterDetailViewControllerContext) {
        [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
        return;
    }
    
    if ([keyPath isEqualToString:@"count"]) {
        self.counterLabel.text = [NSString stringWithFormat:@"%lld", self.counter.count];
    } else if ([keyPath isEqualToString:@"name"]) {
        self.navigationItem.title = self.counter.name;
    }
    
}


// MARK: - Configuration

- (void)configure {
    [self loadCounter];
}

@end
