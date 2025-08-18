//
//  CoreDataStack.m
//  CounterObjC
//
//  Created by Matthew Yuen on 18/8/2025.
//

#import "CoreDataStack.h"

#import "Counter.h"

static CoreDataStack *__coreDataStackSharedStorage;

@interface CoreDataStack ()

@end

@implementation CoreDataStack

// TODO: This will return nil when stack creation fails. Handle nil.
+ (CoreDataStack *)sharedStack {
    if (__coreDataStackSharedStorage) return __coreDataStackSharedStorage;
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    
    BOOL inMemory = [defaults boolForKey:@"com.genapps.CounterObjC.in-memory-database"];
    BOOL addSampleData = [defaults boolForKey:@"com.genapps.CounterObjC.add-sample-data"];
    
    __coreDataStackSharedStorage = [[CoreDataStack alloc] initAsInMemory:inMemory error:nil];
    
    if (addSampleData) {
        NSManagedObjectContext *viewContext = __coreDataStackSharedStorage.persistentContainer.viewContext;
        [CoreDataStack addSampleDataToContext:viewContext];
    }
    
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
                [description setURL:[[NSURL alloc] initFileURLWithPath:@"/dev/null"]];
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

// MARK: - Debug

+ (void)addSampleDataToContext:(NSManagedObjectContext *)context {
    [context performBlockAndWait:^{
        
        Counter *counter1 = [[Counter alloc] initWithContext:context];
        counter1.name = @"Counter 1";
        
        Counter *counter2 = [[Counter alloc] initWithContext:context];
        counter2.name = @"Counter 2";
        counter2.count = 100;
        
        Counter *counter3 = [[Counter alloc] initWithContext:context];
        counter3.name = @"Counter 3";
        counter3.count = -100;
        
    }];
}

@end


