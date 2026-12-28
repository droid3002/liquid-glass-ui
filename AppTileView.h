#import <UIKit/UIKit.h>
#import "GlassPanelView.h"

NS_ASSUME_NONNULL_BEGIN

@interface AppTileView : GlassPanelView

@property (nonatomic, strong) UIImageView *iconView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, copy) NSString *urlScheme;

- (instancetype)initWithIconName:(NSString *)iconName
                          title:(NSString *)title
                     urlScheme:(NSString *)urlScheme;

@end

NS_ASSUME_NONNULL_END
