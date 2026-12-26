#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface BlobView : UIView

@property (nonatomic, strong) UIVisualEffectView *blurView;
@property (nonatomic, strong) UIView *tintView;
@property (nonatomic, strong) CAGradientLayer *highlightLayer;

- (instancetype)initWithColor:(UIColor *)color
                   alpha:(CGFloat)alpha
                cornerRadius:(CGFloat)cornerRadius
                     blurStyle:(UIBlurEffectStyle)blurStyle;

@end

NS_ASSUME_NONNULL_END
