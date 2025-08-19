//
//  CountersListViewController.m
//  CounterObjC
//
//  Created by Matthew Yuen on 18/8/2025.
//

#import "CountersListViewController.h"

#import <CoreData/CoreData.h>
#import <OSLog/OSLog.h>

#import "Counter.h"
#import "CounterDetailViewController.h"

@interface CountersListViewController () <NSFetchedResultsControllerDelegate, UICollectionViewDelegate>

// MARK: Views
@property(nonatomic, readonly, null_unspecified) UICollectionView *collectionView;

// MARK: Actions
- (void)renameCounterWithID:(NSManagedObjectID *)objectID;

// MARK: Collection View
@property(nonatomic, readonly, null_unspecified) UICollectionViewDiffableDataSource *dataSource;
- (UICollectionViewLayout *)createCollectionViewLayout;

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath;
- (UIContextMenuConfiguration *)collectionView:(UICollectionView *)collectionView contextMenuConfigurationForItemAtIndexPath:(nonnull NSIndexPath *)indexPath point:(CGPoint)point;

// MARK: Core Data
@property(nonatomic, readonly, null_unspecified) NSManagedObjectContext *context;
@property(nonatomic, null_unspecified) NSFetchedResultsController *fetchedResultsController;
- (void)performFetch;

- (void)controller:(NSFetchedResultsController *)controller didChangeContentWithSnapshot:(NSDiffableDataSourceSnapshot<NSString *,NSManagedObjectID *> *)snapshot;

// MARK: Configuration
- (void)configure;
- (void)configureNavigationItem;
- (void)configureCollectionView;
- (void)configureFetchedResultsController;

// MARK: Debug
@property(nonatomic, nonnull) os_log_t logger;

@end

@implementation CountersListViewController

// MARK: - Views

- (UICollectionView *)collectionView {
    return (UICollectionView *)self.view;
}


// MARK: - View Controller Lifecycle

- (void)loadView {
    [self setView:[[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:[self createCollectionViewLayout]]];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self configure];
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    
    for (NSIndexPath *indexPath in self.collectionView.indexPathsForSelectedItems) {
        [self.collectionView deselectItemAtIndexPath:indexPath animated:animated];
    }
}

- (void)setEditing:(BOOL)editing animated:(BOOL)animated {
    [super setEditing:editing animated:animated];
    [[self collectionView] setEditing:editing];
}


 // MARK: - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
    if ([segue.identifier isEqualToString:@"showCounterDetail"]) {
        CounterDetailViewController *vc = segue.destinationViewController;
        vc.coreDataStack = self.coreDataStack;
        vc.counterID = (NSManagedObjectID *)sender;
    } else {
        os_log_fault(self.logger, "Unrecognised segue identifier: %@", segue.identifier);
    }
}


// MARK: - Actions

- (IBAction)didTapAddButton:(id)sender {
    os_log_debug(self.logger, "Creating new counter...");
    NSManagedObjectContext *context = self.context;
    Counter *newCounter = [[Counter alloc] initWithContext:context];
    os_log_debug(self.logger, "Created new counter: %@", [newCounter description]);
}

- (void)renameCounterWithID:(NSManagedObjectID *)objectID {
    Counter *counter = [self.context objectWithID:objectID];
    
    NSString *alertTitle = [NSString stringWithFormat:@"Rename \"%@\"", counter.name];
    NSString *message = @"Change the name of the counter.";
    
    UIAlertController *renameAlert = [UIAlertController alertControllerWithTitle:alertTitle
                                                                         message:message
                                                                  preferredStyle:UIAlertControllerStyleAlert];
    
    [renameAlert addTextFieldWithConfigurationHandler:^(UITextField * _Nonnull textField) {
        textField.placeholder = @"New Name...";
    }];
    
    __weak UIAlertController *weakAlert = renameAlert;
    UIAlertAction *renameAction = [UIAlertAction actionWithTitle:@"Rename"
                                                           style:UIAlertActionStyleDefault
                                                         handler:^(UIAlertAction * _Nonnull action) {
        UIAlertController *alert = weakAlert;
        if (alert == nil) return;
        
        UITextField *renameField = [alert.textFields objectAtIndex:0];
        counter.name = renameField.text;
    }];
    
    UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"Cancel"
                                                           style:UIAlertActionStyleCancel
                                                         handler:nil];
    
    [renameAlert addAction:renameAction];
    [renameAlert addAction:cancelAction];
    
    [self presentViewController:renameAlert animated:YES completion:nil];
    
}

