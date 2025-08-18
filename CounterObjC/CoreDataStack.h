//
//  CoreDataStack.h
//  CounterObjC
//
//  Created by Matthew Yuen on 18/8/2025.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>

NS_ASSUME_NONNULL_BEGIN

@interface CoreDataStack : NSObject

@property(class, nonatomic, readonly, null_unspecified) CoreDataStack *sharedStack;

@property(nonatomic, readonly) NSPersistentContainer *persistentContainer;

- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithError:(NSError **)error;
- (instancetype)initAsInMemory:(BOOL)inMemory error:(NSError **)error NS_DESIGNATED_INITIALIZER;

- (BOOL)saveViewContextIfNeededWithError:(NSError **)error;

// MARK: Debug
+ (void)addSampleDataToContext:(NSManagedObjectContext *)context;

@end

NS_ASSUME_NONNULL_END
