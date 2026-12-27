#import <UIKit/UIKit.h>
#import "GlassPanelView.h"

NS_ASSUME_NONNULL_BEGIN

@interface AppTileView : GlassPanelView

@property (nonatomic, strong) UIImageView *iconView;
@property (nonatomic, strong) UILabel *titleLabel;

- (instancetype)initWithIconName:(NSString *)iconName
                          title:(NSString *)title;

@end

NS_ASSUME_NONNULL_END