// MARK: - Collection View

- (UICollectionViewLayout *)createCollectionViewLayout {
    
    UICollectionLayoutListConfiguration *configuration = [[UICollectionLayoutListConfiguration alloc] initWithAppearance:UICollectionLayoutListAppearancePlain];
    
    __weak CountersListViewController *weakSelf = self;
    [configuration setTrailingSwipeActionsConfigurationProvider:^UISwipeActionsConfiguration * _Nullable(NSIndexPath * _Nonnull indexPath) {
        
        UIContextualAction *renameAction = [UIContextualAction
                                            contextualActionWithStyle:UIContextualActionStyleNormal
                                            title:@"Rename"
                                            handler:^(UIContextualAction * _Nonnull action, UICollectionViewListCell * _Nonnull sourceView, void (^ _Nonnull completionHandler)(BOOL)) {
            if (!weakSelf) return completionHandler(NO);
            CountersListViewController *self = weakSelf;
            
            NSManagedObjectID *counterID = [self.dataSource itemIdentifierForIndexPath:indexPath];
            [self renameCounterWithID:counterID];
            
            return completionHandler(YES);
        }];
        
        renameAction.backgroundColor = [UIColor systemCyanColor];
        renameAction.image = [UIImage systemImageNamed:@"pencil"];
        
        UIContextualAction *deleteAction = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleDestructive title:@"Delete" handler:^(UIContextualAction * _Nonnull action, UICollectionViewListCell * _Nonnull sourceView, void (^ _Nonnull completionHandler)(BOOL)) {
            if (!weakSelf) return completionHandler(NO);
            CountersListViewController *self = weakSelf;
            
            NSManagedObjectID *counterID = [self.dataSource itemIdentifierForIndexPath:indexPath];
            Counter *counter = [self.context objectWithID:counterID];
            [self.context deleteObject:counter];
            
            os_log_debug(self.logger, "Deleted counter with id: %@", counterID);
            completionHandler(YES);
        }];
        
        deleteAction.image = [UIImage systemImageNamed:@"trash"];
        
        return [UISwipeActionsConfiguration configurationWithActions:@[
            deleteAction,
            renameAction,
        ]];
    }];
    
    return [UICollectionViewCompositionalLayout layoutWithListConfiguration:configuration];
}

- (void)configureCollectionView {
    NSManagedObjectContext *context = self.coreDataStack.persistentContainer.viewContext;
    
    UICollectionViewCellRegistration *counterItem = [UICollectionViewCellRegistration registrationWithCellClass:[UICollectionViewListCell class] configurationHandler:^(UICollectionViewListCell * _Nonnull cell, NSIndexPath * _Nonnull indexPath, id  _Nonnull item) {
        
        NSManagedObjectID *counterID = [self.dataSource itemIdentifierForIndexPath:indexPath];
        if (!counterID) return;
        Counter *counter = [context existingObjectWithID:counterID error:nil];
        if (!counter) return;
        
        UIListContentConfiguration *configuration = [cell defaultContentConfiguration];
        
        [configuration setText:counter.name];
        [configuration setSecondaryText:[NSString stringWithFormat:@"%lld", counter.count]];
        
        [cell setContentConfiguration:configuration];
        
        cell.accessories = @[
            [[UICellAccessoryDelete alloc] init],
        ];
    }];
    
    _dataSource = [[UICollectionViewDiffableDataSource alloc]
                   initWithCollectionView:self.collectionView cellProvider:^UICollectionViewCell * _Nullable(UICollectionView * _Nonnull collectionView, NSIndexPath * _Nonnull indexPath, id  _Nonnull itemIdentifier) {
        return [collectionView dequeueConfiguredReusableCellWithRegistration:counterItem forIndexPath:indexPath item:itemIdentifier];
    }];
    
    self.collectionView.delegate = self;
}

