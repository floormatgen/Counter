//
//  CountersListViewController.h
//  CounterObjC
//
//  Created by Matthew Yuen on 18/8/2025.
//

#import <UIKit/UIKit.h>

#import "CoreDataStack.h"

typedef NS_ENUM(NSInteger, CountersListViewControllerSection) {
    CountersListViewControllerSectionMain = 0,
};

NS_ASSUME_NONNULL_BEGIN

@interface CountersListViewController : UIViewController

// MARK: Dependencies
@property(nonatomic, null_unspecified) CoreDataStack *coreDataStack;

// MARK: Actions
- (IBAction)didTapAddButton:(id)sender;

@end

NS_ASSUME_NONNULL_END
