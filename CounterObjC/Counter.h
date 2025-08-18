//
//  Counter.h
//  Counter
//
//  Created by Matthew Yuen on 17/8/2025.
//
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>

NS_ASSUME_NONNULL_BEGIN

@interface Counter : NSManagedObject

@property(class, readonly, nonnull) NSArray<NSSortDescriptor *> *defaultSortDescriptors;

@end

NS_ASSUME_NONNULL_END

#import "Counter+CoreDataProperties.h"
