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

// MARK: Configuration
- (void)configure;

@end

@implementation CounterDetailViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self configure];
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
