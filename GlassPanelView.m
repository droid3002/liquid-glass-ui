#import "GlassPanelView.h"

@implementation GlassPanelView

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

- (instancetype)initWithCornerRadius:(CGFloat)cornerRadius
                         blurStyle:(UIBlurEffectStyle)blurStyle {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        [self commonSetup];
        _cornerRadius = cornerRadius;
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
    self.blurView.alpha = 0.82;
    [self addSubview:self.blurView];

    // Thin, bright border that mimics the edge of a pane of glass.
    self.borderLayer = [CALayer layer];
    self.borderLayer.borderWidth = 1.0 / [UIScreen mainScreen].scale;
    self.borderLayer.borderColor = [[UIColor colorWithWhite:1.0 alpha:0.22] CGColor];
    self.borderLayer.masksToBounds = YES;
    [self.layer addSublayer:self.borderLayer];

    // Glossy specular highlight along the top edge.
    self.highlightLayer = [CAGradientLayer layer];
    self.highlightLayer.startPoint = CGPointMake(0.5, 0.0);
    self.highlightLayer.endPoint = CGPointMake(0.5, 0.55);
    self.highlightLayer.colors = @[(id)[UIColor colorWithWhite:1.0 alpha:0.60].CGColor,
                                   (id)[UIColor colorWithWhite:1.0 alpha:0.0].CGColor];
    [self.layer insertSublayer:self.highlightLayer atIndex:0];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.blurView.frame = self.bounds;
    self.blurView.layer.cornerRadius = _cornerRadius;
    self.layer.cornerRadius = _cornerRadius;

    self.borderLayer.frame = self.bounds;
    self.borderLayer.cornerRadius = _cornerRadius;
    self.borderLayer.borderWidth = 1.0 / [UIScreen mainScreen].scale;

    self.highlightLayer.frame = CGRectMake(0, 0, self.bounds.size.width,
                                           self.bounds.size.height * 0.55);
}

- (void)setCornerRadius:(CGFloat)cornerRadius {
    _cornerRadius = cornerRadius;
    [self setNeedsLayout];
}

@end
