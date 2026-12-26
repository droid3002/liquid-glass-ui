#import "BlobView.h"

@implementation BlobView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) [self commonSetup];
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) [self commonSetup];
    return self;
}

- (instancetype)initWithColor:(UIColor *)color
                   alpha:(CGFloat)alpha
                cornerRadius:(CGFloat)cornerRadius
                     blurStyle:(UIBlurEffectStyle)blurStyle {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        [self commonSetup];
        self.layer.cornerRadius = cornerRadius;
        self.blurView.layer.cornerRadius = cornerRadius;
        self.tintView.backgroundColor = [color colorWithAlphaComponent:alpha];
        self.blurView.effect = [UIBlurEffect effectWithStyle:blurStyle];
    }
    return self;
}

- (void)commonSetup {
    self.backgroundColor = UIColor.clearColor;
    self.layer.masksToBounds = YES;

    self.blurView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial]];
    self.blurView.translatesAutoresizingMaskIntoConstraints = NO;
    self.blurView.layer.masksToBounds = YES;
    self.blurView.alpha = 0.85;
    [self addSubview:self.blurView];

    // Tinted layer on top of the blur to give the blob its hue while keeping
    // the frosted look of whatever sits behind it.
    self.tintView = [[UIView alloc] init];
    self.tintView.translatesAutoresizingMaskIntoConstraints = NO;
    self.tintView.layer.masksToBounds = YES;
    self.tintView.alpha = 0.50;
    [self addSubview:self.tintView];

    // Subtle specular rim on the top edge of each blob.
    self.highlightLayer = [CAGradientLayer layer];
    self.highlightLayer.startPoint = CGPointMake(0.5, 0.0);
    self.highlightLayer.endPoint = CGPointMake(0.5, 0.5);
    self.highlightLayer.colors = @[(id)[UIColor colorWithWhite:1.0 alpha:0.45].CGColor,
                                   (id)[UIColor colorWithWhite:1.0 alpha:0.0].CGColor];
    [self.layer insertSublayer:self.highlightLayer atIndex:0];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.blurView.frame = self.bounds;
    self.tintView.frame = self.bounds;
    self.highlightLayer.frame = CGRectMake(0, 0, self.bounds.size.width, self.bounds.size.height * 0.5);
    self.tintView.layer.cornerRadius = self.layer.cornerRadius;
    self.blurView.layer.cornerRadius = self.layer.cornerRadius;
}

- (void)setCornerRadius:(CGFloat)cornerRadius {
    self.layer.cornerRadius = cornerRadius;
    self.blurView.layer.cornerRadius = cornerRadius;
    self.tintView.layer.cornerRadius = cornerRadius;
}

@end
