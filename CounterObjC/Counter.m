//
//  Counter+CoreDataClass.m
//  Counter
//
//  Created by Matthew Yuen on 17/8/2025.
//
//

#import "Counter.h"

@implementation Counter

// MARK: - Support

+ (NSArray<NSSortDescriptor *> *)defaultSortDescriptors {
    return @[
        [NSSortDescriptor sortDescriptorWithKey:@"name" ascending:YES],
        [NSSortDescriptor sortDescriptorWithKey:@"count" ascending:YES],
        [NSSortDescriptor sortDescriptorWithKey:@"timestamp" ascending:YES],
    ];
}


// MARK: - Validation

- (void)awakeFromInsert {
    [super awakeFromInsert];
    
    self.uuid = [[NSUUID alloc] init];
    self.timestamp = [[NSDate alloc] init];
}

@end
