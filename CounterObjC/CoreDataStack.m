//
//  CoreDataStack.m
//  CounterObjC
//
//  Created by Matthew Yuen on 18/8/2025.
//

#import "CoreDataStack.h"

static CoreDataStack *__coreDataStackSharedStorage;

@interface CoreDataStack ()

@end

@implementation CoreDataStack

// TODO: This will return nil when stack creation fails. Handle nil.
+ (CoreDataStack *)sharedStack {
    if (__coreDataStackSharedStorage) return __coreDataStackSharedStorage;
    __coreDataStackSharedStorage = [[CoreDataStack alloc] initWithError:nil];
    return __coreDataStackSharedStorage;
}

- (instancetype)initWithError:(NSError **)error {
    return [self initAsInMemory:NO error:error];
}

- (instancetype)initAsInMemory:(BOOL)inMemory error:(NSError **)error {
    self = [super init];
    if (self) {
        _persistentContainer = [[NSPersistentContainer alloc] initWithName:@"CounterObjC"];
        
        for (NSPersistentStoreDescription *description in _persistentContainer.persistentStoreDescriptions) {
            NSNumber *yes = [[NSNumber alloc] initWithBool:YES];
            [description setOption:yes forKey:NSInferMappingModelAutomaticallyOption];
            [description setOption:yes forKey:NSMigratePersistentStoresAutomaticallyOption];
            
            if (inMemory) {
                [description setURL:[[NSURL alloc] initWithString:@"/dev/null"]];
            }
            
        }
        
        __block NSError *storeLoadError;
        [_persistentContainer loadPersistentStoresWithCompletionHandler:^(NSPersistentStoreDescription * _Nonnull description, NSError * _Nullable error) {
            if (error) {
                storeLoadError = error;
            }
        }];
        
        if (storeLoadError) {
            *error = storeLoadError;
            return nil;
        }
        
    }
    return self;
}

- (BOOL)saveViewContextIfNeededWithError:(NSError **)error {
    if (!self.persistentContainer.viewContext.hasChanges) return YES;
    return [self.persistentContainer.viewContext save:error];
}

@end