// MARK: Delegate Methods

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    NSManagedObjectID *counterID = [self.dataSource itemIdentifierForIndexPath:indexPath];
    [self performSegueWithIdentifier:@"showCounterDetail" sender:counterID];
}

- (UIContextMenuConfiguration *)collectionView:(UICollectionView *)collectionView contextMenuConfigurationForItemAtIndexPath:(NSIndexPath *)indexPath point:(CGPoint)point {
    
    __weak CountersListViewController *weakSelf = self;
    
    UIAction *renameAction = [UIAction actionWithHandler:^(UIAction * _Nonnull action) {
        CountersListViewController *self = weakSelf;
        if (self == nil) return;
        
        os_log_info(self.logger, "Rename requested");
        NSManagedObjectID *counterID = [self.dataSource itemIdentifierForIndexPath:indexPath];
        [self renameCounterWithID:counterID];
    }];
    
    renameAction.title = @"Rename";
    renameAction.image = [UIImage systemImageNamed:@"pencil"];
    
    UIAction *deleteAction = [UIAction actionWithHandler:^(UIAction * _Nonnull action) {
        CountersListViewController *self = weakSelf;
        if (self == nil) return;
        
        NSManagedObjectID *counterID = [self.dataSource itemIdentifierForIndexPath:indexPath];
        Counter *counter = [self.context objectWithID:counterID];
        [self.context deleteObject:counter];
    }];
    
    deleteAction.title = @"Delete";
    deleteAction.attributes = UIMenuElementAttributesDestructive;
    deleteAction.image = [UIImage systemImageNamed:@"trash"];
    
    UIMenu *contextMenu = [UIMenu menuWithChildren:@[
        renameAction,
        deleteAction,
    ]];
    
    return [UIContextMenuConfiguration configurationWithIdentifier:nil
                                                   previewProvider:nil
                                                    actionProvider:^UIMenu * _Nullable(NSArray<UIMenuElement *> * _Nonnull suggestedActions) {
        return contextMenu;
    }];
}


// MARK: - Core Data

- (NSManagedObjectContext *)context {
    return self.coreDataStack.persistentContainer.viewContext;
}

- (void)performFetch {
    NSError *fetchError;
    if (![_fetchedResultsController performFetch:&fetchError]) {
        os_log_error(self.logger, "Failed to perform fetch with error: %@", [fetchError localizedDescription]);
    }
}

- (void)controller:(NSFetchedResultsController *)controller didChangeContentWithSnapshot:(NSDiffableDataSourceSnapshot<NSString *,NSManagedObjectID *> *)snapshot {
    [self.dataSource applySnapshot:snapshot animatingDifferences:YES];
}

- (void)configureFetchedResultsController {
    NSFetchRequest *fetchRequest = [Counter fetchRequest];
    [fetchRequest setSortDescriptors:[Counter defaultSortDescriptors]];
    
    NSManagedObjectContext *context = self.context;
    
    _fetchedResultsController = [[NSFetchedResultsController alloc] initWithFetchRequest:fetchRequest
                                                                    managedObjectContext:context
                                                                      sectionNameKeyPath:nil
                                                                               cacheName:nil];
    
    [_fetchedResultsController setDelegate:self];
    
    [self performFetch];
}

// MARK: - Configuration

- (void)configure {
    [self configureNavigationItem];
    [self configureCollectionView];
    [self configureFetchedResultsController];
}

- (void)configureNavigationItem {
    self.navigationItem.rightBarButtonItems = @[
        self.navigationItem.rightBarButtonItem,
        self.editButtonItem,
    ];
}


// MARK: - Debug

- (os_log_t)logger {
    if (_logger) return _logger;
    _logger = os_log_create("CounterObjC", "CountersListViewController");
    return _logger;
}

@end
