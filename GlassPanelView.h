#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface GlassPanelView : UIView

@property (nonatomic, strong) UIVisualEffectView *blurView;
@property (nonatomic, strong) CALayer *borderLayer;
@property (nonatomic, strong) CAGradientLayer *highlightLayer;
@property (nonatomic, assign) CGFloat cornerRadius;

- (instancetype)initWithCornerRadius:(CGFloat)cornerRadius
                         blurStyle:(UIBlurEffectStyle)blurStyle;

@end

NS_ASSUME_NONNULL_END
