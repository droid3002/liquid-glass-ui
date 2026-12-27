#import "AppTileView.h"

@interface AppTileView ()

@property (nonatomic, strong) UITapGestureRecognizer *tapGesture;
@property (nonatomic, copy) NSString *urlScheme;
@property (nonatomic, assign) BOOL isHighlighted;
@property (nonatomic, strong) CAShapeLayer *glassBorder;
@property (nonatomic, strong) CAGradientLayer *specularHighlight;

@end

@implementation AppTileView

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

- (instancetype)initWithIconName:(NSString *)iconName title:(NSString *)title urlScheme:(NSString *)urlScheme {
    self = [super initWithCornerRadius:28 blurStyle:UIBlurEffectStyleSystemUltraThinMaterial];
    if (self) {
        _urlScheme = urlScheme;
        
        self.iconView = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:iconName]];
        self.iconView.translatesAutoresizingMaskIntoConstraints = NO;
        self.iconView.tintColor = UIColor.whiteColor;
        self.iconView.contentMode = UIViewContentModeScaleAspectFit;
        [self addSubview:self.iconView];

        self.titleLabel = [[UILabel alloc] init];
        self.titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
        self.titleLabel.text = title;
        self.titleLabel.textColor = UIColor.whiteColor;
        self.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
        self.titleLabel.textAlignment = NSTextAlignmentCenter;
        self.titleLabel.numberOfLines = 2;
        self.titleLabel.shadowColor = UIColor.blackColor;
        self.titleLabel.shadowOffset = CGSizeMake(0, 1);
        [self addSubview:self.titleLabel];

        self.tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTap:)];
        self.tapGesture.numberOfTapsRequired = 1;
        [self addGestureRecognizer:self.tapGesture];

        [self setNeedsLayout];
    }
    return self;
}

- (void)commonSetup {
    self.backgroundColor = UIColor.clearColor;
    self.layer.masksToBounds = YES;
    self.layer.cornerRadius = 28;
    
    self.glassBorder = [CALayer layer];
    self.glassBorder.borderWidth = 1.0 / [UIScreen mainScreen].scale;
    self.glassBorder.borderColor = [[UIColor colorWithWhite:1.0 alpha:0.30] CGColor];
    self.glassBorder.masksToBounds = YES;
    [self.layer addSublayer:self.glassBorder];

    self.specularHighlight = [CAGradientLayer layer];
    self.specularHighlight.startPoint = CGPointMake(0.5, 0.0);
    self.specularHighlight.endPoint = CGPointMake(0.5, 0.55);
    self.specularHighlight.colors = @[(id)[UIColor colorWithWhite:1.0 alpha:0.70].CGColor,
                                      (id)[UIColor colorWithWhite:1.0 alpha:0.0].CGColor];
    [self.layer insertSublayer:self.specularHighlight atIndex:0];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.blurView.frame = self.bounds;
    self.blurView.layer.cornerRadius = 28;
    self.tintView.layer.cornerRadius = 28;
    self.layer.cornerRadius = 28;

    self.glassBorder.frame = self.bounds;
    self.glassBorder.cornerRadius = 28;
    self.glassBorder.borderWidth = 1.0 / [UIScreen mainScreen].scale;

    self.specularHighlight.frame = CGRectMake(0, 0, self.bounds.size.width,
                                              self.bounds.size.height * 0.55);

    CGFloat w = self.bounds.size.width;
    CGFloat h = self.bounds.size.height;
    CGFloat iconSize = MIN(w, h) * 0.40;
    self.iconView.frame = CGRectMake((w - iconSize) / 2.0,
                                     (h - iconSize) / 2.0 - 10,
                                     iconSize, iconSize);
    self.titleLabel.frame = CGRectMake(6, (h - iconSize) / 2.0 + iconSize + 8,
                                       w - 12, 28);
}

- (void)setHighlighted:(BOOL)highlighted {
    if (_isHighlighted != highlighted) {
        _isHighlighted = highlighted;
        [UIView animateWithDuration:0.1 animations:^{
            self.transform = highlighted ? CGAffineTransformMakeScale(0.95, 0.95) : CGAffineTransformIdentity;
            self.alpha = highlighted ? 0.7 : 1.0;
        }];
    }
}

- (void)handleTap:(UITapGestureRecognizer *)gesture {
    if (gesture.state == UIGestureRecognizerStateEnded) {
        [self setHighlighted:NO];
        if (_urlScheme && [[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:_urlScheme]]) {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:_urlScheme]
                                               options:@{}
                                        completionHandler:nil];
        }
    } else if (gesture.state == UIGestureRecognizerStateBegan) {
        [self setHighlighted:YES];
    }
}

@end
