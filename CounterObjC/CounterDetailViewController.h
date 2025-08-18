//
//  CounterDetailViewController.h
//  CounterObjC
//
//  Created by Matthew Yuen on 18/8/2025.
//

#import <UIKit/UIKit.h>
#import <CoreData/CoreData.h>

#import "CoreDataStack.h"

NS_ASSUME_NONNULL_BEGIN

@interface CounterDetailViewController : UIViewController

// MARK: Dependencies
@property(nonatomic, null_unspecified) CoreDataStack *coreDataStack;
@property(nonatomic, null_unspecified) NSManagedObjectID *counterID;

// MARK: Connections
@property(nonatomic, weak) IBOutlet UILabel *counterLabel;

- (IBAction)addButtonTapped:(id)sender;
- (IBAction)removeButtonTapped:(id)sender;

@end

NS_ASSUME_NONNULL_END
